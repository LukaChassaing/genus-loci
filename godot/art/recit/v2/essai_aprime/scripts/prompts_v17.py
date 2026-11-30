import json
STY="https://cdn.midjourney.com/f6105580-7662-4a72-986c-419529c95021/0_3.png"
BLOCK="Expressive oil painting, thick impasto and bold palette-knife strokes, simplified flat shapes, stylised monumental clouds, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, visible canvas grain, painterly, not photographic"
NO="text, letters, words, logo, signature, watermark, frame, photorealism, photograph, vector, flat illustration, tractor, machinery, vehicle, farmhouse, house, red roof, snow, mountains"
BASE=("Late summer afternoon, seen from far away in the green field to the south, eye level, low horizon. "
"The same whole hemispherical glass dome with a hexagonal lattice on the horizon, the same ancient oak at its centre, deep green summer foliage, like a giant bell jar placed over the whole tree, clear empty space between the crown and the glass; the same white laboratory block and low ring. ")
T100=BASE+("Behind, right of the dome, a very thin white tower rises straight up and exits the top of the picture. "
"A second dome is overhead: a barely visible, very faint thin hexagonal lattice across the whole sky, not a visible sphere. Green fields, no other large tree. ")
T50=BASE+"Open sky, green fields, no other large tree. "
P={}
P["v17_2100e"]=T100+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --no {NO}, sphere, globe, bubble, planet"
P["v17_2050e"]=T50+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --no {NO}, tower, spire"
for k,v in P.items(): print(k,len(v))
json.dump(P,open(__file__.replace('.py','.json'),'w'))
