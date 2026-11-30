import json
COMPO="https://s.mj.run/73_bbO_YhOE"
D2="https://cdn.midjourney.com/58de851f-9a5a-473c-bcc4-1e5e1a00fadf/0_2.png"
STY="https://cdn.midjourney.com/f6105580-7662-4a72-986c-419529c95021/0_3.png"
BLOCK="Expressive oil painting, thick impasto and bold palette-knife strokes, simplified flat shapes, stylised monumental clouds, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, visible canvas grain, painterly, not photographic"
NO="text, letters, words, logo, signature, watermark, frame, photorealism, photograph, vector, flat illustration, tractor, machinery, vehicle, farmhouse, house, red roof, snow, mountains, sphere, globe, bubble, planet"
T=("Late summer afternoon, seen from far away in the green field to the south, eye level, low horizon. "
"The same whole hemispherical glass dome with a hexagonal lattice on the horizon, the same ancient oak at its centre, deep green summer foliage, like a giant bell jar placed over the whole tree, clear empty space between the crown and the glass; the same white laboratory block and low ring. "
"Behind, right of the dome, a very thin white tower rises straight up and exits the top of the picture. "
"A second dome is overhead: a faint hexagonal lattice across the whole sky, not a visible sphere. Green fields, no other large tree. ")
P={}
P["v16_2100e"]=T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --no {NO}"
P["v16_2100a"]=f"{COMPO} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 2 --no {NO}"
P["v16_2100b"]=f"{COMPO} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 3 --no {NO}"
P["v16_2100c"]=f"{COMPO} {D2} "+T+BLOCK+f" --ar 16:9 --stylize 250 --sref {STY} --sw 400 --iw 2 --no {NO}"
for k,v in P.items(): print(k,len(v))
json.dump(P,open(__file__.replace('.py','.json'),'w'))
