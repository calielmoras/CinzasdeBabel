# BABEL — o mural da profecia: oito painéis de tijolo vitrificado, sem uma palavra. Desenho original.
# Cada painel tem 96x56. Azul do esmalte ao fundo; gente, torre e luz em relevo de ocre e branco.
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'spr')
W, H, K = 96, 56, 6
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (1, 3, 5)], float)
rnd = lambda *a: (math.sin(sum(v*k for v, k in zip(a, (127.1, 311.7, 74.7, 19.3)))) * 43758.5453) % 1.0
SKIN, HAIR, CREAM, OCHRE, RED, TEAL, GOLD = '#efb27a', '#38223f', '#f6e8c4', '#e2a142', '#c65a3e', '#3fb3a6', '#ffcf52'
STONE, STONE2 = '#8f93a6', '#757a90'

class Painel:
    def __init__(s, topo='#1d4a94', base='#1a3a7a'):
        s.im = np.zeros((H, W, 3)); a, b = hx(topo), hx(base)
        for y in range(H):
            for x in range(W):
                r = y // 4; bx = (x + (4 if r % 2 else 0)) // 8; c = a + (b - a)*y/H; c = c*(0.90 + 0.22*rnd(bx, r, 7)); fy, fx = y % 4, (x + (4 if r % 2 else 0)) % 8
                if fy == 3 or fx == 7: c = c*0.66
                elif fy == 0 and fx < 6: c = c*1.14 + 6
                s.im[y, x] = c
    def mask(s, fn):
        I = Image.new('L', (W*K, H*K)); fn(ImageDraw.Draw(I)); return np.array(I).reshape(H, K, W, K).mean((1, 3)) > 110
    # relevo: luz em cima à esquerda, sombra embaixo à direita, e a sombra que cai no esmalte
    def rel(s, m, cor, hi=1.26, lo=0.70, fundo=True):
        c = hx(cor); sh = lambda q, dy, dx: np.roll(np.roll(q, dy, 0), dx, 1)
        if fundo: d = sh(m, 1, 1) & ~m; s.im[d] *= 0.52
        s.im[m] = c; t = m & ~(sh(m, 1, 0) & sh(m, 0, 1)); b = m & ~(sh(m, -1, 0) & sh(m, 0, -1)); s.im[t] = np.minimum(255, c*hi + 12); s.im[b & ~t] = c*lo
    def poly(s, pts, cor, **k): s.rel(s.mask(lambda d: d.polygon([(x*K, y*K) for x, y in pts], fill=255)), cor, **k)
    def disc(s, x, y, r, cor, **k): s.rel(s.mask(lambda d: d.ellipse(((x-r)*K, (y-r)*K, (x+r)*K, (y+r)*K), fill=255)), cor, **k)
    def rect(s, x, y, w, h, cor, **k): m = np.zeros((H, W), bool); m[max(0, y):y+h, max(0, x):x+w] = True; s.rel(m, cor, **k)
    def line(s, pts, w, cor, **k):
        def f(d):
            q = [(x*K, y*K) for x, y in pts]; d.line(q, fill=255, width=int(w*K), joint='curve')
            for x, y in q: r = w*K/2; d.ellipse((x-r, y-r, x+r, y+r), fill=255)
        s.rel(s.mask(f), cor, **k)
    def px(s, x, y, cor):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < W and 0 <= y < H: s.im[y, x] = hx(cor)
    def raio(s, x, y, r0, r1, n, cor, a=0.7, ang=0.0, lim=(-9, 9)):   # raios incrustados: finos, só no esmalte
        for i in range(n):
            t = ang + i*2*math.pi/n
            if not lim[0] <= math.degrees(t) % 360 <= lim[1] and lim != (-9, 9): continue
            for j in range(int(r0*2), int(r1*2)):
                px, py = int(round(x + math.cos(t)*j/2)), int(round(y + math.sin(t)*j/2))
                if 7 <= py < 49 and 2 <= px < W-2: f = a*(1 - (j/2-r0)/(r1-r0)*0.7); s.im[py, px] = s.im[py, px]*(1-f) + hx(cor)*f
    def halo(s, x, y, r, cor, a=0.6):
        yy, xx = np.mgrid[0:H, 0:W]; f = np.clip(1 - np.hypot(xx - x, yy - y)/r, 0, 1); f = np.floor(f*4)/4*a; s.im[:] = s.im*(1-f[..., None]) + hx(cor)*f[..., None]
    def moldura(s):
        s.im[0:7] = hx('#163062'); s.im[49:56] = hx('#163062')
        for y, c in ((0, '#0d1c40'), (6, '#e2a142'), (49, '#e2a142'), (55, '#0d1c40')): s.im[y] = hx(c)
        for y0 in (1, 50):
            for x in range(4, W, 8):
                for dx, dy in ((0, -2), (0, 2), (-2, 0), (2, 0), (-1, -1), (1, 1), (-1, 1), (1, -1), (0, 1), (0, -1), (1, 0), (-1, 0)):
                    if 0 <= x+dx < W: s.im[y0+2+dy, x+dx] = hx('#fff4d8' if abs(dx)+abs(dy) == 2 and (dx == 0 or dy == 0) else '#e8dcc0')
                s.im[y0+2, x] = hx('#e2a142')
        for x in (0, W-1): s.im[7:49, x] = hx('#e2a142')
        for x in (1, W-2): s.im[7:49, x] = hx('#0d1c40')

    # gente em perfil: x = centro dos pés, y = chão, f = lado para onde olha
    def gente(s, x, y, f=1, pose='pe', roupa=CREAM, pele=SKIN, cab=HAIR, faixa=RED, h=22, barba=True):
        X = lambda dx: x + dx*f; hy = y - h; pedra = pele == STONE
        if pose == 'joelho':
            hy = y - h*0.70; s.poly([(X(-6), y), (X(-5), y-5), (X(-1.6), hy+6), (X(2.4), hy+6), (X(3), y-6), (X(5.5), y-3), (X(6), y)], roupa); s.line([(X(-1.5), y-6.4), (X(3), y-7.2)], 1.4, faixa, fundo=False)
            for q in (-4, -1.5, 1, 3.5): s.px(X(q), y-1, faixa)
            s.line([(X(1), hy+8), (X(5), hy+4), (X(6.5), hy-1.5)], 1.7, pele); s.line([(X(-0.4), hy+8), (X(2.8), hy+3.4), (X(3.4), hy-2.2)], 1.7, pele); hx_, hy_ = X(0.6), hy+3.0
        else:
            s.poly([(X(-3.6), y), (X(-2.2), hy+6), (X(2.2), hy+6), (X(3.8), y)], roupa); s.line([(X(-2.2), y-h*0.42), (X(2.4), y-h*0.42)], 1.4, faixa, fundo=False)
            for q in (-2.6, -0.6, 1.4, 3): s.px(X(q), y-1, faixa)
            if pose == 'ergue': s.line([(X(0.5), hy+7), (X(4.6), hy+3), (X(5.6), hy-3.5)], 1.7, pele); s.line([(X(-0.6), hy+7), (X(2.2), hy+2.2), (X(2.4), hy-4)], 1.7, pele)
            elif pose == 'oferece': s.line([(X(0.5), hy+7.4), (X(4), hy+8.6), (X(7), hy+6)], 1.7, pele)
            elif pose == 'cobre': s.line([(X(-1), hy+8), (X(4), hy+7), (X(3), hy+2.6)], 1.7, pele)
            elif pose == 'caido': s.line([(X(0.6), hy+7.4), (X(3), hy+12)], 1.7, pele)
            elif pose == 'escala': s.line([(X(0.6), hy+7), (X(4.4), hy+5), (X(6.4), hy+1.5)], 1.7, pele); s.line([(X(-1), hy+8), (X(-3), hy+11.5)], 1.7, pele)
            hx_, hy_ = X(0), hy+3.0
        s.disc(hx_, hy_, 2.75, pele); s.poly([(hx_-2.9*f, hy_+2.2), (hx_-3.2*f, hy_-1.6), (hx_-0.8*f, hy_-3.6), (hx_+2.2*f, hy_-2.6), (hx_+0.2*f, hy_-0.8), (hx_-0.8*f, hy_+1.4)], cab, fundo=False)
        if barba: s.poly([(hx_+2.6*f, hy_+0.8), (hx_-0.6*f, hy_+1.2), (hx_+0.6*f, hy_+4.6), (hx_+2.4*f, hy_+4.2)], cab, fundo=False)
        s.px(hx_+1.2*f, hy_-0.4, '#2a1a30' if not pedra else '#4a4e60')
    def pedra(s, x, y, f=1, pose='pe', h=22, t=0):                   # os que viraram torre: a mesma gente, rachada
        c = STONE if t == 0 else STONE2; s.gente(x, y, f, pose, c, STONE, '#6a6e82', '#5c6076', h)
        for j in range(5): s.px(x + (j % 3 - 1)*f, y - 4 - j*2.4, '#3f4258')
        for j in range(3): s.px(x - 1*f + j*0.6*f, y - h*0.55 - j, '#b8bccb')
    # Dag: criança, cachecol amarelo ao vento, lanterna na mão
    def dag(s, x, y, f=1, h=15, luz=True, vento=1):
        X = lambda dx: x + dx*f; hy = y - h
        s.line([(X(-1.5), hy+6), (X(-5*vento), hy+5), (X(-9*vento), hy+7.5)], 1.8, GOLD); s.poly([(X(-2.8), y-3.6), (X(-1.8), hy+5), (X(1.8), hy+5), (X(2.8), y-3.6)], '#4f97e8')
        s.line([(X(-1.3), y-3.8), (X(-1.4), y-0.6)], 1.8, '#5a4676', fundo=False); s.line([(X(1.3), y-3.8), (X(1.5), y-0.6)], 1.8, '#5a4676', fundo=False)
        s.line([(X(0.8), hy+6.4), (X(4.6), hy+3.2), (X(5.6), hy-0.6)], 1.6, SKIN); s.line([(X(-1.8), hy+5.4), (X(1.8), hy+5.4)], 1.8, GOLD, fundo=False)
        s.disc(X(0), hy+2.2, 3.1, SKIN); s.poly([(X(-3.4), hy+3.6), (X(-3.6), hy-0.4), (X(-0.8), hy-2.4), (X(2.6), hy-1.0), (X(3), hy+0.8), (X(0.4), hy+0.4), (X(-1.2), hy+2.6)], '#5a3040', fundo=False); s.px(X(1.4), hy+2.2, '#2a1a30')
        if luz: s.lanterna(X(6), hy-4)
    def lanterna(s, x, y): s.poly([(x-1.9, y-2.6), (x+1.9, y-2.6), (x+1.9, y+2.8), (x-1.9, y+2.8)], '#ffe58a', hi=1.2, lo=0.95); s.line([(x-1.6, y-3), (x+1.6, y-3)], 1.0, '#a8662a', fundo=False); s.px(x, y, '#ffffff'); s.px(x-1, y, '#fffbe6'); s.px(x, y+1, '#fffbe6')
    def estrela(s, x, y, g=1):
        s.px(x, y, '#fff6dc')
        if g: [s.px(x+a, y+b, '#c9b98a') for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    def chao(s, y=46, cor=OCHRE): s.rect(2, y, W-4, 49-y, cor, fundo=False)
    # a torre: degraus que estreitam, com portinhas; quebra = linha onde ela parte
    def andares(s, cx, y, larg, n, alt, cor=OCHRE, estreita=3.0, dx=0.0):
        for i in range(n):
            w = larg - i*estreita*2; x0 = cx - w/2 + dx*i; y0 = y - (i+1)*alt; s.poly([(x0, y0+alt), (x0+0.6, y0), (x0+w-0.6, y0), (x0+w, y0+alt)], cor); s.line([(x0+0.4, y0+0.4), (x0+w-0.4, y0+0.4)], 1.0, CREAM, fundo=False)
            for q in np.arange(x0+3, x0+w-2, 4.0):
                for j in range(1, max(2, int(alt)-2)): s.px(q, y0+alt-j, '#6a3a2c')

def p1():                                                     # de joelhos, mãos erguidas para um lugar vazio
    s = Painel('#17346f', '#1d4a94'); s.raio(48, 21, 11, 25, 20, GOLD, 0.8, 0.08)
    for x, y in ((9, 12), (18, 19), (27, 11), (69, 11), (78, 18), (88, 12), (6, 24), (90, 25)): s.estrela(x, y, (x % 2))
    m = s.mask(lambda d: d.ellipse(((48-9.5)*K, (21-9.5)*K, (48+9.5)*K, (21+9.5)*K), fill=255)) & ~s.mask(lambda d: d.ellipse(((48-7.2)*K, (21-7.2)*K, (48+7.2)*K, (21+7.2)*K), fill=255)); s.rel(m, GOLD); q = s.mask(lambda d: d.ellipse(((48-7.2)*K, (21-7.2)*K, (48+7.2)*K, (21+7.2)*K), fill=255)); s.im[q] *= 0.62
    s.chao(); [s.gente(x, 46, f, 'joelho', r, faixa=b, h=23) for x, f, r, b in ((11, 1, OCHRE, RED), (25, 1, CREAM, TEAL), (71, -1, CREAM, RED), (85, -1, '#e8c890', TEAL))]; s.gente(38, 46, 1, 'joelho', '#e8c890', faixa=RED, h=19, barba=False); s.gente(58, 46, -1, 'joelho', OCHRE, faixa=CREAM, h=19, barba=False); return s
def p2():                                                     # das mãos sobem tijolos, e os tijolos fazem parede
    s = Painel(); s.chao()
    for r, (x, w) in enumerate(((36, 24), (38, 20), (40, 16), (43, 10))):
        for i in range(w//4): s.rect(x + i*4 + (r % 2), 11 + (3-r)*4 - 1, 4, 4, OCHRE if (i + r) % 3 else '#d08a3a')
    for x, y, c in ((19, 18, OCHRE), (24, 12, '#d08a3a'), (31, 17, OCHRE), (12, 11, OCHRE), (76, 17, OCHRE), (70, 11, '#d08a3a'), (64, 18, OCHRE), (84, 10, OCHRE), (47, 28, OCHRE), (42, 32, '#d08a3a'), (52, 32, OCHRE)): s.rect(x, y, 5, 3, c); [s.px(x + 2, y + 4 + j*2, '#9fc0f0') for j in range(2)]
    s.gente(14, 46, 1, 'ergue', CREAM, faixa=TEAL, h=22); s.gente(28, 46, 1, 'ergue', '#e8c890', faixa=RED, h=20, barba=False); s.gente(48, 46, 1, 'joelho', CREAM, faixa=RED, h=17); s.gente(68, 46, -1, 'ergue', OCHRE, faixa=CREAM, h=20, barba=False); s.gente(82, 46, -1, 'ergue', CREAM, faixa=RED, h=22); return s
def p3():                                                     # um homem com uma lamparina põe o primeiro tijolo
    s = Painel('#142c60', '#1d4a94'); s.halo(62, 17, 24, '#ffd27a', 0.55); s.raio(62, 17, 6, 21, 16, GOLD, 0.8, 0.1); s.chao(43); s.rect(2, 46, W-4, 3, '#c98a3a', fundo=False)
    s.rect(38, 39, 9, 4, RED); s.rect(39, 40, 4, 1, '#e88a62', fundo=False)
    s.poly([(52, 43), (53, 31), (55, 22), (60, 21), (62, 30), (65, 43)], CREAM); s.line([(52.8, 33), (61.6, 32)], 1.8, RED, fundo=False); [s.px(x, 42, RED) for x in range(53, 65, 2)]; [s.px(54 + j*0.6, 25 + j*2, '#d8c49a') for j in range(8)]
    s.line([(55.5, 25), (50, 31), (45.5, 37)], 2.4, SKIN); s.line([(58.6, 24.6), (62, 23), (62, 20)], 2.2, SKIN); s.disc(55, 17.6, 4.0, SKIN); s.poly([(59.4, 20), (59.2, 14.4), (55.4, 12.6), (51.4, 14.4), (54.4, 16), (56.4, 19.6)], HAIR, fundo=False); s.poly([(51.2, 18.6), (55, 19), (54.4, 26), (51, 24.6)], HAIR, fundo=False); s.px(53, 17, '#2a1a30'); s.line([(51.6, 14.6), (59, 14.4)], 1.4, GOLD, fundo=False)
    s.lanterna(62, 16); [s.gente(x, 43, 1, 'pe', c, faixa=b, h=h, barba=k) for x, c, b, h, k in ((9, OCHRE, RED, 16, True), (17, '#e8c890', TEAL, 15, False), (25, CREAM, RED, 16, True))]; s.gente(80, 43, -1, 'pe', '#e8c890', faixa=RED, h=15, barba=False); s.gente(88, 43, -1, 'pe', OCHRE, faixa=TEAL, h=16); return s
def p4():                                                     # quem sobe vai virando pedra
    s = Painel()
    for i in range(9):
        x = 3 + i*10; y = 47 - i*2.4; s.poly([(x, 49), (x, y), (95, y), (95, 49)], OCHRE if i % 2 else '#d6943c', fundo=False); s.line([(x, y+0.3), (x+10, y+0.3)], 1.0, CREAM, fundo=False)
        for j in range(int(y)+4, 47, 5): [s.px(x+5, j+q, '#6a3a2c') for q in (0, 1)]
    mixc = lambda a, b, t: '#%02x%02x%02x' % tuple(int(v) for v in hx(a) + (hx(b)-hx(a))*t); Y = lambda x: 47 - int((x-3)//10)*2.4
    for x, t, c, b in ((9, 0, CREAM, RED), (25, 0.25, OCHRE, TEAL), (41, 0.55, CREAM, RED), (57, 0.85, OCHRE, RED)): s.gente(x, Y(x), 1, 'escala', mixc(c, STONE, t), mixc(SKIN, STONE, t), mixc(HAIR, '#6a6e82', t), mixc(b, '#5c6076', t), 20)
    for j in range(5): s.px(57 + j % 2, Y(57) - 4 - j*2, '#4a4e60')
    s.pedra(73, Y(73), 1, 'escala', 20); s.pedra(88, Y(88), 1, 'caido', 19, 1); return s
def p5():                                                     # os de pedra viram o rosto para uma luz pequena
    s = Painel('#10234e', '#173a78'); s.halo(48, 38, 26, '#ffd27a', 0.6); s.raio(48, 38, 6, 24, 18, GOLD, 0.7, 0.17); s.chao(46, '#7c80a0')
    for x, f, p, h, t in ((6, 1, 'pe', 28, 1), (90, -1, 'pe', 28, 1), (15, 1, 'cobre', 26, 0), (81, -1, 'caido', 26, 0), (25, 1, 'caido', 23, 1), (71, -1, 'cobre', 23, 1), (34, 1, 'joelho', 22, 0), (62, -1, 'joelho', 22, 0)): s.pedra(x, 46, f, p, h, t)
    s.lanterna(48, 42); return s
def p6():                                                     # uma criança cai do céu, e cai sem ninguém
    s = Painel('#0f2050', '#2a5aa8')
    for x, y in ((8, 10), (17, 20), (12, 31), (27, 13), (72, 11), (83, 19), (89, 31), (78, 33), (66, 24), (36, 25), (58, 9)): s.estrela(x, y, (x + y) % 2)
    for i, dx in enumerate((-7, -3, 1, 5, 9)): [s.px(48 + dx + (j//5) % 2, 8 + j + i % 3, '#6f9ee0') for j in range(0, 13 + (i % 2)*3, 1) if j % 3]
    s.halo(57, 21, 13, '#ffd27a', 0.5)
    s.line([(45, 27), (42, 21), (45, 15), (42, 9)], 2.2, GOLD); s.poly([(43, 26), (54, 25), (55, 30), (45, 32)], '#4f97e8'); s.line([(54, 28), (59, 26), (62, 22)], 2.4, '#5a4676'); s.line([(54, 29.5), (60, 29), (64, 26)], 2.4, '#5a4676'); s.line([(47, 27), (51, 22), (55, 21)], 1.9, SKIN); s.line([(45, 26), (46, 20), (49, 17)], 1.9, SKIN)
    s.disc(41, 30, 4.0, SKIN); s.poly([(44, 26.6), (40, 25), (36.4, 26.4), (36.0, 31), (38, 34.4), (40, 33), (39, 29.6), (42, 28)], '#5a3040', fundo=False); s.line([(44.4, 27), (45.4, 32)], 1.8, GOLD, fundo=False); s.line([(41.6, 31.4), (43, 31.2)], 1.0, '#2a1a30', fundo=False); s.lanterna(58, 18)
    s.chao(47, '#c98a3a'); [s.rect(x, 47-h, w, h, c) for x, w, h, c in ((4, 9, 5, OCHRE), (14, 7, 8, '#d08a3a'), (23, 10, 4, OCHRE), (65, 8, 5, '#d08a3a'), (74, 7, 8, OCHRE), (83, 9, 6, '#d08a3a'))]; [s.px(x, y, '#6a3a2c') for x, y in ((7, 44), (17, 42), (17, 44), (27, 45), (69, 44), (77, 42), (77, 44), (87, 44))]; return s
def p7():                                                     # a criança com a lanterna no alto da torre
    s = Painel('#17346f', '#245099'); s.halo(54, 13, 30, '#ffd27a', 0.5); s.raio(54, 13, 7, 46, 26, GOLD, 0.85, 0.06); s.chao(); s.andares(48, 46, 46, 4, 4.7, OCHRE, 4.6); s.rect(46, 42, 5, 4, '#6a3a2c'); s.rect(47, 43, 3, 3, '#2a1a30', fundo=False); s.dag(48, 27.2, 1, 13.5)
    for x, f, c, b in ((8, 1, CREAM, RED), (17, 1, OCHRE, TEAL), (79, -1, '#e8c890', RED), (88, -1, CREAM, TEAL)): s.gente(x, 46, f, 'cobre' if x in (17, 79) else 'pe', c, faixa=b, h=15, barba=x in (8, 88))
    return s
def p8():                                                     # a torre partida, e o sol embaixo dela
    s = Painel('#2a5aa8', '#c8743e'); s.halo(48, 46, 46, '#ffb85a', 0.75); s.raio(48, 46, 17, 46, 30, '#fff0b0', 0.9, 0.1); s.disc(48, 47, 15.5, GOLD); s.disc(48, 47, 11.5, '#ffe58a', fundo=False); s.chao(46, '#8a4a34')
    bl = lambda cx, cy, w, h, a, c=OCHRE: (lambda R: (s.poly([R(-w/2, h/2), R(-w/2+0.8, -h/2), R(w/2-0.8, -h/2), R(w/2, h/2)], c), s.line([R(-w/2+1, -h/2+0.6), R(w/2-1, -h/2+0.6)], 1.0, CREAM, fundo=False), [s.px(*R(q, 0.8 + j), '#6a3a2c') for q in np.arange(-w/2+3, w/2-2, 4) for j in (0, 1)]))(lambda x, y: (cx + x*math.cos(a) - y*math.sin(a), cy + x*math.sin(a) + y*math.cos(a)))
    for lado, a0 in ((-1, -0.52), (1, 0.60)):                # duas metades que se afastam
        ux, uy = math.sin(a0), -math.cos(a0)
        for i, w in enumerate((19, 15, 11, 7) if lado < 0 else (19, 15, 11)): bl(48 + lado*13.5 + ux*5.6*i, 31 + uy*5.6*i, w, 5.6, a0)
    for x, y in ((47, 27), (50, 21), (45, 19), (53, 14), (43, 11), (50, 10), (69, 12), (79, 22), (17, 25), (24, 12)): s.rect(x, y, 3, 2, '#d08a3a')
    for x, f, c, b in ((8, 1, CREAM, RED), (17, 1, OCHRE, TEAL), (79, -1, '#e8c890', RED), (88, -1, CREAM, TEAL)): s.gente(x, 46, f, 'ergue' if x in (17, 79) else 'pe', c, faixa=b, h=15, barba=x in (8, 88))
    return s
def folha():
    o = np.zeros((H, W*8, 4), np.uint8)
    for k, p in enumerate((p1, p2, p3, p4, p5, p6, p7, p8)): s = p(); s.moldura(); o[:, k*W:(k+1)*W, :3] = np.clip(s.im, 0, 255); o[:, k*W:(k+1)*W, 3] = 255
    return Image.fromarray(o)
if __name__ == '__main__':
    I = folha()
    if len(sys.argv) > 1: Z = 5; o = Image.new('RGB', (W*3*Z + 20, H*3*Z + 20)); [o.paste(I.crop((k*W, 0, (k+1)*W, H)).convert('RGB').resize((W*Z, H*Z), 0), ((k % 3)*(W*Z+10), (k//3)*(H*Z+10))) for k in range(8)]; o.save(sys.argv[1])
    else: I.save(f'{OUT}/mural.png')
