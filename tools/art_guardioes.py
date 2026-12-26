# BABEL v7 — os guardiões dos andares e os seus retratos, e a trouxa que desceu na corda. Desenho original.
# Corpo: mesmo método da queda (tools/art_queda.py), em poucos tons por material. Retrato 40x40: as peças de tools/art_gente.py.
# Uso: python3 tools/art_guardioes.py    (rode depois de art_gente.py; grava art/spr/<quem>.png com 2 quadros, pés a 2 px da base)
import math, os
import numpy as np
from PIL import Image, ImageDraw
from art_queda import Tela, RAMP, K, hx, limb, line, poly, spline, taper, OUT
import art_gente as G
RAMP.update({'argila': ['#5a2a26', '#93483a', '#c2684a', '#eba274'], 'crua': ['#6a5046', '#96705c', '#c09a7c', '#e6c8a4'], 'noite': ['#141834', '#232c5a', '#36448a', '#5a70b8'], 'corda': ['#5a4228', '#94703e', '#c8a05c', '#f0d494'], 'la': ['#5a5048', '#8c8070', '#bcae98', '#ece2cc'],
             'tijolo': ['#5a241e', '#8f3f30', '#bf5f42', '#e8956a'], 'pele2': ['#7a4a3a', '#ae7456', '#d8a07a', '#f6cca4'], 'azulv': ['#16323c', '#27596a', '#3f8a98', '#7cc4c8'], 'rubro': ['#401828', '#7a2a3e', '#b04a52', '#e08a7a'], 'verde': ['#1e3228', '#345844', '#548264', '#8cb88c'],
             'cinza': ['#383448', '#5c586e', '#8a869a', '#c4c0cc'], 'branco': ['#7a7488', '#aca6b8', '#d8d4de', '#fbf8fa'], 'madeira': ['#3a2018', '#6b3f2a', '#96603a', '#c08a56'], 'vidro': ['#2a4a5a', '#4a7a8a', '#7ab0b8', '#c8ecec']})
W, H = 72, 66
ell = lambda d, x, y, rx, ry=None: d.ellipse([v*K for v in (x-rx, y-(ry or rx), x+rx, y+(ry or rx))], fill=255)
def olho(T, x, y, c='#ffe9a0', w=1, h=2, fundo='#1a0f1e'):
    for j in range(-1, h+1):
        for i in range(-1, w+1): T.dot(x+i, y+j, fundo)
    for j in range(h):
        for i in range(w): T.dot(x+i, y+j, c)
def salva(nome, fr):
    fr = [f.done() for f in fr]; Image.fromarray(np.concatenate(fr, 1)).save(f'{OUT}/{nome}.png'); print(nome, fr[0].shape[1], fr[0].shape[0])

# Terá: um oleiro de barro mole, com braços demais e um deus em cada mão; o rosto não para quieto
def deus(T, x, y, k):
    T.part(T.mask(lambda d: (ell(d, x, y-4, 2.3), poly(d, [(x-2.6, y+3), (x-1.8, y-2), (x+1.8, y-2), (x+2.6, y+3)]))), 'crua', 2.4, 0.1); T.dot(x-1, y-5, '#3a2430'); T.dot(x+1, y-5, '#3a2430')
    if k: T.dot(x, y-7, '#ffc850'); T.dot(x-1, y-7, '#ffc850'); T.dot(x+1, y-7, '#ffc850')
def tera(f):
    T = Tela(W, H); b = f
    for ax, ay, bx, by, cx, cy, k in ((30, 30, 18, 24, 11, 15+b, 1), (42, 30, 54, 23, 61, 14-b+1, 0)): T.part(T.mask(lambda d: limb(d, [(ax, ay+b), (bx, by+b), (cx, cy+3)], [4.6, 3.4, 2.8])), 'argila', 4, -0.12); deus(T, cx, cy, k)
    T.part(T.mask(lambda d: poly(d, spline([(24, 28+b), (36, 22+b), (48, 28+b), (52, 46), (55, 63), (17, 63), (20, 46)]))), 'argila', 11)
    T.part(T.mask(lambda d: poly(d, spline([(29, 36+b), (43, 36+b), (46, 60), (26, 60)]))), 'la', 6, 0.02)
    for x, y in ((31, 50), (39, 55), (42, 45)): T.dot(x, y, '#93483a'); T.dot(x+1, y, '#93483a')
    for ax, ay, bx, by, cx, cy, k in ((25, 34, 14, 40, 8, 34+b, 0), (47, 34, 58, 40, 64, 33+b, 1)): T.part(T.mask(lambda d: limb(d, [(ax, ay+b), (bx, by), (cx, cy+3)], [5, 3.8, 3])), 'argila', 4, 0.04); deus(T, cx, cy, k)
    T.part(T.mask(lambda d: poly(d, spline([(26+f, 12+b), (36, 6+b), (46-f, 12+b), (46, 21+b), (37+f, 27+b), (27, 22+b)]))), 'argila', 8, 0.05)
    if f == 0: olho(T, 32, 15+b); olho(T, 40, 15+b); T.stroke([(33, 22+b), (39, 22+b)], 1.2, '#3a1418')
    else: olho(T, 33, 14+b); olho(T, 41, 16+b); T.stroke([(35, 23+b), (39, 21+b)], 1.2, '#3a1418')
    T.stroke([(28, 24+b), (27, 30+b)], 1.6, '#eba274'); T.stroke([(46, 23+b), (47, 28+b)], 1.4, '#93483a')
    return T
