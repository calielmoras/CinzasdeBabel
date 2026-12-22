# BABEL — folhas de sprites (personagens, inimigos, objetos, chefe). Desenho original.
import os, math
import numpy as np
from PIL import Image, ImageDraw
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'spr')
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))
INK = hx('#1a0f1e')
def cv(w, h): return np.zeros((h, w, 4), np.uint8)
def st(im, rows, x, y, pal):
    for j, r in enumerate(rows):
        for i, c in enumerate(r):
            if c in '. ': continue
            if 0 <= y+j < im.shape[0] and 0 <= x+i < im.shape[1]: im[y+j, x+i] = (*hx(pal[c]), 255)
def outline(im, col=INK):
    a = im[..., 3] > 0; o = im.copy(); e = np.zeros_like(a)
    e[1:] |= a[:-1]; e[:-1] |= a[1:]; e[:, 1:] |= a[:, :-1]; e[:, :-1] |= a[:, 1:]
    o[e & ~a] = (*col, 255); return o
def sheet(name, fr): Image.fromarray(np.concatenate(fr, 1)).save(f'{OUT}/{name}.png'); return len(fr)

# ---------------------------------------------------------------- DAG (20x20 por quadro, pés em y=18)
DP = {'h':'#4a2a35','H':'#7d4a44','k':'#2f1a2a','s':'#f0b98d','S':'#ffd9b0','d':'#c98468','e':'#2a1230','w':'#ffffff',
      'b':'#2f68b8','B':'#5fa0e6','n':'#1f3f80','g':'#ffc850','G':'#ffe9a0','p':'#3a2c50','P':'#54426e','o':'#8a4a34'}
HEAD = ["...hh.hh.h..",
        "..hHHhHHhh..",
        ".hHHhhhhhhh.",
        ".hhhhhhhsSh.",
        ".hhhhsSSSSs.",
        ".khhsSeSSes.",
        "..khdSeSSes.",
        "...kdsSSss.."]
HEADUP = ["...hh.hh.h..",
        "..hHHhHHhhh.",
        ".hHHhhhhsSs.",
        ".hhhhhsSeSes",
        ".hhhhsSSeSes",
        ".khhsSSSSSs.",
        "..khdsSSss..",
        "...kddss...."]
HEADBL = [r.replace('e', 'd') if i == 5 else r for i, r in enumerate(HEAD)]
HEADBK = ["...hh.hh.h..","..hHHhHHhh..",".hHHhhhhhhh.",".hhhhhhhhhh.",".hhhhhhhhhh.",".khhhhhhhsS.","..khhhhhhSs.","...kkhhhss.."]
T0 = [".bBBBb.","sbBBBbs","sgggggs",".nbbbb."]
TRUN1 = [".bBBBb.",".bBBBbs","sgggggs","snbbbb."]
TRUN2 = [".bBBBbs","sbBBBbs","sggggg.",".nbbbb."]
TJ = ["sbBBBbs","sbBBBbs",".ggggg.",".nbbbb."]
TC = [".bBBBbs",".bBBBbss",".ggggg.",".nbbbb."]
LEG = {
 'idle': [".p..P..",".o..oo."],
 'r0': ["..pP...",".oo.oo."],'r1': [".pp..PP","oo....o"],'r2': [".pp.PP.","o...oo."],'r3': ["..pP...","..ooo.."],'r4': [".PP..pp","oo....o"],'r5': [".PP.pp.","o...oo."],
 'jump': [".pp.PP.",".o..o.."],'fall': [".p...P.","oo...oo"],'c0': [".pp.P..",".o..oo."],'c1': [".p..PP.",".oo..o."],'dash': ["ppPP...","oo....."]}
def dag(head, tor, leg, hx_=0, hy=0, ty=0, pal=DP):
    im = cv(20, 20); L = LEG[leg]; st(im, L, 7, 17, pal); st(im, tor, 7, 13+ty, pal); st(im, head, 4+hx_, 6+hy+ty-1, pal)
    return outline(im)
white = {k: '#ffffff' if k in 'sSBwG' else '#fff0b0' if k in 'hHbg' else '#ffcf6b' for k in DP}
frames = [dag(HEAD, T0, 'idle'), dag(HEAD, T0, 'idle', 0, 1), dag(HEADBL, T0, 'idle'),                 # 0-2 parado
  dag(HEAD, TRUN1, 'r0', 1, 0), dag(HEAD, TRUN1, 'r1', 1, 0, -1), dag(HEAD, TRUN2, 'r2', 1, 0), dag(HEAD, TRUN2, 'r3', 1, 0), dag(HEAD, TRUN2, 'r4', 1, 0, -1), dag(HEAD, TRUN1, 'r5', 1, 0),  # 3-8 corrida
  dag(HEADUP, TJ, 'jump'), dag(HEAD, TJ, 'fall', 0, 0), dag(HEADBK, TC, 'c0', 1), dag(HEADBK, TC, 'c1', 1, 0, -1), dag(HEAD, TJ, 'dash', 2, 1, 0, white), dag(HEADUP, T0, 'idle')]  # 9 pulo 10 queda 11-12 escalar 13 impulso 14 olhar p/ cima
sheet('dag', frames)

# ---------------------------------------------------------------- PERSONAGENS (24x26, pés em y=24)
def npc(rows, pal, dx=0):
    out = []
    for f in range(2):
        im = cv(24, 26); h = len(rows); 
        for j, r in enumerate(rows): st(im, [r], 5+dx, 25-h+j + (1 if f and j < h*0.62 else 0), pal)
        out.append(outline(im))
    return out
sheet('npc_old', npc(["...wwwww.....","..wWWWWWw....","..wsSSSSw....","..wSeSSeS....","..wsSddSs....","..wWwwwwW....","..wWWWWWw..g.","..rwWWWwr.gGg","..rrwWwrr..o.",".rRrrwrrrr.o.",".rRRrrrrRrso.",".rRRrgrrRrro.",".rRRrgrrRr.o.",".rRRrgrrRr.o.",".rRRrgrrRr.o.","..rrrrrrrr.o.","..kk...kk..o."],
  {'w':'#c9c2d0','W':'#f4efe8','s':'#c98a68','S':'#e8b08a','d':'#a86a52','e':'#2a1230','r':'#7a3a4a','R':'#a65a54','g':'#e0a040','G':'#fff0b0','o':'#6b4232','k':'#3a2430'}))
sheet('npc_mira', npc(["....rrrr.....","..rrRRRrr.rr.","..rRRrrrrrRr.","..rrsSSSs.r..","..rSeSSeS....","..rsSSSSs....","...dsSSd.....","..gyyyyyg....",".gGGgyggGg...",".gGggggggG...",".sGgmMMMMms..",".sggmMoMMms..","..ggmMMoMm...","..gGgggggg...","..gGg..gGg...","...k....k....","...kk...kk..."],
  {'r':'#a63a34','R':'#e06a4a','s':'#d99a74','S':'#ffd0a4','d':'#b87458','e':'#2a1230','g':'#2f6a5a','G':'#4f9a7a','y':'#ffc850','m':'#c9a870','M':'#f6e6bc','o':'#b04a3a','k':'#3a2430'}))
