# BABEL v5.4 — desenhos das cenas: a mão do primeiro tijolo, a lanterna e a chama de perto, Boaz e Natã com a porta entre os dois, a fachada da torre.
# Mesmo método da queda (tools/art_queda.py): desenha em alta, reduz para poucos tons por material e contorna. Uso: python3 tools/art_cenas.py [gente mao lanterna chama fachada lama]
import os, sys, math
import numpy as np
from PIL import Image
import art_queda as Q
from art_queda import Tela, RAMP, K, hx, limb, line, poly, spline, bez, taper, rnd, BAY
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); OUT = os.path.join(ROOT, 'art', 'spr')
RAMP.update({'bpele': ['#8a5a44', '#b87c5c', '#d9a07a', '#f2c39c'], 'bcab': ['#1e141c', '#2f2028', '#43302f', '#6b4c46'], 'btun': ['#3b3f38', '#5b5f52', '#7d8470', '#a3a98e'], 'bcal': ['#2a2230', '#40343f', '#5a4a50', '#7a6766'], 'couro': ['#43241e', '#6b3f2a', '#96603a', '#c08a56'],
             'pedra': ['#4b4552', '#6f6772', '#968d92', '#c3b8b2'], 'piche': ['#0c0810', '#1a1220', '#2e2236', '#5c4a6a'], 'la': ['#6a5a50', '#93806e', '#bba78e', '#e2d2b4'], 'barro': ['#6b2f28', '#93483a', '#c2684a', '#eba274'],
             'fogo1': ['#d9501e', '#ff7a24', '#ff9a34', '#ffb850'], 'fogo2': ['#ffb030', '#ffc850', '#ffdc78', '#ffeca8'], 'fogo3': ['#fff0b0', '#fff6d0', '#fffbe8', '#ffffff']})
ell = lambda d, c, rx, ry=None: d.ellipse([v*K for v in (c[0]-rx, c[1]-(ry or rx), c[0]+rx, c[1]+(ry or rx))], fill=255)
def salva(fr, nome): im = Image.fromarray(np.concatenate(fr, 1)); im.save(f'{OUT}/{nome}.png'); print(nome, im.size)

