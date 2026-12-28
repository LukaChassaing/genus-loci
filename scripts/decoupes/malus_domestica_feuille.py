# Recopie de travail : lit les téléchargements de target/plantnet/reel/ (non versionnés, voir godot/art/*/SOURCES.md).
# Feuille de pommier redressée (pointe en haut, base en bas), détourée sur le fond blanc d'une planche d'herbier :
# Commons « Malus x domestica Borkh. (AM AK363543).jpg », CC BY 4.0, Ewen Cameron (Auckland Museum).
import math
from PIL import Image, ImageFilter
R='/home/lkcs/code/dendrologia/target/plantnet/reel/'
a=Image.open(R+'herbier_a.jpg').convert('RGB'); k=1280/475
src=a.crop((int(170*k),int(145*k),int(280*k),int(260*k)))
W,H=src.size; sp=src.load()
# masque : plus sombre que le fond
m=Image.new('L',(W,H)); mp=m.load()
for y in range(H):
    for x in range(W):
        r,g,b=sp[x,y]
        mp[x,y]=255 if (r+g+b)/3<175 else 0
# composante connexe contenant le centre
seen=Image.new('1',(W,H)); sv=seen.load()
stack=[(W//2,H//2)]; keep=set()
while stack:
    x,y=stack.pop()
    if x<0 or y<0 or x>=W or y>=H or sv[x,y] or not mp[x,y]: continue
    sv[x,y]=1; keep.add((x,y))
    stack+= [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]
for y in range(H):
    for x in range(W):
        mp[x,y]=255 if (x,y) in keep else 0
m=m.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
rgba=src.copy(); rgba.putalpha(m)
B=(240,282); T=(25,30)
ang=math.degrees(math.atan2(T[0]-B[0], -(T[1]-B[1])))  # angle of B->T from up
rot=rgba.rotate(ang, resample=Image.BICUBIC, expand=True, center=None)
bb=rot.getchannel('A').point(lambda v:255 if v>40 else 0).getbbox()
rot=rot.crop(bb)
rot.save(R+'feuille_rot.png'); print(ang, rot.size)
# Limbe seul (le pétiole et un bout de feuille voisine coupés sous la base), nervure médiane au centre de l'image.
ax=82; top=3; base=333; hw=107
blade=rot.crop((0,top,rot.size[0],base))
canvas=Image.new('RGBA',(2*hw,base-top),(0,0,0,0)); canvas.paste(blade,(hw-ax,0))
canvas.save('/home/lkcs/code/dendrologia/godot/art/feuilles/malus_domestica.webp',lossless=True)
bg=Image.new('RGBA',canvas.size,(255,255,255,255)); bg.alpha_composite(canvas); bg.convert('RGB').save(R+'feuille_finale.png')
print(canvas.size)