# Naor: um manto cheio de olhos, todos para cima
def naor(f):
    T = Tela(W, H); b = f
    T.part(T.mask(lambda d: poly(d, spline([(27, 24+b), (36, 18+b), (45, 24+b), (50, 44), (58, 63), (14, 63), (22, 44)]))), 'noite', 11)
    T.part(T.mask(lambda d: limb(d, [(28, 28+b), (17, 33), (13, 20+b)], [5.2, 4.2, 2.8])), 'noite', 4, 0.05); T.part(T.mask(lambda d: (limb(d, [(13, 20+b), (12, 14+b)], [2.4, 2.2]), limb(d, [(12, 14+b), (10, 10+b)], [1.1, 0.8]), limb(d, [(13, 14+b), (14, 9+b)], [1.1, 0.8]))), 'pele2', 2)
    T.part(T.mask(lambda d: limb(d, [(44, 28+b), (52, 38), (45, 44)], [5.2, 4.4, 3])), 'noite', 4, 0.05); T.part(T.mask(lambda d: poly(d, [(33, 41), (48, 39), (50, 47), (35, 49)])), 'la', 3); T.stroke([(36, 44), (46, 42.6)], 0.9, '#8c8070'); T.stroke([(37, 46.5), (45, 45)], 0.9, '#8c8070')
    T.part(T.mask(lambda d: poly(d, spline([(27, 14+b), (36, 3+b), (45, 14+b), (44, 24+b), (36, 28+b), (28, 24+b)]))), 'noite', 7, 0.05); T.part(T.mask(lambda d: ell(d, 36, 17+b, 6.4, 8)), 'pele2', 5, -0.6)
    P = [(31, 14, 1), (37, 14, 1), (34, 19, 1), (24, 34, 1), (29, 31, 0), (30, 53, 1), (40, 55, 1), (22, 48, 1), (26, 57, 0), (48, 54, 1), (34, 36, 1), (44, 34, 0), (19, 57, 1), (52, 60, 1), (36, 60, 0), (17, 29, 1), (50, 35, 1), (29, 43, 1)]
    for i, (x, y, k) in enumerate(P):
        yy = y + (b if y < 40 else 0)
        if (i % 5 == 1 and f) or (i % 7 == 3 and not f): T.stroke([(x-1, yy+1), (x+3, yy+1)], 1.2, '#0c1028'); continue
        for a, c in ((-1, 1), (3, 1)): T.dot(x+a, yy+c, '#0c1028')
        for a in range(3): T.dot(x+a, yy-1, '#0c1028'); T.dot(x+a, yy, '#fff4d0'); T.dot(x+a, yy+1, '#fff4d0'); T.dot(x+a, yy+2, '#0c1028')
        T.dot(x+1+(f if k else 0), yy, '#3a2a8a')
    return T
# Serugue: ninguém por baixo, só corda; as pontas somem no teto
def serugue(f):
    T = Tela(W, H); b = f
    for x0, x1 in ((14, 25), (24, 30), (50, 43), (60, 47)): T.part(T.mask(lambda d: line(d, [(x0+f, -2), ((x0+x1)/2, 14), (x1, 30)], 2.2)), 'corda', 1.6, 0.05)
    n = 13
    for i in range(n):
        u = i/(n-1); y = 61 - i*3.3 + (b if i > 6 else 0); w = 16 - 7*u**1.4 + 1.6*math.sin(i*1.9); x = 36 + 1.6*math.sin(i*1.3+f*0.6)
        T.part(T.mask(lambda d: line(d, [(x-w, y+1.2), (x, y-0.6), (x+w, y+1.4)], 4.2)), 'corda', 2.2, -0.12 if i % 2 else 0.03)
        for k in range(int(-w)+1, int(w), 4): T.dot(x+k, y+0.6, '#94703e')
    for s, ex, ey in ((-1, 10, 46), (1, 62, 43)): T.part(T.mask(lambda d: line(d, spline([(36+s*9, 28+b), (36+s*20, 32), (ex, ey+b), (36+s*20, 33.5)])[:21], 3.8)), 'corda', 2, 0.04); T.part(T.mask(lambda d: ell(d, ex, ey+b, 3.4)), 'corda', 3, 0.08); [T.part(T.mask(lambda d: line(d, [(ex, ey+b), (ex+q*2.2, ey+7+b)], 1.4)), 'corda', 1) for q in (-1, 0.1, 1.1)]
    T.part(T.mask(lambda d: ell(d, 36, 17+b, 8.4, 9)), 'corda', 7, 0.06)
    for k in range(5): T.stroke([(28.5+k*0.3, 11+k*3.2+b), (36, 9.6+k*3.2+b), (43.5-k*0.3, 11.4+k*3.2+b)], 0.9, '#94703e')
    olho(T, 32, 16+b, '#ffffff', 2, 2); olho(T, 38, 16+b, '#ffffff', 2, 2); T.dot(33, 17+b, '#3a2430'); T.dot(39, 17+b, '#3a2430')
    return T
