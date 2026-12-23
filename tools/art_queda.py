# BABEL v5 — a queda da abertura: Dag cai de costas, a lanterna escapa, Dag acorda, se estica e a alcança. Desenho original.
# Um boneco articulado desenhado em alta e reduzido para poucos tons por material, com contorno; cada quadro é uma pose diferente (cabelo, roupa e cachecol no vento).
import os, json, math, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, binary_dilation, gaussian_filter
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); OUT = os.path.join(ROOT, 'art', 'spr')
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5)); INK = '#1a0f1e'
K = 6; FW, FH = 128, 144; OX, OY = 70, 100                      # origem = quadril
RAMP = {'pele': ['#a8604c', '#d98f6c', '#f0b98d', '#ffd9b0'], 'azul': ['#1b3570', '#2f68b8', '#5fa0e6', '#a6d2fa'], 'cabelo': ['#22111e', '#3a2030', '#54303a', '#855048'], 'calca': ['#241a35', '#3a2c50', '#54426e', '#7a659c'],
        'bota': ['#4a2420', '#6e3a2a', '#94553a', '#c07a50'], 'ouro': ['#b0601e', '#e8942e', '#ffc850', '#fff0b0'], 'bronze': ['#5a3218', '#8f5a26', '#cf8f3a', '#ffd98a']}
LIGHT = np.array([-0.55, -0.72, 0.42]); LIGHT /= np.linalg.norm(LIGHT)

class Tela:
    def __init__(s, w=FW, h=FH): s.w, s.h = w, h; s.rgb = np.zeros((h, w, 3), np.uint8); s.a = np.zeros((h, w), bool)
    def mask(s, fn):                                          # desenha em alta e devolve a cobertura em baixa
        I = Image.new('L', (s.w*K, s.h*K)); fn(ImageDraw.Draw(I)); return np.asarray(I, np.float32) / 255
    def part(s, hi, mat, round_=5.0, bias=0.0, cut=0.5, line=True, light=LIGHT, th=(0.10, 0.37, 0.80)):
        lo = hi.reshape(s.h, K, s.w, K).mean((1, 3)) > cut
        if not lo.any(): return lo
        ys, xs = np.nonzero(lo); y0, y1, x0, x1 = max(ys.min()-2, 0), min(ys.max()+3, s.h), max(xs.min()-2, 0), min(xs.max()+3, s.w); sub = hi[y0*K:y1*K, x0*K:x1*K]      # só o pedaço que tem desenho
        d = np.minimum(distance_transform_edt(sub > 0.5) / K, round_) / round_; z = np.sqrt(np.clip(1 - (1 - d)**2, 0, 1)) * round_; z = gaussian_filter(z, K*0.6)
        gy, gx = np.gradient(z, 1.0 / K); n = np.stack([-gx, -gy, np.ones_like(gx)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); l = np.zeros((s.h, s.w)); l[y0:y1, x0:x1] = (n @ light).reshape(y1-y0, K, x1-x0, K).mean((1, 3)) + bias
        t = np.digitize(l, th); R = np.array([hx(c) for c in RAMP[mat]], np.uint8)
        if line:                                              # linha escura onde a peça passa por cima de outra
            e = binary_dilation(lo) & ~lo & s.a; s.rgb[e] = (np.array(hx(RAMP[mat][0])) * 0.62).astype(np.uint8)
        s.rgb[lo] = R[t[lo]]; s.a |= lo; return lo
    def dot(s, x, y, c):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < s.w and 0 <= y < s.h: s.rgb[y, x] = hx(c); s.a[y, x] = True
    def stroke(s, pts, w, c, cut=0.42):                       # traço fino de cor chapada
        lo = s.mask(lambda d: line(d, pts, w)).reshape(s.h, K, s.w, K).mean((1, 3)) > cut; s.rgb[lo] = hx(c); s.a |= lo; return lo
    def done(s):
        e = binary_dilation(s.a) & ~s.a; o = np.zeros((s.h, s.w, 4), np.uint8); o[..., :3] = s.rgb; o[e, :3] = hx(INK); o[s.a | e, 3] = 255; return o

def line(d, pts, w):
    P = [(x*K, y*K) for x, y in pts]; w = w*K; d.line(P, fill=255, width=int(round(w)), joint='curve')
    for x, y in P: d.ellipse((x-w/2, y-w/2, x+w/2, y+w/2), fill=255)
def limb(d, pts, ws):                                         # membro que afina
    for (a, b), (r0, r1) in zip(zip(pts, pts[1:]), zip(ws, ws[1:])):
        for i in range(25): u = i/24; x, y, r = (a[0]+(b[0]-a[0])*u)*K, (a[1]+(b[1]-a[1])*u)*K, (r0+(r1-r0)*u)*K; d.ellipse((x-r, y-r, x+r, y+r), fill=255)
def poly(d, pts): d.polygon([(x*K, y*K) for x, y in pts], fill=255)
def bez(P, n=16):
    P = [np.array(p, float) for p in P]; o = []
    for i in range(n+1):
        q = P[:]; u = i/n
        while len(q) > 1: q = [a + (b-a)*u for a, b in zip(q, q[1:])]
        o.append(q[0])
    return o
def spline(P, n=10):                                          # curva fechada suave por pontos
    P = [np.array(p, float) for p in P]; o = []; m = len(P)
    for i in range(m):
        a, b, c, e = P[i-1], P[i], P[(i+1) % m], P[(i+2) % m]
        for k in range(n): t = k/n; o.append(0.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-e)*t*t+(-a+3*b-3*c+e)*t**3))
    return o
def taper(d, pts, w0, w1=0.0, bulge=0.0):                     # mecha: grossa na raiz, fina na ponta
    n = len(pts); L, R = [], []
    for i, p in enumerate(pts):
        q = pts[min(i+1, n-1)] - pts[max(i-1, 0)]; q = q / (np.linalg.norm(q) + 1e-6); u = i/(n-1); w = (w0 + (w1-w0)*u + bulge*math.sin(math.pi*u)) / 2; L.append((p[0]-q[1]*w, p[1]+q[0]*w)); R.append((p[0]+q[1]*w, p[1]-q[0]*w))
    poly(d, L + R[::-1])

