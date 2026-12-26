# BABEL — pinta as salas (camada de tiles) e os fundos em paralaxe. Tudo gerado aqui, nada copiado.
import json, os, sys, zlib, math
import numpy as np
from PIL import Image, ImageDraw
from multiprocessing import Pool
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))
def ramp(*c): return np.array([hx(x) for x in c], np.uint8)
R = {
 'ruin':   ramp('#1a1624','#312838','#53424c','#7c6460','#a98d78','#dcc3a0'),
 'sand':   ramp('#2b1a2e','#4b2b3a','#7a4440','#ab6a4a','#d99a5e','#f7cf8d'),
 'kiln':   ramp('#1c0b16','#3a1420','#62202a','#8e3629','#c25e34','#f2a057'),
 'aqua':   ramp('#0d1a2b','#16303f','#23505a','#3a7b7c','#6cb0a0','#b9e6cb'),
 'wood':   ramp('#1b1428','#352238','#573541','#855046','#b67f52','#e6b97a'),
 'city':   ramp('#10102a','#1c1e48','#2b3474','#41559f','#6d8bc9','#b8cdf0'),
 'split':  ramp('#1c0a24','#3b1440','#64235a','#94406f','#c96f8b','#f5b3b5'),
 'market': ramp('#21121f','#43222a','#6f3a2e','#a05f38','#d0914c','#f5ca80'),
 'garden': ramp('#0f1c2b','#1c3440','#355046','#5f7553','#93a26c','#d0cf98'),
 'dark':   ramp('#07070f','#12121f','#20223a','#353a5c','#5a6390','#98a8d8'),
 'summit': ramp('#4d4064','#7d6788','#ae93a3','#d9c0b3','#f5e4c6','#fffbe6'),
}
# cores do topo dos blocos (escuro, médio, claro, detalhe)
TOP = {
 'ruin': ['#5a4f48','#8a7a68','#c9b48c','#8f9a5a'],
 'sand': ['#8a6a35','#c79a4b','#f3d483','#9fb05a'], 'kiln': ['#4a3a44','#7d6a70','#b7a5a0','#ff8a3d'],
 'aqua': ['#1c5a48','#35906a','#7fd39a','#d6fff0'], 'wood': ['#3f5a3a','#6b8a45','#b3c765','#f0a050'],
 'city': ['#8a5a20','#d99a35','#ffdc7d','#ff7a5a'], 'split': ['#7a2f86','#b95bc0','#f0a0f0','#ffe0ff'],
 'market': ['#7e1f3a','#c93a4a','#ff8a6a','#ffd66b'], 'garden': ['#226040','#46a052','#a4dd62','#ff9ccb'],
 'dark': ['#1c4a5c','#2f8a92','#7fe6d8','#c8fff4'], 'summit': ['#b5873a','#eab84e','#fff0a0','#ffffff'],
}
SPK = {'ruin':('#4a3a44','#c8b8a8','#f0e8dc'),'sand':('#6b4a4a','#e8d2b0','#fff6e0'),'kiln':('#5a2a26','#e2a070','#fff0c8'),'aqua':('#2b5a66','#a9d8d0','#f0fffa'),'wood':('#5a3a3a','#d8bc94','#fff4dc'),
 'city':('#33407a','#b9c6ec','#ffffff'),'split':('#6a2f68','#f0b0d0','#fff0fa'),'market':('#6b3a30','#ecc890','#fff6dc'),'garden':('#6a2f55','#e88ab0','#ffe0ee'),
 'dark':('#2b3560','#93a5e0','#eef4ff'),'summit':('#8f7a98','#efe2ea','#ffffff')}

def noise(h, w, cell, rng):
    gy, gx = h // cell + 2, w // cell + 2
    g = rng.random((gy, gx)); y = np.arange(h) / cell; x = np.arange(w) / cell
    yi, xi = y.astype(int), x.astype(int); fy = (y - yi)[:, None]; fx = (x - xi)[None]
    fy = fy*fy*(3-2*fy); fx = fx*fx*(3-2*fx)
    a = g[yi][:, xi]; b = g[yi][:, xi+1]; c = g[yi+1][:, xi]; d = g[yi+1][:, xi+1]
    return (a*(1-fx)+b*fx)*(1-fy) + (c*(1-fx)+d*fx)*fy

def dist(mask, n):
    """distância aproximada (px) de cada pixel True até o False mais próximo, até n"""
    d = np.zeros(mask.shape, np.int32); cur = mask.copy()
    for i in range(n):
        d += cur
        p = np.pad(cur, 1, constant_values=True)
        nb = p[1:-1,:-2] & p[1:-1,2:] & p[:-2,1:-1] & p[2:,1:-1]
        if i % 2: nb &= p[:-2,:-2] & p[:-2,2:] & p[2:,:-2] & p[2:,2:]
        cur = cur & nb
    return d

def masonry(tile, rng, wood=False):
    """agrupa tiles sólidos em blocos; devolve id do bloco e coordenadas locais por pixel"""
    H, W = tile.shape; bid = np.zeros((H, W), int); info = [None]; n = 1
    sizes = [(5,1),(4,1),(3,1),(2,1),(1,1)] if wood else [(3,2),(2,2),(2,2),(3,1),(2,1),(2,1),(1,2),(1,1)]
    for y in range(H):
        for x in range(W):
            if not tile[y, x] or bid[y, x]: continue
            st = 0 if wood and rng.random() < .5 else rng.integers(0, len(sizes)-2)
            for w, h in sizes[st:] + [(1,1)]:
                if y+h <= H and x+w <= W and tile[y:y+h, x:x+w].all() and not bid[y:y+h, x:x+w].any():
                    bid[y:y+h, x:x+w] = n; info.append((x*8, y*8, w*8, h*8)); n += 1; break
    P = np.kron(bid, np.ones((8,8), int)); I = np.array([(0,0,8,8)] + info[1:])
    yy, xx = np.mgrid[0:H*8, 0:W*8]
    return P, xx - I[P,0], yy - I[P,1], I[P,2], I[P,3]

def put(img, x, y, c, a=255):
    if 0 <= y < img.shape[0] and 0 <= x < img.shape[1]: img[y, x] = (*c, a)

def shade_blocks(tile, th, rng, solid_px, depth_n=26):
    H, W = solid_px.shape; ra = R[th]
    P, lx, ly, bw, bh = masonry(tile, rng, th == 'wood')
    lum = rng.random(P.max()+1)[P]                       # tom de cada bloco
    v = 2.35 + (lum - .5) * 1.0 + (noise(H, W, 6, rng) - .5) * .9
    rx, ry = bw-1-lx, bh-1-ly
    joint = (rx == 0) | (ry == 0)
    corner = ((lx+ly) < 1) | ((rx+ly) < 2) | ((lx+ry) < 2) | ((rx+ry) < 3)
    v = np.where((ly == 0) & ~joint, v+.95, v); v = np.where((lx == 0) & ~joint, v+.45, v)
    v = np.where((ry == 1), v-.55, v); v = np.where((rx == 1), v-.35, v)
    v = np.where(joint | corner, .75, v)
    if th == 'wood':                                     # veios da madeira
        g = noise(H, W*1, 3, rng); v = np.where(((ly == 3) | (ly == 5)) & (np.roll(g, 3, 1) > .45) & ~joint, v-.6, v)
        v = np.where(((lx == 2) | (rx == 2)) & (ly == 3), .5, v)
    # rachaduras e grãos
    v = np.where(rng.random((H, W)) > .985, v-.8, v); v = np.where(rng.random((H, W)) > .985, v+.7, v)
    d = dist(solid_px, depth_n)
    fade = np.clip((d - 5) / 15., 0, 1)                  # interior escurece
    v = v*(1-fade) + (0.55 + (v-2.3)*.22)*fade
    # luz da borda
    up = np.zeros_like(solid_px); up[1:] = ~solid_px[:-1]; up &= solid_px
    lf = np.zeros_like(solid_px); lf[:,1:] = ~solid_px[:,:-1]; lf &= solid_px
    rt = np.zeros_like(solid_px); rt[:,:-1] = ~solid_px[:,1:]; rt &= solid_px
    dn = np.zeros_like(solid_px); dn[:-1] = ~solid_px[1:]; dn &= solid_px
    v = np.where(lf, np.maximum(v, 3.6), v); v = np.where(rt, 1.2, v); v = np.where(dn, .4, v); v = np.where(up, 5, v)
    bay = np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16. - .47
    yy, xx = np.mgrid[0:H, 0:W]
    q = np.clip(np.floor(v + .5 + bay[yy%4, xx%4]*.35), 0, 5).astype(int)
    return ra[q], P, lx, ly, bw, bh, lum, d