# Reú: um pastor enorme, dobrado debaixo dos tijolos que carrega
def reu(f):
    T = Tela(W, H); b = f
    for r, (x0, n, y) in enumerate(((6, 5, 28), (8, 5, 22), (5, 5, 16), (9, 4, 10), (12, 3, 4))):
        for i in range(n): x = x0 + i*8 + (r % 2); T.part(T.mask(lambda d: poly(d, [(x, y+b), (x+7.4, y+b), (x+7.4, y+5.4+b), (x, y+5.4+b)])), 'tijolo', 2.4, -0.1 + 0.12*((r+i) % 3))
    T.stroke([(9, 34+b), (25, 2+b), (44, 34+b)], 1.6, '#c8a05c')
    T.part(T.mask(lambda d: line(d, [(63, 20), (62, 64)], 2.6)), 'madeira', 2); T.part(T.mask(lambda d: line(d, [(63, 21), (63, 15), (61, 11), (57, 11), (55, 15)], 2.4)), 'madeira', 2)
    for x in (24, 41): T.part(T.mask(lambda d: (limb(d, [(x, 48), (x, 61)], [6, 5]), poly(d, [(x-6, 60), (x+7, 60), (x+8, 64), (x-6, 64)]))), 'madeira', 4, -0.08)
    T.part(T.mask(lambda d: poly(d, spline([(12, 36+b), (26, 28+b), (44, 27+b), (52, 36+b), (50, 54), (16, 55)]))), 'la', 10)
    for i in range(16): x, y = 15+(i*7) % 34, 37+(i*5) % 15; T.stroke([(x, y+1), (x+1.5, y), (x+3, y+1)], 0.9, '#8c8070')
    T.part(T.mask(lambda d: limb(d, [(47, 36+b), (56, 44), (62, 38+b)], [6, 5, 3.4])), 'la', 4, 0.05); T.part(T.mask(lambda d: ell(d, 62, 37+b, 3.8)), 'pele2', 3)
    T.part(T.mask(lambda d: limb(d, [(18, 38+b), (13, 48), (17, 55)], [6, 5, 4])), 'la', 4, 0.05); T.part(T.mask(lambda d: ell(d, 17.6, 56, 3.8)), 'pele2', 3); T.part(T.mask(lambda d: poly(d, [(14, 57), (22, 57), (22, 62), (14, 62)])), 'tijolo', 2.4, 0.08)
    T.part(T.mask(lambda d: ell(d, 49, 27+b, 7.4, 8)), 'pele2', 6); T.part(T.mask(lambda d: poly(d, spline([(43, 29+b), (50, 32+b), (57, 28+b), (56, 38+b), (50, 43+b), (44, 38+b)]))), 'cinza', 5); T.part(T.mask(lambda d: poly(d, spline([(41, 26+b), (43, 18+b), (51, 17+b), (57, 22+b), (50, 23+b), (45, 27+b)]))), 'cinza', 4)
    T.stroke([(48, 27+b), (50, 27.4+b)], 1.2, '#1a0f1e'); T.stroke([(53, 27+b), (55, 26.6+b)], 1.2, '#1a0f1e')
    return T
