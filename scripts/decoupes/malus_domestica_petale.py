# Recopie de travail : lit les téléchargements de target/plantnet/reel/ (non versionnés, voir godot/art/*/SOURCES.md).
# Découpe d'un pétale (photo CC0 AnRo0002, Commons « 20130429Malus domestica blossom2.jpg ») redressé base -> pointe.
from PIL import Image, ImageDraw, ImageFilter
R='/home/lkcs/code/dendrologia/target/plantnet/reel/'
src=Image.open(R+'zoom_orig.png').convert('RGB')
ox,oy=int(180*1.953),int(120*1.953)
c=src.crop((ox,oy,ox+352,oy+273))
poly=[(20,120),(45,92),(100,58),(150,43),(200,44),(250,58),(295,80),(322,104),(340,130),(343,162),(330,185),(290,203),(240,218),(190,232),(140,240),(95,228),(55,210),(20,190)]
S=4
m=Image.new('L',(352*S,273*S)); ImageDraw.Draw(m).polygon([(x*S,y*S) for x,y in poly],fill=255)
m=m.filter(ImageFilter.MinFilter(4*S+1)).filter(ImageFilter.GaussianBlur(S*1.0)).resize((352,273),Image.LANCZOS)
c.putalpha(m)
W,H=300,440
out=Image.new('RGBA',(W,H)); cp=c.load(); op=out.load()
def samp(x,y):
    x0=int(x); y0=int(y); fx=x-x0; fy=y-y0
    def g(a,b): return cp[min(max(a,0),351),min(max(b,0),272)]
    p=[g(x0,y0),g(x0+1,y0),g(x0,y0+1),g(x0+1,y0+1)]
    return tuple(int(p[0][k]*(1-fx)*(1-fy)+p[1][k]*fx*(1-fy)+p[2][k]*(1-fx)*fy+p[3][k]*fx*fy) for k in range(4))
for j in range(H):
    t=1.0-j/(H-1)
    for i in range(W):
        s=i/(W-1)
        r,g,b,a=samp(20+t*323,140+(s-0.5)*220)
        if t<0.12: a=int(a*t/0.12)
        op[i,j]=(r,g,b,a)
out.save('/home/lkcs/code/dendrologia/godot/art/fleurs/petales/malus_domestica.webp',lossless=True)
out.resize((150,220)).save(R+'petale_apercu.png')