PROPS = {  # desenhos próprios em ASCII: o=contorno 1..5=rampa g/G/w = cores do topo
 'pote': ["..oooo..","..o54o..","...oo...","..o43o..",".o5432o.","o543221o","o4GGGG1o","o432221o",".o3221o.","..oooo.."],
 'anfora': ["..ooo..","..o5o..",".oo4oo.","o.o4o.o","oo543oo",".o432o.",".oGGGo.",".o432o.",".o321o.","..o2o..","..ooo.."],
 'tijolos': ["....ooooo...","....o543o...","..ooooooooo.","..o543o432o.","ooooooooooo.","o543o543o32o","oooooooooooo"],
 'caixa': ["ooooooooooo","o555555554o","o4oooooo43o","o45o44o3o3o","o44oooo33o3o"[:11],"o4o44o33o3o","o43ooooo32o","o322222221o","ooooooooooo"],
 'coluna': [".ooooooooo.","o555444332o",".ooooooooo.","..o54332o..","..o54332o..","..o54232o..","..o5o332o..","..o54332o..","..o54332o..","..o54432o..","..o44332o..",".ooooooooo.","o544433321o","ooooooooooo"],
 'colquebrada': ["....oo.....","...o5oo.oo.","..o543oo3o.","..o54332o..","..o54332o..","..o5o332o..",".ooooooooo.","o544433321o","ooooooooooo"],
 'estatua': ["...ooooo...","..oGGGGGo..","..o54432o..","..oo4o4oo..","..o44432o..","..o4o4o2o..",".oo43o32oo.","o5o4o4o2o3o","o4o4o3o2o2o","o4oo333oo2o",".oo54332oo.","..o54332o..","..o5o3o2o..",".ooooooooo.","o544433321o","ooooooooooo"],
 'brasa': [".g.G..g..","..ooooo..",".oGwGGgo.","ooooooooo","o5433321o",".o43321o.","..ooooo.."],
 'cogumelo': ["...ooo...","..oGwGo..",".oGGGGgo.",".ooo4ooo.","...o4o...","...o4o.oo","...o4ooGo","...o4oo4o"],
 'flor': ["..w..","wwGww"[:5],"..w..","..2..",".22..","..2.."],
 'estandarte': ["ooooooooo",".oGGGGGo.",".oGwwwgo.",".oGwGwgo.",".oGwwwgo.",".oGGwGgo.",".oGGwGgo.",".oGGGGgo.",".oGGGGgo.",".oGGGggo.",".oGGoggo.",".oGo.ogo.",".oo...oo."],
 'fardo': ["..ooooooo..",".oGwGGGggo.","oGGwGGGgggo","ooooooooooo","oGGwGGGgggo","oGGwGGGgggo",".ooooooooo."],
 'banca': ["ooooooooooooooo","oGGwwGGwwGGwwgo","oGGwwGGwwGGwwgo","ooo.ooo.ooo.ooo","..o.........o..","..o.........o..","..o.ww..GG..o..","..ooooooooooo..","..o543222211o..","..ooooooooooo.."],
 'lampiao': ["..ooo..",".oGGGo.",".oGwGo.",".oGGGo.","..ooo..","...o...","...o...","...o...","...o...","...o...","..ooo.."],
}
FLOORP = {'ruin':['pote','tijolos','colquebrada','caixa','pote','tijolos'],'sand':['pote','anfora','colquebrada','tijolos','coluna','estatua'],'kiln':['brasa','tijolos','brasa','pote','tijolos'],'aqua':['anfora','coluna','colquebrada','pote','estatua'],
 'wood':['caixa','tijolos','caixa','pote','lampiao'],'city':['lampiao','estatua','pote','coluna','caixa'],'split':['colquebrada','coluna','estatua','colquebrada'],
 'market':['banca','fardo','caixa','anfora','banca','pote'],'garden':['anfora','coluna','estatua','colquebrada','pote'],'dark':['cogumelo','colquebrada','cogumelo','estatua','cogumelo'],'summit':['coluna','estatua','tijolos','coluna','colquebrada']}

def blit(img, rows, x, y, th, dim=1.0, flip=False, only_empty=None):
    ra = R[th]; tp = [np.array(hx(c)) for c in TOP[th]]
    for j, r in enumerate(rows):
        if flip: r = r[::-1]
        for i, ch in enumerate(r):
            if ch == '.': continue
            c = {'o': ra[0], 'g': tp[0], 'G': tp[1], 'w': tp[2]}.get(ch)
            if c is None: c = ra[min(5, int(ch))]
            c = tuple(int(a*dim + b*(1-dim)) for a, b in zip(c, ra[1]))
            Y, X = y+j, x+i
            if 0 <= Y < img.shape[0] and 0 <= X < img.shape[1] and (only_empty is None or not only_empty[Y, X]): img[Y, X] = (*c, 255)

def spikes(img, ch, x, y, th, rng):
    d, m, l = [hx(c) for c in SPK[th]]
    for k in range(2):
        hgt = 6 + int(rng.integers(0, 2)); 
        for j in range(hgt):
            half = [0,0,1,1,1,2,2,2][j]
            for i in range(-half, half+1 if half < 2 else 2):
                c = l if i <= -half and j > 0 else (d if i >= half and half else m)
                if j == 0: c = l
                a, b = 2+k*4+i, 8-hgt+j
                X, Y = {'^': (a, b), 'v': (a, 7-b), '<': (b, a), '>': (7-b, a)}[ch]
                put(img, x+X, y+Y, c)

# ladrilho vitrificado: o azul do mural, liso; nele a mão não agarra. Igual em todos os andares, para se reconhecer de longe
GLZ = ramp('#0c1a3a','#16306a','#1f4a96','#2f6cc4','#6fb0f4','#e8f6ff')
def glaze(img, gz, solid, d):
    H, W = solid.shape; yy, xx = np.mgrid[0:H, 0:W]; px = np.kron(gz, np.ones((8, 8), bool)); lx, ly = xx % 8, yy % 8; ty, tx = yy//8, xx//8
    tom = ((tx*7 + ty*13) % 5 == 0)*.55 - ((tx*5 + ty*3) % 7 == 0)*.45; v = 2.45 + tom
    v = np.where((lx == 7) | (ly == 7), .9, v); v = np.where(((ly == 0) & (lx < 7)) | ((lx == 0) & (ly < 7)), v + .8, v)
    v = np.where(((lx + ly == 5) & (lx > 1) & (ly > 0)) , v + 1.0, v); v = np.where((lx == 2) & (ly == 2), 5, v)              # reflexo atravessado
    v = np.where((lx == 5) & (ly == 5), v - .5, v); f = np.clip((d - 9)/12., 0, 1); v = v*(1-f) + (.9 + (v-2.4)*.3)*f
    up = np.zeros_like(solid); up[1:] = ~solid[:-1]; dn = np.zeros_like(solid); dn[:-1] = ~solid[1:]; lf = np.zeros_like(solid); lf[:, 1:] = ~solid[:, :-1]; rt = np.zeros_like(solid); rt[:, :-1] = ~solid[:, 1:]
    img[px, :3] = GLZ[np.clip(np.floor(v + .5), 0, 5).astype(int)][px]; img[px, 3] = 255
    for e, a, b in ((lf, '#ffdf8a', '#e2a142'), (rt, '#c98a3a', '#9a6430'), (up, '#fff0b8', '#ffcf6a'), (dn, '#8a5a30', '#6a4228')):                      # friso de ouro na beirada
        q = e & px; img[q, :3] = np.where((((xx + yy) % 8) < 6)[..., None], hx(a), hx(b))[q]