# Pelegue: dois meios homens; o vão do meio é o andar partido
def pelegue(f):
    T = Tela(W, H)
    for s, mat, b in ((-1, 'azulv', f), (1, 'rubro', 1-f)):
        c = 36 + s*4.5; X = lambda u: c + s*u; corte = lambda d: poly(d, [(c, -2), (c+s*60, -2), (c+s*60, 80), (c, 80)])
        def so(fn):
            a = T.mask(fn); return a * (T.mask(corte) > 0.5)
        T.part(so(lambda d: poly(d, spline([(X(-9), 24+b), (X(0), 20+b), (X(9), 25+b), (X(13), 45), (X(17), 63), (X(-14), 63), (X(-12), 44)]))), mat, 9)
        T.part(T.mask(lambda d: limb(d, [(X(8), 28+b), (X(15), 38), (X(13 if s < 0 else 19), 47 if s < 0 else 34)], [5, 4, 2.8])), mat, 4, 0.05); T.part(T.mask(lambda d: ell(d, X(13 if s < 0 else 20), 49 if s < 0 else 32, 3)), 'pele2', 2.6)
        T.part(so(lambda d: ell(d, X(1), 14+b, 9.4, 10.4)), 'pele2', 8); T.part(so(lambda d: poly(d, spline([(X(-3), 5+b), (X(3), 2.6+b), (X(11), 8+b), (X(11.4), 17+b), (X(8), 13+b), (X(4), 9+b), (X(-3), 9+b)]))), 'cinza', 4)
        olho(T, X(4) - (s < 0), 14+b, '#ffffff', 2, 2); T.dot(X(4), 15+b, '#1a0f1e'); T.stroke([(X(0.6), 20.4+b), (X(4), 20.4+b + (0.8 if s < 0 else -0.8))], 1.1, '#5a2028')
        for y in range(5, 63, 3): T.dot(c + s*(0.4 + (y*7 % 3)*0.5), y+b, '#ffe9a0' if y % 2 else '#ffb850')
    return T
# Héber: um escriba coberto de bocas, todas fechadas
def heber(f):
    T = Tela(W, H); b = f
    T.part(T.mask(lambda d: poly(d, spline([(26, 25+b), (36, 19+b), (46, 25+b), (50, 44), (55, 63), (17, 63), (22, 44)]))), 'verde', 11)
    T.part(T.mask(lambda d: (ell(d, 58, 48, 3.4), poly(d, [(55, 48), (61, 48), (61, 61), (55, 61)]))), 'la', 3); T.part(T.mask(lambda d: ell(d, 58, 61, 3.4)), 'la', 3)
    T.part(T.mask(lambda d: limb(d, [(44, 29+b), (54, 37), (58, 45+b)], [5, 4.2, 3])), 'verde', 4, 0.05); T.part(T.mask(lambda d: (ell(d, 58, 46+b, 2.6), limb(d, [(58, 47+b), (60, 52+b)], [1.2, 0.9]))), 'pele2', 2.4)
    T.part(T.mask(lambda d: limb(d, [(28, 29+b), (19, 38), (23, 47)], [5, 4.2, 3])), 'verde', 4, 0.05); T.part(T.mask(lambda d: ell(d, 24, 48, 2.8)), 'pele2', 2.4)
    T.part(T.mask(lambda d: ell(d, 36, 15+b, 8.4, 10)), 'pele2', 8); T.part(T.mask(lambda d: poly(d, spline([(27, 13+b), (29, 5+b), (36, 2+b), (43, 5+b), (45, 13+b), (40, 8+b), (32, 8+b)]))), 'verde', 4, 0.05)
    for x in (32, 38): T.stroke([(x, 12.6+b), (x+2.6, 12.6+b)], 1.2, '#1a0f1e')
    P = [(34, 18), (30, 22), (39, 21), (31, 34), (39, 32), (26, 42), (36, 42), (45, 40), (30, 50), (41, 50), (22, 54), (35, 58), (48, 57), (25, 61), (44, 62), (19, 36), (51, 35)]
    for x, y in P:
        y += b if y < 40 else 0; T.stroke([(x-1.8, y+0.4), (x, y-0.5), (x+2.8, y+0.4)], 1.5, '#d8707a', 0.36); T.stroke([(x-1.6, y+0.8), (x+2.6, y+0.8)], 0.9, '#4a1420', 0.3)
    return T
# Arfaxade: um médico sem rosto, com uma palavra acesa em cada pote
def pote(T, x, y, c, f):
    T.part(T.mask(lambda d: poly(d, [(x-2.6, y-3), (x+2.6, y-3), (x+3, y+3), (x-3, y+3)])), 'vidro', 2.6, 0.05); T.dot(x-1, y+1, c); T.dot(x, y-f, c); T.dot(x+1, y+1, '#fff8e0'); T.dot(x, y+1, c); T.stroke([(x-2.4, y-4.2), (x+2.4, y-4.2)], 1.6, '#96603a')