# ---------------------------------------------------------------- poses (x para a direita, y para baixo, a partir do quadril)
POSE = {
 'solto':  dict(peito=(-17, -3), nuca=(-25, -6), cab=(-36, -7), ang=100, om1=(-20, -4), cot1=(-11, -18), mao1=(1, -27), om2=(-21, -7), cot2=(-29, -21), mao2=(-22, -34), jo1=(17, -9), pe1=(25, -25), jo2=(20, -2), pe2=(35, -12), olho=0.0, mao=0.35, lan=(-21, -46)),
 'acorda': dict(peito=(-17, -4), nuca=(-25, -8), cab=(-35, -12), ang=82, om1=(-20, -5), cot1=(-9, -17), mao1=(4, -23), om2=(-21, -8), cot2=(-30, -20), mao2=(-29, -34), jo1=(17, -6), pe1=(28, -19), jo2=(20, 1), pe2=(35, -6), olho=1.0, mao=0.8, lan=(-6, -66)),
 'estica': dict(peito=(-16, -8), nuca=(-22, -14), cab=(-30, -22), ang=52, om1=(-16, -12), cot1=(-6, -27), mao1=(3, -44), om2=(-19, -11), cot2=(-32, -11), mao2=(-43, -18), jo1=(16, 1), pe1=(31, -5), jo2=(16, 7), pe2=(29, 12), olho=1.0, mao=1.0, lan=(8, -62)),
 'quase':  dict(peito=(-14, -10), nuca=(-19, -17), cab=(-26, -27), ang=40, om1=(-13, -15), cot1=(-2, -31), mao1=(8, -49), om2=(-17, -13), cot2=(-30, -9), mao2=(-42, -12), jo1=(15, 5), pe1=(29, 6), jo2=(12, 11), pe2=(22, 21), olho=1.0, mao=1.0, lan=(12, -57)),
 'pega':   dict(peito=(-14, -9), nuca=(-20, -15), cab=(-28, -23), ang=46, om1=(-14, -13), cot1=(-1, -24), mao1=(0, -39), om2=(-17, -12), cot2=(-17, -29), mao2=(-6, -39), jo1=(16, -3), pe1=(29, 2), jo2=(14, 4), pe2=(27, 11), olho=0.75, mao=0.3, lan=(-2, -44)),
 'abraca': dict(peito=(-13, -7), nuca=(-18, -13), cab=(-24, -21), ang=30, om1=(-14, -10), cot1=(-2, -8), mao1=(-9, -17), om2=(-15, -11), cot2=(-5, -17), mao2=(-11, -13), jo1=(11, -15), pe1=(20, -3), jo2=(8, -18), pe2=(19, -9), olho=0.0, mao=0.1, lan=(-3, -18)),
}
def mix(a, b, u):
    f = lambda p, q: tuple(x+(y-x)*u for x, y in zip(p, q)) if isinstance(p, tuple) else p+(q-p)*u
    return {k: f(a[k], b[k]) for k in a}

