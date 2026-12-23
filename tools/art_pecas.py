# BABEL — peças dos quebra-cabeças da versão 5 e Boaz segurando a porta. Desenho original.
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image, ImageDraw
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'spr')
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))
INK = '#1a0f1e'
def cv(w, h): return np.zeros((h, w, 4), np.uint8)
def st(im, rows, x, y, pal):
    for j, r in enumerate(rows):
        for i, c in enumerate(r):
            if c in '. ': continue
            if 0 <= y+j < im.shape[0] and 0 <= x+i < im.shape[1]: im[y+j, x+i] = (*hx(pal[c]), 255)
def outline(im, col=INK):
    a = im[..., 3] > 0; o = im.copy(); e = np.zeros_like(a)
    e[1:] |= a[:-1]; e[:-1] |= a[1:]; e[:, 1:] |= a[:, :-1]; e[:, :-1] |= a[:, 1:]
    o[e & ~a] = (*hx(col), 255); return o
def sheet(name, fr): Image.fromarray(np.concatenate(fr, 1)).save(f'{OUT}/{name}.png')

# ---------------------------------------------------------------- símbolos dos grupos: sol, gota, triângulo, folha, lua, quadrado (apagado, aceso) 8x8
SIM = [["........","..#..#..","...##...",".######.",".######.","...##...","..#..#..","........"], ["...#....","...##...","..####..",".######.",".######.",".######.","..####..","........"],
       ["........","...##...","...##...","..####..","..####..",".######.",".######.","........"], ["........",".##.....",".####...",".#####..","..#####.","...####.","....##..","........"],
       ["........","..###...",".###....",".##.....",".##.....",".###..#.","..####..","........"], ["........",".######.",".######.",".##..##.",".##..##.",".######.",".######.","........"]]
COR = [('#8a6a30','#ffe08a'), ('#2f6f90','#a8ecff'), ('#90404e','#ffc0c8'), ('#4a7a3a','#d8ffb0'), ('#6a4a90','#dcc0ff'), ('#6e6a72','#fffdf0')]
fr = []
for k, g in enumerate(SIM):
    for c in COR[k]: im = cv(8, 8); st(im, g, 0, 0, {'#': c}); fr.append(im)
sheet('simbolos', fr)

# ---------------------------------------------------------------- tijolo solto 16x16: barro cozido com a marca de uma mão
P = {'L':'#ffd9a0','l':'#f0a868','B':'#d9804a','b':'#b8603a','d':'#8a3f30','k':'#4a1f28','m':'#a04c34'}
im = cv(16, 16)
st(im, ["kkkkkkkkkkkkkkkk","kLLLLLLLLLLLLLdk","kLlBBBBBBBBBBBdk","kLBBBmBmBmBBBbdk","kLBBBmBmBmBBBbdk","kLBmBmBmBmBBBbdk","kLBmBmmmmmBBBbdk","kLBmmmmmmmBBBbdk","kLBBmmmmmmBBBbdk","kLBBmmmmmmBBBbdk","kLBBBmmmmBBBBbdk","kLBBBmmmmBBBBbdk","kLBBBBBBBBBBbbdk","kLBbbbbbbbbbbbdk","kddddddddddddddk","kkkkkkkkkkkkkkkk"], 0, 0, P); sheet('tijolo', [im])

# ---------------------------------------------------------------- grade 8x8: barra, ponta de baixo, ponte (topo), ponte (corpo)
P = {'g':'#c98a3a','G':'#ffe08a','d':'#6a3f2a','k':'#1a0f1e','r':'#3a2430'}
fr = []
for rows in (["kGgkkGgk","kGgkkGgk","kGgkkGgk","kGgkkGgk","GGGGGGGG","ggggdggg","kGgkkGgk","kGgkkGgk"], ["kGgkkGgk","kGgkkGgk","GGGGGGGG","ggggdggg","kGgkkGgk","kGgkkGgk",".kgk.kgk","..k...k."],
             ["GGGGGGGG","gggdgggd","kkkkkkkk","rGrrrGrr","rgrrrgrr","dddddddd","kkkkkkkk","........"], ["rrrrrrrr","rrdrrrdr","rrrrrrrr","rdrrrdrr","rrrrrrrr","rrdrrrdr","rrrrrrrr","kkkkkkkk"]):
    im = cv(8, 8); st(im, rows, 0, 0, P); fr.append(im)
sheet('ferro', fr)

# ---------------------------------------------------------------- espelho 16x16: solto / e \, fixo / e \
def mirror(r, fix):
    I = Image.new('RGBA', (16, 16)); d = ImageDraw.Draw(I); c = lambda s: (*hx(s), 255)
    d.ellipse((1, 1, 14, 14), fill=c('#3a2a40' if not fix else '#4a3a34')); d.ellipse((2, 2, 13, 13), outline=c('#c98a3a' if not fix else '#7a6a60'))
    if not fix: [d.point(q, fill=c('#ffe08a')) for q in ((7, 1), (8, 1), (1, 7), (14, 8), (7, 14), (8, 14))]
    a, b = ((3, 12), (12, 3)) if r == 0 else ((3, 3), (12, 12)); s = 1 if r == 0 else -1
    d.line((a, b), fill=c('#5f9ab8'), width=4); d.line((a, b), fill=c('#c8f0ff'), width=2); d.line(((a[0]+2, a[1]-2*s), (a[0]+5, a[1]-5*s)), fill=(255, 255, 255, 255))
    if fix: [d.point(q, fill=c('#d8c8b0')) for q in ((4, 4 if r == 0 else 11), (11, 11 if r == 0 else 4))]
    return outline(np.array(I))
