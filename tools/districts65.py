"""Generate an original 4x4 atlas of ground floors and apartment windows.
No textures from external sources. Signs use a locally installed DejaVu Sans Bold.
"""
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
import random,sys
font=TTFont(sys.argv[1] if len(sys.argv)>1 else '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf')
glyphs=font.getGlyphSet()
out=['<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="1536" viewBox="0 0 1536 1536">']
emit=out.append
def rect(x,y,w,h,c,rr=0):
    emit(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rr}" fill="#{c}"/>')
def disk(x,y,r,c):
    emit(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#{c}"/>')
def path(d,c):
    emit(f'<path fill="#{c}" d="{d}"/>')
def label(text,y,h,w,c):
    shapes=[glyphs[font.getBestCmap()[ord(s)]] for s in text]
    size=sum(k.width+154 for k in shapes)
    emit(f'<g transform="translate({192-w/2:.2f} {y}) scale({w/size:.6f} {-h/1493:.6f})">')
    cur=0
    pen=SVGPathPen(glyphs)
    from fontTools.pens.transformPen import TransformPen
    for g in shapes:
        g.draw(TransformPen(pen,(1,0,0,1,cur,0)))
        cur+=g.width+154
    path(pen.getCommands(),c)
    emit('</g>')
ink='10182a'
gold='ffbe69'
white='fff2bc'
for i,name in enumerate(('CAFE 59','TIDELINE','NORTH PIER','NIGHT OWL','OYSTER','TAPE CLUB','LUNA','ORBIT','DRY DOCK','HARBOR','HOTEL','MIDNIGHT','BAZAAR','EMBER','STUDIO 7','NEON BAY')):
    emit(f'<g transform="translate({i%4*384} {i//4*384})">')
    r=random.Random(i+65)
    c=['ff9362','62f2e0','ffca69','e48adf','92dffa','ffa280','e1aaef','70e4d4'][i%8]
    trim=['713340','16505a','60402e','47315e','154964','853840','3b365b','164653'][i%8]
    wall=['743c38','657785','88604e','42486b','535869','4b3938','886054','326574'][i%8]
    # Store, lamp shade, counter, silhouettes, mullions and brass fittings.
    rect(0,0,384,384,ink)
    rect(3,3,378,218,trim)
    rect(8,21,368,27,ink)
    rect(9,24,366,2,c)
    for x in (11,355):
        rect(x,16,18,195,ink)
        rect(x+7,27,4,162,c)
        for y in (17,186,202):rect(x-2,y,22,6,'ba7445')
    rect(31,32,322,156,ink)
    for x in (34,250):
        rect(x,37,100,143,trim)
        rect(x+3,39,94,134,['f49b5c','247484','da744a','9360a9'][i%4])
        rect(x+6,44,88,125,['ffc178','4ea5a2','ffad5c','ae7599'][i%4])
        for j in range(3):
            y=98+j*25
            for z in range(7):
                l=x+7+12*z
                k=r.randrange(7,19)
                color=r.choice(['52263a',trim,'83453c','374462','20485a'])
                rect(l,y-k,9,k,color,2)
                rect(l+2,y-k-4,5,6,color)
                rect(l+1,y-k//2,7,3,gold if z%3 else c)
            rect(x+3,y,94,5,ink)
        rect(x+3,150,94,23,'603043')
        for u in (23,75):
            rect(x+u,41,2,26,ink)
            disk(x+u+1,70,7,white)
            path(f'M{x+u-11} 69l8 -9h9l8 9Z',ink)
        for z in (0,49,97):rect(x+z,35,4,146,ink)
        rect(x,76,100,4,ink)
        rect(x,177,100,6,c)
        for z in (0,50):rect(x+z,190,49,17,ink,3)
    rect(142,21,100,200,'0a1220')
    rect(147,43,90,166,trim,5)
    for x in (151,194):
        rect(x,46,39,153,ink)
        rect(x+3,49,33,98,'245065')
        rect(x+5,53,28,21,c)
        rect(x+4,79,31,66,'32647a')
        path(f'M{x+4} 111l31 -27v13l-31 31Z','508696')
        rect(x+3,152,33,40,trim)
    for x in (182,199):rect(x,116,4,27,white)
    rect(55,6,274,42,ink,6)
    rect(57,7,270,38,c,5)
    rect(60,10,264,32,ink,4)
    for x in (73,311):disk(x,26,4,c)
    label(name,36,19,min(205,len(name)*21),white if i%2==0 else c)
    # Upper floor. Deliberately different bays, masonry, sash shapes and curtains.
    rect(0,224,384,160,wall)
    for row in range(16):
        rect(0,224+10*row,384,1,trim)
        for col in range(15):rect((col*28+14*(row%2))%384,224+10*row,1,9,trim)
    for x in (3,368):
        rect(x,224,13,160,ink)
        rect(x+5,224,6,160,'bc8d66')
    n=2+i%3
    for j in range(n):
        w=int(336/n)
        x=24+j*w
        rr=22 if i%3==0 else 0
        rect(x+6,240,w-12,124,'342638',rr)
        rect(x+9,242,w-18,114,'b5926d',rr)
        rect(x+12,245,w-24,111,ink,rr)
        inside=r.choice([ink,'253458','ffb466','ffe3a2','ee9d73'])
        rect(x+17,250,w-34,95,inside,rr)
        if inside in (ink,'253458'):
            path(f'M{x+17} 312l{w-34} -43v28l{-w+34} 42Z','405379')
        elif j%2==1:
            for k in range(5):rect(x+17,258+k*6,w-34,3,trim)
        else:
            for dx in (x+17,x+w-29):rect(dx,250,12,95,trim,6)
            rect(x+w//2-1,250,2,34,ink)
            disk(x+w//2,287,8,white)
        rect(x+13,283,w-26,5,ink)
        rect(x+w//2-2,245,4,111,ink)
        rect(x+3,355,w-6,7,'e1bc8b')
        rect(x+4,362,w-8,3,ink)
    rect(0,224,384,6,ink)
    rect(0,230,384,3,'d8a268')
    rect(0,376,384,8,'352a38')
    emit('</g>')
emit('</svg>')
(Path(__file__).resolve().parents[1]/'game/assets/arcades65.svg').write_text('\n'.join(out)+'\n')