# ---------------------------------------------------------------- gente de perto, de perfil, olhando para a direita
FW, FH = 112, 116
def pessoa(P, m, olho=1.0, frio=False):
    """P: pose (pontos); m: material de cada parte; olho: 0 fechado, 1 aberto"""
    T = Tela(FW, FH); A = {k: np.array(v, float) for k, v in P.items() if isinstance(v, tuple)}
    def braco(o, c, h, b):
        T.part(T.mask(lambda d: limb(d, [c, h], [4.6, 3.6])), m['pele'], 4.0, b)
        n = (h-c)/np.linalg.norm(h-c); q = np.array([-n[1], n[0]]); T.part(T.mask(lambda d: (limb(d, [h, h+n*4.6], [4.2, 3.9]), [limb(d, [h+n*4+q*k*2.0, h+n*(9.4-abs(k)*0.9)+q*k*2.3], [1.5, 1.2]) for k in (-1.4, -0.45, 0.5, 1.4)])), m['pele'], 3.2, b, 0.45)
        T.part(T.mask(lambda d: limb(d, [o, c, c+(h-c)*0.2], [8.6, 7.2, 6.4])), m['tun'], 6.0, b)
    def perna(o, j, p, b):
        T.part(T.mask(lambda d: limb(d, [o, j, j+(p-j)*0.8], [10.5, 8.4, 6.4])), m['cal'], 7.0, b)
        T.part(T.mask(lambda d: (limb(d, [j+(p-j)*0.72, p], [6.4, 6.0]), limb(d, [p+(0, 1), p+(P.get('bico', 11), 2.5)], [5.4, 3.8]))), m['bota'], 5.0, b)
    perna(A['qua'] + (2, -2), A['jo2'], A['pe2'], -0.22)
    braco(A['om'] + (4, 1), A['cot2'], A['mao2'], -0.22)
    h, o = A['qua'], A['om']; ax = (o-h)/np.linalg.norm(o-h); f = np.array([-ax[1], ax[0]]); f = f if f[0] > 0 else -f
    T.part(T.mask(lambda d: poly(d, spline([o-f*9+ax*2, o-f*2+ax*9, o+f*8+ax*5, o+f*13-ax*8, h+f*14+ax*10, h+f*13-ax*8, h-f*10-ax*9, h-f*13+ax*8, o-f*12-ax*12]))), m['tun'], 11)
    T.part(T.mask(lambda d: line(d, [tuple(h-f*12+ax*7), tuple(h+f*2+ax*4), tuple(h+f*14+ax*8)], 4.2)), m['cinto'], 2.2, 0.05)
    perna(h, A['jo1'], A['pe1'], 0)
    # cabeça: u para a frente do rosto, v para o queixo
    c = A['cab']; a = math.radians(P['ang']); U, V = np.array([math.cos(a), math.sin(a)]), np.array([-math.sin(a), math.cos(a)]); F = lambda u, v: tuple(c + U*u + V*v)
    T.part(T.mask(lambda d: limb(d, [tuple(o+ax*4+f*2), F(-2, 9)], [6.6, 6.4])), m['pele'], 5, -0.3)
    T.part(T.mask(lambda d: poly(d, spline([F(-13, -5), F(-6, -15), F(5, -15.5), F(12, -9), F(13, -3), F(12.4, 0), F(17.2, 5.4), F(12.6, 7.4), F(12, 13), F(3, 16), F(-8, 11)]))), m['pele'], 9, 0.05, th=(-0.3, 0.15, 0.66))
    T.part(T.mask(lambda d: poly(d, spline([F(-9, 2), F(-4, 5), F(1, 9), F(7, 8.4), F(13.4, 8.6), F(14.6, 13), F(13, 20), F(5, 23), F(-4, 18), F(-9, 10)]))), m['cab'], 7, -0.02)
    T.stroke([F(9.6, 12.2), F(14, 12.4)], 1.3, RAMP[m['pele']][0], 0.4)
    T.part(T.mask(lambda d: poly(d, spline([F(-6, 9), F(-12, 7), F(-16.5, -2), F(-14, -12), F(-6, -19), F(5, -20), F(13, -14.5), F(13.6, -9), F(6, -10.5), F(-1, -8), F(-3, -2), F(-5, 3)]))), m['cab'], 8, 0.05)
    T.part(T.mask(lambda d: ell(d, F(-3.4, 1.6), 2.7, 3.6)), m['pele'], 2.4, 0.05)
    if P.get('pedra'):
        T.stroke([F(6, 0.4), F(11, 0.8)], 1.6, '#3a3442', 0.4); T.stroke([F(5, -4.4), F(12, -3.4)], 1.8, '#5a525e', 0.4)
        for i in range(26):                                      # rachas e poeira
            x, y = int(rnd(i, 3)*FW), int(rnd(i, 4)*FH)
            for k in range(3 + int(rnd(i, 5)*5)):
                if 0 <= x < FW and 0 <= y < FH and T.a[y, x]: T.rgb[y, x] = hx('#5a525e')
                x += int(rnd(i, k)*3) - 1; y += 1
    else:
        if olho < 0.4: T.stroke([F(6.2, 0.6), F(8.6, 1.8), F(11.4, 1.0)], 1.5, '#1e141c', 0.4)
        else: T.stroke([F(9.4, -1.6), F(9.4, 2.0)], 4.2, '#fff8ee', 0.45); T.stroke([F(10.4, -1.4), F(10.4, 2.0)], 2.6, '#1e141c', 0.45); T.stroke([F(6.6, -2.4), F(12, -2.4)], 1.4, '#1e141c', 0.42)
        T.stroke([F(5.6, -5.6 - olho), F(12.6, -4.6 - olho*1.4)], 2.4, RAMP['bcab'][1], 0.42)
    braco(o + f*1.0, A['cot1'], A['mao1'], 0.03)
    return T.done()
BOAZ = dict(pele='bpele', cab='bcab', tun='btun', cal='bcal', bota='couro', cinto='couro'); NATA = dict.fromkeys(BOAZ, 'pedra'); NATA_VIVO = dict(BOAZ, tun='la', cinto='couro')
SENTADO = dict(qua=(25, 98), om=(23, 60), cab=(31, 38), ang=30, jo1=(58, 74), pe1=(68, 107), jo2=(52, 70), pe2=(58, 105), cot1=(41, 80), mao1=(56, 72), cot2=(44, 76), mao2=(60, 70))
AJOELHADO = dict(qua=(24, 90), om=(34, 52), cab=(48, 34), ang=14, jo1=(48, 104), pe1=(20, 107), jo2=(54, 104), pe2=(26, 107), cot1=(56, 68), mao1=(72, 52), cot2=(52, 72), mao2=(66, 74), bico=-4)
def gente():
    S = SENTADO
    salva([pessoa(S, BOAZ, 0.0), pessoa(dict(S, ang=14, cab=(31, 36)), BOAZ, 0.0), pessoa(dict(S, ang=-6, cab=(30, 35)), BOAZ, 1.0), pessoa(dict(S, ang=-20, cab=(28, 35)), BOAZ, 1.0)], 'cena_boaz')      # cabisbaixo, levantando, olhando, olhando para cima
    N = dict(AJOELHADO); B = dict(N, cot1=(52, 72), mao1=(61, 56))
    salva([pessoa(dict(N, pedra=1), NATA), pessoa(dict(B, pedra=1), NATA), pessoa(N, NATA_VIVO), pessoa(B, NATA_VIVO)], 'cena_nata')                                                                     # mão na porta, mão recuada; de pedra e antes dela

