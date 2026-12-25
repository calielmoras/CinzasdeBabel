# BABEL — o que se mexe na cidade: urubus, ratos, o sino grande, o balde e o peixe do poço. Desenho original.
#   python3 tools/art_cidade.py
import os, math
import numpy as np
from PIL import Image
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
def sheet(name, fr): Image.fromarray(np.concatenate(fr, 1)).save(f'{OUT}/{name}.png')

# ---------------------------------------------------------------- URUBU (28x22 por quadro, olhando para a direita, pés em y=20)
# 0-1 pousado, 2 olha para trás, 3 susto; 4-7 voo (asa em cima, no meio, embaixo, no meio)
UP = {'k': '#2c2440', 'K': '#463a5c', 'b': '#6a5a7e', 'h': '#8a7c88', 'H': '#b8aab0', 'e': '#ffe9a0', 'y': '#e8c890', 'l': '#a89a98', 'w': '#c9bccb'}
CORPO = ["..kkKk...", ".kKKKKk..", "kKKbKKKk.", "kKbbbKKk.", "kKKbbKKk.", ".kKKbKk..", ".kkKKk...", "kk.l.l...", "k..l.l..."]
CAB = [".hH..", "hHeH.", "hhHyy", ".hh.y"]
CABT = ["..Hh.", ".HeHh", "yyHhh", "y.hh."]
def pousado(cab, cx, cy, dy=0, abre=False):
    im = cv(28, 22); st(im, CORPO, 9, 12, UP)
    if dy: im[12:18] = np.roll(im[12:18], 0, 0)
    st(im, ["kk", "Kk", "kK"], 14, 9+dy, UP); st(im, cab, cx, cy+dy, UP)
    if abre: st(im, ["k.....", "Kk....", "bKk...", "wKKkk.", ".wbKKk"], 4, 9, UP); st(im, ["...k", "..kK", "kkKw", "KKw."], 17, 10, UP)
    return outline(im)
def voo(asa):
    im = cv(28, 22)
    st(im, ["...kkkkk....", "kkkKKKKKKk..", ".kkkKbbKKKk.", "...kkkkkk..."], 7, 10, UP); st(im, ["hH..", "HeHy", ".hhy"], 19, 10, UP)
    A = {'cima': (["k.k.k......", "kwkwk......", ".wKwKk.....", ".kKbKKk....", "..kKbKKk...", "...kKbKKk..", "....kKbKKk.", ".....kKKKk."], 6, 2),
         'meio': (["w.kk.........", "kwKKKkkk.....", ".kwKKbbKKKkk.", "..wkKKKKbKKKk"], 3, 8),
         'baixo': (["....kKKKKk", "...kKbKKk.", "..kKbKKk..", "..kKbKk...", ".kKwKk....", ".wkwk.....", ".k.k......"], 8, 12)}[asa]
    st(im, *A, UP); return outline(im)
sheet('urubu', [pousado(CAB, 15, 6), pousado(CAB, 15, 6, 1), pousado(CABT, 13, 6), pousado(CAB, 16, 5, 0, True), voo('cima'), voo('meio'), voo('baixo'), voo('meio')])

# ---------------------------------------------------------------- RATO (18x12 por quadro, olhando para a direita, pés em y=10)
# 0-1 fareja, 2 em pé, 3-5 corre
RP = {'g': '#5a4a5a', 'G': '#86737c', 'L': '#a8949a', 'e': '#ffe9a0', 'r': '#d08a90', 't': '#b0787e', 'p': '#c89a98'}
def rato(rows, x, y): im = cv(18, 12); st(im, rows, x, y, RP); return outline(im)
sheet('rato', [
    rato([".........r...", "...ggGGg.rG..", "t.gGGLLGGGeG.", ".tgGGLLGGGGGr", "..tggggggpg.."], 2, 6),
    rato([".........r...", "...ggGGGgrG..", ".tgGGLLGGGeGr", "t.gGGLLGGGGG.", "..tggggggpg.."], 2, 6),
    rato([".....r...", ".....rG..", "....gGeG.", "...gGGGGr", "...gGLp..", "..gGGLp..", "t.gGGLg..", ".ttgggp.."], 4, 3),
    rato(["..........r..", "...gGGGg.rG..", "ttgGGLLGGGeG.", "..gGGLLGGGGGr", ".pg......gp.."], 2, 6),
    rato(["t.........r..", ".t.gGGGg.rG..", "..gGGLLGGGeG.", "..gGGLLGGGGGr", "....gp.pg...."], 2, 5),
    rato(["..........r..", ".t.gGGGg.rG..", "t.gGGLLGGGeG.", "..gGGLLGGGGGr", "...pg...pg..."], 2, 6)])

# ---------------------------------------------------------------- SINO GRANDE (48x40 por quadro, pendurado em x=24, y=4): 9 inclinações, a do meio é a parada
def sino(graus):
    im = cv(48, 40); a = math.radians(graus); ca, sa = math.cos(a), math.sin(a)
    R = [hx(c) for c in ('#6a3f1a', '#8f5c22', '#c08a30', '#ecb845', '#ffdc78', '#fff6c8')]
    for y in range(40):
        for x in range(48):
            dx, dy = x-23.5, y-4+.5; u = dx*ca - dy*sa; v = dx*sa + dy*ca       # volta ao sino em pé
            if -1 <= v < 4 and abs(u) < 1.6: im[y, x] = (*hx('#53424c'), 255); continue
            if 24 <= v < 27.4 and abs(u + graus*.09) < 2.1: im[y, x] = (*hx('#7a6a70'), 255); continue      # badalo
            if not 4 <= v < 24: continue
            k = (v-4)/20; hw = 5.5 + 3.2*k + (4.2*((k-.72)/.28)**1.4 if k > .72 else 0) - (2.2*(1-v/6) if v < 6 else 0)
            if abs(u) > hw: continue
            s = (u+hw)/(2*hw); i = 3 if s < .12 else 5 if s < .24 else 4 if s < .42 else 3 if s < .62 else 2 if s < .84 else 1
            if 9 <= v < 10.2 or 18 <= v < 19.2: i = max(0, i-2)
            if v >= 22.6: i = max(0, i-1)
            im[y, x] = (*R[i], 255)
    return outline(im)
sheet('sino_cidade', [sino(g) for g in (-34, -24, -15, -7, 0, 7, 15, 24, 34)])

# ---------------------------------------------------------------- BALDE do poço (11x10) e PEIXE (12x8, dois quadros)
BP = {'w': '#7a5030', 'W': '#a8764a', 'd': '#4a2e20', 'm': '#a98d78', 'o': '#ff8a2a', 'O': '#ffc850', 'e': '#1a0f1e', 'f': '#d9603e'}
im = cv(11, 10); st(im, ["..mmmmm..", ".m.....m.", "WWWWWWWWW", ".wWwwwwd.", ".mmmmmmm.", ".wWwwwwd.", "..wwwwd.."], 1, 1, BP); sheet('balde', [outline(im)])
pe = []
for r in (["f..ooo..", "ffoOOeo.", ".foOOOoo", "ff.ooo.."], [".f.ooo..", ".foOOeo.", "ffoOOOoo", ".f.ooo.."]): im = cv(12, 8); st(im, r, 2, 2, BP); pe.append(outline(im))
sheet('peixe', pe)