sheet('espelho', [mirror(0, 0), mirror(1, 0), mirror(0, 1), mirror(1, 1)])

# ---------------------------------------------------------------- olho de vidro 16x16: fechado e aberto (a íris é pintada no jogo com a cor do grupo)
def eye(on):
    im = cv(16, 16); P = {'g':'#8a6434','G':'#e0aa54','L':'#ffe9a0','d':'#5a3a2a','w':'#fff8e0','s':'#c8b8a8','i':'#3a2a40','a':'#6a4a3a'}
    if on: st(im, ["....LLLL....","..LGGGGGGg..",".LGdddddddg.",".GdwwwwwwdG.","GdwwwiiwwwdG","GdwwiiiiwwdG","GdwwiiiiwwdG","GdwwwiiwwwdG",".GdwwwwwwdG.",".gGdddddddg.","..gGGGGGGg..","....gggg...."], 2, 2, P)
    else: st(im, ["....LLLL....","..LGGGGGGg..",".LGaaaaaaGg.",".GaaaaaaaaG.","GaaaaaaaaaaG","GaaaaaaaaaaG","GdaaaaaaaadG","GadddddddddG"[:12],".GadadadadG.",".gGaaaaaaGg.","..gGGGGGGg..","....gggg...."], 2, 2, P)
    return outline(im)
sheet('olho', [eye(0), eye(1)])

# ---------------------------------------------------------------- farol 16x16: R L U D acesos e R L U D apagados
def emit(on):
    im = cv(16, 16); P = {'g':'#8a5a2a','G':'#d99a40','L':'#ffe9a0','k':'#3a2028','w':'#ffffff' if on else '#6a6480','y':'#ffd860' if on else '#4a4560','o':'#ff9a3a' if on else '#3a3450'}
    st(im, ["..kkkkk.....",".gGGGGGk....","gGLLLLGGkk..","gGLooooooGk.","gGoyyyyyyoG.","gGoywwwwwwyo","gGoywwwwwwyo","gGoyyyyyyoG.","gGgooooooGk.","gGGGGGGGkk..",".ggggggk....","..kkkkk....."], 2, 2, P); return im
fr = []
for on in (1, 0):
    a = emit(on); fr += [outline(a), outline(a[:, ::-1].copy()), outline(np.rot90(a, 1).copy()), outline(np.rot90(a, -1).copy())]
sheet('farol', fr)

# ---------------------------------------------------------------- facho 16x24: tocha de pé, apagada e três quadros de chama azul
def torch(f):
    im = cv(16, 24); P = {'k':'#2a2438','K':'#5f5a7a','G':'#ffd070','g':'#b87a30','f':'#4a7aff','F':'#a8d8ff','w':'#ffffff','u':'#3a3a58','U':'#5a5a80'}
    st(im, ["gGGGGGg",".gKKKg.","..kKk..","..kKk..","..kKk..","..kKk..",".kKKKk.","kKKKKKk"], 4, 15, P)
    if f < 0: st(im, ["..uUu..",".uUUUu."], 4, 13, P)
    else: st(im, [["...f...","...f...","..fF...","..fFf..",".fFFFf.",".fFwFf.","fFwwwFf",".fFwFf."],["....f..","...f...","...Ff..","..fFf..",".fFFf..",".fFwFf.","fFwwwFf",".fFwFf."],["..f....","...f...","..fF...",".fFFf..","..fFFf.",".fFwFf.","fFwwwFf",".fFwFf."]][f], 4, 7, P)
    return outline(im)
sheet('facho', [torch(-1)] + [torch(f) for f in range(3)])

# ---------------------------------------------------------------- blocos de sombra e de luz 8x8: firme no escuro (firme, vazio), firme no claro (firme, vazio)
def shade(c, solid):
    a, b, l, d = c; im = cv(8, 8)
    if solid: st(im, ["llllllll","lbbabbbd","lbabbabd","labbbbad","lbabbabd","lbbabbbd","lbbbbbbd","dddddddd"], 0, 0, {'l': l, 'b': b, 'a': a, 'd': d}); return im
    for i in range(0, 8, 3):
        for x, y in ((i, 0), (7, i), (7-i, 7), (0, 7-i)): im[y, x] = (*hx(l), 130)
    return im
NO = ('#2a1f5a','#4a3a8a','#8a7ae0','#1a1240'); CL = ('#d8a040','#ffd878','#fff8d0','#9a6a20')
sheet('sombra', [shade(NO, 1), shade(NO, 0), shade(CL, 1), shade(CL, 0)])