# ---------------------------------------------------------------- a mão de piche e o tijolo (3 quadros: o tijolo, a mão fechada, a mão aberta)
def mao():
    D = 76                                                    # folga em cima, para o braço
    T = Tela(290, 168)
    T.part(T.mask(lambda d: poly(d, [(14, 50+D), (74, 50+D), (74, 84+D), (14, 84+D)])), 'barro', 5); T.part(T.mask(lambda d: poly(d, [(14, 50+D), (22, 43+D), (82, 43+D), (74, 50+D)])), 'barro', 3, 0.35); T.part(T.mask(lambda d: poly(d, [(74, 50+D), (82, 43+D), (82, 77+D), (74, 84+D)])), 'barro', 3, -0.35)
    for i in range(60):
        x, y = 16 + int(rnd(i, 1)*56), 53 + D + int(rnd(i, 2)*28); T.rgb[y, x] = hx(RAMP['barro'][0 if rnd(i, 3) < 0.6 else 3])
    fr = [T.done()]
    for ab in (0.0, 1.0):
        T = Tela(290, 168); up = D - 7*ab
        T.part(T.mask(lambda d: limb(d, [(296, -70+up), (160, 2+up), (118, 24+up)], [30, 19, 14])), 'la', 12); T.part(T.mask(lambda d: limb(d, [(121, 14+up), (112, 34+up)], [4, 4])), 'la', 4, 0.2)
        T.part(T.mask(lambda d: limb(d, [(116, 25+up), (92, 33+up)], [9.5, 9])), 'piche', 8)
        T.part(T.mask(lambda d: limb(d, [(94, 33+up), (72, 35+up)], [12, 11])), 'piche', 9, 0.04)
        for k, (x, y) in enumerate(((78, 42), (67, 41), (56, 39), (47, 36))): L = 15 - k*1.2; T.part(T.mask(lambda d: limb(d, [(x+7, 33+up), (x-3-3*ab, y-3+up), (x-5-7*ab, y+L+up-5*ab)], [5.0, 4.6, 3.6])), 'piche', 4, 0.05)
        T.part(T.mask(lambda d: limb(d, [(96, 40+up), (90, 52+up), (84-5*ab, 58+up)], [5.6, 5.0, 4.0])), 'piche', 4.6, 0.1)
        fr.append(T.done())
    salva(fr, 'cena_mao')

# ---------------------------------------------------------------- lanterna grande: 0 sem luz, 1 luz fraca, 2 acesa
def lanterna():
    fr = []
    for f in range(3):
        T = Tela(72, 100); C = 36
        T.part(T.mask(lambda d: d.ellipse([v*K for v in (C-12, 4, C+12, 28)], outline=255, width=int(3.4*K))), 'bronze', 2, 0.1, 0.45)
        T.part(T.mask(lambda d: poly(d, [(C-7, 24), (C+7, 24), (C+9, 29), (C+22, 38), (C-22, 38), (C-9, 29)])), 'bronze', 7, 0.05)
        g = np.zeros((100, 72), bool); g[39:82, C-18:C+18] = True; col = ['#181430', '#3a2a4a', '#ffc850'][f]; T.rgb[g] = hx(col); T.a |= g
        yy, xx = np.mgrid[0:100, 0:72]; r = np.hypot((xx-C+0.5)/15.0, (yy-62)/19.0)
        if f == 1: T.rgb[g & (r < 0.62)] = hx('#6a4a4a'); T.rgb[g & (r < 0.36)] = hx('#b0743a')
        if f == 2: T.rgb[g & (r < 0.95)] = hx('#ffdc78'); T.rgb[g & (r < 0.7)] = hx('#ffeca8'); T.rgb[g & (r < 0.45)] = hx('#ffffff')
        T.rgb[42:78, C-15:C-13] = hx(['#4a4470', '#8a6a7a', '#fff6d0'][f])
        for x in (-18, 0, 18): T.part(T.mask(lambda d: line(d, [(C+x, 40), (C+x, 81)], 2.6 if x else 1.4)), 'bronze', 1.6, 0.0, 0.45)
        T.part(T.mask(lambda d: poly(d, [(C-23, 81), (C+23, 81), (C+19, 92), (C-19, 92)])), 'bronze', 5, 0.05); T.part(T.mask(lambda d: poly(d, [(C-19, 91), (C+19, 91), (C+21, 95), (C-21, 95)])), 'bronze', 3, -0.1)
        for j, r in enumerate(("##...#...##", "#.#.#.#.#..", "#.#.###.#.#", "##..#.#..##")):                                                              # o nome riscado
            for i, c in enumerate(r):
                if c == '#': T.dot(C-6+i, 84+j, '#4a2612')
        fr.append(T.done())
    salva(fr, 'cena_lanterna')
