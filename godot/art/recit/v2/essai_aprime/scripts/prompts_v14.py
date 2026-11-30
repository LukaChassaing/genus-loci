import json
REF="https://cdn.midjourney.com/c5486023-ee92-4b93-8c8c-b4e1b3545905/0_2.png"
MAQ="https://s.mj.run/vRljKisqtD4"
STY="https://cdn.midjourney.com/f6105580-7662-4a72-986c-419529c95021/0_3.png"
BLOCK="Expressive oil painting, thick impasto and bold palette-knife strokes, simplified flat shapes, stylised monumental clouds, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, visible canvas grain, painterly, not photographic"
NO="text, letters, words, logo, signature, watermark, frame, photorealism, photograph, vector, flat illustration, tractor, machinery, vehicle, farmhouse, house, red roof, snow, mountains, tower, spire"
T=("Late summer afternoon, seen from far away in the green field to the south, eye level, low horizon, huge sky. "
"Right of centre, standing on the horizon, a whole hemispherical glass dome with a hexagonal lattice of large glass cells, 40% of the picture width, open sky above it. "
"At its centre the same giant ancient oak, 400 years old, deep green summer foliage, like a giant bell jar placed over the whole tree, the glass dome much taller and wider than the tree, clear empty space between the crown and the glass. "
"A low ring of white laboratory buildings around the base of the dome. Left of the dome a long low white laboratory building, one third of the height of the oak. Green fields, no other large tree. ")
P={}
P["v14_2050a"]=f"{MAQ} {REF} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 300 --iw 1 --no {NO}"
P["v14_2050b"]=f"{MAQ} {REF} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 300 --iw 1.5 --no {NO}"
P["v14_2050c"]=f"{MAQ} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 1 --no {NO}"
P["v14_2050d"]=f"{MAQ} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 0.6 --no {NO}"
for k,v in P.items(): print(k,len(v))
json.dump(P,open(__file__.replace('.py','.json'),'w'))