def arfaxade(f):
    T = Tela(W, H); b = f
    for y in (24, 38, 52): T.part(T.mask(lambda d: poly(d, [(2, y), (20, y), (20, y+2), (2, y+2)])), 'madeira', 1.6); T.part(T.mask(lambda d: poly(d, [(52, y+4), (70, y+4), (70, y+6), (52, y+6)])), 'madeira', 1.6)
    for x in (3, 19, 53, 69): T.part(T.mask(lambda d: line(d, [(x, 14 if x < 30 else 18), (x, 64)], 1.8)), 'madeira', 1.4, -0.08)
    C = ['#ffc850', '#ff8a6a', '#8ae0c0', '#c8a0ff', '#ffe9a0', '#7ac0ff']
    for i, (x, y) in enumerate(((7, 20), (14.6, 20), (7, 34), (14.6, 34), (8, 48), (14.6, 48), (57, 24), (64.6, 24), (57, 38), (64.6, 38), (58, 52), (65, 52))): pote(T, x, y, C[i % 6], (i+f) % 2)
    T.part(T.mask(lambda d: poly(d, spline([(26, 24+b), (36, 18+b), (46, 24+b), (48, 44), (52, 63), (20, 63), (24, 44)]))), 'branco', 11); T.part(T.mask(lambda d: poly(d, [(32, 24+b), (40, 24+b), (41, 62), (31, 62)])), 'cinza', 4, 0.12)
    T.part(T.mask(lambda d: limb(d, [(28, 29+b), (22, 40), (31, 46+b)], [5, 4.2, 3])), 'branco', 4, 0.03); T.part(T.mask(lambda d: limb(d, [(44, 29+b), (50, 40), (41, 46+b)], [5, 4.2, 3])), 'branco', 4, 0.03); T.part(T.mask(lambda d: (ell(d, 32, 46+b, 2.8), ell(d, 40, 46+b, 2.8))), 'pele2', 2.4)
    pote(T, 36, 44+b, '#ff9a4a', f); T.dot(36, 44+b, '#fff8e0')
    T.part(T.mask(lambda d: ell(d, 36, 13+b, 8, 10)), 'branco', 8, 0.05); T.part(T.mask(lambda d: poly(d, spline([(27, 12+b), (29, 4+b), (36, 1.6+b), (43, 4+b), (45, 12+b), (41, 7+b), (31, 7+b)]))), 'cinza', 4, 0.1)
    return T
# Salá: de joelhos na beira, os braços compridos demais, segurando uma corda frouxa (mais largo: 104)
def sala(f):
    T = Tela(104, H); b = f
    T.part(T.mask(lambda d: poly(d, spline([(12, 50), (24, 44), (40, 48), (44, 58), (42, 63), (8, 63), (7, 57)]))), 'azulv', 7, -0.05)
    T.part(T.mask(lambda d: limb(d, [(34, 32+b), (56, 41), (80, 50)], [5, 3.6, 2.6])), 'pele2', 3.4, -0.12)
    T.part(T.mask(lambda d: poly(d, spline([(15, 32+b), (26, 23+b), (37, 28+b), (39, 42), (36, 54), (14, 54), (12, 42)]))), 'azulv', 9)
    T.part(T.mask(lambda d: limb(d, [(23, 31+b), (44, 47), (76, 53)], [6, 4, 2.8])), 'pele2', 3.8, 0.04); T.part(T.mask(lambda d: limb(d, [(23, 30+b), (30, 37)], [6.6, 5.6])), 'azulv', 5, 0.05)
    T.part(T.mask(lambda d: poly(d, spline([(26, 20+b), (28, 9+b), (37, 6+b), (45, 11+b), (46, 19+b), (42, 26+b), (33, 27+b)]))), 'pele2', 8); T.part(T.mask(lambda d: poly(d, spline([(24, 24+b), (24, 9+b), (34, 2.6+b), (44, 6+b), (45, 10+b), (36, 11+b), (32, 18+b), (30, 30+b), (26, 34+b)]))), 'cabelo', 6, 0.06); T.part(T.mask(lambda d: poly(d, spline([(35, 23+b), (41, 22.4+b), (45, 21+b), (44, 28+b), (39, 31+b), (34, 28+b)]))), 'cabelo', 4)
    T.stroke([(40, 16+b), (43, 16.4+b)], 1.2, '#1a0f1e'); T.stroke([(39, 12.6+b), (43, 13.4+b)], 1.1, '#3a2030')
    T.part(T.mask(lambda d: line(d, [(96, 70), (95, 58), (90, 53), (80, 51), (72, 54), (66, 60), (56, 61.6), (48, 60)], 2.0)), 'corda', 1.4, 0.05); [T.dot(96-(i > 3)*1, 64-i*2, '#94703e') for i in range(4)]
    T.part(T.mask(lambda d: (ell(d, 80, 51, 3.2, 3), ell(d, 75, 53.6, 3.4, 3))), 'pele2', 2.8, 0.05); [T.dot(x, 55, '#ae7456') for x in (73, 75, 77)]
    return T