def chama():
    fr = []
    for i in range(8):
        w = 2*math.pi*i/8; T = Tela(48, 64); C = 24
        def f(d, s, y0): poly(d, spline([(C, y0), (C-13*s, y0-8*s), (C-12*s+1.5*math.sin(w), y0-22*s), (C-3*s+3*math.sin(w+1), y0-34*s), (C+2.5*math.sin(w+2.2), y0-(50+3*math.sin(2*w))*s), (C+5*s+2*math.sin(w+0.6), y0-32*s), (C+12*s+1.5*math.sin(w+2), y0-21*s), (C+13*s, y0-8*s)]))
        T.part(T.mask(lambda d: f(d, 1.0, 58)), 'fogo1', 6, 0.1, line=False); T.part(T.mask(lambda d: f(d, 0.68, 57)), 'fogo2', 5, 0.15, line=False); T.part(T.mask(lambda d: f(d, 0.36, 55)), 'fogo3', 4, 0.2, line=False)
        a = 5*w/5; T.part(T.mask(lambda d: ell(d, (C+9*math.sin(w+1), 10 - i*1.1 + 4), 1.6 - i*0.12)), 'fogo2', 2, 0.1, line=False)
        o = np.zeros((64, 48, 4), np.uint8); o[..., :3] = T.rgb; o[T.a, 3] = 255; fr.append(o)
    salva(fr, 'cena_chama')