CL = {'a':'#8a6458','A':'#b98a70','L':'#e0b890','d':'#5c3e44','o':'#ffe9a0','c':'#3a2430','b':'#b04a34','B':'#e07a4a'}
sheet('npc_calado', npc(["....aaaa.....","...aALAAa....","..aALAAAAd...","..aAoAAoAd...","..aAoAAoAd...","..aAAAAAdd...","...aAcAdd....","..aaAAAdda...",".aALAcAAdAa..",".aAaAAcAdaA..",".aA.aAAAd.aA.","..A.aAcAd.BBb","....aAAAd.Bbb","....aA.Ad....","....aA.Ad....","...aAA.AAd..."], CL))
sheet('npc_merchant', npc(["...tttttt....","..tTTTTTTt...","..yyyyyyyyy..","..aAoAAoAd...","..aAoAAoAd...","..aAAAAAdd...","..pPPPPPPp...",".pPPpPPpPPp..",".pPpPPPPpPp..",".aApyyyypaA..",".BbpPPPPpBb..","..ypPPPPpy...","..ypPPPPpy...","..ppPPPPpp...","...pp..pp...."], {**CL,'t':'#7e2f6a','T':'#b04a8a','y':'#ffc850','p':'#2f5a8a','P':'#4f8ac0'}))
sheet('npc_child', npc(["....aaaa.....","...aALAAa....","..aALAAAAd.f.","..aAoAAoAd.fF","..aAoAAoAd.g.","...aAAAdd..g.","...aAAAda..g.","..aAaAAdaaag.","..aAAAAAd..g.","...aAAAd.....","...aA.Ad....."], {**CL,'f':'#ff9ccb','F':'#ffe0ee','g':'#46a052'}))
sheet('npc_father', npc(["....hhhhh....","...hHhhhhh...","..hhssaAaA...","..hsSSaALa...","..hseSaoAd...","..hsSSaAAd...","...ddsaAd....","..bBBgaALa...",".bBBbgaAAAa..",".bBbbgaAcAa..",".sBbbgaAAdA..",".sSbbgacAdA..",".s.nbgaAAdaA.","...nbbaAd.dA.","...pP..aAd...","...pP..aAd...","...oo..aAA..."], {**CL,'h':'#4a2a35','H':'#7d4a44','s':'#d99a74','S':'#f0b98d','e':'#2a1230','b':'#2f5a9a','B':'#4f86c8','n':'#1f3f70','g':'#ffc850','p':'#3a2c50','P':'#54426e','o':'#8a4a34'}))
sheet('npc_mark', [outline(np.pad(cv(1,1), ((25,0),(23,0),(0,0))))]*2)

# ---------------------------------------------------------------- INIMIGOS
def walker(f):
    im = cv(20, 20); b = [0,1,1,0][f]; y = 5+b
    st(im, ["....aaaaa...","..aaALLAAd..",".aALAAAAAAd.",".aAAAAoAAoA.",".aAAAAoAAoA.",".aAAcAAAAAd.","..aAAcAAAd..","..daAAAAdd.."], 4, y, CL)
    st(im, ["bBBBBb","bBBBBb","rrrrrr","BbbBBB"][:3], 2, y-2, {'b':'#8e3629','B':'#d9703e','r':'#5c2430'})
    L = [["aA...aA","aAA..aAA"],["aA..aA.","aAA.aAA"],[".aAaA..",".aAaAA."],["aA..aA.","aAA.aAA"]][f]; st(im, L, 7, 16, CL)
    st(im, ["Aa","Aa","A."], [4,5,6,5][f], 12+b, CL); return outline(im)
sheet('calado', [walker(f) for f in range(4)])
def whisper(f):
    im = cv(28, 24); a = f/6*6.283; W = [hx('#2a1040'), hx('#4a1f6a'), hx('#7a3a9a'), hx('#c07ae0')]
    yy, xx = np.mgrid[0:24, 0:28]
    for k in range(6, 0, -1):
        cx = 19-k*2.6; cy = 12+math.sin(a+k*.9)*k*.55; r = 6.2-k*.75; m = (xx-cx)**2+(yy-cy)**2 < r*r; im[m] = (*W[0 if k > 3 else 1], 255)
    m = (xx-19)**2+(yy-11.5)**2 < 40; im[m] = (*W[1], 255); m = (xx-18)**2+(yy-9.5)**2 < 17; im[m] = (*W[2], 255); m = (xx-17)**2+(yy-8)**2 < 4; im[m] = (*W[3], 255)
    for i in range(5):                                       # franjas
        x = 14+i*2; L = 2+int(1.5+1.5*math.sin(a+i*1.7)); im[16:17+L, x] = (*W[1], 255)
    for x in (19, 23): im[10:13, x] = (255, 200, 240, 255); im[11, x] = (255, 255, 255, 255)
    im[14, 20:23] = (*W[0], 255); return outline(im, hx('#150620'))
sheet('sussurro', [whisper(f) for f in range(6)])

# ---------------------------------------------------------------- OBJETOS
def crystal(f):
    im = cv(16, 20); w = [5,4,2,1,2,4][f]; c = [hx('#b8762a'), hx('#ffc850'), hx('#fff0b0'), (255,255,255)]
    for j in range(-6, 7):
        hw = int(round(w*(1-abs(j)/6.5)))
        for i in range(-hw, hw+1): im[10+j, 8+i] = (*(c[3] if i < 0 and j < -1 else c[2] if i < 0 else c[1] if j < 2 else c[0]), 255)
    return outline(im, hx('#4a2030'))
sheet('cristal', [crystal(f) for f in range(6)])
g = crystal(0); a = g[..., 3] > 0; inner = a.copy(); inner[1:-1,1:-1] &= a[:-2,1:-1] & a[2:,1:-1] & a[1:-1,:-2] & a[1:-1,2:]
e = cv(16, 20); e[a & ~inner] = (255, 230, 170, 130); sheet('cristal_off', [e])
def spring(k):
    im = cv(16, 20); h = [4, 2, 11][k]; P = {'g':'#d99a35','G':'#ffe08a','d':'#8a5a20','r':'#c93a4a','R':'#ff8a6a'}
    for q in range(h): st(im, ["dGGgggd" if q % 2 else ".dgggd."], 4, 17-q, P)
    st(im, ["rRRRRRRRr", "drrrrrrrd"], 3, 17-h-1, P); st(im, ["ddddddddd"], 3, 18, P); return outline(im)
