# BABEL — Sem na luta: um homem velho, do tamanho de um homem, com as mãos pretas de piche. Desenho original.
# Quadros de 40x36, pés em y=33, centro em x=20, virado para a direita.
# 0-1 paira · 2-3 ora de braços erguidos · 4 lança · 5 toma impulso · 6 risco · 7 queda · 8-9 sem fôlego (aberto) · 10 ferido · 11 rendido · 12 em pé
import os
import numpy as np
from PIL import Image
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'spr')
W, H, CX = 40, 36, 20
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))
P = {'w':'#cfc4d8','W':'#fbf6ee','s':'#a8704e','S':'#d8a478','d':'#7e4c3a','e':'#1a0f1e','y':'#ffd860','m':'#5a1f24',
     'g':'#c98a2a','G':'#ffd860','r':'#a08a70','R':'#e0d0b0','L':'#fff4d8','k':'#1f1626','K':'#4a3a56'}
def cv(): return np.zeros((H, W, 4), np.uint8)
def px(im, x, y, c):
    if 0 <= x < W and 0 <= y < H: im[y, x] = (*hx(P[c]), 255)
def st(im, rows, x, y):
    for j, r in enumerate(rows):
        for i, c in enumerate(r):
            if c not in '. ': px(im, x+i, y+j, c)
def outline(im):
    a = im[..., 3] > 0; e = np.zeros_like(a); o = im.copy()
    e[1:] |= a[:-1]; e[:-1] |= a[1:]; e[:, 1:] |= a[:, :-1]; e[:, :-1] |= a[:, 1:]
    o[e & ~a] = (*hx('#1a0f1e'), 255); return o
def arm(im, x0, y0, x1, y1, back=False):                       # manga larga e mão preta de piche
    n = max(abs(x1-x0), abs(y1-y0), 1)
    for i in range(n+1):
        x, y = round(x0+(x1-x0)*i/n), round(y0+(y1-y0)*i/n)
        for dx, dy in ((0,0),(0,1)): px(im, x+dx, y+dy, 'r' if back or dy else 'R')
    for dx in (0,1):
        for dy in (0,1): px(im, x1+dx, y1+dy, 'k' if dx or dy else 'K')

CALM = ["...wwww...","..wWWWWw..",".wWWWWWWw.",".wWsSSSS..",".wWSeSSe..",".wwsSSSS..",".wWWWSWWW.","..WWWWWWw.","..wWWWWW..","...wWWW..."]
FURY = [r for r in CALM]; FURY[4] = ".wWSySSy.."; FURY[6] = ".wWWWmmWW."
SHUT = [r for r in CALM]; SHUT[4] = ".wWSddSd.."; SHUT[6] = ".wWWWmWWW."
TOR = [".rRRRRRr..","rRRRLRRRr.","rRRRLRRRr.",".rRRLRRr..",".gGGGGGg.."]
SK_A = [".rRRRRRr..",".rRRrRRr..","rRRRrRRRr.","rRRrrRRRr.","rRR.rRRrr.",".r...rr..."]
SK_B = [".rRRRRRr..",".rRRrRRr..",".rRRrRRRr.","rRRRr.RRr.","rRr...rRr.","r......r.."]
STAND= [".rRRRRRr..",".rRRrRRr..",".rRRrRRr..",".rRRrRRr..","rRRRrRRRr.","..ss..ss.."]
def upright(head, skirt, back, front, y=0, lean=0):
    im = cv(); b = 28+y                                          # b: linha do cinto, contando a saia de seis
    arm(im, 17+lean, b-5, *back, back=True)
    st(im, skirt, 15, b); st(im, TOR, 15+lean//2, b-5); st(im, head, 15+lean, b-14)
    arm(im, 22+lean, b-4, *front); return outline(im)
def flying():                                                  # corpo deitado no ar, braço à frente, manto para trás
    im = cv()
    st(im, ["....rrrRRRRRRRR.",".rrRRRRRRRRLLLRr","rRRRRrrRRRgGRRRr","..rrRRRRRRgGRRr.","rRRRrrrRRRRRRr..","..rr...rrrrr...."], 5, 21)
    st(im, FURY, 18, 15); arm(im, 24, 25, 34, 24); return outline(im)
def plunge():                                                  # desce com os dois punhos juntos, manto para cima
    im = cv()
    st(im, ["r..r....r..","rr.Rr..rR..",".rRRr.rRRr.",".rRRRrRRr..","..rRRRRRr..","..rRRRRRr..","..gGGGGGg..","..rRRLRRr..","..rRRLRRr.."], 14, 4)
    st(im, FURY, 15, 13); arm(im, 16, 14, 18, 27, True); arm(im, 24, 14, 21, 27); return outline(im)
def kneel(head, dy, arms):
    im = cv(); arm(im, 16, 22+dy, *arms[0], back=True)
    st(im, [".rRRRRRRr...","rRRRrRRRRr..","rRRrrrRRRRr.","rrRRRRRRRRss"], 14, 30)
    st(im, TOR, 15, 25+dy); st(im, head, 16, 17+dy); arm(im, 22, 26+dy, *arms[1]); return outline(im)
F = [upright(CALM, SK_A, (12, 26), (27, 26)), upright(CALM, SK_B, (12, 25), (27, 25)),
     upright(FURY, SK_A, (11, 14), (28, 13)), upright(FURY, SK_B, (12, 12), (27, 12)),
     upright(FURY, SK_B, (12, 26), (32, 22), 0, 1), upright(FURY, STAND, (11, 23), (13, 28), 0, 2), flying(), plunge(),
     kneel(SHUT, 0, ((13, 32), (26, 32))), kneel(SHUT, 1, ((13, 32), (26, 32))),
     upright(SHUT, SK_B, (9, 17), (30, 18), 0, -2), kneel(SHUT, 1, ((15, 31), (22, 31))), upright(CALM, STAND, (14, 28), (25, 28))]
if __name__ == '__main__': Image.fromarray(np.concatenate(F, 1)).save(f'{OUT}/sem_luta.png')
