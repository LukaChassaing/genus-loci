import json
MAQ="https://s.mj.run/vRljKisqtD4"
SUR="https://s.mj.run/5_LiV1ivFJY"
STY="https://cdn.midjourney.com/f6105580-7662-4a72-986c-419529c95021/0_3.png"
BLOCK="Expressive oil painting, thick impasto and bold palette-knife strokes, simplified flat shapes, stylised monumental clouds, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, visible canvas grain, painterly, not photographic"
NO="text, letters, words, logo, signature, watermark, frame, photorealism, photograph, vector, flat illustration, tractor, machinery, vehicle, farmhouse, house, red roof, snow, mountains, tower, spire"
T=("Late summer afternoon, seen from far away in the green field to the south, eye level, low horizon, huge sky. "
"Right of centre, standing on the horizon, a whole hemispherical glass dome with a hexagonal lattice of large glass cells, 40% of the picture width, open sky above it. "
"At its centre the same ancient oak, 400 years old, massive trunk, broad crown, deep green summer foliage, like a giant bell jar placed over the whole tree: the dome is twice as tall as the oak and three times as wide as its crown, clear empty space between the crown and the glass. "
"A low ring of white laboratory buildings around the base of the dome. Against the left edge of the dome a white three-storey laboratory block, its roof at one third of the oak's height. Green fields, no other large tree. ")
P={}
P["v15_2050a"]=f"{MAQ} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 1 --no {NO}"
P["v15_2050b"]=f"{SUR} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 1 --no {NO}"
P["v15_2050c"]=f"{SUR} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 1.5 --no {NO}"
P["v15_2050d"]=f"{SUR} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 2 --no {NO}"
for k,v in P.items(): print(k,len(v))
json.dump(P,open(__file__.replace('.py','.json'),'w'))