sheet('mola', [spring(k) for k in range(3)])
# palavra: tábua de barro com escrita luminosa
def word(f):
    im = cv(20, 20); P = {'a':'#c98a4a','A':'#f0c070','L':'#fff0c0','d':'#8a5434','g':'#fffbe0'}
    G = [[".g.g","gg.g",".ggg"],["g.gg",".g.g","gg.."],["gg.g","g.g.",".g.g"],["g..g","ggg.","..gg"]][f//2 % 4]
    st(im, [".LLLLLLL.","LAAAAAAAd","LAAAAAAAd","LAAAAAAAd","LAAAAAAAd","LAAAAAAAd","LAAAAAAAd","LAAAAAAAd","LAAAAAAAd",".ddddddd."], 5, 5, P); st(im, [r[0]+'.'+r[1]+'.'+r[2]+r[3]+'.' if False else r for r in G], 7, 7, P); st(im, ["ggg.g"], 7, 11, P)
    return outline(im, hx('#4a2030'))
sheet('palavra', [word(f) for f in range(8)])
def lamp(lit, f=0):
    im = cv(16, 20); P = {'k':'#3a2a40','K':'#5f4a5e','g':'#c98a3a','G':'#ffd070','f':'#ff9a3a','F':'#ffe08a','w':'#ffffff','u':'#4a4560'}
    st(im, ["...ggg...","..gGGGg..","...kkk...","...kKk...","....k....","....k....","...kKk..."], 3, 12, P)
    if lit: st(im, [["....f....","...fF....","...fFf...","..fFwFf..","..fFwFf..","...fff..."],["...f.....","....Ff...","...fFf...","..fFwFf..","..fFwFf..","...fff..."],["....f....","....F....","..ffFf...","..fFwFf..","..fFwFf..","...fff..."]][f], 3, 6, P)
    else: st(im, ["...uuu..."], 3, 11, P)
    return outline(im)
sheet('lampada', [lamp(False)] + [lamp(True, f) for f in range(3)])
def seal(lit):
    im = cv(24, 24); yy, xx = np.mgrid[0:24, 0:24]; d = np.hypot(xx-11.5, yy-11.5)
    c = [hx('#8a5a20'), hx('#ffc850'), hx('#fff6d0')] if lit else [hx('#2a2440'), hx('#5a527a'), hx('#8d86b0')]
    im[d < 9] = (*c[0], 255); im[(d < 8.3) & (d > 6.3)] = (*c[1], 255); im[(d < 8.3) & (d > 7) & (xx+yy < 20)] = (*c[2], 255)
    for k in range(8):
        a = k/8*6.283
        for q in range(2, 6): im[int(round(11.5+math.sin(a)*q)), int(round(11.5+math.cos(a)*q))] = (*c[2 if lit else 1], 255)
    return outline(im)
sheet('selo', [seal(False), seal(True)])
def gate(k):
    im = cv(8, 8); P = {'g':'#c98a3a','G':'#ffe08a','d':'#6a3f2a','b':'#2a4f9a','B':'#5f9ae6','k':'#1a0f1e'}
    st(im, [["kGgggggk","GbBbbBbd","gBGbbGbd","gbbBBbbd","gbbBBbbd","gBGbbGbd","gbBbbBbd","kddddddk"]][0], 0, 0, P); return im
sheet('portao', [gate(0)])
def crumb(k):
    im = cv(8, 8); P = {'a':'#b67f52','A':'#e6b97a','L':'#ffe0a8','d':'#6b3f3a','k':'#2a1826'}
    st(im, ["LLLLLLLL","AAaAAAaA","aaadaaaa","kkkkkkkk","AaaaAaad","adaaaada","dddddddd",".k.kk.k."] if k == 0 else ["LLLkLLLL","AAakAAaA","aakdaakk","kkkkkkkk","AakaAaad","adakaada","dkdddkdd","..k..k.."], 0, 0, P); return im
sheet('andaime', [crumb(0), crumb(1)])
def mover(k):                                                # ponta esq., meio, ponta dir.
    im = cv(8, 10); P = {'g':'#c98a3a','G':'#ffe9a0','m':'#eab84e','d':'#6a3f2a','b':'#2f6a8a','B':'#6fc0c8','k':'#1a0f1e'}
    st(im, [["kGGGGGGG","kGmmmmmm","kgbbBbbb","kdbBBBbb","kkddddkk",".kkkkkk.","...kgk..","....k..."],["GGGGGGGG","mmmmmmmm","bbbBBbbb","bbBBBBbb","dddddddd","kkkkkkkk"],["GGGGGGGk","mmmmmmgk","bbbBbbgk","bbBBBbdk","kkddddkk",".kkkkkk.","..kgk...","...k...."]][k], 0, 0, P); return im
sheet('balsa', [mover(k) for k in range(3)])

# ---------------------------------------------------------------- RETRATOS 40x40
def face(kind):
    im = Image.new('RGBA', (40, 40)); d = ImageDraw.Draw(im); C = lambda s: (*hx(s), 255)
    bgc = {'dag':'#2f4a8a','old':'#5a3040','mira':'#234f48','father':'#33305a','calado':'#40303a','merchant':'#4a2450','child':'#2f5a4a','mark':'#4a3a2a','tower':'#5a1f34','sem':'#4a2a14','heart':'#8a5a2a'}[kind]
    d.rectangle((0, 0, 39, 39), fill=C(bgc)); 
    for r in range(0, 40, 2): d.line((0, r, 39, r), fill=(*[min(255, v+10) for v in hx(bgc)], 255))
    if kind in ('dag','old','mira','father'):
        sk, sl, sd = {'dag':('#f0b98d','#ffd9b0','#c98468'),'old':('#c98a68','#e8b08a','#9a5a48'),'mira':('#e6ab80','#ffd0a4','#b87458'),'father':('#d99a74','#f0b98d','#a86a52')}[kind]
        hr, hl = {'dag':('#4a2a35','#7d4a44'),'old':('#c9c2d0','#f4efe8'),'mira':('#a63a34','#e06a4a'),'father':('#4a2a35','#6d4244')}[kind]
        cl, ch = {'dag':('#2f68b8','#5fa0e6'),'old':('#7a3a4a','#a65a54'),'mira':('#2f6a5a','#4f9a7a'),'father':('#2f5a9a','#4f86c8')}[kind]
        d.ellipse((4, 31, 35, 52), fill=C(INKH)); d.ellipse((5, 32, 34, 52), fill=C(cl)); d.line((9, 34, 16, 32), fill=C(ch)); d.rectangle((17, 28, 23, 34), fill=C(sd))
        d.ellipse((8, 7, 31, 33), fill=C(INKH)); d.ellipse((9, 8, 30, 32), fill=C(sk)); d.ellipse((13, 11, 30, 30), fill=C(sl)); d.arc((10, 9, 30, 32), 60, 130, fill=C(sd))
        ey = 21
        for x in (15, 24): d.rectangle((x, ey-1, x+3, ey+3), fill=(255,255,255,255)); d.rectangle((x+1, ey-1, x+3, ey+3), fill=C({'dag':'#3a2a5a','old':'#3a3a4a','mira':'#2a5a3a','father':'#3a2a4a'}[kind])); d.point((x+2, ey), fill=(255,255,255,255)); d.line((x, ey-3, x+3, ey-3-(kind == 'mira')), fill=C(hr)); d.line((x, ey-2, x+3, ey-2), fill=C(INKH))
        d.point((22, 26), fill=C(sd)); d.line((18, 29, 22, 29), fill=C('#8a3a3a'))
        if kind == 'dag':
            d.polygon([(6,22),(5,12),(10,4),(14,7),(18,2),(21,6),(27,3),(27,7),(33,8),(32,16),(29,12),(24,15),(22,11),(17,16),(14,13),(11,18),(10,24)], fill=C(hr)); d.line([(9,10),(13,7),(17,7)], fill=C(hl), width=2); d.line([(20,8),(26,7)], fill=C(hl)); d.polygon([(7,33),(20,37),(33,33),(33,37),(20,40),(7,38)], fill=C('#ffc850')); d.line((9,34,20,37), fill=C('#fff0b0'))
        if kind == 'old': d.polygon([(8,22),(12,25),(16,27),(24,27),(28,25),(32,22),(31,33),(20,40),(9,33)], fill=C(hr)); d.polygon([(11,27),(20,28),(29,27),(27,34),(20,39),(13,34)], fill=C(hl)); d.line((18,30,22,30), fill=C('#8a3a3a')); d.arc((7,4,32,30), 180, 360, fill=C(hr), width=4)
        if kind == 'mira': d.ellipse((24,1,34,10), fill=C(hr)); d.ellipse((26,2,31,6), fill=C(hl)); d.polygon([(6,28),(5,12),(12,4),(24,4),(33,11),(34,24),(30,14),(22,12),(12,16),(10,26)], fill=C(hr)); d.line([(10,10),(15,7),(22,7)], fill=C(hl), width=2); d.line((14,26,15,26), fill=C(sd)); d.line((25,26,27,26), fill=C(sd))
        if kind == 'father':
            d.polygon([(6,20),(6,10),(13,4),(24,4),(32,10),(31,14),(22,12),(12,15),(9,22)], fill=C(hr)); d.line([(10,9),(15,7)], fill=C(hl), width=2)
            a = np.array(im); b = a.copy(); yy, xx = np.mgrid[0:40, 0:40]; edge = 20 + (np.sin(yy*.9)*2).astype(int); m = (xx > edge) & (np.abs(a[..., :3].astype(int) - np.array(hx(bgc))).sum(2) > 60)
            lum = a[..., :3].mean(2); q = np.clip((lum/52).astype(int), 0, 4); cr = np.array([hx(c) for c in ('#3a2430','#5c3e44','#8a6458','#b98a70','#e0b890')]); b[m, :3] = cr[q[m]]
            for y in range(8, 38): b[y, 20+int(np.sin(y*.9)*2)] = (*hx('#3a2430'), 255)
            b[20:25, 24:28] = (*hx('#ffe9a0'), 255); b[21:24, 25:27] = 255; im = Image.fromarray(b)
    elif kind in ('calado','merchant','child'):
        d.ellipse((5,30,34,52), fill=C('#5c3e44')); d.ellipse((7,6,32,34), fill=C(INKH)); d.ellipse((8,7,31,33), fill=C('#8a6458')); d.ellipse((9,8,27,28), fill=C('#b98a70')); d.ellipse((11,9,20,17), fill=C('#e0b890'))
        for x in (13, 23): d.rectangle((x-1,17,x+4,25), fill=C('#3a2430')); d.rectangle((x,18,x+3,24), fill=C('#ffd070')); d.rectangle((x+1,19,x+2,22), fill=(255,255,255,255))
        d.line([(20,8),(18,13),(21,16)], fill=C('#5c3e44')); d.line([(28,24),(25,28),(27,32)], fill=C('#5c3e44'))
        if kind == 'merchant': d.polygon([(5,14),(9,4),(20,0),(31,4),(35,14)], fill=C('#b04a8a')); d.line((5,14,35,14), fill=C('#ffc850'), width=2); d.line((12,5,20,2), fill=C('#e07ab8'), width=2)
        if kind == 'child':
            for x, y in ((7,6),(11,3),(4,10)): d.ellipse((x-3,y-3,x+3,y+3), fill=C('#ff9ccb')); d.point((x,y), fill=C('#fff0a0'))
    elif kind == 'mark': 
        d.rectangle((6,7,33,33), fill=C('#8a6a4a')); d.rectangle((6,7,33,9), fill=C('#c9a070'))
        for y in (14,19,24,29): d.line((10,y,28 - (y % 3)*3,y), fill=C('#ffe0a0')); 
    elif kind == 'heart':
        for r, c in ((19,'#c98a3a'),(15,'#ffc850'),(11,'#ffe9a0'),(7,'#ffffff')): d.ellipse((20-r,20-r,20+r,20+r), fill=C(c))
    else:
        c = ('#5a2030','#8a3040','#c95a50','#ffd0a0') if kind == 'tower' else ('#6b3f3a','#a05f38','#e0a860','#fff0b0')
        d.rectangle((6,4,33,38), fill=C(c[0])); d.rectangle((8,5,31,37), fill=C(c[1]))
        for y in range(5, 38, 5): d.line((8,y,31,y), fill=C(c[0])); [d.line((x+(y%2)*4,y,x+(y%2)*4,y+4), fill=C(c[0])) for x in range(10,30,8)]
        for x in (11, 23): d.rectangle((x,14,x+6,20), fill=C(INKH)); d.rectangle((x+2,16,x+4,19), fill=C(c[3]))
        d.rectangle((13,27,26,31), fill=C(INKH)); d.rectangle((6,2,33,5), fill=C(c[2])); 
    return im
INKH = '#1a0f1e'
for k in ('dag','old','mira','father','calado','merchant','child','mark','tower','sem','heart'): face(k).save(f'{OUT}/face_{k}.png')

# ---------------------------------------------------------------- SEM, o Nome: rosto-monumento de tijolo e duas mãos
C6 = [hx(c) for c in ('#2b1522','#5a2a30','#93483a','#cc7a48','#f0b86e','#ffecb0')]
LAP = [hx(c) for c in ('#0f1d4a','#1f3f8f','#3f7fd9','#9fd0ff')]; AU = [hx(c) for c in ('#6a3f1a','#c98a2a','#ffd050','#fff6c0')]
def tex(mask, light, seed, br=(10, 5)):
    """textura de tijolos sobre uma máscara, com volume dado por light (0..1)"""
    H, W = mask.shape; rng = np.random.default_rng(seed); yy, xx = np.mgrid[0:H, 0:W]; row = yy//br[1]; lx = (xx+(row % 2)*(br[0]//2)) % br[0]; ly = yy % br[1]
    b = rng.random((H//br[1]+2, W//br[0]+3))[row, (xx+(row % 2)*(br[0]//2))//br[0]]
    v = light*4.6 + (b-.5)*.8 + (rng.random((H, W))-.5)*.35; v = np.where((lx == 0) | (ly == br[1]-1), v-1.1, v); v = np.where((ly == 0) & (lx > 0), v+.45, v)
    q = np.clip(np.round(v), 0, 5).astype(int); im = np.zeros((H, W, 4), np.uint8); im[mask] = np.concatenate([np.array(C6)[q], np.full((H, W, 1), 255)], 2)[mask]; return im
def boss(expr):
    W, H = 112, 112; m = Image.new('L', (W, H)); d = ImageDraw.Draw(m)
    d.polygon([(30,34),(82,34),(86,58),(80,82),(72,92),(40,92),(32,82),(26,58)], fill=255); d.polygon([(20,46),(30,40),(30,66),(22,62)], fill=255); d.polygon([(92,46),(82,40),(82,66),(90,62)], fill=255)
    M = np.array(m) > 0; yy, xx = np.mgrid[0:H, 0:W]
    lt = .62 - np.abs(xx-50)/62. + np.clip((60-yy)/110., -.2, .2); im = tex(M, np.clip(lt, .1, .9), 3); I = Image.fromarray(im); d = ImageDraw.Draw(I); f = lambda c: (*c, 255)
    # barba: cachos quadrados em fileiras
    for r in range(5):
        n = 8-r; y = 74+r*7; x0 = 56-n*4
        for k in range(n):
            x = x0+k*8; d.rectangle((x, y, x+7, y+7), fill=f(C6[0])); d.rectangle((x+1, y, x+6, y+6), fill=f(LAP[1])); d.rectangle((x+1, y, x+5, y+1), fill=f(LAP[2])); d.rectangle((x+3, y+3, x+4, y+4), fill=f(AU[1 + (r+k) % 2])); d.point((x+1, y), fill=f(LAP[3]))
    # coroa em degraus com ameias e chifres
    for k, (w, y, h) in enumerate(((66,26,10),(54,16,10),(40,6,10))):
        x = 56-w//2; d.rectangle((x-1, y-1, x+w, y+h), fill=f(C6[0])); d.rectangle((x, y, x+w-1, y+h-1), fill=f(LAP[1])); d.rectangle((x, y, x+w-1, y+1), fill=f(AU[2])); d.rectangle((x, y+h-2, x+w-1, y+h-1), fill=f(AU[1])); d.line((x, y, x+w-8, y), fill=f(AU[3]))
        for q in range(x+4, x+w-4, 8): d.rectangle((q, y+4, q+2, y+6), fill=f(AU[2] if (q//8) % 2 else LAP[3]))
    for q in range(38, 74, 8): d.rectangle((q, 1, q+4, 6), fill=f(C6[0])); d.rectangle((q+1, 2, q+3, 6), fill=f(AU[2]))
    for s in (1, -1):
        P = lambda x, y: (56+s*x, y); d.line([P(33,34), P(44,30), P(50,20), P(49,10)], fill=f(C6[0]), width=8); d.line([P(33,34), P(44,30), P(50,20), P(49,11)], fill=f(AU[1]), width=5); d.line([P(35,32), P(44,28), P(49,18)], fill=f(AU[3]), width=1)
    # sobrancelhas, olhos, nariz, boca
    low = {'calm': 0, 'rage': 3, 'hurt': -1, 'free': 0}[expr]
    for s in (1, -1):
        P = lambda x, y: (56+s*x, y); 
        d.polygon([P(5,54), P(23,52), P(21,62), P(7,62)], fill=f(C6[0]))
        if expr == 'free': d.arc((56+s*14-7, 53, 56+s*14+7, 61), 0, 180, fill=f(AU[3]), width=2)
        elif expr == 'hurt': d.line([P(8,56), P(20,60)], fill=f(AU[3]), width=2); d.line([P(8,60), P(20,56)], fill=f(AU[3]), width=2)
        else: d.ellipse((56+s*14-4, 54, 56+s*14+4, 61), fill=f(AU[1] if expr == 'calm' else hx('#ff5a3a'))); d.ellipse((56+s*14-2, 55, 56+s*14+2, 60), fill=f(AU[3]))
        d.polygon([P(4,50+low), P(25,46-low), P(26,51-low), P(4,55+low)], fill=f(LAP[1])); d.line([P(4,50+low), P(25,46-low)], fill=f(LAP[3]))
        d.rectangle((56+s*27-2, 64, 56+s*27+2, 72), fill=f(AU[1])); d.rectangle((56+s*27-1, 64, 56+s*27, 70), fill=f(AU[3]))
    d.polygon([(53,52),(59,52),(63,68),(56,71),(49,68)], fill=f(C6[3])); d.line((54,52,51,67), fill=f(C6[5]), width=1); d.line((60,54,63,68), fill=f(C6[1]), width=1); d.line((50,69,62,69), fill=f(C6[1]))
    d.rectangle((46,74,66,78 + (4 if expr in ('rage','hurt') else 0)), fill=f(C6[0])); d.line((47,74,65,74), fill=f(C6[4]))
    if expr == 'rage': [d.rectangle((x,75,x+2,77), fill=f(C6[5])) for x in range(48, 65, 4)]
    # rachaduras
    for pts in ([(34,40),(38,46),(36,50)], [(78,60),(74,66),(77,74),(72,80)]) if expr != 'free' else []: d.line(pts, fill=f(C6[0]))
    if expr == 'free':
        for pts in ([(34,40),(38,46),(36,54),(42,66)], [(78,48),(74,66),(77,74),(72,84)], [(56,38),(58,46),(54,50)]): d.line(pts, fill=f(AU[3]), width=1)
    return outline(np.array(I), hx('#160a14'))
def hand(pose, gold):
    W, H = 52, 40; m = Image.new('L', (W, H)); d = ImageDraw.Draw(m)
    if pose == 'open': [d.rounded_rectangle((x, 20-h, x+8, 26), 3, fill=255) for x, h in ((5,12),(15,17),(25,18),(35,14))]; d.rounded_rectangle((4,16,44,36), 5, fill=255); d.polygon([(42,24),(50,18),(51,24),(44,34)], fill=255)
    else: d.rounded_rectangle((3,8,47,37), 6, fill=255); d.rectangle((14,1,36,10), fill=255)
    M = np.array(m) > 0; yy, xx = np.mgrid[0:H, 0:W]; im = tex(M, np.clip(.75-yy/62.-np.abs(xx-22)/80., .12, .95), 9, (9, 5)); I = Image.fromarray(im); d = ImageDraw.Draw(I); f = lambda c: (*c, 255)
    if pose == 'open': [d.line((x,6 if i else 9,x,20), fill=f(C6[0])) for i, x in enumerate((14,24,34))]; d.rectangle((4,30,44,34), fill=f(AU[1])); d.line((4,30,44,30), fill=f(AU[3])); [d.rectangle((x,31,x+2,33), fill=f(LAP[2])) for x in range(8,42,7)]
    else:
        for x in (14,25,36): d.line((x,20,x,37), fill=f(C6[0]), width=2)
        d.line((5,20,45,20), fill=f(C6[1])); [d.rounded_rectangle((x,22,x+7,30), 2, outline=f(C6[1])) for x in (5,16,27,38)]
        d.rectangle((14,2,36,6), fill=f(AU[1])); d.line((14,2,36,2), fill=f(AU[3])); [d.rectangle((x,3,x+2,5), fill=f(LAP[2])) for x in range(17,35,6)]
    a = np.array(I)
    if gold:
        l = a[..., :3].mean(2); q = np.clip((l/255*4.4).astype(int), 0, 3); g = np.array([hx('#8a4a10'), hx('#e09020'), hx('#ffd84a'), hx('#fffbd8')])[q]; a[..., :3] = np.where(a[..., 3:] > 0, g, 0)
    return outline(a, hx('#160a14') if not gold else hx('#fff6c0'))
sheet('sem_mao', [hand('open', 0), hand('fist', 0), hand('open', 1), hand('fist', 1)])
def brick(k):
    im = cv(16, 12); st(im, ["LLLLLLLLLLLL","LBBBBBBBBBBd","LBBbBBBBbBBd","BBBBBbBBBBbd","BbBBBBBBBBBd","dddddddddddd"] , 2, 3, {'L':'#ffd090','B':'#d9703e','b':'#a8482e','d':'#6a2430'}); return outline(np.rot90(im, 2).copy() if k else im)
sheet('sem_tijolo', [brick(0)])
def heart(f):
    im = cv(32, 32); yy, xx = np.mgrid[0:32, 0:32]; r = np.hypot(xx-15.5, yy-15.5); p = [0,1,2,1][f]
    for lim, c in ((10+p, '#e08a2a'), (8+p, '#ffc850'), (6+p, '#ffe9a0'), (3.5+p*.5, '#ffffff')): im[r < lim] = (*hx(c), 255)
    return outline(im, hx('#7a3a1a'))
sheet('coracao', [heart(f) for f in range(4)])
# ---------------------------------------------------------------- LOGOTIPO: letras de tijolo
def logo():
    G = {'B':["####.","##.##","##.##","####.","##.##","##.##","####."],'A':[".###.","##.##","##.##","#####","##.##","##.##","##.##"],'E':["#####","##...","##...","####.","##...","##...","#####"],'L':["##...","##...","##...","##...","##...","##...","#####"]}
    c = 6; im = cv(5*5*c+4*8+8, 7*c+10); ra = [hx(x) for x in ('#8e3629','#c9602e','#f0903a','#ffc04a','#ffdf78','#fff6c8')]; x0 = 4
    for ch in "BABEL":
        g = np.kron(np.array([[k == '#' for k in r] for r in G[ch]]), np.ones((c, c), bool)); h, w = g.shape
        for y in range(h):
            for x in range(w):
                if not g[y, x]: continue
                v = 4.6-y/h*3.4; row = y//6; 
                if y % 6 == 5 or (x+(row % 2)*5) % 10 == 9: v -= 1.3
                if y == 0 or not g[y-1, x]: v = 5
                elif x == 0 or not g[y, x-1]: v += .9
                im[y+3, x+x0] = (*ra[int(np.clip(round(v), 0, 5))], 255)
        x0 += w+8
    a = im[..., 3] > 0; e = im.copy()
    for k in (1, 2, 3, 4):
        m = np.zeros_like(a); m[k:] = a[:-k]; m &= ~a & (e[..., 3] == 0); e[m] = (*hx('#5a1f2c'), 255)
    return outline(e, hx('#1a0a14'))
Image.fromarray(logo()).save(f'{OUT}/logo.png')
# ================================================================ VERSÃO 3: personagens novos, objetos de quebra-cabeça e Sem em pessoa
def small(rows, pal, dx, w=24, h=26, breathe=.62):
    out = []
    for f in range(2):
        im = cv(w, h)
        for j, r in enumerate(rows): st(im, [r], dx, h-1-len(rows)+j + (1 if f and j < len(rows)*breathe else 0), pal)
        out.append(outline(im))
    return out
# Irad: 15 anos, cabelo raspado dos lados, capa vermelha, corda no ombro
sheet('npc_irad', npc(["....kkkk.....","...kKKkkk....","...kKkkkkk...","...dsSSSs....","...sSeSSe....","...sSSSSs....","....dSSd.....","..rroyoorr...",".rRRyooyRRr..",".rRryoooyRr..",".sRroyoooRs..",".s.roooyor...","...rppPPpr...","...rpp.Ppr...","....pp.PP....","....pp.PP....","...oo..oo...."],
  {'k':'#1f1a2a','K':'#4a3f5e','s':'#a8683f','S':'#cc8a58','d':'#80492f','e':'#1a0f1e','r':'#9a2338','R':'#d8434a','o':'#d9b26a','y':'#8a5a30','p':'#2f3350','P':'#4a5078'}))
CL2 = {**CL, 'q':'#8e3629','Q':'#d9703e','f':'#3f7fd9','F':'#9fd0ff'}
sheet('npc_pequeno', npc(["..qqqqqq.....","..QQQqQQ.....","...aaaa......","..aALAAa.....","..AoAAoAd....","..AoAAoAd....","..aAAAAAd....","...fFfFf.....","..aAAAAd.....","..A.AA.A.....","....a.Ad....."], CL2, 1))
OIL = {'w':'#cfc4d8','W':'#fbf6ee','s':'#a8704e','S':'#d8a478','d':'#7e4c3a','e':'#fff6c0','g':'#c98a2a','G':'#ffd860','r':'#b8a890','R':'#efe4cc','k':'#7a6a6a','j':'#8a4a2a','J':'#c9793f'}
sheet('npc_azeite', npc(["....gGGg.....","...rRRRRr....","..rRsSSsRr...","..rRSeSeRr...","..rRsSSsRr...","..rwWWWWwr...","..rwWWWWwr...",".rRwWWWWwRr..",".rRRwWWwRRr..",".rRRgwWgRRr.G",".rRRRggRRRsjj",".rRrRRRRrRsJj",".rRrRRRRrRrJj",".rRrRRRRrR.jj",".rRrRRRRrR...",".rRrRRRRrR...","..rrrrrrrr...","...dd..dd...."], OIL))
sheet('npc_sem', npc(["....gGGg.....","...rRRRRr....","..rRsSSsRr...","..rRSdSdRr...","..rRsSSsRr...","..rwWWWWwr...",".rRwWWWWwRr..",".rRRwWWwRRr..","rRRRwWWwRRRr.","rRRsRwwRsRRr.","rRRRssssRRRr.","rRRrRRRRrRRr.","rrRRRRRRRRrr.",".rrrrrrrrrr.."], OIL))

# --- objetos
def bell(k):
    im = cv(20, 20); P = {'g':'#b87a24','G':'#ffcf50','L':'#fff6c8','d':'#6a3f1a','k':'#3a2a40','r':'#ff6a4a' if not k else '#4aa8ff'}
    st(im, ["....kk....","....kk....","...rrrr...","..gLGGGd..","..gLGGGd..","..gLGGGd..",".gGLGGGgd.",".gGGGGGgd.","dddddddddd","....gG...."], 5, 4, P); return outline(im)
sheet('sino', [bell(0), bell(1)])
def key_():
    out = []
    for w in (3, 2, 1, 2):
        im = cv(16, 16); c = [hx('#c98a2a'), hx('#ffd860'), hx('#fff6c0')]
        yy, xx = np.mgrid[0:16, 0:16]; m = ((xx-7.5)/(w+.6))**2+((yy-4.5)/3.4)**2; im[(m < 1.1) & (m > .28)] = (*c[1], 255); im[(m < 1.1) & (m > .28) & (yy < 4)] = (*c[2], 255)
        im[8:14, 7:9] = (*c[1], 255); im[8:14, 8] = (*c[0], 255); im[10, 9:9+w] = (*c[1], 255); im[13, 9:9+w] = (*c[1], 255); out.append(outline(im, hx('#4a2030')))
    return out
sheet('chave', key_())
def tile8(rows, P): im = cv(8, 8); st(im, rows, 0, 0, P); return im
sheet('porta', [tile8(["dBBbbBBd","dBbbbbBd","dggggggd","dBbbbbBd","dBbbbbBd","dBbbbbBd","dggggggd","dbbbbbbd"], {'d':'#2a1420','B':'#c9804a','b':'#8e4a30','g':'#ffc850'})])
im = cv(16, 16); st(im, ["..gGGGg..",".g.....G.",".g.....G.","gGGGGGGGg","gGGkkkGGg","gGGkkkGGg","gGGGkGGGg","gGGGkGGGg","ggggggggg"], 3, 3, {'g':'#b87a24','G':'#ffd860','k':'#2a1420'}); sheet('cadeado', [outline(im)])
def plate(k):
    im = cv(16, 8); st(im, (["..GGGGGGGG..",".gRRRRRRRRg.","dddddddddddd"] if not k else ["............","............","gRRRRRRRRRRg"]), 2, 4, {'G':'#fff0b0','g':'#ffc850','R':'#e8553f' if not k else '#ffd070','d':'#5a3a30'}); return outline(im)
sheet('placa', [plate(0), plate(1)])
def tog(c, solid):
    a, b, l, d = c
    if solid: return tile8(["llllllll","lbbbbbbd","lbabbabd","lbbaabbd","lbbaabbd","lbabbabd","lbbbbbbd","dddddddd"], {'l':l,'b':b,'a':a,'d':d})
    im = cv(8, 8)
    for i in range(0, 8, 2): 
        for x, y in ((i, 0), (7, i), (7-i, 7), (0, 7-i)): im[y, x] = (*hx(b), 200)
    im[3:5, 3:5] = (*hx(b), 90); return im
RD = ('#7a1f34','#d8434a','#ff9a8a','#4a1024'); BU = ('#173a7a','#3f7fe0','#9fd8ff','#0f2050')
sheet('trocas', [tog(RD, 1), tog(RD, 0), tog(BU, 1), tog(BU, 0)])
GR = ('#7a5a1a','#d9a030','#fff0a0','#4a3010'); z0 = tog(GR, 1); sheet('grade', [z0, tog(GR, 0)])
def ember(f):
    im = cv(16, 16); yy, xx = np.mgrid[0:16, 0:16]; r = np.hypot(xx-7.5, yy-7.5); rng = np.random.default_rng(f+3); a = np.arctan2(yy-7.5, xx-7.5)
    rr = r - .9*np.sin(a*4+f*1.6) 
    for lim, c in ((6.2, '#8e2018'), (5, '#e8482a'), (3.7, '#ff9a3a'), (2.3, '#ffe9a0')): im[rr < lim] = (*hx(c), 255)
    return outline(im, hx('#3a0a18'))
sheet('brasa', [ember(f) for f in range(4)])
def torch(lit, f=0):
    im = cv(16, 20); P = {'k':'#2a2438','K':'#4f4a68','f':'#5a9aff','F':'#b8e0ff','w':'#ffffff','u':'#3a3a58'}
    st(im, [".KKKKK.","..kKk..","...k...","...k...","..kKk.."], 4, 13, P)
    st(im, [["...f...","..fF...","..fFf..",".fFwFf.",".fFwFf."],["...f...","...Ff..","..fFf..",".fFwFf.",".fFwFf."],["..f....","..fFf..","..fFf..",".fFwFf.","..fwf.."]][f] if lit else ["..uuu.."], 4, 8 if lit else 12, P); return outline(im)
sheet('tocha', [torch(False)] + [torch(True, f) for f in range(3)])
# glifos dos selos em ordem (sol, água, folha, olho): 9x9
GLY = [["....#....",".#..#..#.","..#####..","..#...#..","###.#.###","..#...#..","..#####..",".#..#..#.","....#...."],
       [".........",".##...##.","#..#.#..#","....#....",".##...##.","#..#.#..#","....#....",".........","........."],
       ["......###","....##..#","...#...#.","..#...#..",".#...#...",".#..##...",".#.#.....",".##......","#........"],
       [".........","..#####..",".#.....#.","#...#...#","#..###..#","#...#...#",".#.....#.","..#####..","........."]]
gl = []
for g in GLY:
    im = cv(12, 12); st(im, g, 1, 1, {'#': '#ffffff'}); gl.append(im)
sheet('glifos', gl)

# --- retratos
def face2(kind):
    I = Image.new('RGBA', (40, 40)); d = ImageDraw.Draw(I); C = lambda s: (*hx(s), 255)
    bgc = {'irad':'#5a1f2c','pequeno':'#2a3f5a','azeite':'#5a4a2a','sem':'#6a3a14'}[kind]; d.rectangle((0,0,39,39), fill=C(bgc))
    for r in range(0, 40, 2): d.line((0,r,39,r), fill=(*[min(255, v+10) for v in hx(bgc)], 255))
    if kind == 'irad':
        d.polygon([(2,40),(6,31),(34,31),(38,40)], fill=C('#1a0f1e')); d.polygon([(4,40),(8,32),(32,32),(36,40)], fill=C('#b02c40')); d.line((8,33,16,37), fill=C('#ff7a6a')); d.line((26,30,16,40), fill=C('#d9b26a'), width=3)
        d.rectangle((16,27,24,34), fill=C('#80492f')); d.ellipse((9,7,31,33), fill=C('#1a0f1e')); d.ellipse((10,8,30,32), fill=C('#a8683f')); d.ellipse((13,10,30,30), fill=C('#cc8a58'))
        d.polygon([(8,18),(9,9),(15,4),(26,4),(31,10),(31,14),(24,11),(15,12),(11,20)], fill=C('#1f1a2a')); d.line([(13,8),(18,6),(24,7)], fill=C('#5a4f72'), width=2)
        for x in (15,24): d.rectangle((x,19,x+3,23), fill=(255,255,255,255)); d.rectangle((x+1,19,x+3,23), fill=C('#5a2a1a')); d.point((x+2,20), fill=(255,255,255,255)); d.line((x-1,16+(x>20),x+4,17-(x>20)), fill=C('#1f1a2a'), width=2)
        d.line((18,28,23,27), fill=C('#5a2024')); d.line((27,23,28,27), fill=C('#ffb890'))
    elif kind == 'pequeno':
        d.rounded_rectangle((7,10,33,38), 9, fill=C('#1a0f1e')); d.rounded_rectangle((8,11,32,38), 8, fill=C('#8a6458')); d.rounded_rectangle((9,12,28,34), 8, fill=C('#b98a70')); d.ellipse((11,13,20,20), fill=C('#e0b890'))
        for x in (13,23): d.ellipse((x-1,18,x+5,26), fill=C('#3a2430')); d.ellipse((x,19,x+4,25), fill=C('#ffd070')); d.rectangle((x+1,20,x+2,22), fill=(255,255,255,255))
        d.arc((17,26,24,31), 10, 170, fill=C('#3a2430')); d.rectangle((9,3,31,11), fill=C('#1a0f1e')); d.rectangle((10,4,30,10), fill=C('#d9703e')); d.line((10,4,30,4), fill=C('#ffb070')); d.line((20,4,20,10), fill=C('#8e3629')); d.polygon([(8,33),(32,33),(33,38),(7,38)], fill=C('#3f7fd9')); d.line((9,34,31,34), fill=C('#9fd0ff'))
    else:
        sem = kind == 'sem'
        if sem:
            for k in range(12): a = k*math.tau/12; d.line((20+math.cos(a)*14, 17+math.sin(a)*14, 20+math.cos(a)*30, 17+math.sin(a)*30), fill=C('#d98a2a'), width=2)
            d.ellipse((3,0,37,34), outline=C('#ffd860'), width=2)
        d.polygon([(1,40),(5,16),(13,4),(27,4),(35,16),(39,40)], fill=C('#1a0f1e')); d.polygon([(3,40),(7,16),(14,6),(26,6),(33,16),(37,40)], fill=C('#e4d6bc')); d.line([(8,18),(14,8),(24,7)], fill=C('#ffffff'), width=2)
        d.ellipse((10,8,30,32), fill=C('#7e4c3a')); d.ellipse((11,9,29,31), fill=C('#a8704e')); d.ellipse((14,10,29,28), fill=C('#d8a478'))
        d.rectangle((11,8,29,11), fill=C('#c98a2a')); d.line((11,8,29,8), fill=C('#fff0a0')); d.rectangle((19,6,22,11), fill=C('#ffd860'))
        for x in (14,23): d.line((x-1,16,x+4,15 if not sem else (14 if x < 20 else 18)), fill=C('#fbf6ee'), width=2); d.rectangle((x,18,x+3,20), fill=C('#fff6c0' if sem else '#4a3020')); d.line((x,21,x+3,21), fill=C('#7e4c3a'))
        d.polygon([(10,22),(15,25),(20,24),(25,25),(30,22),(31,34),(25,40),(15,40),(9,34)], fill=C('#cfc4d8')); d.polygon([(13,26),(20,25),(27,26),(27,36),(20,40),(13,36)], fill=C('#fbf6ee')); d.line((17,28,23,28), fill=C('#7a3a3a')); [d.line((x,30,x-(20-x)//4,39), fill=C('#cfc4d8')) for x in (15,18,22,25)]
        d.rectangle((18,35,22,37), fill=C('#ffc850'))
    return I
for k in ('irad','pequeno','azeite','sem'): face2(k).save(f'{OUT}/face_{k}.png')

# --- SEM, em pessoa: um ancião imenso, inchado de fé, com auréola de preces
SK = [hx(c) for c in ('#3f1f24','#7a4434','#ad7350','#d9a173','#f3cb98','#fff0cc')]; RB = [hx(c) for c in ('#3a2f52','#6f6388','#a89cb6','#d8cdd2','#f4ebdc','#ffffff')]
BD = [hx(c) for c in ('#5a5478','#8f88ac','#c2bccf','#e6e2ea','#fbf8f4','#ffffff')]; GD = [hx(c) for c in ('#5a2f14','#9a6420','#dc9e30','#ffd050','#fff0a0','#ffffff')]
BAY = np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.-.47
def poly(pts, W=112, H=112):
    m = Image.new('L', (W, H)); ImageDraw.Draw(m).polygon([(float(a), float(b)) for a, b in pts], fill=255); return np.array(m) > 0
def paintm(im, m, ramp, light, edge=None):
    H, W = m.shape; b = np.tile(BAY, (H//4+1, W//4+1))[:H, :W]; q = np.clip(np.floor(light*6+b*.75), 0, 5).astype(int)
    im[m] = np.concatenate([np.array(ramp)[q], np.full((H, W, 1), 255)], 2)[m].astype(np.uint8)
    if edge is not None:
        i = m.copy(); i[1:-1,1:-1] &= m[:-2,1:-1] & m[2:,1:-1] & m[1:-1,:-2] & m[1:-1,2:]; im[m & ~i] = (*edge, 255)
def sem(expr):
    W = H = 112; im = cv(W, H); yy, xx = np.mgrid[0:H, 0:W].astype(float); f = lambda c: (*c, 255)
    I = Image.fromarray(im); d = ImageDraw.Draw(I)                                        # auréola: anel e raios de preces
    calmo = expr in ('calm', 'free'); rc = '#ffd860' if calmo else '#ff8a3a'
    if expr != 'free':
        for k in range(24):
            a = k*math.tau/24; r0, r1 = 41, 48 if k % 2 else 52; d.line((56+math.cos(a)*r0, 44+math.sin(a)*r0, 56+math.cos(a)*r1, 44+math.sin(a)*r1), fill=f(hx(rc)), width=2)
        d.ellipse((17,5,95,83), outline=f(hx('#8a4a1a')), width=4); d.ellipse((18,6,94,82), outline=f(hx(rc)), width=2)
    im = np.array(I)
    lx = 1-np.abs(xx-46)/62
    fold = .10*np.sin(xx*.55+np.sin(yy*.11)*2)
    paintm(im, poly([(56,60),(84,68),(101,84),(108,112),(4,112),(11,84),(28,68)]), RB, lx*.75+fold+.12-(yy-70)/210, hx('#2a2040'))       # ombros e manto
    paintm(im, poly([(26,72),(34,68),(50,112),(38,112)]), GD, .55+fold*1.5, None); paintm(im, poly([(86,72),(78,68),(62,112),(74,112)]), GD, .42+fold*1.5, None)
    paintm(im, poly([(56,4),(78,12),(87,34),(86,64),(80,76),(32,76),(26,64),(25,34),(34,12)]), RB, lx*.85+.05+fold*.5, hx('#2a2040'))         # capuz
    paintm(im, poly([(56,14),(73,20),(78,38),(76,60),(66,74),(46,74),(36,60),(34,38),(39,20)]), RB, np.full((H, W), .12), None)               # sombra dentro
    fl = .98-np.hypot((xx-50)/30, (yy-34)/40)*.62; paintm(im, poly([(56,18),(70,23),(75,38),(72,58),(62,70),(50,70),(40,58),(37,38),(42,23)]), SK, fl, hx('#4a2428'))
    paintm(im, poly([(38,26),(74,26),(75,32),(37,32)]), GD, .72-(yy-26)/14+.12*np.sin(xx*.8), hx('#4a2410'))                                 # diadema
    paintm(im, poly([(56,12),(62,22),(60,33),(56,36),(52,33),(50,22)]), GD, .95-np.abs(xx-55)/12, hx('#4a2410'))
    low = {'calm':0,'rage':3,'hurt':-2,'free':0}[expr]
    bdy = 6 if expr in ('rage','hurt') else 0
    st_ = .12*np.sin((xx-56)*.9+np.sin(yy*.16)*2.4)
    I = Image.fromarray(im); d = ImageDraw.Draw(I)
    for s in (1, -1):
        P = lambda x, y: (56+s*x, y)
        d.polygon([P(4,42),P(16,40),P(16,49),P(5,49)], fill=f(SK[1]))                      # órbita
        if expr == 'free': d.arc((56+s*10-5,40,56+s*10+5,48), 10, 170, fill=f(SK[0]), width=2); d.line([P(12,49),P(12,56)], fill=f(GD[4]))
        elif expr == 'hurt': d.line([P(5,42),P(14,47)], fill=f(GD[4]), width=2); d.line([P(5,47),P(14,43)], fill=f(GD[4]), width=2)
        elif expr == 'rage': d.ellipse((56+s*10-5,41,56+s*10+5,49), fill=f(hx('#ff7a2a'))); d.ellipse((56+s*10-3,42,56+s*10+3,48), fill=f(GD[5]))
        else: d.rectangle((56+s*10-4,44,56+s*10+4,47), fill=f(GD[4])); d.rectangle((56+s*10-1,44,56+s*10+1,47), fill=f(hx('#b87a24'))); d.line((56+s*10-5,43,56+s*10+5,43), fill=f(SK[0]))
        d.polygon([P(3,39+low),P(17,35-low),P(19,38-low),P(16,40-low//2),P(3,43+low)], fill=f(BD[4])); d.line([P(3,43+low),P(16,40-low//2)], fill=f(BD[1]))
        d.line([P(7,52),P(14,54)], fill=f(SK[1])); d.line([P(15,58),P(12,64)], fill=f(SK[1]))
    d.polygon([(54,42),(58,42),(61,55),(56,58),(51,55)], fill=f(SK[3])); d.line((54,43,52,54), fill=f(SK[5])); d.line((59,45,61,55), fill=f(SK[1])); d.line((52,57,60,57), fill=f(SK[1]))
    im = np.array(I)
    # barba até o peito, em mechas
    paintm(im, poly([(36,54),(44,60),(56,58),(68,60),(76,54),(80,74),(74,92),(66,102),(60,108),(56,111),(52,108),(46,102),(38,92),(32,74)]), BD, .78+st_-np.abs(xx-51)/75-(yy-58)/190, hx('#4a4468'))
    paintm(im, poly([(42,58),(56,56),(70,58),(74,66),(60,63),(56,61),(52,63),(38,66)]), BD, .98+st_*.6-np.abs(xx-54)/70, None)
    I = Image.fromarray(im); d = ImageDraw.Draw(I)
    d.ellipse((49,63,63,67+bdy), fill=f(SK[0])); 
    if bdy: d.rectangle((52,63,60,64), fill=f(BD[5]))
    for x, y in ((45,86),(66,86),(56,98)): d.rectangle((x-3,y,x+4,y+4), fill=f(GD[1])); d.rectangle((x-3,y,x+3,y+2), fill=f(GD[3])); d.line((x-3,y,x+2,y), fill=f(GD[5]))
    if expr in ('hurt','free'):
        for pts in ([(40,24),(43,34),(40,42),(44,52)],[(72,30),(69,40),(73,50)],[(20,84),(27,92),(24,104)],[(92,80),(86,92),(90,106)]): d.line(pts, fill=f(GD[4])); 
    a = np.array(I)
    o = outline(a, hx('#1a0d20'))
    for y in range(100, 112):                                                             # a barra do manto se desfaz em luz
        for x in range(W):
            if o[y, x, 3] and BAY[y % 4, x % 4]+.47 < (y-99)/13.: o[y, x] = 0
    return o
sheet('sem_corpo', [sem(e) for e in ('calm','rage','hurt','free')])
def shand(pose, gold):
    W, H = 52, 40; im = cv(W, H); yy, xx = np.mgrid[0:H, 0:W].astype(float); lt = .92-yy/58-np.abs(xx-20)/70; sk = SK if not gold else GD; e = hx('#4a2428') if not gold else hx('#8a4a10')
    P = lambda *p: poly(p, W, H)
    if pose == 'open':
        for i, (x, h) in enumerate(((4,11),(13,4),(22,2),(31,6))): paintm(im, P((x+1,h+2),(x+4,h),(x+7,h+2),(x+8,25),(x,25)), sk, lt+.1-(xx-x)/40, e)
        paintm(im, P((39,20),(46,13),(50,14),(49,19),(42,31)), sk, lt+.05, e); paintm(im, P((3,20),(40,20),(43,27),(37,34),(8,34),(3,28)), sk, lt+.05, None)
        paintm(im, P((5,33),(40,33),(43,39),(2,39)), RB if not gold else GD, .75+.15*np.sin(xx*.7), hx('#2a2040')); paintm(im, P((7,31),(38,31),(39,34),(6,34)), GD, .8-np.abs(xx-18)/50, hx('#4a2410'))
        I = Image.fromarray(im); d = ImageDraw.Draw(I); d.arc((10,20,34,34), 200, 330, fill=(*sk[1], 255)); d.line((14,29,30,26), fill=(*sk[1], 255)); im = np.array(I)
    else:
        paintm(im, P((10,1),(38,1),(40,8),(8,8)), RB if not gold else GD, .75+.15*np.sin(xx*.7), hx('#2a2040')); paintm(im, P((11,7),(37,7),(38,11),(10,11)), GD, .8-np.abs(xx-18)/50, hx('#4a2410'))
        paintm(im, P((8,11),(40,11),(46,18),(46,28),(4,28),(3,18)), sk, lt+.08, e)
        for x in (4,15,26,37): paintm(im, P((x,22),(x+3,20),(x+8,20),(x+10,23),(x+10,34),(x+7,37),(x+2,37),(x,34)), sk, lt+.22-(xx-x)/30, e)
    return outline(im, hx('#1a0d20') if not gold else hx('#fff6c0'))
sheet('sem_mao', [shand('open',0), shand('fist',0), shand('open',1), shand('fist',1)])
def orb(f):
    im = cv(14, 14); yy, xx = np.mgrid[0:14, 0:14]; r = np.hypot(xx-6.5, yy-6.5)+(.5 if f else 0)
    for lim, c in ((5.4,'#b8482a'),(4.4,'#ffb040'),(3.1,'#ffe9a0'),(1.8,'#ffffff')): im[r < lim] = (*hx(c), 255)
    return im
sheet('prece', [orb(0), orb(1)])
# contato para conferência
if __name__ == '__main__':
    import glob
    fs = sorted(glob.glob(OUT+'/*.png')); y = x = 0; S = Image.new('RGB', (420, 900), (110, 100, 130)); rh = 0
    for f in fs:
        i = Image.open(f).convert('RGBA')
        if x+i.width > 420: x = 0; y += rh+2; rh = 0
        S.paste(i, (x, y), i); x += i.width+3; rh = max(rh, i.height)
    S.crop((0,0,420,y+rh)).resize((1260, 3*(y+rh)), 0).save(os.path.join(__import__('tempfile').gettempdir(), 'spr.png'))