# a trouxa: o bebê, a lanterna e a corda (48x60; a corda sai pelo alto, em x=24)
def trouxa(f):
    T = Tela(48, 60); s = [-0.6, 0.6][f]
    T.part(T.mask(lambda d: line(d, [(24, -2), (24, 14)], 2.4)), 'corda', 1.6, 0.05)
    T.part(T.mask(lambda d: poly(d, spline([(24, 12), (28, 18), (40, 30), (43, 42), (34, 51), (14, 51), (5, 42), (8, 30), (20, 18)]))), 'ouro', 12)
    T.part(T.mask(lambda d: poly(d, spline([(24, 22), (34, 30), (35, 40), (24, 45), (13, 40), (14, 30)]))), 'ouro', 4, -0.45); T.part(T.mask(lambda d: ell(d, 24, 34, 8.4, 8)), 'pele', 7, 0.05); T.part(T.mask(lambda d: poly(d, spline([(16, 32), (18, 26), (25, 24.6), (31, 27), (32, 32), (26, 29), (20, 30)]))), 'cabelo', 3, 0.05)
    for x in (19, 26): T.stroke([(x, 35), (x+1.6, 35.8), (x+3.2, 35)], 1.0, '#4a2028')
    T.stroke([(23.4, 39), (25.2, 39)], 1.0, '#a8604c'); T.part(T.mask(lambda d: (ell(d, 24, 15, 4, 3.4), taper(d, [np.array(p, float) for p in ((25, 15), (32, 11+s), (38, 13+s*2))], 4, 1.5), taper(d, [np.array(p, float) for p in ((23, 15), (16, 11-s), (11, 14-s*2))], 4, 1.5))), 'ouro', 3, 0.05)
    T.stroke([(12, 47), (17, 42), (24, 47), (31, 42), (37, 46)], 1.0, '#e8942e')
    T.part(T.mask(lambda d: line(d, [(38, 36), (41, 42)], 1.6)), 'bronze', 1); T.part(T.mask(lambda d: poly(d, [(36, 43), (46, 43), (47, 55), (35, 55)])), 'bronze', 3); T.part(T.mask(lambda d: poly(d, [(38, 45), (44, 45), (44, 53), (38, 53)])), 'ouro', 6, 0.5, line=False); T.dot(41, 48, '#ffffff'); T.dot(41, 49, '#ffffff'); T.dot(40, 49, '#ffffff')
    return T

# ---------------------------------------------------------------- retratos
def r_tera():
    I, d, C = G.bgp('#4a2a20'); G.base(d, C, ('#93483a', '#c2684a', '#5a2a26'), '#5a2a26', '#93483a', 13, 5, 35); d.polygon([(6,14),(12,5),(27,3),(34,11),(30,9),(22,8),(13,11)], fill=C('#93483a')); d.line([(12,8),(19,5),(26,5)], fill=C('#eba274'), width=2)
    for x, y in ((11,19),(24,17)): d.rectangle((x,y,x+6,y+5), fill=C('#3a1418')); d.rectangle((x+2,y+1,x+4,y+4), fill=C('#ffe9a0'))
    d.line([(14,30),(19,31),(27,28)], fill=C('#3a1418'), width=2); d.line([(8,26),(8,35)], fill=C('#c2684a'), width=3); d.line([(31,25),(32,37)], fill=C('#93483a'), width=3); d.line([(19,14),(17,20),(20,26)], fill=C('#93483a')); d.line([(28,9),(30,14)], fill=C('#5a2a26')); d.ellipse((2,29,8,35), fill=C('#e6c8a4')); d.point((4,31), fill=C('#3a1418')); d.point((6,31), fill=C('#3a1418')); d.polygon([(2,40),(3,34),(7,34),(8,40)], fill=C('#c09a7c')); return I
def r_naor():
    I, d, C = G.bgp('#141834'); d.polygon([(4,40),(5,16),(13,3),(20,0),(27,3),(35,16),(36,40)], fill=C('#232c5a')); d.line([(7,36),(8,17),(15,5)], fill=C('#5a70b8'), width=2); G.base(d, C, ('#ae7456', '#d8a07a', '#7a4a3a'), '#232c5a', '#36448a', 10, 6)
    for x, y, k in ((13,18,1),(22,17,1),(17,11,0),(18,24,1),(26,24,0),(11,26,2),(5,30,1),(30,31,1),(14,34,2),(23,35,0)):
        d.ellipse((x-1,y-1,x+6,y+5), fill=C('#1a0f1e'))
        if k == 2: d.rectangle((x,y,x+5,y+3), fill=C('#ae7456')); continue
        d.ellipse((x,y,x+5,y+4), fill=C('#fff8e0')); d.rectangle((x+2+k,y+(k == 0),x+3+k,y+2+(k == 0)), fill=C('#4a3aa8'))
    d.line((18,31,23,31), fill=C('#7a3434')); return I
