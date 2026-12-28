# Recopie de travail : lit les téléchargements de target/plantnet/reel/ (non versionnés, voir godot/art/*/SOURCES.md).
# Carte photo d'une fleur ouverte de pommier, détourée (photo CC0 AnRo0002, Commons
# « 20130429Malus domestica blossom2.jpg »), centrée sur les étamines.
from PIL import Image, ImageDraw, ImageFilter
R='/home/lkcs/code/dendrologia/target/plantnet/reel/'
src=Image.open(R+'zoom_orig.png').convert('RGB')
poly=[(200,200),(230,140),(300,75),(370,55),(440,60),(470,100),(480,160),(470,230),(450,270),
 (520,270),(600,290),(660,320),(690,370),(690,410),(670,440),(600,460),(520,470),(460,470),
 (520,500),(590,540),(630,590),(625,630),(580,660),(520,660),(440,650),(380,640),(300,640),(285,600),
 (280,640),(270,720),(240,790),(180,815),(100,810),(80,760),(90,650),(120,560),(160,500),
 (130,520),(60,500),(30,450),(15,370),(40,320),(100,290),(130,245),(180,240),(205,260)]
S=2
W,H=src.size
m=Image.new('L',(W*S,H*S)); ImageDraw.Draw(m).polygon([(x*S,y*S) for x,y in poly],fill=255)
m=m.filter(ImageFilter.MinFilter(3*S+1)).filter(ImageFilter.GaussianBlur(S*1.2)).resize((W,H),Image.LANCZOS)
# Fond vert sombre resté dans le contour : transparent (les étamines vert-jaune sont claires, gardées).
mp=m.load(); sp=src.load()
for y in range(H):
    for x in range(W):
        r,g,b=sp[x,y]
        if mp[x,y] and g>r+12 and (r+g+b)/3<165 and (x-310)**2+(y-400)**2>150**2:
            mp[x,y]=0
m=m.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.0))
rgba=src.copy(); rgba.putalpha(m)
cx,cy,h=310,400,410
card=Image.new('RGBA',(2*h,2*h)); card.paste(rgba,(h-cx,h-cy))
card=card.resize((512,512),Image.LANCZOS)
card.save('/home/lkcs/code/dendrologia/godot/art/fleurs/cartes/malus_domestica.webp',lossless=True)
bg=Image.new('RGBA',card.size,(30,30,30,255)); bg.alpha_composite(card); bg.convert('RGB').save(R+'carte_apercu.png')