def topping(img, solid, tile, th, rng, spk, gz):
    """musgo, areia, grama, cinza, flores… no topo dos blocos; franjas embaixo"""
    H, W = solid.shape; g, m, l, x4 = [hx(c) for c in TOP[th]]; ra = R[th]
    nz = noise(1, W, 5, rng)[0]; TH, TW = tile.shape
    for x in range(W):
        col = solid[:, x]; tops = np.where(col[1:] & ~col[:-1])[0] + 1; bots = np.where(col[:-1] & ~col[1:])[0]
        for y in tops:
            ty, tx = y//8, x//8
            if (ty > 0 and spk[ty-1, tx]) or gz[ty, tx]: continue
            dp = 1 + int(nz[x]*3.6) + (rng.random() < .25)
            if th in ('city', 'summit'):                          # friso de ouro e azulejo
                put(img, x, y, l if x % 8 != 7 else m); put(img, x, y+1, m if x%4 else g); put(img, x, y+2, g)
                if y+4 < H and solid[y+4, x]:
                    z = x % 8; blue = hx('#2f6fd0') if th == 'summit' else hx('#17a0a8')
                    if z in (2,3,4): put(img, x, y+4 + (z != 3), blue)
                    if z == 3: put(img, x, y+3, blue); put(img, x, y+5, blue); put(img, x, y+4, l)
                continue
            for k in range(dp):
                if y+k >= H or not solid[y+k, x]: break
                put(img, x, y+k, l if k == 0 else (m if k < dp-1 else g))
            if y+dp < H and solid[y+dp, x]: put(img, x, y+dp, ra[1])
            r = rng.random()
            if th in ('garden', 'wood', 'aqua', 'sand', 'split', 'dark', 'ruin'):
                p, hm = {'garden': (.62, 5), 'wood': (.22, 3), 'aqua': (.3, 2), 'sand': (.16, 4), 'ruin': (.2, 4), 'split': (.12, 5), 'dark': (.14, 4)}[th]
                if r < p:
                    hh = 1 + int(rng.random()*hm); 
                    for k in range(1, hh+1): put(img, x, y-k, m if k < hh else l)
                    if th in ('garden', 'split', 'dark') and rng.random() < .16 and hh > 2:
                        for a, b in ((0,0),(1,0),(-1,0),(0,1),(0,-1)): put(img, x+a, y-hh-1+b, x4 if (a or b) else (255, 240, 170))
            if th == 'kiln' and r < .07: put(img, x, y+1, x4); put(img, x, y+2, hx('#c23a1c'))
        for y in bots:
            ty, tx = y//8, x//8
            if (ty+1 < TH and spk[min(TH-1, ty+1), tx]) or gz[ty, tx]: continue
            r = rng.random()
            if th in ('garden', 'aqua', 'wood', 'split') and r < {'garden': .3, 'aqua': .16, 'wood': .1, 'split': .08}[th]:
                L = 3 + int(rng.random()**2 * (26 if th == 'garden' else 14)); xx = x
                for k in range(1, L):
                    if y+k >= H or solid[y+k, min(W-1, xx)]: break
                    put(img, xx, y+k, m if k % 3 else l) if k < L-1 else put(img, xx, y+k, l)
                    if th == 'garden' and k % 4 == 2: put(img, xx + (1 if k % 8 == 2 else -1), y+k, g)
                    if rng.random() < .12: xx += int(rng.integers(-1, 2))
                if th == 'garden' and L > 12 and rng.random() < .5: put(img, xx, y+L-1, x4); put(img, xx+1, y+L-1, x4)
            elif r < .05: put(img, x, y+1, ra[1])
    # borda irregular
    ys, xs = np.where(solid)