def dag(P, rot, t, vento=1.0, lanterna=True, lan_ang=0.0):
    """P: pose; rot: giro do corpo em graus; t: tempo em segundos (balanço do vento)"""
    T = Tela(); c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    M = lambda p: (OX + p[0]*c - p[1]*s, OY + p[0]*s + p[1]*c); J = {k: M(v) for k, v in P.items() if isinstance(v, tuple)}; H = M((0, 0)); up = np.array([0, -1.0]); w = 2*math.pi*t
    ang = math.radians(P['ang'] - rot); cr = np.array([-math.sin(ang), -math.cos(ang)]); fx = np.array([math.cos(ang), -math.sin(ang)])   # direção do alto da cabeça e do lado direito do rosto
    hc = np.array(J['cab']); G = 1.13; F = lambda u, v: hc + (fx*u - cr*v)*G                                   # rosto: u para o lado, v para o queixo
    # ---- cachecol: duas pontas que sobem
    nk = np.array(J['nuca'])
    def fita(L, amp, ph, w0, w1, dx):
        o = []; n = 26
        for i in range(n+1): u = i/n; o.append(nk + up*(L*u) + np.array([dx*u + amp*(u**0.8)*math.sin(w*2.3 - u*7.0 + ph) + amp*0.35*u*math.sin(w*4.1 - u*12.0 + ph*2), 1.5*math.sin(w*3 - u*6)*u]))
        return o, w0, w1
    def desenha_fita(q):
        o, w0, w1 = q; hi = T.mask(lambda d: taper(d, o, w0, w1, 1.6)); lo = T.part(hi, 'ouro', 2.6, line=True, th=(0.05, 0.42, 0.9))
        ys, xs = np.nonzero(lo); pts = np.array(o)                                                # dobra: onde a fita vira, o avesso aparece mais escuro
        for y, x in zip(ys, xs):
            i = int(np.argmin((pts[:, 0]-x-0.5)**2 + (pts[:, 1]-y-0.5)**2)); a, b = pts[max(i-1, 0)], pts[min(i+1, len(pts)-1)]; sl = b[0]-a[0]
            if sl > 0.75: T.rgb[y, x] = hx(RAMP['ouro'][1 if (x + y) % 2 or sl > 1.5 else 2])
            elif sl < -1.3 and T.rgb[y, x].tolist() == list(hx(RAMP['ouro'][2])): T.rgb[y, x] = hx(RAMP['ouro'][3])
            if i > len(pts)-5 and (i % 2 == 0): T.rgb[y, x] = hx('#fff6d8')                          # barra clara na ponta
    desenha_fita(fita(38*vento, 5.0, 1.9, 5.0, 4.4, 13)); desenha_fita(fita(58*vento, 6.0, 0.0, 6.4, 5.4, -2))
    # ---- braço de trás e lanterna presa na mão
    def braco(o, co, m, frente):
        T.part(T.mask(lambda d: limb(d, [co, m], [2.7, 2.1])), 'pele', 2.6, 0 if frente else -0.16)
        n = np.array(m) - np.array(co); n = n / (np.linalg.norm(n)+1e-6); q = np.array([-n[1], n[0]]); ab = P['mao']; mm = np.array(m) + n*1.6
        def hand(d):
            limb(d, [m, mm], [2.5, 2.6])
            for k in (-1.25, -0.42, 0.42, 1.25): a = mm + q*k*1.5; b = a + n*(2.2+2.0*ab) + q*k*(1.5*ab); limb(d, [a, b], [0.95, 0.75])
            a = mm - q*2.0; limb(d, [a, a - q*(1.0+1.2*ab) + n*(1.0+0.6*ab)], [1.0, 0.75])
        T.part(T.mask(hand), 'pele', 2.2, 0.06 if frente else -0.12, 0.42)
        e = np.array(co) + (np.array(co)-np.array(o))*0.12
        T.part(T.mask(lambda d: limb(d, [o, e], [4.4, 3.9])), 'azul', 3.6, 0 if frente else -0.2)
    braco(J['om2'], J['cot2'], J['mao2'], False)
    # ---- perna de trás, perna da frente
    def perna(o, j, p, frente):
        b = 0 if frente else -0.2; j, p = np.array(j), np.array(p); T.part(T.mask(lambda d: limb(d, [o, j, j+(p-j)*0.82], [5.4, 4.2, 3.2])), 'calca', 4.0, b)
        n = (p-j)/(np.linalg.norm(p-j)+1e-6); q = np.array([n[1], -n[0]]); q = q if q[0]*1.0 + q[1]*-0.6 > 0 else -q
        T.part(T.mask(lambda d: (limb(d, [j+(p-j)*0.76, p], [3.5, 3.5]), limb(d, [p, p+q*4.6], [3.2, 2.3]))), 'bota', 3.2, b)
        T.part(T.mask(lambda d: line(d, [tuple(j+(p-j)*0.74 + q*3.4), tuple(j+(p-j)*0.74 - q*3.4)], 1.7)), 'bota', 1.2, 0.35+b, line=False)
    perna(M((1, -2)), J['jo2'], J['pe2'], False)
    # ---- cabelo de trás
    def mechas(lst, base):
        for k, (a, L, wd, ph) in enumerate(lst):
            d0 = cr*math.cos(a) + fx*math.sin(a); r = hc + d0*10.2; tip = r + d0*4.5 + up*(L*vento) + np.array([2.6*math.sin(w*2.9+ph) + 1.2*math.sin(w*5.3+ph*1.7), 0]); mid = r + d0*5.5 + up*L*0.35
            T.part(T.mask(lambda d: taper(d, bez([r - d0*3.5, r, mid, tip], 14), wd, 0.4)), 'cabelo', 3.4, base, 0.45)
    mechas([(-1.5, 9, 7, 0.3), (-1.05, 13, 8, 1.2), (0.2, 11, 8, 2.9), (0.9, 14, 8, 2.1), (1.4, 10, 7, 3.4)], -0.18)
    T.part(T.mask(lambda d: d.ellipse([v*K for v in (*(hc + cr*2.2 - 12.6), *(hc + cr*2.2 + 12.6))], fill=255)), 'cabelo', 6)
    # ---- túnica
    ch, n0 = np.array(J['peito']), np.array(J['nuca']); ax = np.array(H) - n0; ax = ax/np.linalg.norm(ax); q = np.array([ax[1], -ax[0]]); q = q if q[1] < 0 else -q; Hn = np.array(H)
    fl = lambda k, a: a*math.sin(w*2.7 + k)
    saia = [n0+q*4.2, ch+q*7.0, Hn-ax*4+q*6.6, Hn+ax*3+q*(9.5+fl(0, 1.4)), Hn+ax*8+q*(15+fl(0.8, 2.6)), Hn+ax*12.5+q*(16.5+fl(1.6, 3.0)), Hn+ax*12+q*(9+fl(2.4, 2.2)), Hn+ax*11.5+q*(2+fl(3.2, 1.2)), Hn+ax*9-q*6.0, Hn-ax*1-q*8.2, ch-q*7.6, n0-q*4.6]
    T.part(T.mask(lambda d: poly(d, spline(saia))), 'azul', 6.5)
    for k, u in ((0.0, 5.5), (0.9, 8.6)): T.stroke([tuple(Hn+ax*(u*0.45)+q*3.0), tuple(Hn+ax*(u*0.9)+q*(8.0+fl(k, 1.5))), tuple(Hn+ax*u+q*(13.0+fl(k, 2.4)))], 0.9, RAMP['azul'][0], 0.5)
    perna(M((1, 2)), J['jo1'], J['pe1'], True)
    T.part(T.mask(lambda d: poly(d, spline([Hn-ax*3+q*5.8, Hn+ax*5+q*(6.5+fl(0.4, 1.0)), Hn+ax*9.5+q*(4.0+fl(1.2, 1.6)), Hn+ax*8.0-q*2.0, Hn+ax*7.5-q*6.4, Hn-ax*2-q*7.8]))), 'azul', 5.0, 0.04)
    cx = Hn - ax*4.5; T.part(T.mask(lambda d: line(d, [tuple(cx+q*6.6), tuple(cx-q*7.6)], 3.0)), 'ouro', 1.7, 0.05)                      # faixa na cintura
    T.part(T.mask(lambda d: taper(d, bez([cx+q*5.5, cx+q*9+ax*2, cx+q*12+up*3+np.array([fl(2, 1.5), 0]), cx+q*12+up*10+np.array([3+fl(2.6, 3), 0])], 12), 3.0, 1.8)), 'ouro', 1.4, -0.05)
    # ---- cabeça
    T.part(T.mask(lambda d: limb(d, [J['nuca'], tuple(hc - cr*8)], [3.8, 3.6])), 'pele', 3, -0.35)
    face = [F(-8.6, -4), F(-9.0, 1.5), F(-6.6, 7.2), F(-1.5, 10.2), F(3.4, 9.6), F(8.0, 5.8), F(9.4, 0.5), F(8.6, -5), F(0, -9)]
    T.part(T.mask(lambda d: poly(d, spline(face))), 'pele', 7.5, 0.06, th=(-0.35, 0.12, 0.62))
    e = P['olho']
    for sx in (-1, 1):
        ex, ey = 0.9 + sx*4.0, 2.2
        if e < 0.3: T.stroke([tuple(F(ex-1.9, ey+0.1)), tuple(F(ex, ey+1.1)), tuple(F(ex+1.9, ey+0.1))], 1.15, INK)
        else:
            o = 1.4 + 1.7*e; T.stroke([tuple(F(ex, ey-o*0.75)), tuple(F(ex, ey+o*0.75))], 2.9, '#ffffff', 0.5); T.stroke([tuple(F(ex+0.45, ey-o*0.6)), tuple(F(ex+0.45, ey+o*0.7))], 2.0, '#3a2a68', 0.45); T.dot(*F(ex+0.9, ey-o*0.55), '#ffe9a0'); T.stroke([tuple(F(ex-1.7, ey-o-0.4)), tuple(F(ex+1.9, ey-o-0.4))], 1.1, INK, 0.45)
        T.stroke([tuple(F(ex-1.7, ey-4.9 - e*0.7 + (0.5 if sx < 0 else -0.2)*(1-e))), tuple(F(ex+1.7, ey-4.9 - e*0.7 + (-0.2 if sx < 0 else 0.5)*(1-e)))], 1.0, RAMP['cabelo'][1], 0.42)
    T.stroke([tuple(F(1.6, 4.6)), tuple(F(2.1, 5.2))], 0.8, RAMP['pele'][1], 0.35)
    if e > 0.6 and P['mao'] > 0.6: T.part(T.mask(lambda d: d.ellipse([v*K for v in (*(F(1.0, 7.6)-1.7), *(F(1.0, 7.6)+1.7))], fill=255)), 'cabelo', 9, -1, line=False); T.dot(*F(1.0, 8.4), '#c8504a')
    else: T.stroke([tuple(F(-0.6, 7.4)), tuple(F(2.4, 7.4))], 0.9, '#8a3a3a', 0.4)
    # ---- franja, puxada para cima pelo vento
    for a, L, wd, ph, r0 in ((-1.15, 8, 7.0, 0.7, 11.0), (-0.62, 11, 7.5, 1.6, 11.0), (-0.1, 9, 8, 2.6, 11.0), (0.42, 12, 7.5, 0.2, 11.0), (0.95, 9, 7.0, 3.3, 11.0)):
        d0 = cr*math.cos(a) + fx*math.sin(a); r = hc + d0*r0; tip = r + d0*3.0 + up*(L*vento) + np.array([2.4*math.sin(w*3.1+ph), 0]); T.part(T.mask(lambda d: taper(d, bez([r - d0*4.6, r - d0*0.5, r + d0*4 + up*L*0.3, tip], 14), wd, 0.4)), 'cabelo', 3.2, 0.05, 0.45, line=False)
    for u, v0, v1 in ((-6.6, -8.4, -4.6), (-2.6, -9.6, -6.6), (2.2, -9.8, -5.6), (6.4, -8.6, -5.0)): T.part(T.mask(lambda d: poly(d, [F(u-2.4, v0), F(u+2.4, v0), F(u+0.6, v1)])), 'cabelo', 3, 0.0, 0.45, line=False)
    # ---- volta do cachecol no pescoço, ponta comprida e braço da frente
    a, b = hc - cr*11.8 + fx*7.4, hc - cr*11.8 - fx*7.4; T.part(T.mask(lambda d: taper(d, bez([a, (a+b)/2 - cr*3.4, b], 10), 5.6, 5.6, 1.2)), 'ouro', 2.8, 0.05)
    if lanterna == 'frente': T.lan = J['lan']; lamp(T, J['lan'], lan_ang)
    braco(J['om1'], J['cot1'], J['mao1'], True)
    if lanterna is True: T.lan = J['lan']; lamp(T, J['lan'], lan_ang)
    return T