def r_serugue():
    I, d, C = G.bgp('#33402e'); d.ellipse((5,31,35,52), fill=C('#1a0f1e'))
    for k, (y, w) in enumerate(((4,7),(8,10),(12,12),(16,13),(20,13),(24,13),(28,11),(32,9),(36,14),(39,16))): d.line([(20-w,y+1),(20,y-1),(20+w,y+1)], fill=C('#1a0f1e'), width=6); d.line([(20-w,y+1),(20,y-1),(20+w,y+1)], fill=C('#c8a05c' if k % 2 else '#b08a4c'), width=4); [d.line((x,y+1,x+2,y-1), fill=C('#7a5a30')) for x in range(20-w+1, 20+w-1, 4)]; d.line([(20-w+2,y-1),(18,y-2)], fill=C('#f0d494'))
    for x in (12, 23): d.rectangle((x-1,16,x+5,22), fill=C('#1a0f1e')); d.rectangle((x,17,x+4,21), fill=C('#ffffff')); d.rectangle((x+2,18,x+3,20), fill=C('#3a2a20'))
    d.line([(33,0),(31,8),(28,12)], fill=C('#94703e'), width=3); d.line([(6,0),(8,7),(11,10)], fill=C('#94703e'), width=3); return I
def r_reu():
    I, d, C = G.bgp('#3a3a44')
    for r in range(4):
        for k in range(5): x, y = k*9-4*(r % 2)-1, 1+r*6; d.rectangle((x,y,x+7,y+4), fill=C(['#bf5f42','#8f3f30','#a84e3a'][(r+k) % 3])); d.line((x,y,x+7,y), fill=C('#e8956a'))
    G.base(d, C, ('#ae7456', '#d8a07a', '#7a4a3a'), '#8c8070', '#ece2cc', 13, 9, 36); d.polygon([(6,24),(12,28),(20,27),(28,28),(34,24),(33,36),(26,40),(13,40),(7,36)], fill=C('#5c586e')); d.polygon([(12,31),(28,31),(25,39),(15,39)], fill=C('#8a869a')); d.line((16,31,24,31), fill=C('#5a2a30'))
    d.polygon([(6,21),(7,12),(14,7),(26,7),(33,12),(34,21),(29,14),(20,12),(11,14)], fill=C('#5c586e')); d.line([(10,13),(17,9),(24,9)], fill=C('#c4c0cc')); G.eyes(d, C, '#3a3040', '#3a3448', 19, 0, 2, sad=0); d.line((12,25,16,26), fill=C('#ae7456')); d.line((24,26,28,25), fill=C('#ae7456')); return I
def r_pelegue(outro):
    I, d, C = G.bgp('#7a2a3e' if outro else '#27596a'); G.base(d, C, ('#ae7456', '#d8a07a', '#7a4a3a'), '#7a2a3e' if outro else '#27596a', '#b04a52' if outro else '#3f8a98', 12, 5)
    d.polygon([(7,20),(6,10),(13,3),(27,3),(34,10),(33,20),(29,12),(20,10),(11,12)], fill=C('#5c586e')); d.line([(10,11),(16,6),(25,6)], fill=C('#8a869a'), width=2); G.eyes(d, C, '#7a2a3e' if outro else '#1e5a68', '#383448', 19, 1 if outro else 0, 0, sad=0 if outro else 1); G.nose(d, C, '#7a4a3a', '#7a3434', 6, 25, 30)
    e = [(19,0),(21,6),(18,12),(21,18),(19,24),(22,30),(19,36),(20,40)]; d.polygon([(0,0)]+e+[(0,40)] if outro else e+[(40,40),(40,0)], fill=C('#0c0814')); d.line(e, fill=C('#ffc850')); d.line([(x+(-1 if outro else 1), y) for x, y in e], fill=C('#8a4a20')); return I
def r_heber():
    I, d, C = G.bgp('#2a3a30'); G.base(d, C, ('#ae7456', '#d8a07a', '#7a4a3a'), '#345844', '#548264', 11, 5, 34); d.polygon([(6,20),(6,9),(13,2),(27,2),(34,9),(34,20),(30,11),(20,8),(10,11)], fill=C('#345844')); d.line([(10,10),(15,5),(25,5)], fill=C('#8cb88c'), width=2); G.eyes(d, C, '#345844', '#3a2a24', 17, 0, 2)
    for x, y in ((20,29),(13,25),(27,25),(12,31),(28,31),(20,13),(8,36),(20,37),(32,36)): d.line((x-3,y,x+3,y), fill=C('#4a1420')); d.line((x-2,y-1,x+2,y-1), fill=C('#d8707a')); d.line((x-1,y+1,x+1,y+1), fill=C('#d8707a')); d.point((x,y-1), fill=C('#b04a52'))
    return I