def wallback(tile, back, th, rng, solid):
    """parede de fundo: tijolos escuros com janelas e arcos, desbotando nas beiradas"""
    H, W = solid.shape; ra = R[th].astype(float)
    near = ~solid; d = np.where(solid, 0, dist(near, 30))
    n = noise(H, W, 9, rng)*.6 + noise(H, W, 4, rng)*.4
    halo = (~solid) & (d < 3 + n*20 - 4)
    bk = np.kron(back, np.ones((8,8), bool)) & ~solid
    db = dist(np.kron(back | tile, np.ones((8,8), bool)), 8)
    bk &= db > n*5
    area = halo | bk
    yy, xx = np.mgrid[0:H, 0:W]; row = yy//6; off = (row % 2)*6
    lx, ly = (xx+off) % 12, yy % 6; idx = ((xx+off)//12*7919 + row*104729) % 997 / 997.
    v = 1.35 + (idx-.5)*.5 + (n-.5)*.6; v = np.where((lx == 0) | (ly == 5), .7, v); v = np.where((ly == 0) & (lx > 0), v+.35, v)
    v -= np.clip((6-d)/6., 0, 1)*.55
    q = np.clip(np.floor(v+.5), 0, 5).astype(int)
    col = ra[q]*.62 + ra[0]*.38
    return area, col


def deco(img, q, solid):
    """casas, poço, templo, torre… pintados atrás de tudo; [tipo, coluna, linha do chão, largura, altura] em blocos"""
    k, tx, ty, w, h = q[:5]; ra = R['ruin']; rng = np.random.default_rng(tx*131+len(k)*7+w); H, W = solid.shape
    X, Y1 = tx*8, (ty+1)*8; w *= 8; h *= 8; Y0 = Y1-h; c = lambda i: tuple(int(v) for v in ra[i]); mix = lambda a, b, t: tuple(int(p+(o-p)*t) for p, o in zip(a, b))
    def P(x, y, col): put(img, x, y, col) if 0 <= y < H and 0 <= x < W and not solid[y, x] else None
    def box(x, y, ww, hh, f):
        for j in range(y, y+hh):
            for i in range(x, x+ww): P(i, j, f(i, j) if callable(f) else f)
    tone = float(rng.random())*.25; plaster = [mix(c(2), hx(['#6a5a64','#7a5a50','#5a5a6a'][int(rng.integers(0, 3))]), .5), mix(c(3), hx(['#8a7684','#9a7460','#74768a'][int(rng.integers(0, 3))]), .5)]
    nz = noise(H, W, 7, rng) if k in ('casa','templo','torre','muro') else None
    def wall(x, y):
        v = nz[y, x] if 0 <= y < H and 0 <= x < W else .5; e = min(x-X, X+w-1-x)
        if v > .66: row = (y-Y0)//5; b = (x + (row % 2)*4) % 9 == 0 or (y-Y0) % 5 == 4; return c(1) if b else c(2)     # reboco caído mostra tijolo
        col = plaster[1] if (v < .52) else mix(plaster[0], plaster[1], .5); col = mix(col, c(0), max(0, (.22 if e > w*.6 else 0)+tone)); return mix(col, c(0), .35) if x > X+w-7 else (mix(col, c(5), .3) if x == X else col)
    if k == 'casa':
        broken = rng.random() < .45; cut = [int(3+rng.random()*3) if not broken else int(3+max(0, (i-w*.55))*.45+rng.random()*4) for i in range(w)]
        for i in range(w):
            for j in range(Y0+cut[i], Y1): P(X+i, j, wall(X+i, j))
            P(X+i, Y0+cut[i], c(4)) ; P(X+i, Y0+cut[i]+1, c(3))
        for x in range(X+4, X+w-3, 9): box(x, Y0+13, 3, 2, c(1)); P(x, Y0+13, c(4))                                    # pontas de viga
        dx = X+int(w*(.2 if rng.random() < .5 else .62)); box(dx-1, Y1-22, 14, 22, c(1)); box(dx, Y1-21, 12, 21, mix(c(0), (0,0,0), .25)); box(dx-2, Y1-24, 16, 2, c(4))
        if rng.random() < .7: cc = hx(['#8a3a44','#3f5f7a','#7a6a3a'][int(rng.integers(0, 3))]); box(dx, Y1-21, 5, 17, lambda i, j: mix(cc, (0,0,0), .3 if (i-dx) % 3 == 2 else 0)); box(dx, Y1-21, 12, 2, mix(cc, (255,255,255), .15))
        for wx, wy in ((X+int(w*.14), Y0+20), (X+int(w*.44), Y0+20), (X+int(w*.74), Y0+20), (X+int(w*.44), Y0+42)):
            if wy+12 > Y1-6 or abs(wx-dx) < 13 and wy > Y1-38 or cut[min(w-1, wx-X)] > 14: continue
            lit = rng.random() < .4; box(wx-1, wy-1, 10, 12, c(1)); box(wx, wy, 8, 10, (lambda i, j: mix(hx('#ffbf5a'), hx('#d9702e'), (j-wy)/12)) if lit else mix(c(0), (0,0,0), .2)); box(wx+3, wy, 1, 10, c(1)); box(wx, wy+5, 8, 1, c(1)); box(wx-2, wy+11, 12, 1, c(4))
        if rng.random() < .8:                                                                                       # fuligem do incêndio
            sx = X+int(rng.random()*w*.7); 
            for j in range(int(14+rng.random()*16)):
                for i in range(12):
                    y = Y0+18-j; x = sx+i+int(math.sin(j*.4)*2)
                    if abs(i-6) < 6-j*.2 and 0 <= y < H and 0 <= x < W and img[y, x, 3] and not solid[y, x] and rng.random() < .7: img[y, x, :3] = (img[y, x, :3]*.62).astype(np.uint8)
    elif k == 'muro':
        cut = [int(6*abs(math.sin(i*.13))+rng.random()*3) for i in range(w)]
        for i in range(w):
            for j in range(Y0+cut[i], Y1): row = (j-Y0)//6; P(X+i, j, c(1) if (j-Y0) % 6 == 5 or (i+(row % 2)*6) % 12 == 0 else mix(c(3), c(2), (row*7+i//12*3) % 5/5))
            P(X+i, Y0+cut[i], c(5))
        for _ in range(16): x, y = X+3+int(rng.random()*(w-10)), Y0+12+int(rng.random()*(h-16)); box(x, y, int(2+rng.random()*6), 1, c(5))
    elif k == 'poco':
        box(X+3, Y1-14, w-6, 14, lambda i, j: c(1) if (j-Y1) % 5 == 0 or (i+((Y1-j)//5 % 2)*4) % 8 == 0 else c(3) if i < X+w-14 else c(2)); box(X+1, Y1-17, w-2, 4, lambda i, j: c(5) if j == Y1-17 else c(4)); box(X+4, Y0+4, 3, h-18, c(2)); box(X+w-7, Y0+4, 3, h-18, c(2)); box(X, Y0+1, w, 4, lambda i, j: c(4) if j == Y0+1 else hx('#8a4a40'))      # a corda e o balde se mexem: scripts/cidade.gd
    elif k == 'mesa':
        box(X, Y1-12, w, 3, lambda i, j: hx('#e8dcc4') if j < Y1-10 else hx('#a89880')); [box(X+i, Y1-9, 2, 9, hx('#5a3a2a')) for i in (3, w//2, w-5)]
        for i in range(7): x = X+3+i*(w-8)//6; box(x-2, Y1-13, 6, 1, hx('#f6efe0')); box(x-1, Y1-12, 4, 1, hx('#b0a490'))
        for i in range(4): box(X+4+i*(w//4), Y1-6, 8, 2, hx('#7a5030')); box(X+5+i*(w//4), Y1-4, 1, 4, hx('#5a3a2a')); box(X+10+i*(w//4), Y1-4, 1, 4, hx('#5a3a2a'))
    elif k == 'banca':
        for i in range(w):
            s = int(3*math.sin(i/w*3.14)); cc = hx('#d8434a') if (i//7) % 2 else hx('#f6e6bc'); [P(X+i, Y0+4-s+j, mix(cc, (0,0,0), .3 if j > 8 else 0)) for j in range(11 if i % 7 else 9)]
        box(X+2, Y0+12, 2, h-12, hx('#5a3a2a')); box(X+w-4, Y0+12, 2, h-12, hx('#5a3a2a')); box(X, Y1-16, w, 3, hx('#b07a4a')); box(X+2, Y1-13, w-4, 13, lambda i, j: hx('#6b3f2a') if i % 8 else hx('#43241e'))
        for i, cc in enumerate(('#ffc850','#c8d0e0','#d8434a','#8fd0c0','#ffc850','#e0d0b0','#a86ad0')): x = X+4+i*8; box(x, Y1-20-(i % 3), 4, 4+(i % 3), hx(cc)); P(x, Y1-20-(i % 3), (255,255,255)); (i % 2) and box(x+1, Y0+13, 1, 6, hx('#8a7a68')); (i % 2) and box(x, Y0+19, 3, 4, hx(cc))
    elif k == 'lamp':
        cx = X+4; box(cx-1, Y0+10, 2, h-10, c(1)); box(cx-3, Y1-3, 6, 3, c(2)); box(cx-4, Y0+1, 8, 10, c(0)); box(cx-3, Y0+3, 6, 6, hx('#3a3448')); box(cx-3, Y0, 6, 1, c(4))
    elif k == 'varal':                                            # [varal, coluna, telhado da esquerda, largura, altura da estaca, telhado da direita, altura da estaca]: as linhas são as dos telhados
        (ya, yb), x2 = [(ln-n)*8+2 for ln, n in ((ty, q[4]), (q[5], q[6]))], X+w
        corda = lambda i: int(ya+(yb-ya)*i/w+10*math.sin(i/w*3.14))
        for px, topo, pe in ((X, ya, ty*8), (x2, yb, q[5]*8)):
            box(px-2, topo-3, 5, 2, c(0)); box(px-1, topo-2, 3, pe-topo+2, lambda i, j: hx('#8a6248') if i == px else c(0)); box(px-1, topo-3, 3, 1, c(4)); box(px-3, pe-3, 7, 3, lambda i, j: c(2) if j == pe-3 else c(0))
        for i in range(w+1): P(X+i, corda(i), c(4))
        for px, topo in ((X, ya), (x2, yb)): box(px-1, topo-1, 3, 3, c(5)); P(px, topo+2, c(4))                      # o nó
        for n in range(8, w-12, 15):
            cc = hx(['#8a5a6a','#c9b48c','#5a7a8a','#a5604a'][int(rng.integers(0, 4))]); y = corda(n+4); L = int(8+rng.random()*6); box(X+n, y+1, 8, L, lambda i, j: mix(cc, (0,0,0), .25 if (i-X-n) % 4 == 3 else 0))
    elif k == 'arvore':
        cx = X+w//2; st = [(cx, Y1, -1.57, h*.42, 4)]
        while st:
            x, y, a, L, t = st.pop()
            for i in range(int(L)): x += math.cos(a); y += math.sin(a); a += (rng.random()-.5)*.12; box(int(x-t/2), int(y), max(1, int(t)), 1, lambda i, j: c(1) if i > x else c(2))
            if t > 1: [st.append((x, y, a+s*(.35+rng.random()*.5), L*.7, t-1)) for s in (-1, 1)]
    elif k == 'cratera':
        cx = X+w//2
        for a in np.arange(-2.9, -.2, .3): L = 20+rng.random()*26; [P(int(cx+math.cos(a)*(18+t)), int(Y1-4+math.sin(a)*(10+t*.6)), c(3)) for t in range(int(L)) if rng.random() < .6]
    elif k == 'sineiro':
        box(X+2, Y0+4, 4, h-4, lambda i, j: c(4) if i == X+2 else c(2)); box(X+w-6, Y0+4, 4, h-4, lambda i, j: c(3) if i == X+w-6 else c(1)); box(X-2, Y0, w+4, 5, lambda i, j: c(5) if j == Y0 else c(3)); [box(X+4, Y0+y, w-8, 2, c(2)) for y in (40, 64)]
        # o sino e a corda se mexem: quem desenha é scripts/cidade.gd
    elif k == 'templo':
        box(X+10, Y0+22, w-20, h-22, lambda i, j: mix(c(1), c(0), .35+.3*((j//10+i//22) % 2)))
        for i in range(w): t = abs(i-w/2)/(w/2); y = int(Y0+4+t*16); [P(X+i, j, c(4) if j == y else c(2) if j < y+3 else mix(c(3), c(2), .5)) for j in range(y, Y0+22)]
        box(X-3, Y0+20, w+6, 7, lambda i, j: c(5) if j == Y0+20 else (c(1) if j == Y0+26 else (c(4) if (i//6) % 2 and Y0+21 < j < Y0+25 else c(3))))
        ey = Y0+13; ex = X+w//2                                                                     # nicho vazio onde haveria um rosto
        for a in range(-9, 10):
            for b in range(-6, 7):
                if (a/9)**2+(b/6)**2 < 1: P(ex+a, ey+b, c(0) if (a/7)**2+(b/4)**2 < 1 else c(5))
        n = 7
        for i in range(n):
            x = X+6+i*(w-22)//(n-1); top = Y0+27 if i not in (1, 5) else Y0+27+int(rng.integers(26, 50))
            box(x, top, 11, Y1-top, lambda a, b: c([4,3,4,3,3,2,3,2,2,1,1][a-x])); box(x-2, Y1-14, 15, 5, lambda a, b: c(4) if b == Y1-14 else c(2)); (top == Y0+27) and box(x-2, top, 15, 5, lambda a, b: c(5) if b == top else c(3))
        ax = X+w//2; box(ax-13, Y1-28, 26, 14, lambda i, j: c(5) if j == Y1-28 else c(3)); [box(ax-10+i*5, Y1-30-(i % 3), 2, 3+(i % 3), hx('#efe6d0')) for i in range(5)]
    elif k == 'torre':
        for j in range(0, Y1):
            for i in range(X+int((Y1-j)*.06), X+w):
                row = j//10; b = j % 10 == 9 or (i+(row % 2)*9) % 18 == 0; v = ((i//18)*37+row*91) % 7/7; P(i, j, c(0) if b else mix(mix(c(2), hx('#7a4440'), .45), c(1), v*.7)); (j % 10 == 0 and not b) and P(i, j, mix(c(3), hx('#ab6a4a'), .4))
        dx = X+8*8+20
        for j in range(Y1-54, Y1):
            for i in range(X+20, X+74):
                r = math.hypot(i-(X+47), max(0, (Y1-30)-j)); (r < 24) and P(i, j, (10, 6, 14)); (24 <= r < 27) and P(i, j, c(5) if (i+j) % 9 else c(1))
        for i in range(6): box(X+22+i*4, Y1-2-i*3, 50-i*8, 3, mix(c(1), c(0), i*.14))

def paint(job):
    th, r = job; m = r['map']; TH, TW = len(m), len(m[0])
    rng = np.random.default_rng(zlib.crc32(r['id'].encode()))
    ch = np.array([list(l) for l in m]); gz = ch == 'p'; tile = (ch == '#') | gz; back = ch == 'b'
    spk = np.isin(ch, list('^v<>'))
    H, W = TH*8, TW*8; solid = np.kron(tile, np.ones((8,8), bool))
    out = np.zeros((H, W, 4), np.uint8)
    area, col = wallback(tile, back, th, rng, solid)
    if th == 'ruin': area &= False
    out[area] = np.concatenate([col, np.full((H, W, 1), 255.)], 2)[area].astype(np.uint8)
    # nichos e janelas nas paredes marcadas
    ra = R[th]; gl = [hx(c) for c in TOP[th]]
    seen = np.zeros_like(back)
    for y in range(1, TH-3):
        for x in range(1, TW-3):
            if back[y:y+4, x:x+3].all() and not seen[max(0,y-3):y+6, max(0,x-3):x+5].any() and rng.random() < .3:
                seen[y:y+4, x:x+3] = True; X, Y = x*8+5, y*8+3; lit = th in ('city','market','summit','kiln','wood') and rng.random() < .65
                for j in range(24):
                    for i in range(14):
                        dx, dy = i-6.5, j-7; ins = (j >= 7 and True) or dx*dx+dy*dy < 49
                        if not ins: continue
                        e = i in (0, 13) or j == 23 or (j < 7 and dx*dx+dy*dy > 34)
                        c = tuple(ra[2]) if e else (tuple(int(a*.55+b*.45) for a, b in zip(gl[2] if (j+i) % 5 else gl[1], ra[1])) if lit else tuple((ra[0]*.8).astype(int)))
                        if lit and not e and (i == 6 or i == 7 or j == 13): c = tuple(ra[1])
                        put(out, X+i, Y+j, c)
    if th == 'ruin':                                         # escoras das coberturas
        for y in range(TH):
            for x in range(TW):
                if ch[y, x] == '=' and ((x == 0 or ch[y, x-1] != '=') or (x == TW-1 or ch[y, x+1] != '=')):
                    X = x*8+(2 if x == 0 or ch[y, x-1] != '=' else 4)
                    for Y in range(y*8+3, H):
                        if solid[Y, X]: break
                        put(out, X, Y, tuple(R[th][3])); put(out, X+1, Y, tuple(R[th][1]))
    for q in r.get('deco', []): deco(out, q, solid)
    # objetos de cenário
    fl = [(x, y) for y in range(2, TH) for x in range(1, TW-2) if tile[y, x] and not gz[y, x] and tile[y, min(TW-1, x+1)] and not tile[y-1, x] and not tile[y-1, x+1] and not tile[y-2, x] and not spk[y-1, x] and not spk[y-1, x+1] and ch[y-1, x] in '.b' and ch[y-1, x+1] in '.b']
    rng.shuffle(fl); used = []
    for x, y in fl:
        if any(abs(x-a) < 5 and abs(y-b) < 4 for a, b in used) or rng.random() < (.75 if th == 'ruin' else .35): continue
        rows = PROPS[FLOORP[th][int(rng.integers(0, len(FLOORP[th])))]]; w = max(map(len, rows)); used.append((x, y))
        if not all(tile[y, min(TW-1, x+k)] for k in range((w+7)//8)): continue
        blit(out, rows, x*8 + int(rng.integers(0, 5)), y*8 - len(rows) + (1 if th in ('garden','sand') else 0), th, .62, rng.random() < .5, solid)
    cl = [(x, y) for y in range(1, TH-3) for x in range(1, TW-2) if tile[y, x] and tile[y, x+1] and not tile[y+1:y+4, x:x+2].any() and not spk[y+1:y+3, x:x+2].any()]
    rng.shuffle(cl); used = []
    for x, y in cl:
        if any(abs(x-a) < 6 and abs(y-b) < 4 for a, b in used) or rng.random() < .55: continue
        used.append((x, y)); X, Y = x*8+3, y*8+8
        if th in ('city','market','summit','sand') and rng.random() < .6: blit(out, PROPS['estandarte'], X, Y, th, .75, False, solid)
        else:                                                     # corrente com lamparina
            L = int(rng.integers(8, 26))
            for k in range(L):
                if Y+k < H and not solid[Y+k, X]: put(out, X + (k//2) % 2 * 0, Y+k, ra[2] if k % 3 else ra[1])
            if Y+L+6 < H and not solid[Y+L:Y+L+6, X-2:X+3].any(): blit(out, [".ooo.","oGwGo","oGGgo",".ooo."], X-2, Y+L, th, .85, False, solid)
    # blocos
    rgb, *_, dep = shade_blocks(tile, th, rng, solid)
    out[solid] = np.concatenate([rgb, np.full((H, W, 1), 255, np.uint8)], 2)[solid]
    topping(out, solid, tile, th, rng, spk, gz); glaze(out, gz, solid, dep)
    # cantos roídos
    for y in range(TH):
        for x in range(TW):
            if tile[y, x] and not gz[y, x]:
                o = lambda a, b: 0 <= y+b < TH and 0 <= x+a < TW and not tile[y+b, x+a]
                for a, b, px, py in ((-1,-1,0,0),(1,-1,7,0),(-1,1,0,7),(1,1,7,7)):
                    if o(a, 0) and o(0, b): out[y*8+py, x*8+px] = 0
            c = ch[y, x]
            if c in '^v<>': spikes(out, c, x*8, y*8, th, rng)
            elif c == '=':
                g, mm, l, x4 = [hx(q) for q in TOP[th]]; L = x == 0 or ch[y, x-1] != '='; Rr = x == TW-1 or ch[y, x+1] != '='
                X, Y = x*8, y*8; cloth = th in ('market','city','split','summit'); roof = th == 'ruin'
                for i in range(8):
                    if roof:
                        put(out, X+i, Y, ra[5] if (i+x*3) % 4 else ra[4]); put(out, X+i, Y+1, hx('#a5604a')); put(out, X+i, Y+2, hx('#8a4a40') if i % 4 else ra[1]); put(out, X+i, Y+3, hx('#6a3638')); put(out, X+i, Y+4, ra[0]); (i % 4 == 1) and put(out, X+i, Y+5, ra[1])
                    elif cloth:
                        cc = [mm, l, hx('#3f9fd0')][(x//2) % 3] if th == 'market' else mm
                        put(out, X+i, Y, l); put(out, X+i, Y+1, cc); put(out, X+i, Y+2, cc)
                        dd = tuple(int(q*.6) for q in cc)
                        put(out, X+i, Y+3, dd)
                        if i % 4 < 3: put(out, X+i, Y+4, dd)
                        if i % 4 == 1: put(out, X+i, Y+5, l)
                    else:
                        put(out, X+i, Y, ra[5]); put(out, X+i, Y+1, ra[4]); put(out, X+i, Y+2, ra[3]); put(out, X+i, Y+3, ra[1])
                if L or Rr:
                    e = X if L else X+7
                    for k in range(6): put(out, e, Y+k, ra[4] if k < 4 else ra[2])
    Image.fromarray(out).save(f'{ROOT}/art/rooms/{r["id"]}.png')
    return r['id']

# ------------------------------------------------------------------ fundos
BW, BH = 480, 232
SKY = {
 'ruin': ['#2a2440','#4a3a58','#7a5464','#b07a6a','#dba67c','#f0cf9c'],
 'sand': ['#3a2350','#7b3b5e','#c9605a','#f29a5c','#ffd08a','#ffe9b8'], 'kiln': ['#12060f','#2a0c18','#571620','#93301f','#d65f28','#ffa347'],
 'aqua': ['#0c1c30','#123a4c','#1f6068','#3f8f88','#7fc2a8','#c8ecc8'], 'wood': ['#1b1736','#35284f','#5f3f68','#9c5f74','#d98f7a','#f7c78c'],
 'city': ['#090a20','#11143a','#1f2358','#3b3579','#6b4d96','#b0709c'], 'split': ['#13051e','#2f0b38','#611a54','#a33668','#e06a78','#ffb38a'],
 'market': ['#16203a','#234058','#3f6a6c','#8f8a5c','#dca452','#ffd98a'], 'garden': ['#143058','#23568a','#3f8fb0','#7cc4bc','#bfe6bc','#f4f6c6'],
 'dark': ['#020207','#04050e','#080a1a','#0d1128','#141b3a','#1d2850'], 'summit': ['#2a5fc0','#4a8fe6','#7fbdf6','#b6defa','#e6f2f2','#fff2cf'],
 'heart': ['#2b1a5a','#5a3a94','#a866b0','#f09aa0','#ffcf9a','#fff6d0']}
def lerp(a, b, t): return tuple(int(x+(y-x)*t) for x, y in zip(a, b))
def sky(th):
    cs = [hx(c) for c in SKY[th]]; im = np.zeros((184, 320, 3), np.uint8)
    bay = np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.
    N = 15
    pal = [lerp(cs[min(4, int(i/N*5))], cs[min(4, int(i/N*5))+1], i/N*5-min(4, int(i/N*5))) for i in range(N+1)]
    for y in range(184):
        for x in range(320):
            v = (y/183.)*N; im[y, x] = pal[min(N, int(v + bay[y%4, x%4]*.9))]
    I = Image.fromarray(im); d = ImageDraw.Draw(I, 'RGBA'); rng = np.random.default_rng(5+len(th))
    if th in ('city','dark','split','wood','kiln','heart'):
        for _ in range(110 if th != 'dark' else 60):
            x, y = int(rng.integers(0, 320)), int(rng.random()**1.6*140); a = int(rng.integers(60, 230)); d.point((x, y), (255, 244, 225, a))
            if a > 205: [d.point((x+i, y+j), (255, 244, 225, 90)) for i, j in ((1,0),(-1,0),(0,1),(0,-1))]
    sun = {'sand': (222, 92, 21, '#fff3c4'), 'market': (90, 104, 15, '#fff0b8'), 'garden': (235, 48, 15, '#fffbe0'), 'summit': (160, 44, 24, '#ffffff'), 'wood': (250, 60, 13, '#ffe3c8'), 'city': (66, 46, 17, '#e9defa'), 'split': (160, 58, 19, '#ffd6c0'), 'heart': (160, 60, 34, '#ffffff')}.get(th)
    if sun:
        x, y, r, c = sun; c = hx(c)
        for k in (3, 2, 1): d.ellipse((x-r-k*9, y-r-k*9, x+r+k*9, y+r+k*9), fill=(*c, 24))
        d.ellipse((x-r, y-r, x+r, y+r), fill=(*c, 255))
        if th in ('city','wood'):
            for a, b, q in ((-6,-4,4),(5,3,3),(-2,7,2)): d.ellipse((x+a-q, y+b-q, x+a+q, y+b+q), fill=(*lerp(c, hx(SKY[th][3]), .22), 255))
    # nuvens em faixas
    if th in ('sand','garden','summit','market','wood','split','heart','ruin'):
        lite = hx(SKY[th][5]); 
        for _ in range(9):
            y = int(rng.integers(20, 150)); x = int(rng.integers(-40, 300)); w = int(rng.integers(40, 130)); a = int(rng.integers(40, 110))
            for k in range(4):
                ww = int(w*(1-k*.2)); d.line((x+(w-ww)//2+int(rng.integers(-6, 6)), y-k, x+(w+ww)//2, y-k), fill=(*lite, a))
    return I.convert('RGBA')

class Layer:
    """camada que emenda na horizontal: tudo é desenhado em x-BW, x e x+BW"""
    def __init__(s, base, seed): s.im = Image.new('RGBA', (BW, BH)); s.d = ImageDraw.Draw(s.im); s.c = base; s.rng = np.random.default_rng(seed)
    def w(s, f):
        for o in (-BW, 0, BW): f(o)
    def rect(s, x, y, w, h, c): (w >= 1 and h >= 1) and s.w(lambda o: s.d.rectangle((x+o, y, x+o+w-1, y+h-1), fill=c))
    def poly(s, pts, c): s.w(lambda o: s.d.polygon([(a+o, b) for a, b in pts], fill=c))
    def ell(s, x, y, rx, ry, c): s.w(lambda o: s.d.ellipse((x-rx+o, y-ry, x+rx+o, y+ry), fill=c))
    def line(s, pts, c, w=1): s.w(lambda o: s.d.line([(a+o, b) for a, b in pts], fill=c, width=w))
    def finish(s, fog, amt, rim=None, y0=90):
        a = np.array(s.im).astype(float); al = a[..., 3] > 0
        if rim is not None:                                     # luz na aresta superior e lateral
            up = al & ~np.roll(al, 1, 0); up[0] = False; a[up, :3] = a[up, :3]*.35 + np.array(rim)*.65
            lf = al & ~np.roll(al, 1, 1); a[lf, :3] = a[lf, :3]*.65 + np.array(rim)*.35
        t = np.clip((np.arange(BH)-y0)/(BH-y0), 0, 1)[:, None]*amt; bay = (np.indices((BH, BW)).sum(0) % 2)*.05
        t = np.clip(np.floor((t+bay)*10)/10, 0, 1)[..., None]
        a[..., :3] = a[..., :3]*(1-t) + np.array(fog)*t; a[..., 3] = np.where(al, a[..., 3], 0)
        return Image.fromarray(a.astype(np.uint8))

def windows(L, x, y, w, h, cols, p=.35, sx=6, sy=9):
    for j in range(y+5, y+h-4, sy):
        for i in range(x+4, x+w-4, sx):
            if L.rng.random() < p: L.rect(i, j, 2, 4, cols[int(L.rng.integers(0, len(cols)))])
def ziggurat(L, x, base, w, n, c, c2, win=None):
    h = 11
    for k in range(n):
        ww = w - k*w//(n+1); xx = x+(w-ww)//2; y = base-(k+1)*h; L.rect(xx, y, ww, h, c)
        L.rect(xx, y+h-2, ww, 2, c2); [L.rect(i, y+3, 2, 6, c2) for i in range(xx+5, xx+ww-4, 9)]
        if win: [L.rect(i+4, y+4, 2, 3, win) for i in range(xx+5, xx+ww-6, 9) if L.rng.random() < .3]
def arches(L, y, w, ph, c, c2, top=12, pil=12):
    n = BW//w
    for i in range(n):
        x = i*w; L.rect(x, y, w, top, c); L.rect(x, y+top, pil, ph, c)
        for k in range(w-pil):
            r = (w-pil)/2; dx = k+.5-r; hh = int(r - math.sqrt(max(0, r*r-dx*dx))); L.rect(x+pil+k, y+top, 1, hh, c)
        L.rect(x, y+top-3, w, 2, c2); L.rect(x+2, y+top+int((w-pil)/2), pil-4, 2, c2); L.rect(x+pil-3, y+top+8, 2, ph, c2)
def blob(L, x, y, r, c, hi):
    for _ in range(9):
        a = L.rng.random()*6.28; q = L.rng.random()*r*.7; rr = r*(.35+L.rng.random()*.3); L.ell(x+math.cos(a)*q, y+math.sin(a)*q*.7, rr, rr*.8, c)
    for _ in range(16):
        a = L.rng.random()*6.28; q = L.rng.random()*r*.8; X, Y = x+math.cos(a)*q-r*.15, y+math.sin(a)*q*.7-r*.2; L.rect(int(X), int(Y), int(3+L.rng.random()*4), 2, hi)

def bg(th):
    sky(th).save(f'{ROOT}/art/bg/{th}_0.png')
    sk = [hx(c) for c in SKY[th]]; ra = [tuple(int(v) for v in c) for c in R['summit' if th == 'heart' else th]]
    for li in (1, 2, 3):
        k = {1: .72, 2: .42, 3: .12}[li]; fog = sk[4] if th not in ('dark','city','kiln') else sk[3]
        base = lerp(ra[1], fog, k); shade = lerp(ra[0], fog, k*.92); lite = lerp(ra[3], fog, k*.8)
        L = Layer(base, li*31+len(th)*7); g = L.rng; gold = lerp(hx('#ffcf6b'), base, .25 if li > 1 else .5)
        if th == 'sand':
            for x in range(BW): 
                h = 34*li*.6 + 12*math.sin(x/BW*6.283*(li+1)+li*2) + 6*math.sin(x/BW*6.283*5+li); L.rect(x, int(BH-20-h), 1, 200, base)
            if li == 1: [ziggurat(L, x, BH-34, w, n, base, shade) for x, w, n in ((20,110,7),(170,80,4),(270,150,10),(430,60,3))]
            else:
                for i in range(6 if li == 2 else 4):
                    x = int(i*BW/(6 if li == 2 else 4)+g.integers(0, 40)); h = int(g.integers(26, 90)); w = int(g.integers(10, 16)); y = BH-30-h
                    L.rect(x, y, w, h+30, base); L.rect(x-3, y, w+6, 5, base); L.rect(x+w-4, y+5, 4, h, shade)
                    if g.random() < .6: L.rect(x+w, y+1, int(g.integers(20, 44)), 7, base)
                    blob(L, x+40, BH-34, 12, lerp(base, hx('#6a7a3a'), .3), lite) if li == 3 else None
        elif th == 'kiln':
            for i in range(7-li):
                w = int(g.integers(26, 52)); x = int(i*BW/(7-li)+g.integers(0, 24)); h = int(g.integers(70, 150)); y = BH-h
                L.poly([(x, BH), (x+w*.18, y+18), (x+w*.32, y), (x+w*.68, y), (x+w*.82, y+18), (x+w, BH)], base); L.rect(x+int(w*.26), y-4, int(w*.5), 5, lite)
                for q in range(y+16, BH, 10): L.line([(x+4, q), (x+w-4, q)], shade)
                fy = BH-44; L.ell(x+w//2, fy, 7, 9, lerp(hx('#ff7a24'), base, .35 if li < 3 else .1)); L.ell(x+w//2, fy+2, 4, 6, lerp(hx('#ffd070'), base, .3 if li < 3 else .05)); L.rect(x+w//2-8, fy+9, 17, 40, base)
        elif th == 'aqua':
            arches(L, [96, 70, 38][li-1], [48, 80, 120][li-1], 220, base, shade, [9, 13, 18][li-1], [10, 17, 26][li-1])
            for _ in range(5*li):
                x = int(g.integers(0, BW)); y = [96, 70, 38][li-1]; q = int(g.integers(12, 60)); L.rect(x, y+6, 2, q, lerp(hx('#bff7e8'), base, .45)); L.rect(x-1, y+4, 4, 2, lite)
        elif th == 'wood':
            st = [30, 60, 96][li-1]; tk = [2, 3, 5][li-1]
            for x in range(0, BW, st): L.rect(x, int(g.integers(0, 60)), tk, BH, base); L.rect(x+tk-1, 0, 1, BH, shade)
            for y in range(20, BH, [26, 40, 60][li-1]):
                for x in range(0, BW, st):
                    if g.random() < .75: L.rect(x-4, y, st+8, tk, base); L.rect(x-4, y+tk-1, st+8, 1, shade)
                    if g.random() < .5: L.line([(x, y), (x+st, y+[26,40,60][li-1])], base, max(1, tk-1))
                    if g.random() < .16*li: blob(L, x+st//2, y, 6+3*li, lerp(base, hx('#7a8a3a'), .35), lerp(lite, hx('#c7cf5a'), .4))
        elif th == 'city':
            x = 0
            while x < BW-10:
                w = min(BW-x, int(g.integers(22, 48))); h = int(g.integers(40, [150, 120, 84][li-1])); y = BH-h; L.rect(x, y, w-2, h, base); L.rect(x+w-6, y, 4, h, shade)
                for q in range(x, x+w-4, 5): L.rect(q, y-3, 3, 3, base)
                windows(L, x, y, w-3, h, [gold, lerp(hx('#ff9a4a'), base, .3), shade], .5); x += w + (int(g.integers(4, 26)) if li == 3 else 0)
                if g.random() < .35: ziggurat(L, x-w, y, w-2, 3, base, shade, gold)
        elif th == 'split':
            for i in range(8-li):
                x = int(i*BW/(8-li)+g.integers(0, 22)); w = int(g.integers(20, 30+14*li)); h = int(g.integers(50, 140)); 
                L.poly([(x, BH), (x+w*.1, BH-h*.7), (x+w*.35, BH-h), (x+w*.75, BH-h*.92), (x+w, BH-h*.4), (x+w*1.05, BH)], base); L.poly([(x+w*.55, BH), (x+w*.6, BH-h*.93), (x+w*.75, BH-h*.92), (x+w, BH-h*.4), (x+w*1.05, BH)], shade)
                x += 26; h = int(g.integers(20, 80)); L.poly([(x, 0), (x+w*.9, 0), (x+w*.6, h*.6), (x+w*.45, h), (x+w*.2, h*.5)], base)
            for _ in range(7): 
                x, y = int(g.integers(0, BW)), int(g.integers(50, 150)); q = int(g.integers(3, 6+2*li)); L.poly([(x-q*2, y), (x+q*2, y), (x+q, y+q*2), (x-q, y+q)], base)
        elif th == 'market':
            for i in range(9-li*2):
                w = int(g.integers(36, 46+12*li)); x = int(i*BW/(9-li*2)+g.integers(0, 14)); h = int(g.integers(36, 80)); y = BH-h
                tc = lerp(hx(['#c93a4a','#e0a040','#3f8fb0','#6a9a50'][int(g.integers(0, 4))]), fog, k*.75); tl = lerp(hx('#ffe6b0'), fog, k*.7)
                L.rect(x+3, y+10, w-6, h, base); L.rect(x+w-10, y+10, 7, h, shade); L.poly([(x-4, y+14), (x+w*.5, y-8), (x+w+4, y+14)], tc)
                for q in range(0, w, 12): L.poly([(x+q, y+14), (x+w*.5, y-8), (x+q+5, y+14)], tl)
                for q in range(-4, w+4, 6): L.ell(x+q+3, y+15, 3, 3, tc if (q//6) % 2 else tl)
                windows(L, x+6, y+18, w-12, h, [gold, shade], .5)
            for y in ([30, 58] if li == 2 else [16] if li == 3 else []):
                P = [(x, y+18*math.sin(math.pi*((x % 160)/160.))) for x in range(0, BW+1, 4)]; L.line(P, shade)
                for x in range(6, BW, 12):
                    yy = y+18*math.sin(math.pi*((x % 160)/160.)); L.poly([(x-4, yy), (x+4, yy), (x, yy+8)], lerp(hx(['#ff6a5d','#ffcf6b','#5dc7ff','#9cdf7a'][(x//12) % 4]), fog, k*.6))
        elif th == 'ruin':
            if li == 1:                                          # a base da torre toma o horizonte
                for (cx, w0) in ((250, 230),):
                    for j in range(BH):
                        ww = int(w0*(.52+.48*(j/BH)**1.4)); L.rect(cx-ww//2, j, ww, 1, lerp(base, sk[2], .25)); L.rect(cx+ww//2-ww//5, j, ww//5, 1, lerp(shade, sk[1], .2))
                        if j % 15 == 14: L.rect(cx-ww//2-2, j-1, ww+4, 2, shade)
                    for j in range(4, BH, 15):
                        ww = int(w0*(.52+.48*(j/BH)**1.4))
                        for q in range(cx-ww//2+6, cx+ww//2-6, 11): L.rect(q, j+3, 3, 6, lerp(hx('#ffcf6b'), base, .35) if g.random() < .16 else shade)
                for i in range(11): x = i*46+int(g.integers(0, 20)); h = int(g.integers(12, 34)); L.rect(x, BH-24-h, int(g.integers(18, 34)), h+40, lerp(base, shade, .5))
            else:
                n = 11 if li == 2 else 7
                for i in range(n):
                    x = int(i*BW/n+g.integers(0, 14)); w = int(g.integers(24, 36+8*li)); h = int(g.integers(34, [0,0,86,70][li])); y = BH-h
                    L.poly([(x, BH), (x, y+int(g.integers(0, 12))), (x+w*.3, y), (x+w*.55, y+int(g.integers(4, 20))), (x+w, y+int(g.integers(2, 16))), (x+w, BH)], base); L.rect(x+w-5, y+20, 5, h, shade)
                    windows(L, x, y+18, w-4, h-18, [gold, shade, shade, shade], .4, 8, 13)
                    if g.random() < .5: L.rect(x+w//2, y-12, 2, 16, base); L.line([(x+w//2-8, y-9), (x+w//2+9, y-11)], base, 1)
        elif th in ('garden',):
            lf = lerp(hx('#2f8a5a'), fog, k*.8); lh = lerp(hx('#a4dd62'), fog, k*.75)
            for i in range(7-li):
                x = int(i*BW/(7-li)+g.integers(0, 24)); w = [50, 72, 90][li-1]; y = int(g.integers(70, 160)) if li < 3 else int(g.integers(130, 180)); L.rect(x, y, w, 200, base); L.rect(x-3, y, w+6, 5, lite); L.rect(x+w-6, y+5, 6, 200, shade)
                [L.ell(x+w//2, y+26, 9, 12, shade), L.rect(x+w//2-9, y+26, 19, 30, shade)] if li > 1 else None
                blob(L, x+w*.3, y-4, 10+4*li, lf, lh); blob(L, x+w*.8, y-2, 7+3*li, lf, lh)
                for q in range(x, x+w, 6): L.rect(q, y+3, 2, int(g.integers(6, 34)), lf)
        elif th == 'dark':
            arches(L, [60, 24, -20][li-1], [60, 96, 160][li-1], 260, base, shade, 14, [14, 24, 40][li-1])
            for _ in range(10): x, y = int(g.integers(0, BW)), int(g.integers(60, 220)); L.rect(x, y, 2, 1, lerp(hx('#ff9ae0'), base, .3)); L.rect(x+4, y, 2, 1, lerp(hx('#ff9ae0'), base, .3))
        else:                                                    # cume: mar de nuvens e ilhas de tijolo
            wt = lerp((255, 255, 255), sk[3], [.45, .2, 0][li-1]); wh = lerp(wt, sk[2] if th == 'summit' else sk[1], .22)
            for i in range(4): 
                x = int(i*120+g.integers(0, 60)); y = int(g.integers(40, 120)); w = int(g.integers(14, 26+8*li)); L.rect(x, y, w, 6, base); L.poly([(x+2, y+6), (x+w-2, y+6), (x+w*.6, y+6+w*.6), (x+w*.35, y+6+w*.4)], shade); L.rect(x, y-1, w, 1, lite)
                if li > 1: L.rect(x+w//2-2, y-14, 5, 14, base); L.rect(x+w//2-4, y-16, 9, 3, lite)
            for i in range(16): x = i*30+int(g.integers(0, 20)); r = int(g.integers(14, 30)); y = [150, 176, 204][li-1]+int(g.integers(-8, 8)); L.ell(x, y+4, r, r*.8, wh); L.ell(x-2, y, r, r*.72, wt)
            L.rect(0, [160, 186, 214][li-1], BW, 100, wt)
        L.finish(fog, [.75, .6, .45][li-1], lite if th != 'dark' else lerp(lite, base, .5)).save(f'{ROOT}/art/bg/{th}_{li}.png')
    return th

if __name__ == '__main__':
    F = json.load(open(ROOT+'/data/levels.json')); only = sys.argv[1:]
    jobs = [(f['pal'], r) for f in F for r in f['rooms'] if not only or r['id'] in only or f['pal'] in only]
    with Pool(4) as p:
        print(len(p.map(paint, jobs, 1)), 'salas'); print(p.map(bg, [t for t in SKY if not only or t in only], 1))