def lamp(T, c, ang):                                          # lanterna de bronze: argola, tampa, vidro com chama, base
    c = np.array(c); a = math.radians(ang); X, Y = np.array([math.cos(a), math.sin(a)]), np.array([-math.sin(a), math.cos(a)]); Q = lambda u, v: tuple(c + X*u + Y*v)
    ring = T.mask(lambda d: d.ellipse([v*K for v in (*(np.array(Q(0, -8.2))-2.6), *(np.array(Q(0, -8.2))+2.6))], outline=255, width=int(1.3*K))); T.part(ring, 'bronze', 1, 0.1, 0.4)
    T.part(T.mask(lambda d: poly(d, [Q(-2.2, -6.2), Q(2.2, -6.2), Q(4.8, -3.2), Q(-4.8, -3.2)])), 'bronze', 2.4, 0.05, 0.45)
    g = T.mask(lambda d: poly(d, [Q(-4.0, -3.4), Q(4.0, -3.4), Q(4.0, 4.0), Q(-4.0, 4.0)])).reshape(T.h, K, T.w, K).mean((1, 3)) > 0.5; e = binary_dilation(g) & ~g & T.a; T.rgb[e] = hx('#5a3218'); T.rgb[g] = hx('#ffd860'); T.a |= g
    f = T.mask(lambda d: d.ellipse([v*K for v in (*(np.array(Q(0, 0.4))-2.7), *(np.array(Q(0, 0.4))+2.7))], fill=255)).reshape(T.h, K, T.w, K).mean((1, 3)) > 0.5; T.rgb[f] = hx('#fffbe8')
    for u in (-4.0, 4.0): T.stroke([Q(u, -3.4), Q(u, 4.0)], 1.0, '#8f5a26', 0.45)
    T.part(T.mask(lambda d: poly(d, [Q(-5.0, 3.8), Q(5.0, 3.8), Q(4.0, 6.6), Q(-4.0, 6.6)])), 'bronze', 2.0, 0.05, 0.45)

