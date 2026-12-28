#!/usr/bin/env python3
"""Plantes du pré autour de l'arbre : modèles 3D CC0 de Poly Haven, convertis pour un chargement sans import Godot.

    scripts/prairie_assets.py            # télécharge et convertit toutes les plantes de PLANTES

Pour chaque modèle : le glTF 1k (maillages), la couleur (Diffuse) et le masque (Alpha) 1k. Sorties dans
godot/art/prairie/ :
  - <nom>.bin : les maillages du modèle (variantes), format simple lu par godot/scripts/meadow_flora.gd :
      u32 nombre de maillages, puis pour chacun : u32 nb sommets, u32 nb indices, f32 positions (3n), f32 normales (3n),
      f32 uv (2n), u32 indices ;
  - <nom>.webp : couleur RGBA (masque dans l'alpha), 1024 px.
Licence : CC0 (Poly Haven), auteurs dans godot/art/prairie/SOURCES.md.
"""
import io
import json
import pathlib
import struct
import sys
import urllib.request

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from plante import ROOT  # noqa: E402

UA = "dendrologia-bench/1.0"
# Nom Poly Haven -> nom du fichier (espèce).
PLANTES = {
    "dandelion_01": "taraxacum",
    "celandine_01": "ficaria",
    "shrub_sorrel_01": "oxalis",
    "nettle_plant": "urtica",
}
COMPONENT = {5121: "B", 5123: "H", 5125: "I", 5126: "f"}
NCOMP = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}


def get(url: str) -> bytes:
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": UA}), timeout=120) as r:
        return r.read()


def accessor(gl: dict, binary: bytes, k: int) -> list:
    a = gl["accessors"][k]
    v = gl["bufferViews"][a["bufferView"]]
    n = NCOMP[a["type"]]
    fmt = COMPONENT[a["componentType"]]
    size = struct.calcsize(fmt)
    stride = v.get("byteStride", size * n)
    off = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    out = []
    for i in range(a["count"]):
        out.extend(struct.unpack_from(f"<{n}{fmt}", binary, off + i * stride))
    return out


def main() -> int:
    out = ROOT / "godot" / "art" / "prairie"
    out.mkdir(parents=True, exist_ok=True)
    for ph, name in PLANTES.items():
        files = json.loads(get(f"https://api.polyhaven.com/files/{ph}"))
        g = files["gltf"]["1k"]["gltf"]
        gl = json.loads(get(g["url"]))
        binary = get(next(v["url"] for k, v in g["include"].items() if k.endswith(".bin")))
        blob = [struct.pack("<I", len(gl["meshes"]))]
        tris = []
        for m in gl["meshes"]:
            p = m["primitives"][0]
            at = p["attributes"]
            pos = accessor(gl, binary, at["POSITION"])
            nor = accessor(gl, binary, at["NORMAL"])
            uv = accessor(gl, binary, at["TEXCOORD_0"])
            idx = accessor(gl, binary, p["indices"])
            n = len(pos) // 3
            blob.append(struct.pack("<II", n, len(idx)))
            blob.append(struct.pack(f"<{3 * n}f", *pos))
            blob.append(struct.pack(f"<{3 * n}f", *nor))
            blob.append(struct.pack(f"<{2 * n}f", *uv))
            blob.append(struct.pack(f"<{len(idx)}I", *idx))
            tris.append(len(idx) // 3)
        (out / f"{name}.bin").write_bytes(b"".join(blob))
        col = Image.open(io.BytesIO(get(files["Diffuse"]["1k"]["jpg"]["url"]))).convert("RGB")
        alpha = Image.open(io.BytesIO(get(files["Alpha"]["1k"]["jpg"]["url"]))).convert("L").resize(col.size)
        col.putalpha(alpha)
        col.save(out / f"{name}.webp", quality=90)
        info = json.loads(get(f"https://api.polyhaven.com/info/{ph}"))
        authors = ", ".join(f"{a} ({r})" for a, r in info.get("authors", {}).items())
        print(f"{name:10s} <- {ph:16s} {len(tris)} maillages, triangles {tris}  auteurs : {authors}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
