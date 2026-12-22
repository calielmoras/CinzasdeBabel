# Símbolos de botões para a interface: Xbox, PlayStation, Switch e genérico. Desenho próprio, uma cor só (a do texto).
# Saída: fonts/botoes.png + fonts/botoes.json {código: [x, largura]}
import json, os
import numpy as np
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fonts')
F = {'A':"010101111101101",'B':"110101110101110",'X':"101101010101101",'Y':"101101010010010",'L':"100100100100111",'R':"110101110101101",'S':"011100010001110",'T':"111010010010010",'Z':"111001010100111",
 '1':"010110010010111",'2':"110001010100111",'3':"110001010001110",'4':"101101111001001",'P':"110101110100100",'+':"000010111010000",'-':"000000111000000",'C':"011100100100011"}
H = 11
def txt(m, s, x, y, v=0):
    for c in s:
        for i, b in enumerate(F[c]):
            if b == '1': m[y+i//3, x+i % 3] = v
        x += 4
def disc():
    m = np.zeros((H, 11), bool)
    for y in range(H):
        for x in range(11): m[y, x] = (x-5)**2+(y-5)**2 <= 28
    return m
def ring():
    m = disc(); m[2:9, 2:9] = False
    for y in range(H):
        for x in range(11): m[y, x] = 17 < (x-5)**2+(y-5)**2 <= 28
    return m
def pill(s, w=None, r=1):
    w = w or len(s)*4+3; m = np.zeros((H, w), bool); m[1:10, :] = True
    for y in (1, 9):
        for x in (0, w-1): m[y, x] = False
    if s: txt(m, s, (w-len(s)*4+1)//2, 3)
    return m
def letter(c): m = disc(); txt(m, c, 4, 3); return m
def shape(k):
    m = disc(); P = {'x':[(3,3),(4,4),(5,5),(6,6),(7,7),(7,3),(6,4),(4,6),(3,7)], 'o':[(4,3),(5,3),(6,3),(3,4),(7,4),(3,5),(7,5),(3,6),(7,6),(4,7),(5,7),(6,7)], 'q':[(x, y) for x in range(3,8) for y in range(3,8) if x in (3,7) or y in (3,7)], 't':[(5,2),(4,3),(6,3),(4,4),(6,4),(3,5),(7,5),(3,6),(7,6),(2,7),(3,7),(4,7),(5,7),(6,7),(7,7),(8,7)]}[k]
    for x, y in P: m[y, x] = False
    return m
def diamond(k):                                              # genérico: os quatro botões, com o da vez cheio
    m = np.zeros((H, 11), bool)
    for i, (x, y) in enumerate(((4,8),(8,4),(0,4),(4,0))):
        m[y:y+3, x:x+3] = True
        if i != k: m[y+1, x+1] = False
    return m
def cross(k):
    m = np.zeros((H, 11), bool); m[4:7, 0:11] = True; m[0:11, 4:7] = True; o = m.copy()
    o[5, 1:10] = False; o[1:10, 5] = False
    a = {'u':(slice(0,4),slice(4,7)),'d':(slice(7,11),slice(4,7)),'l':(slice(4,7),slice(0,4)),'r':(slice(4,7),slice(7,11))}[k]; o[a] = True; return o
def stick(k, s=''):
    m = ring(); P = {'u':[(5,3),(4,4),(5,4),(6,4),(3,5),(4,5),(5,5),(6,5),(7,5)]}['u']
    for x, y in P:
        a, b = {'u':(x,y),'d':(x,10-y),'l':(y,x),'r':(10-y,x)}[k]; m[b, a] = True
    if s: m[10, 0] = m[10, 1] = True
    return m
def menu(k):
    if k == 'home': m = disc(); m[3:8, 5] = False; m[5, 3:8] = False; m[4:7, 4:7] = False; return m
    m = pill('', 11)
    if k == 'linhas': m[3, 3:8] = m[5, 3:8] = m[7, 3:8] = False
    if k == 'telas': m[3, 2:7] = m[6, 2:7] = m[3:7, 2] = m[3:7, 6] = False; m[8, 5:9] = m[5:9, 8] = False
    if k == 'raio': m[3:5, 3] = m[2:5, 5] = m[3:5, 7] = False; m[7, 3:8] = False
    return m
def style(k):
    G = {}
    face = [[letter(c) for c in 'ABXY'], [shape(c) for c in 'xoqt'], [letter(c) for c in 'BAYX'], [diamond(i) for i in range(4)]][k]
    for i in range(4): G[i] = face[i]
    G[4] = [menu('telas'), menu('raio'), letter('-'), pill('S1')][k]; G[5] = menu('home'); G[6] = [menu('linhas'), menu('linhas'), letter('+'), pill('S2')][k]
    G[7], G[8] = [pill('LS'), pill('RS')] if k in (0, 2) else [pill('L3'), pill('R3')]
    G[9], G[10] = [(pill('LB'), pill('RB')), (pill('L1'), pill('R1')), (pill('L'), pill('R')), (pill('L1'), pill('R1'))][k]
    for i, d in enumerate('udlr'): G[11+i] = cross(d)
    G[15] = pill('C'); G[20] = pill('TP')
    for i in range(16, 20): G[i] = pill('P'+str(i-15))
    for ax in (0, 1, 2, 3):                                  # eixos: 32 + eixo*2 + (1 se positivo)
        for pos in (0, 1): G[32+ax*2+pos] = stick(('lr' if ax % 2 == 0 else 'ud')[pos], 'R' if ax > 1 else '')
    a, b = [('LT','RT'), ('L2','R2'), ('ZL','ZR'), ('L2','R2')][k]
    for pos in (0, 1): G[32+8+pos] = pill(a); G[32+10+pos] = pill(b)
    return G
im = []; J = {}; x = 0
for k in range(4):
    for i, m in style(k).items(): J[str(0xE000+k*64+i)] = [x, m.shape[1]]; im.append(np.pad(m, ((0,0),(0,1)))); x += m.shape[1]+1
M = np.concatenate(im, 1); O = np.zeros((*M.shape, 4), np.uint8); O[..., :3] = 255; O[..., 3] = M*255
Image.fromarray(O).save(D+'/botoes.png'); json.dump(J, open(D+'/botoes.json', 'w')); print(len(J), 'símbolos', M.shape)
if __name__ == '__main__':
    import tempfile
    rows = [np.concatenate([np.pad(m, ((1,2),(1,2))) for m in style(k).values()], 1) for k in range(4)]; w = max(r.shape[1] for r in rows)
    S = np.concatenate([np.pad(r, ((0,0),(0,w-r.shape[1]))) for r in rows]); Image.fromarray((S*200+30).astype(np.uint8)).resize((w*3, S.shape[0]*3), 0).save(tempfile.gettempdir()+'/botoes.png')