# ---------------------------------------------------------------- sequência: 24 quadros solto, 32 quadros acordando e alcançando (5 tiques cada)
ez = lambda u: (lambda v: v*v*(3-2*v))(min(1, max(0, u)))
def solta(i):                                                 # 0..23
    u = i/23; P = dict(POSE['solto']); t = i/12; w = 2*math.pi
    P['mao1'] = (1+2.0*math.sin(w*t*0.7), -27+1.5*math.sin(w*t*0.7+1)); P['pe1'] = (25+1.6*math.sin(w*t*0.8+2), -25+1.6*math.sin(w*t*0.6)); P['pe2'] = (35+1.8*math.sin(w*t*0.7+0.6), -12+2.2*math.sin(w*t*0.8+1.4)); P['ang'] = 100 + 5*math.sin(w*t*0.55)
    P['mao2'] = (-22+2.2*math.sin(w*t*0.6+2), -34+1.0*math.sin(w*t*0.9)); f = ez((i-13)/4.0)                        # a mão afrouxa
    P['mao'] = 0.2 + 0.75*f; h = np.array(P['mao2']); a = 180 + 9*math.sin(w*t*0.8+0.5); k = max(0, i-15)
    P['lan'] = tuple(h + np.array([0.6*math.sin(w*t), -9.6]) + np.array([k*1.25, -(k**1.35)*1.25])); return P, -14 + 19*ez(u) + 2*math.sin(w*t*0.5), t, True, a + k*17
def acorda(i):                                                # 0..31
    t = 2.6 + i/12; w = 2*math.pi; S = [(0, 'solto'), (3, 'acorda'), (6, 'acorda'), (11, 'estica'), (14, 'quase'), (16, 'quase'), (19, 'estica'), (22, 'pega'), (25, 'pega'), (30, 'abraca'), (31, 'abraca')]
    for (a, ka), (b, kb) in zip(S, S[1:]):
        if a <= i <= b: P = mix(POSE[ka], POSE[kb], ez((i-a)/(b-a))); break
    if i < 2: P['olho'] = 0.8
    for k, a, f, ph in (('pe1', 1.6, 0.9, 0), ('pe2', 1.8, 0.8, 1.7), ('mao2', 1.4, 0.7, 0.4)):
        if i < 22: P[k] = (P[k][0]+a*math.sin(w*t*f+ph), P[k][1]+a*math.cos(w*t*f+ph))
    # a lanterna boia acima, desce para perto, leva um toque dos dedos, gira e volta
    L = [(0, (4, -84), 60), (4, (7, -80), 30), (9, (9, -74), -8), (13, (12, -62), -30), (14, (13, -60), -34), (16, (19, -68), 60), (19, (13, -64), 190), (22, (-1, -47), 352), (25, (-2, -45), 366), (30, (-4, -19), 370), (31, (-4, -19), 370)]
    for (a, pa, ra), (b, pb, rb) in zip(L, L[1:]):
        if a <= i <= b: v = ez((i-a)/(b-a)) if i > 16 else (i-a)/(b-a); P['lan'] = tuple(x+(y-x)*v for x, y in zip(pa, pb)); la = ra+(rb-ra)*v; break
    R = [(0, 5), (6, -4), (13, 3), (16, 9), (22, 4), (31, -10)]
    for (a, ra), (b, rb) in zip(R, R[1:]):
        if a <= i <= b: rot = ra+(rb-ra)*ez((i-a)/(b-a)); break
    return P, rot, t, 'frente' if i >= 22 else True, la
def calma(i):                                                 # 0..7, em laço: a queda do final, abraçando a lanterna
    w = 2*math.pi*i/8; P = dict(POSE['abraca']); P['mao1'] = (-9, -17+0.5*math.sin(w)); P['pe1'] = (20+1.2*math.sin(w), -3+1.2*math.cos(w)); P['pe2'] = (19+1.4*math.sin(w+1), -9+1.0*math.cos(w+1)); P['lan'] = (-4, -19); return P, -10 + 3*math.sin(w), None, 'frente', 10 + 3*math.sin(w+1)
