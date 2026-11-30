import math, random, sys
from PIL import Image, ImageDraw, ImageFilter
W,H=1456,816
HOR=650            # horizon (80 % de la hauteur)
CX=int(0.60*W); RW=int(0.20*W); TOP=int(0.40*H); RH=HOR-TOP   # dôme : 40 % largeur, sommet à 60 % de hauteur
def hexgrid(d, cell, clip, col, width, alpha_img=None):
    s=cell; h=math.sqrt(3)*s
    for i in range(-2, W//int(1.5*s)+3):
        for j in range(-2, H//int(h)+3):
            x=i*1.5*s; y=j*h+(h/2 if i%2 else 0)
            pts=[(x+s*math.cos(math.radians(60*k)), y+s*math.sin(math.radians(60*k))) for k in range(7)]
            d.line(pts, fill=col, width=width)
def make(fleche):
    random.seed(3)
    im=Image.new("RGB",(W,H))
    d=ImageDraw.Draw(im)
    for y in range(HOR):  # ciel dégradé
        t=y/HOR; d.line([(0,y),(W,y)], fill=(int(110+70*t),int(150+50*t),int(190+20*t)))
    # nuages
    for (x,y,r) in [(250,250,110),(360,200,130),(480,260,100),(170,320,80),(1250,180,70),(1340,210,60)]:
        d.ellipse([x-r,y-r*0.7,x+r,y+r*0.7], fill=(236,214,180))
    if fleche:  # résille très ténue sur tout le ciel
        sky=Image.new("RGBA",(W,H),(0,0,0,0)); ds=ImageDraw.Draw(sky)
        hexgrid(ds,95,None,(255,255,255,40),1)
        mask=Image.new("L",(W,H),0); ImageDraw.Draw(mask).rectangle([0,0,W,HOR-40],fill=255)
        im.paste(sky,(0,0),Image.composite(sky,Image.new("RGBA",(W,H)),mask).split()[3])
        d=ImageDraw.Draw(im)
        fx=int(0.88*W)  # Flèche, derrière à droite, sort par le haut
        d.polygon([(fx-9,HOR-8),(fx+9,HOR-8),(fx+3,0),(fx-3,0)], fill=(242,240,232))
        d.rectangle([fx-26,HOR-26,fx+26,HOR-6], fill=(230,230,225))
    # champs, lisière lointaine
    d.rectangle([0,HOR,W,H], fill=(104,138,70))
    for k in range(0,W,6): d.line([(k,HOR),(k,HOR-random.randint(4,14))], fill=(70,96,58), width=6)
    for y in range(HOR+20,H,28): d.line([(0,y),(W,y)], fill=(94,128,62), width=3)
    # Arbre au centre du dôme, ~moitié de sa hauteur
    TH=int(RH*TREEH); tb=HOR
    
    cy=tb-int(TH*0.62)
    k=CROWN
    d.rectangle([CX-int(15*k),tb-int(TH*0.45),CX+int(15*k),tb], fill=(84,62,42))
    for (dx,dy,r) in [(0,-22,48),(-50,0,42),(50,0,42),(-30,22,40),(30,22,40),(-70,18,30),(70,18,30),(0,10,46)]:
        d.ellipse([CX+k*(dx-r),cy+k*(dy-r*0.9),CX+k*(dx+r),cy+k*(dy+r*0.9)], fill=(58,88,44))
    # dôme : voile de verre + résille hexagonale clippée
    glass=Image.new("RGBA",(W,H),(0,0,0,0)); dg=ImageDraw.Draw(glass)
    dg.ellipse([CX-RW,TOP,CX+RW,HOR+RH],fill=(220,235,245,45))
    lat=Image.new("RGBA",(W,H),(0,0,0,0)); hexgrid(ImageDraw.Draw(lat),46,None,(245,248,250,150),2)
    m=Image.new("L",(W,H),0); ImageDraw.Draw(m).ellipse([CX-RW,TOP,CX+RW,HOR+RH],fill=255)
    ImageDraw.Draw(m).rectangle([0,HOR,W,H],fill=0)
    la=Image.composite(lat,Image.new("RGBA",(W,H)),m)
    gm=Image.composite(glass,Image.new("RGBA",(W,H)),m)
    im.paste(gm,(0,0),gm); im.paste(la,(0,0),la)
    d=ImageDraw.Draw(im)
    d.arc([CX-RW,TOP,CX+RW,HOR+RH],180,360,fill=(250,250,250),width=4)
    # anneau bas du labo
    d.rectangle([CX-RW-6,HOR-20,CX+RW+6,HOR], fill=(236,236,230))
    for x in range(CX-RW+10,CX+RW,26): d.rectangle([x,HOR-14,x+12,HOR-8], fill=(120,135,145))
    # bâtiment du labo, à gauche du dôme, 1/3 de l'Arbre
    LH=LABH; lx0,lx1=CX-RW-LABW,CX-RW-LABGAP
    d.rectangle([lx0,HOR-LH,lx1,HOR+LABDROP], fill=(240,240,234)); d.rectangle([lx0,HOR-LH,lx1,HOR-LH+5], fill=(200,200,196))
    for x in range(lx0+14,lx1-14,30): d.rectangle([x,HOR-LH+16,x+16,HOR-LH+26], fill=(120,135,145))
    im=im.filter(ImageFilter.GaussianBlur(1.2))
    return im
import json
cfg=json.loads(sys.argv[3]) if len(sys.argv)>3 else {}
TREEH=cfg.get('TREEH',0.54); CROWN=cfg.get('CROWN',1.0); LABH=cfg.get('LABH',int(RH*0.54)//3); LABW=cfg.get('LABW',300); LABGAP=cfg.get('LABGAP',40); LABDROP=cfg.get('LABDROP',0)
make(cfg.get('fleche',False)).save(sys.argv[1]+'/'+sys.argv[2])