def r_sala():
    I, d, C = G.bgp('#2a4438'); G.base(d, C, ('#ae7456', '#e0ac84', '#7a4a3a'), '#27596a', '#3f8a98', 11, 6); d.polygon([(4,34),(5,12),(12,3),(20,5),(26,1),(34,8),(35,30),(31,24),(31,15),(25,10),(18,13),(12,11),(9,18),(9,30)], fill=C('#3a2030')); d.line([(9,12),(14,6),(20,8)], fill=C('#855048'), width=2); d.line([(27,4),(32,10)], fill=C('#54303a'), width=2)
    d.polygon([(9,25),(14,29),(26,29),(31,25),(29,34),(20,37),(11,34)], fill=C('#3a2030')); d.line((17,31,23,31), fill=C('#a8604c')); d.line([(13,33),(20,35),(27,33)], fill=C('#54303a')); G.eyes(d, C, '#3a2a5a', '#3a2030', 19, 0, 1, sad=1); d.point((21,26), fill=C('#7a4a3a')); d.point((22,26), fill=C('#7a4a3a')); d.line((13,25,16,26), fill=C('#ae7456')); d.line((25,26,28,25), fill=C('#ae7456')); return I
def r_arfaxade():
    I, d, C = G.bgp('#2c2838')
    for x, y, c in ((1,2,'#ffc850'),(31,1,'#8ae0c0'),(1,14,'#ff8a6a'),(32,14,'#c8a0ff')): d.rectangle((x,y,x+6,y+9), fill=C('#2a4a5a')); d.rectangle((x+1,y+2,x+5,y+8), fill=C('#4a7a8a')); d.rectangle((x+2,y+4,x+4,y+6), fill=C(c)); d.point((x+3,y+5), fill=(255,255,255,255)); d.line((x+1,y,x+5,y), fill=C('#96603a'))
    G.base(d, C, ('#c8c2d0', '#f0ecf2', '#8a8498'), '#aca6b8', '#fbf8fa', 11, 4, 34); d.polygon([(8,16),(8,8),(14,2),(26,2),(32,8),(32,16),(28,9),(20,7),(12,9)], fill=C('#5c586e')); d.line([(11,8),(16,4),(24,4)], fill=C('#8a869a'), width=2)
    for x in (13, 24): d.arc((x,17,x+4,21), 20, 160, fill=C('#d8d2de'))
    d.arc((15,24,25,30), 30, 150, fill=C('#d8d2de')); d.rectangle((18,34,22,39), fill=C('#8a869a')); return I
def r_torre():
    I, d, C = G.bgp('#120c1c')
    for r in range(7):
        for k in range(6): x, y = k*9-4*(r % 2)-2, r*6-1; d.rectangle((x,y,x+7,y+4), fill=C(['#4b2b3a','#5a3444','#6a3c4a'][(r*2+k) % 3])); d.line((x,y,x+7,y), fill=C('#8a5262'))
    for x in (7, 23): d.rectangle((x,12,x+9,22), fill=C('#120c1c')); d.rectangle((x+1,14,x+8,22), fill=C('#ffcf6b')); d.rectangle((x+3,15,x+6,22), fill=C('#fff0b8')); d.line((x+4,14,x+4,22), fill=C('#8a5a3a'))
    d.rectangle((11,28,29,37), fill=C('#120c1c')); d.rectangle((12,30,28,37), fill=C('#7a3a30')); d.rectangle((15,32,25,37), fill=C('#c8743a')); return I
# expressões que não cabem em art_rostos.py
def triste(I, xs=(14, 23), y=19, pele='#e0ac84', sob='#3a2030'):
    d = ImageDraw.Draw(I); C = lambda s: (*hx(s), 255)
    for k, x in enumerate(xs):
        d.rectangle((x-1,y-5,x+5,y+5), fill=C(pele)); d.line((x-1,y+2,x+4,y+2), fill=C('#1a0f1e')); d.rectangle((x,y+3,x+4,y+4), fill=(255,255,255,255)); d.rectangle((x+1+(k == 0),y+3,x+2+(k == 0),y+4), fill=C('#3a2a5a')); a, b = (y-3, y-5) if k == 0 else (y-5, y-3); d.line((x-1,a+1,x+4,b+1), fill=C(sob), width=2); d.line((x+2,y+6,x+2,y+9), fill=C('#a6d2fa'))
    return I
if __name__ == '__main__':
    for n, fn in (('tera', tera), ('naor', naor), ('serugue', serugue), ('reu', reu), ('pelegue', pelegue), ('heber', heber), ('arfaxade', arfaxade), ('sala', sala), ('cena_trouxa', trouxa)): salva(n, [fn(0), fn(1)])
    for n, I in (('tera', r_tera()), ('naor', r_naor()), ('serugue', r_serugue()), ('reu', r_reu()), ('pelegue', r_pelegue(False)), ('pelegue_outro', r_pelegue(True)), ('heber', r_heber()), ('sala', r_sala()), ('sala_triste', triste(r_sala())), ('arfaxade', r_arfaxade()), ('torre', r_torre())): I.save(f'{OUT}/face_{n}.png')