COLS = 8
def folha():
    fr, pos = [], []
    for q in [solta(i) for i in range(24)] + [acorda(i) for i in range(32)] + [(lambda c: (c[0], c[1], i/8, c[3], c[4]))(calma(i)) for i in range(8)]:
        T = dag(q[0], q[1], q[2], lanterna=q[3], lan_ang=q[4]); fr.append(T.done()); pos.append([round(float(T.lan[0]) - OX, 1), round(float(T.lan[1]) - OY, 1)])
    n = len(fr); R = (n + COLS - 1)//COLS; im = Image.new('RGBA', (FW*COLS, FH*R))
    for i, f in enumerate(fr): im.paste(Image.fromarray(f), (FW*(i % COLS), FH*(i//COLS)))
    im.save(f'{OUT}/dag_queda.png'); json.dump({'w': FW, 'h': FH, 'ox': OX, 'oy': OY, 'cols': COLS, 'solto': 24, 'acorda': 32, 'calma': 8, 'lan': pos}, open(os.path.join(ROOT, 'data', 'queda.json'), 'w')); return im

# ---------------------------------------------------------------- os olhos, de perto (faixa 320x92, 7 quadros)
EW, EH = 320, 92
def olhos():
    out = []; S = [0.0, 0.0, 0.22, 0.6, 1.0, 0.92, 0.92]; LOOK = [(0, 0)]*5 + [(5, -5), (5, -5)]
    for k, (o, lk) in enumerate(zip(S, LOOK)):
        T = Tela(EW, EH); w = k*1.1; T.rgb[:] = hx('#f0b98d'); T.a[:] = True; yy, xx = np.mgrid[0:EH, 0:EW]; c, s_ = math.cos(math.radians(-7)), math.sin(math.radians(-7)); R = lambda x, y: (160 + (x-160)*c - (y-46)*s_, 46 + (x-160)*s_ + (y-46)*c)
        fill = lambda pts, col, cut=0.5: T.rgb.__setitem__(T.mask(lambda d: poly(d, pts)).reshape(EH, K, EW, K).mean((1, 3)) > cut, hx(col))
        fill(spline([R(96, -20), R(210, -20), R(216, 20), R(188, 60), R(160, 96), R(132, 64), R(100, 22)]), '#ffd9b0')                                          # testa e nariz no claro
        for cx in (74, 246): fill(spline([R(cx-50, 84), R(cx, 74), R(cx+50, 84), R(cx+46, 120), R(cx-46, 120)]), '#ffd9b0')
        fill(spline([R(-20, -20), R(14, -10), R(26, 40), R(16, 110), R(-20, 110)]), '#d98f6c'); fill(spline([R(340, -20), R(300, -10), R(290, 44), R(300, 110), R(340, 110)]), '#d98f6c')
        fill(spline([R(168, 30), R(176, 52), R(184, 74), R(174, 80), R(166, 60)]), '#f0b98d'); T.stroke([R(171, 78), R(178, 81), R(184, 78)], 1.6, '#c07a58')
        for sx, cx in ((-1, 82), (1, 238)):
            cy, wd, h = 44, 33, 21*o; E = lambda u, v: R(cx + u*wd, cy + v)
            fill(spline([E(-1.15, 2), E(-0.5, -h-9), E(0.4, -h-10), E(1.15, 0), E(0.4, -h-2), E(-0.5, -h-2)]), '#d98f6c')                                                # sombra da pálpebra
            if o > 0.1:
                top = bez([E(-1, 3), E(-0.62, -h*1.45), E(0.55, -h*1.5), E(1, 0)], 24); bot = bez([E(1, 0), E(0.6, h*0.95), E(-0.6, h*1.0), E(-1, 3)], 24); eye = T.mask(lambda d: poly(d, top + bot)).reshape(EH, K, EW, K).mean((1, 3)) > 0.5
                T.rgb[eye] = hx('#fffaf2'); ix, iy = R(cx + lk[0]*1.6 + 1, cy - 1 + lk[1]*0.9); r = np.hypot(xx + 0.5 - ix, (yy + 0.5 - iy)*0.93); rr = 17.5 if k != 4 else 15.0
                T.rgb[eye & (r < rr)] = hx('#2a1c4e'); T.rgb[eye & (r < rr - 2.2)] = hx('#3f2f78'); T.rgb[eye & (r < rr - 2.2) & (yy > iy + 3)] = hx('#6a52b0'); T.rgb[eye & (r < rr - 4.0) & (yy > iy + 7.5)] = hx('#a88ae0'); T.rgb[eye & (r < (8.2 if k != 4 else 5.2))] = hx('#140c1c')
                shade = np.zeros_like(eye); shade[4:] = eye[:-4]; T.rgb[eye & ~shade & (r >= rr)] = hx('#cdbfe0'); T.rgb[eye & ~shade & (r < rr)] = hx('#1c1238')
                T.rgb[eye & (np.hypot(xx - ix + 6.5, yy - iy + 6.5) < 4.0)] = hx('#ffffff'); T.rgb[eye & (np.hypot(xx - ix - 5.5, yy - iy - 6.5) < 1.9)] = hx('#e8dcff')
                if k >= 4: gx, gy = ix + 4.5, iy - 5.0; L = eye & (np.abs(xx + .5 - gx) < 2.6) & (np.abs(yy + .5 - gy) < 3.6); T.rgb[L] = hx('#ffd860'); T.rgb[L & (np.abs(xx + .5 - gx) < 1.6) & (np.abs(yy + .5 - gy) < 1.6)] = hx('#fffbe8')   # a lanterna refletida
                T.stroke([tuple(p) for p in top], 4.6, INK, 0.45); T.stroke([E(sx*1.0, 1 if sx > 0 else 3), E(sx*1.16, -5), E(sx*1.24, -8)], 3.0, INK); T.stroke([E(sx*0.82, -h*0.66), E(sx*1.06, -h*0.66-8)], 2.4, INK); T.stroke([tuple(p) for p in bot[3:-3]], 1.5, '#a8604c')
            else:
                lid = bez([E(-1, -2), E(-0.5, 10), E(0.5, 10), E(1, -3)], 24); T.stroke([tuple(p) for p in lid], 4.2, INK, 0.45)
                for u in (-0.75, -0.3, 0.2, 0.7): T.stroke([E(u, 5-abs(u)*4), E(u*1.12, 12-abs(u)*4)], 2.0, INK)
            br = bez([E(-1.05, -28 - 8*o + (5 if sx < 0 else 1)*(1-o)), E(-0.3, -37 - 7*o), E(0.4, -37 - 7*o), E(1.05, -28 - 8*o + (1 if sx < 0 else 5)*(1-o))], 20); T.rgb[T.mask(lambda d: taper(d, br if sx > 0 else br[::-1], 7.5, 2.0)).reshape(EH, K, EW, K).mean((1, 3)) > 0.5] = hx('#3a2030')
        for x0, a, L, wd, ph in ((-6, -0.25, 74, 34, 0), (22, -0.05, 46, 24, 1.3), (302, 0.1, 58, 28, 2.2), (326, 0.3, 82, 38, 0.8), (120, -0.12, 16, 18, 3.0), (206, 0.10, 18, 18, 4.0)):   # mechas subindo
            y0 = 66 if L > 70 else (30 if L > 40 else 5); p = [np.array(R(x0, y0)), np.array(R(x0 + 10*math.sin(w+ph), y0 - L*0.5)), np.array(R(x0 + a*60 + 12*math.sin(w*1.3+ph), y0 - L*1.3))]
            T.part(T.mask(lambda d: taper(d, bez([p[0] + (0, 22), *p], 16), 2, wd*0.7, wd*0.55)), 'cabelo', 9, 0.02)
        o_ = np.zeros((EH, EW, 4), np.uint8); o_[..., :3] = T.rgb; o_[..., 3] = 255; out.append(o_)
    Image.fromarray(np.concatenate(out, 0)).save(f'{OUT}/dag_olhos.png'); return out

# ---------------------------------------------------------------- plano aberto: céu em pé, torre ao longe, mar de nuvens
BAY = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
def degrade(w, h, stops, passos=44):
    y = np.arange(h); C = np.array([hx(c) for _, c in stops], float); Y = [a for a, _ in stops]; g = np.stack([np.interp(y, Y, C[:, i]) for i in range(3)], -1)
    lv = np.interp(y, [0, h-1], [0, passos]); k = np.floor(lv[:, None] + BAY[np.arange(h) % 4][:, np.arange(w) % 4]); yy = np.clip(k/passos*(h-1), 0, h-1).astype(int); return g[yy].astype(np.uint8)
rnd = lambda *a: (math.sin(sum(v*k for v, k in zip(a, (127.1, 311.7, 74.7, 19.3)))) * 43758.5453) % 1.0
CEU_H = 620
def ceu():
    im = degrade(320, CEU_H, [(0, '#07061a'), (110, '#12103a'), (250, '#33256a'), (350, '#74407f'), (430, '#c4627c'), (490, '#f39a6a'), (540, '#ffd28c'), (CEU_H, '#ffe6b0')], 90); a = np.concatenate([im, np.full((CEU_H, 320, 1), 255, np.uint8)], 2)
    for i in range(210):
        x, y = int(rnd(i, 1)*320), int(rnd(i, 2)**1.5*360); q = rnd(i, 3); c = hx('#ffffff' if q < 0.2 else '#b8b0f0' if q < 0.6 else '#6a62b0'); f = max(0, 1 - y/330.0)
        if f <= 0.05: continue
        a[y, x, :3] = [int(p + (r-p)*f) for p, r in zip(a[y, x, :3], c)]
        if q < 0.045:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= x+dx < 320 and 0 <= y+dy < CEU_H: a[y+dy, x+dx, :3] = hx('#7a72c0')
    I = Image.fromarray(a); d = ImageDraw.Draw(I, 'RGBA')
    for i in range(16):                                         # nuvens altas e finas
        x, y, w = rnd(i, 5)*360-40, 210 + rnd(i, 6)*280, 50 + rnd(i, 7)*110
        for j in range(3): d.rectangle((x + j*w*0.14, y + j*2, x + w - j*w*0.2, y + 1 + j*2), fill=((168, 120, 200) if y < 330 else (255, 178, 160)) + (26 + 16*j,))
    I.convert('RGB').save(f'{ROOT}/art/bg/queda_ceu.png'); return I
def torre():                                                  # 150 x 640; o topo inacabado, sem ninguém
    W, H = 150, 640; im = np.zeros((H, W, 4), np.uint8); base = [(0, '#3a2c66'), (200, '#553a72'), (380, '#8a4e74'), (520, '#c4706c'), (H, '#e09a78')]; Cc = np.array([hx(c) for _, c in base], float); Yc = [a for a, _ in base]
    for y in range(34, H):
        hw = 33 + 27*((y-34)/(H-34))**1.25; fl = (y-34) % 24; hw2 = hw + (3 if fl < 3 else 0); x0, x1 = int(76-hw2), int(76+hw2)
        for x in range(max(0, x0), min(W, x1)):
            u = (x - 76)/hw2; c = np.array([np.interp(y, Yc, Cc[:, i]) for i in range(3)]); l = 1.16 - 0.62*max(0, (u + 1)/2)**1.1
            if fl < 1: l += 0.22
            elif fl in (3, 4): l -= 0.30
            ramp = (y*0.55 + x*0.42) % 88
            if 0 <= ramp < 2.2 and fl > 4: l += 0.16
            elif 2.2 <= ramp < 5 and fl > 4: l -= 0.14
            if fl > 5 and ((y // 4) % 2 * 4 + x) % 9 == 0 and rnd(x, y//4) < 0.5: l -= 0.08
            b = BAY[y % 4, x % 4]*0.09 - 0.045; im[y, x] = (*np.clip(c*(l + b), 0, 255).astype(int), 255)
        if u is not None and x0 >= 0: im[y, x0, :3] = np.clip(np.array(hx('#ffc09a'))*(0.62 + 0.38*min(1, y/420)), 0, 255)
    for f in range(0, 25):                                      # janelas
        y = 34 + f*24 + 9; hw = 33 + 27*((y-34)/(H-34))**1.25
        for x in range(int(76-hw)+6, int(76+hw)-6, 8):
            q = rnd(x, f, 3)
            if q < 0.62 and y+8 < H: on = q < 0.27; im[y:y+6, x:x+3] = (*hx('#ffd27a' if on else '#231a3e'), 255); im[y-1, x+1] = (*hx('#ffe9b0' if on else '#1a1430'), 255)
    d0 = Image.fromarray(im); d = ImageDraw.Draw(d0)                                                       # topo: paredes pela metade, andaimes e guindaste
    for x in range(44, 109, 5): h = int(3 + rnd(x, 9)*13); d.rectangle((x, 34-h, x+4, 34), fill='#3f3069'); d.line((x, 34-h, x+4, 34-h), fill='#7a64a8')
    for x in (50, 66, 84, 100): d.line((x, 34, x, 8 + int(rnd(x)*8)), fill='#231a3e')
    for y in (14, 22): d.line((50, y, 100, y), fill='#231a3e')
    d.line((66, 22, 84, 14), fill='#231a3e'); d.line((92, 34, 92, 2), fill='#231a3e', width=2); d.line((78, 4, 118, 4), fill='#231a3e'); d.line((92, 0, 116, 4), fill='#231a3e'); d.line((114, 4, 114, 16), fill='#4a3a70'); d.rectangle((112, 16, 116, 18), fill='#5a4480')
    d0.save(f'{ROOT}/art/bg/queda_torre.png'); return d0
def nuvens():                                                 # mar de nuvens, 480 x 150, três fundos de luz
    W, H = 480, 150; I = Image.new('RGBA', (W, H)); d = ImageDraw.Draw(I)
    for l, (y0, c, hi) in enumerate(((26, '#e08a86', '#ffd9b0'), (54, '#b0648a', '#f6a890'), (86, '#74477e', '#c87a90'))):
        P = []
        for i in range(26): x = i*20 + rnd(i, l)*14 - 14; r = 13 + rnd(i, l, 2)*15; P.append((x, y0 + 14 + rnd(i, l, 4)*7, r))
        for x, y, r in P: d.ellipse((x-r, y-r*0.72, x+r, y+r*0.72), fill=hi)
        for x, y, r in P: d.ellipse((x-r+1.5, y-r*0.72+3, x+r+2.5, y+r*0.72+6), fill=c)
        d.rectangle((0, y0+22, W, H), fill=c)
    I.save(f'{ROOT}/art/bg/queda_nuvens.png'); return I
def mini():                                                   # Dag bem longe, 4 quadros de 22x22
    P = {'h': '#54303a', 'H': '#855048', 's': '#f0b98d', 'b': '#2f68b8', 'B': '#5fa0e6', 'p': '#54426e', 'o': '#94553a', 'y': '#ffc850', 'Y': '#fff0b0', 'l': '#ffe08a', 'w': '#ffffff'}
    Q = [["......y.l......", "......y.w......", ".....yy.s...o..", "..h.hy.s..p.o..", ".hhHhybs.pp.p..", ".hhsSbBbpp.p...".replace('S', 's'), "..hssbBbbp.....", "...ssbbb......."], [".......yl......", "......y.w......", "......y.s....o.", ".h.h.ys..s..pp.", ".hhHhyb.s..pp..", ".hhssbBbbppp...", "..hssbBbbpp....", "....sbbb......."],
         [".....y..l......", "......y.w......", "......ys....o..", "..h.hy.b..p.oo.", ".hhHhybb.pp.p..", ".hhssbBbppp....", "..hssbBbbp.....", "...s.bb........"], ["....y...l......", ".....y..w......", ".....y.s...o...", ".h.h.yb..p.oo..", ".hhHhybs.p.p...", ".hhssbBbppp....", "..hssbbbbp.....", "...ssbb........"]]
    fr = []
    for q in Q:
        T = Tela(22, 22)
        for j, r in enumerate(q):
            for i, c in enumerate(r):
                if c in P: T.dot(3+i, 7+j, P[c])
        fr.append(T.done())
    Image.fromarray(np.concatenate(fr, 1)).save(f'{OUT}/dag_mini.png')
def cidade():                                                 # telhados de Sinar em contraluz, 320 x 96
    W, H = 320, 96; T = Tela(W, H); d_ = lambda pts, c: T.rgb.__setitem__(T.mask(lambda d: poly(d, pts)).reshape(H, K, W, K).mean((1, 3)) > 0.5, hx(c)); a = np.zeros((H, W), bool)
    def bloco(pts, c, rim):
        m = T.mask(lambda d: poly(d, pts)).reshape(H, K, W, K).mean((1, 3)) > 0.5; T.rgb[m] = hx(c); up = m.copy(); up[1:] &= ~m[:-1]; T.rgb[up] = hx(rim); a[m] = True
    for x, w, h, k in ((-6, 44, 50, 0), (32, 30, 34, 1), (70, 52, 58, 2), (128, 26, 30, 0), (150, 48, 42, 1), (204, 34, 62, 2), (232, 46, 38, 0), (282, 46, 54, 1)):
        y = H - h; brk = [(x, y + 6), (x + w*0.18, y), (x + w*0.42, y), (x + w*0.5, y + 7 + 4*k), (x + w*0.66, y + 4), (x + w*0.8, y - 3 if k == 2 else y + 5), (x + w, y + 2), (x + w, H), (x, H)]; bloco(brk, ('#2c1f3a', '#261a33', '#32233f')[k], '#a8646a')
        for j in range(int(w//13)):
            wx, wy = int(x + 6 + j*13), int(y + 16 + (j % 2)*3)
            if 0 <= wx < W-5 and wy + 8 < H: T.rgb[wy:wy+7, wx:wx+4] = hx('#ffcf7a' if rnd(x, j) < 0.3 else '#160f20')
    for x0, x1, y in ((66, 128, 44), (198, 246, 40)):                                                            # varais
        for i in range(x0, x1): yy = int(y + 5*math.sin(math.pi*(i-x0)/(x1-x0))); T.rgb[yy, i] = hx('#160f20'); a[yy, i] = True
        for q in range(x0+8, x1-8, 12): yy = int(y + 5*math.sin(math.pi*(q-x0)/(x1-x0))); T.rgb[yy+1:yy+8, q:q+6] = hx('#4a2c4a'); a[yy+1:yy+8, q:q+6] = True
    bloco([(0, H-9), (320, H-13), (320, H), (0, H)], '#1a1226', '#5a3a50'); o = np.zeros((H, W, 4), np.uint8); o[..., :3] = T.rgb; o[a, 3] = 255; Image.fromarray(o).save(f'{ROOT}/art/bg/queda_cidade.png')

if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == 'teste':
        fr = [dag(POSE[k], [-6, -4, 0, 2, 0, 0][i], 0.13*i, lanterna='frente' if k == 'abraca' else True, lan_ang=[10, 25, -20, -10, 0, 8][i]).done() for i, k in enumerate(POSE)]
        Z = 3; o = Image.new('RGBA', (FW*3, FH*2), '#4a4070')
        for i, f in enumerate(fr): o.alpha_composite(Image.fromarray(f), (FW*(i % 3), FH*(i//3)))
        o.convert('RGB').resize((FW*3*Z, FH*2*Z), 0).save(sys.argv[2])
    elif len(sys.argv) > 1 and sys.argv[1] == 'fundo': olhos(); ceu(); torre(); nuvens(); mini(); cidade()
    else: print(folha().size); olhos(); ceu(); torre(); nuvens(); mini(); cidade()