# ---------------------------------------------------------------- a fachada: portão embaixo; mais acima, janelas que um dia foram portões
def fachada():
    W, H = 320, 760; yy, xx = np.mgrid[0:H, 0:W]; lo, hi = np.array(hx('#7a4638'), float), np.array(hx('#4a3566'), float); u = (yy/H)[..., None]; base = hi*(1-u) + lo*u
    row = yy//12; bx = xx + (row % 2)*14; br = bx//28; h = np.vectorize(lambda a, b: rnd(a, b, 2))(np.arange(H//12+1)[:, None], np.arange(14)[None, :]); s = h[row, br % 14]
    l = 0.80 + 0.22*s - 0.22*np.abs(xx-150)/160.0 + (BAY[yy % 4, xx % 4] - 0.5)*0.05; l = np.where(yy % 12 == 0, l*0.62, l); l = np.where(bx % 28 == 0, l*0.66, l); l = np.where((yy % 12 == 1) & (bx % 28 != 0), l*1.18, l)
    im = np.clip(base*l[..., None], 0, 255)
    def arco(cx, base_y, w, h_, dentro, moldura=6, luz=None):
        cy = base_y - h_ + w/2; ins = lambda g: ((np.abs(xx-cx) <= w/2+g) & (yy >= cy) & (yy < base_y)) | (np.hypot(xx-cx, yy-cy) <= w/2+g); fr = ins(moldura) & ~ins(0); ang = (np.arctan2(yy-cy, xx-cx)*w/9).astype(int); k = np.where(yy >= cy, (yy//9) % 2, ang % 2)
        im[ins(moldura+1) & ~ins(moldura)] *= 0.45; im[fr] = np.clip(im[fr]*1.35 + 22, 0, 255); im[fr & (k == 0)] *= 0.84; im[ins(0)] = hx(dentro)
        if luz:
            d = np.clip((base_y - yy)/h_, 0, 1) + np.abs(xx-cx)/w*0.5 + (BAY[yy % 4, xx % 4]-0.5)*0.16
            for lim, c in luz: im[ins(0) & (d < lim)] = hx(c)
        m = ins(0) & ~ins(-2) & (xx < cx); im[m] = np.clip(im[m]*0.6, 0, 255); return ins
    for y in range(40, H-150, 118): im[y:y+8] = np.clip(im[y:y+8]*1.25+14, 0, 255); im[y] = np.clip(im[y]*1.3+20, 0, 255); im[y+8:y+12] *= 0.6      # cornijas
    arco(150, H-14, 92, 128, '#140c1c', 9, [(1.0, '#24142a'), (0.72, '#3a1f30'), (0.5, '#5e3230'), (0.3, '#8a4c30')])
    for cy_, tam, on in ((520, 0.62, 1), (402, 0.50, 0), (284, 0.40, 1), (166, 0.32, 1)):                                                                       # o mesmo portão, cada vez mais alto e mais longe, com um parapeito no lugar do degrau
        w, h_ = 92*tam, 128*tam; arco(150, cy_, w, h_, '#1a1024', max(3, int(9*tam)), [(1.2, '#c8843a'), (0.8, '#ffcf6b'), (0.4, '#ffe9a8')] if on else None); y = int(cy_ - h_*0.30); x0, x1 = int(150-w/2), int(150+w/2)
        im[y:cy_, x0:x1+1] = im[y+24-(y % 12)+(y % 12):y+24-(y % 12)+(y % 12)+(cy_-y), 8:8+x1+1-x0]*0.92; im[y, x0-2:x1+3] = hx('#d8a070'); im[y+1:y+3, x0-2:x1+3] = hx('#8a5a48')
        if on:
            for q in (0,): im[int(cy_-h_)+2:y, 150-1:150+1] = hx('#6a4028')
    for i in range(34):                                                                                                                                          # janelinhas
        x, y = int(rnd(i, 21)*300)+8, 60 + int(rnd(i, 22)*560); y -= y % 12
        if abs(x-150) < 62 or (y-40) % 118 < 16: continue
        on = rnd(i, 23) < 0.45; im[y+1:y+11, x-1:x+7] = hx('#3a2030'); im[y+2:y+11, x:x+6] = hx('#ffcf6b' if on else '#1c1226')
        if on: im[y+2:y+11, x+3] = hx('#8a5a3a')
    im[H-14:] = hx('#312838'); im[H-14] = hx('#c9b48c'); im[H-13] = hx('#8a7466')
    for i in range(70): x, y = int(rnd(i, 31)*320), H-11+int(rnd(i, 32)*10); im[y, x:x+2] = hx('#4a3c50')
    Image.fromarray(im.astype(np.uint8)).save(f'{ROOT}/art/bg/cena_fachada.png'); print('cena_fachada', W, H)

# ---------------------------------------------------------------- a lama depois da água: 320 x 184
def lama():
    W, H = 320, 184; hz = 84; im = np.concatenate([Q.degrade(W, hz, [(0, '#3a3a5e'), (40, '#7a6a86'), (68, '#d09a8c'), (hz, '#ffdcae')], 30), Q.degrade(W, H-hz, [(0, '#8a6a68'), (20, '#6a4a50'), (60, '#46303e'), (H-hz, '#241826')], 26)], 0); yy, xx = np.mgrid[0:H, 0:W]
    for i in range(54):                                          # poças: guardam o céu
        p = rnd(i, 1); y = hz + 3 + (p**1.7)*92; s = 0.25 + (y-hz)/70.0; cx, rx, ry = rnd(i, 2)*340-10, (16+rnd(i, 3)*34)*s, (1.2+rnd(i, 4)*3.0)*s; r = np.hypot((xx-cx)/rx, (yy-y)/ry) + 0.12*np.sin(xx*0.35+i) ; m = (r < 1) & (yy > hz)
        if 40 < cx < 190 and y > 118: continue
        im[(r < 1.18) & (yy > hz+1)] = (im[(r < 1.18) & (yy > hz+1)]*0.72).astype(np.uint8); k = np.clip((y-yy)/ry*0.5+0.5, 0, 1); a, b = np.array(hx('#ffd4a8')), np.array(hx('#8a7494')); im[m] = (a*(1-k[m][:, None]) + b*k[m][:, None]).astype(np.uint8)
    for i in range(260):                                         # rachas e brilho
        y = hz + 2 + int(rnd(i, 7)**1.5*96); x = int(rnd(i, 8)*318); L = 1 + int((y-hz)/22*rnd(i, 9)*3); im[y, x:x+L] = (im[y, x:x+L]*(0.72 if i % 3 else 1.3)).clip(0, 255).astype(np.uint8)
    Image.fromarray(im).save(f'{ROOT}/art/bg/cena_lama.png'); print('cena_lama')

if __name__ == '__main__':
    for f in (gente, mao, lanterna, chama, fachada, lama):
        if not sys.argv[1:] or f.__name__ in sys.argv[1:]: f()
