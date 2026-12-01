import sys, colorsys
# Étalonnage d'une planche : mesure (chaleur R−B, contraste p95−p5, saturation) et ajustement des couleurs sans toucher au dessin.
# Usage : python3 etalonne.py <source> <sortie> <chaleur> <contraste> <saturation>
from PIL import Image, ImageStat, ImageEnhance
def stats(im):
    s=im.convert('RGB').resize((400,225)); r,g,b=ImageStat.Stat(s).mean
    L=sorted(s.convert('L').get_flattened_data() if hasattr(s,'get_flattened_data') else s.convert('L').getdata())
    n=len(L); p5,p95=L[int(.05*n)],L[int(.95*n)]
    sat=sum(colorsys.rgb_to_hsv(*(c/255 for c in p))[1] for p in s.getdata())/n
    return r-b, p95-p5, sat, p95
def grade(im, rb, con, sat):
    im=im.convert('RGB')
    for _ in range(3):
        cur=stats(im)
        d=(cur[0]-rb)/2
        R,G,B=im.split(); R=R.point(lambda v:max(0,min(255,v-d))); B=B.point(lambda v:max(0,min(255,v+d)))
        im=Image.merge('RGB',(R,G,B))
        im=ImageEnhance.Contrast(im).enhance(con/stats(im)[1])
        im=ImageEnhance.Color(im).enhance(sat/stats(im)[2])
    return im
src,dst,rb,con,sat=sys.argv[1],sys.argv[2],*map(float,sys.argv[3:6])
im=Image.open(src); out=grade(im,rb,con,sat); out.save(dst,quality=92)
print(dst.split('/')[-1],['%.2f'%x for x in stats(im)],'->',['%.2f'%x for x in stats(out)])
