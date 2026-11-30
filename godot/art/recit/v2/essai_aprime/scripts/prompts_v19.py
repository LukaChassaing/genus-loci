import json
STY="https://cdn.midjourney.com/f6105580-7662-4a72-986c-419529c95021/0_3.png"
REF="https://cdn.midjourney.com/c5486023-ee92-4b93-8c8c-b4e1b3545905/0_2.png"
BLOCK="Expressive oil painting, thick impasto and bold palette-knife strokes, simplified flat shapes, stylised monumental clouds, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, visible canvas grain, painterly, not photographic"
NO="text, letters, words, logo, signature, watermark, frame, photorealism, photograph, vector, flat illustration, tractor, machinery, vehicle, farmhouse, house, red roof, snow, mountains, orange clouds, flat field, tower, spire"
T=("Late summer afternoon, soft golden light, seen from far away across a textured crop field to the south, eye level, low horizon. "
"The same whole hemispherical glass dome with a hexagonal lattice on the horizon; at its centre a massive 400-year-old oak, very thick short trunk, broad low spreading crown wider than tall, deep green summer foliage, like a giant bell jar placed over the whole tree, clear empty space between the crown and the glass; the same white laboratory block; the low ring of buildings passes in front of the foot of the trunk. "
"Cream and bone white clouds, light slate blue sky, no other large tree. ")
def p(sw): return T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} {REF} --sw {sw} --no {NO}"
P={"sw200":p(200),"sw150":p(150),"sw250":p(250)}
for k,v in P.items(): print(k,len(v), len(T))
json.dump(P,open(__file__.replace('.py','.json'),'w'))