# ---------------------------------------------------------------- chama do impulso 24x24, 4 quadros
def flame(f):
    im = cv(24, 24); yy, xx = np.mgrid[0:24, 0:24].astype(float); t = f/4*math.tau
    for lim, c in ((8.6,'#c2501c'),(7,'#ff8a2a'),(5.2,'#ffc850'),(3.4,'#fff0a8'),(1.8,'#ffffff')):
        w = lim*(.62+.38*np.clip((yy-2)/14, 0, 1)); sway = np.sin((yy-18)*.32+t)*np.clip((18-yy)/9, 0, 1.4); top = 20-lim*2.05+np.sin(t+lim)*.8
        m = (np.abs(xx-11.5-sway) < w*np.sqrt(np.clip((yy-top)/(20-top+.01), 0, 1))*np.sqrt(np.clip((21.5-yy)/6., 0, 1))) & (yy > top) & (yy < 21.5); im[m] = (*hx(c), 255)
    return outline(im, '#5a1f14')
sheet('chama', [flame(f) for f in range(4)])

# ---------------------------------------------------------------- vulto: Sem visto de longe, só o contorno e a lamparina (36x34)
a = np.array(Image.open(f'{OUT}/sem.png').convert('RGBA')); fr = []
for f in range(2):
    q = a[:, f*36:(f+1)*36].copy(); m = q[..., 3] > 0; lum = q[..., :3].max(2); yy, xx = np.mgrid[0:q.shape[0], 0:36]
    lamp = m & (xx >= 24) & (yy >= 12) & (yy <= 22) & (q[..., 0].astype(int) > 180) & (q[..., 2] < 190); s = q.copy(); s[m] = (*hx('#1d1428'), 255); edge = m.copy(); edge[:, 1:] &= m[:, :-1]; s[m & ~edge] = (*hx('#5a4668'), 255); s[lamp] = q[lamp]; fr.append(s)
sheet('vulto', fr)

# ---------------------------------------------------------------- peregrino 20x22: gente que virou pedra com os braços para a luz; pés em y=21
CL = {'a':'#7a6870','A':'#a8949a','L':'#d8c8c4','d':'#4f4048','o':'#ffd070','c':'#33262e','q':'#5f5058'}
def pil(f):
    im = cv(20, 23); b = [0, 1, 0, 1][f]
    st(im, ["..aaaa...",".aLLAAd..","aLAAAAAd.","aAAAoAoA.","aAAAoAoA.","aAcAAAAd.",".aAcAAd..","..ddddd.."], 4, 3+b, CL)
    st(im, ["aLAAAd...","aLAAAdAAA","aAAcAdaaA","aAcAAd...","aAAAAd...","aqqqqd..."], 5, 11+b, CL)
    st(im, [["aA..aA...","aAA.aAA.."],[".aA.aA...",".aAAaAA.."],["aA.aA....","aAAaAA..."],[".aAaA....",".aAAAA..."]][f], 5, 19, CL); st(im, ["A","L"][:1], 14, 12+b, CL)
    return outline(im)
sheet('peregrino', [pil(f) for f in range(4)])

# ---------------------------------------------------------------- Boaz segurando a porta sobre a cabeça (36x40, pés em y=39; topo da porta 24 px acima dos pés)
import art_gente as G
def hold(f):
    im = cv(36, 40); P = G.BP
    st(im, G.LEG['i'], 14, 34, P); st(im, ["S.cCCLCCCc.S","ScCCLCCCCCcS",".cCLCCCCCCc.","..LCCCCCCn..","..nCCCCCCn..","..llllllll..","..nCCCCCCn.."], 12, 27+f, P)
    st(im, G.BH, 13, 18+f, P); st(im, ["S","S","S","S","S","S"], 11, 19+f, P); st(im, ["S","S","S","S","S","S"], 24, 19+f, P); st(im, ["d","d","d"], 10, 21+f, P); st(im, ["d","d","d"], 25, 21+f, P)
    im = outline(im); D = {**G.DO, 'k':'#1a0f1e'}
    st(im, ["kLLLLLLLLLLLLLLLLk","kAAaAAAaAAAaAAAagk","kaadaaadaaadaaaddk","kkkkkkkkkkkkkkkkkk"], 9, 15, D); return im
sheet('boaz_segura', [hold(0), hold(1)])

if __name__ == '__main__':
    names = ['simbolos','tijolo','ferro','espelho','olho','farol','facho','sombra','chama','vulto','peregrino','boaz_segura']; S = Image.new('RGB', (300, 260), (90, 80, 110)); y = 2
    x = 2; rh = 0
    for n in names:
        i = Image.open(f'{OUT}/{n}.png').convert('RGBA')
        if x+i.width > 298: x = 2; y += rh+3; rh = 0
        S.paste(i, (x, y), i); x += i.width+4; rh = max(rh, i.height)
    S.crop((0, 0, 300, y+rh+2)).resize((1200, 4*(y+rh+2)), 0).save(sys.argv[1] if len(sys.argv) > 1 else '/tmp/pecas.png')
