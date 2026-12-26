# BABEL v4 — gente: companheiros (animação completa), moradores da cidade, objetos de parada e retratos. Desenho original.
import os, math
import numpy as np
from PIL import Image, ImageDraw
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'spr')
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))
INK = '#1a0f1e'; W, H = 36, 34                                # pés em y=32, centro em x=18
def cv(w=W, h=H): return np.zeros((h, w, 4), np.uint8)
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

# ---------------------------------------------------------------- pernas (9 de largura, 5 linhas) e saias
LEG = {
 'i': [".pp..PP..",".pp..PP..",".pp..PP..",".pp..PP..",".oo..ooo."],
 'r0': ["..ppPP...",".ppp.PP..",".pp...PP.","pp.....PP","o......oo"],
 'r1': ["..ppPP...","..pp.PP..",".pp..PP..","opp..PP..","o....ooo."],
 'r2': ["...pPP...","...pPP...","..pp.PP..","..o..PP..","..o..ooo."],
 'r3': ["..PPpp...",".PPP.pp..",".PP...pp.","PP.....pp","o......oo"],
 'r4': ["..PPpp...","..PP.pp..",".PP..pp..","oPP..pp..","o....ooo."],
 'r5': ["...Ppp...","...Ppp...","..PP.pp..","..o..pp..","..o..ooo."],
 'j': ["..pp.PP..",".pp...PP.",".pp...PP.","..p....o.","..oo....."],
 'f': [".pp...PP.",".pp...PP.","pp.....PP","pp.....PP","oo.....oo"],
 'c0': [".pp.PP...",".pp..PP..",".pp..PP..",".oo...PP.","......oo."],
 'c1': [".pp.PP...",".pp.PP...","..pp.PP..","...pp.oo.","...oo...."]}
SKIRT = {                                                      # batina: r/R tecido, o pés
 'i': [".rRRRRRr.",".rRRrRRr.",".rRRrRRr.",".rRRrRRr.","..oo.oo.."],
 'r0': [".rRRRRRr.",".rRRrRRRr","rrRRrRRRr","rRRr.rRRR","o......oo"], 'r1': [".rRRRRRr.",".rRRrRRr.",".rRRrRRRr","rrRr.rRRr","o....oo.."], 'r2': [".rRRRRRr.",".rRRRRRr.",".rRRrRRr.",".rRRrRRr.","..o..oo.."],
 'r3': [".rRRRRRr.",".rRRrRRRr","rrRRrRRRr","rRRr.rRRR","oo.....o."], 'r4': [".rRRRRRr.",".rRRrRRr.",".rRRrRRRr","rrRr.rRRr","oo....o.."], 'r5': [".rRRRRRr.",".rRRRRRr.",".rRRrRRr.",".rRRrRRr.","..oo..o.."],
 'j': [".rRRRRRr.",".rRRRRRr.","rrRRrRRr.","rRRr.rRr.","..o..o..."], 'f': ["rrRRRRRrr","rRRRRRRRr","rRRr.rRRr","rr.....rr",".oo...oo."],
 'c0': [".rRRRRRr.",".rRRrRRr.",".rRRrRRRr",".rRr.rRRr",".oo...oo."], 'c1': [".rRRRRRr.",".rRRrRRr.","..rRRrRr.","...rRrRr.","...oo.oo."]}
SEQ = ['i','i','r0','r1','r2','r3','r4','r5','j','f','c0','c1']
def person(sp, extra=None):
    """sp: head, tor{idle,run,air,climb}, pal, robe, hx, back(im,frame), front(im,frame), sit rows"""
    fr = []; P = sp['pal']; hd = sp['head']; hw = len(hd[0]); hb = sp.get('headb', hd)
    for k, q in enumerate(SEQ):
        im = cv(); L = (SKIRT if sp.get('robe') else LEG)[q]; t = sp['tor']; T = t['idle'] if k < 2 else t['run'][(k//3) % len(t['run'])] if k < 8 else t['air'] if k < 10 else t['climb']
        br = 1 if k == 1 else (-1 if k in (3, 6) else 0); ln = 1 if 2 <= k < 8 else 0; ty = 28-len(T)+1; ty += max(br, 0) if k > 1 else 0
        if k in (3, 6): ty -= 1
        if sp.get('back'): sp['back'](im, k, ty)
        st(im, L, 14, 28, P); st(im, T, 18-len(T[0])//2+ln, ty, P); st(im, hb if k > 9 else hd, 18-hw//2+ln+sp.get('hx', 0), ty-len(hd)+sp.get('nk', 1)+(1 if k == 1 else 0), P)
        if sp.get('front'): sp['front'](im, k, ty)
        fr.append(outline(im))
    for b in range(2):                                         # sentado
        im = cv(); S = sp['sit']; 
        if sp.get('sitback'): sp['sitback'](im)
        st(im, S, 18-len(S[0])//2, 33-len(S), P); st(im, hd, 18-hw//2+sp.get('hx', 0), 33-len(S)-len(hd)+sp.get('nk', 1)+b, P); fr.append(outline(im))
    return fr

# ---------------------------------------------------------------- ABRAO
BP = {'h':'#a39ba8','H':'#e2dce4','s':'#b5785a','S':'#d9a07a','d':'#8a5644','e':'#1a0f1e','b':'#c2bac4','B':'#f0ebee','c':'#5b5f52','C':'#83886f','n':'#3f4239','l':'#8a5a30','L':'#c08a4a','p':'#3b3346','P':'#544a5e','o':'#3a2420'}
BH = ["..hhhhhh..",".hHHHhhhh.",".hHhhhhhh.",".hhsSSSSs.",".hsSeSSeS.",".dsSSSSSs.",".bbSddSbb.",".bBBBBBBb.","..bBBBBb.."]
BHB = ["..hhhhhh..",".hHHHhhhh.",".hHhhhhhh.",".hhhhhhhh.",".hhhhhhhs.",".dhhhhhhs.",".bbhhhhbb.",".bbbbbbbb.","..bbbbbb.."]
BT = {'idle': ["..cCCLCCCc..",".cCCLCCCCCc.",".cCLCCCCCCc.",".sLCCCCCCns.",".SnCCCCCCnS.",".Sdlllllll S".replace(' ','d')[:12],"..nCCCCCCn.."],
      'run': [["..cCCLCCCc..",".cCCLCCCCCc.","ccCLCCCCCCcc","ssLCCCCCCnSS","S.nCCCCCCn.S","..llllllll..","..nCCCCCCn.."],["..cCCLCCCc..",".cCCLCCCCCc.",".cCLCCCCCcc.",".sLCCCCCCsS.","..nCCCCCCSS.","..llllllll..","..nCCCCCCn.."]],
      'air': ["S.cCCLCCCc.S","ScCCLCCCCCcS",".cCLCCCCCCc.","..LCCCCCCn..","..nCCCCCCn..","..llllllll..","..nCCCCCCn.."], 'climb': ["..cCCCCCCcSS",".cCCCCCCCCsS",".cCCCCCCCc..",".sCCCCCCCsSS","..nCCCCCnSS.","..llllllll..","..nCCCCCCn.."]}
BSIT = ["..cCCLCCCc..",".cCCLCCCCCc.",".cCLCCCCCCc.",".sLCCCCCCns.",".SSCCCCCSSd.","..llllllll..",".pPPPPPPPPoo",".pppppppPPoo"]
DO = {'a':'#8a7450','A':'#c8ac78','L':'#ecd8a4','d':'#5a4630','r':'#8a3a30','R':'#c05a40','p':'#6b3f2a','P':'#a8703c'}
TENDA = ["...pP....","...pP.pP.","..aaaaaa.",".aLAAAAad",".aLAAAAad",".rRRRRRrd",".aLAAAAad",".aLAAAAad",".aLAaAAad",".aLAAAAad",".aLAAAAad",".aLAaAAad",".aLAAAAad",".rRRRRRrd",".aLAAAAad",".aLAAAAad","..aaaaad.","...pP.pP.","...pP...."]
def tenda_back(im, k, ty): st(im, TENDA, 6 if k < 10 else 5, ty-8+(1 if k in (4, 7) else 0), DO)
abrao = dict(head=BH, headb=BHB, tor=BT, pal=BP, back=tenda_back, sit=BSIT, sitback=lambda im: st(im, TENDA, 5, 14, DO))
sheet('abrao', person(abrao))

# ---------------------------------------------------------------- OFIR: moço, com um saco de ouro
OP = {'h':'#5a2f20','H':'#96583a','s':'#c28a68','S':'#e6b590','d':'#94614a','e':'#1a0f1e','c':'#8a5a24','C':'#d89a3c','L':'#ffd070','n':'#5e3a1c','l':'#5a2a2c','p':'#3a4456','P':'#586a80','o':'#3a2420','m':'#8a3a3a'}
OH = ["...hhhhhh.","..hHHHHhhh",".hHHhhhhhh",".hhhSSSShh",".hsSeSSeS.",".dsSSSSSS.","..sSSmSS..","...dSSS..."]
OHB = ["...hhhhhh.","..hHHHHhhh",".hHHhhhhhh",".hhhhhhhhh",".hhhhhhhh.",".dhhhhhhs.","..shhhhs..","...dsss..."]
OBP = {k: [r.replace('B', 'C') for r in v] if isinstance(v[0], str) else v for k, v in BT.items()}
sheet('ofir', person(dict(head=OH, headb=OHB, tor=OBP, pal=OP, sit=[r for r in BSIT])))

# ---------------------------------------------------------------- MORADORES (2 quadros parados)
def still(name, rows, pal, dx=0, extra=None, br=.6):
    fr = []
    for f in range(2):
        im = cv(); h = len(rows)
        if extra: extra(im, f, 0)
        for j, r in enumerate(rows): st(im, [r], 18-len(rows[0])//2+dx, 33-h+j + (1 if f and j < h*br else 0), pal)
        if extra: extra(im, f, 1)
        fr.append(outline(im))
    sheet(name, fr)
SK = {'s':'#c28a68','S':'#e6b590','d':'#94614a','e':'#1a0f1e'}
still('tirza', ["...hhhhh....","..hHHhhhh...","..hHhhhhhh..","..hhsSSSs...","..hhSdSSdS..","..hhsSSSs...","..hhhdSd....","..hwwwwww...",".hwWWWWWWw..",".wwWWWWWWs..",".wWWWWWWssS.",".wWWWWWWsSs.","..wWWWWWw...","..wWWwWWw...","..wWWwWWw...","..wWwWWWw...",".wwWwWWWWw..",".wWWwWWWWw..",".wWWwWWWWww.","...ss..ss..."],
  {**SK,'h':'#5a3a34','H':'#8a5c4a','w':'#8b8794','W':'#c6c2c8'}, 0)
def stones(im, f, z):
    if not z: return
    G = {'g':'#6d6a74','G':'#98949c','L':'#c8c4c6','d':'#4a4650','c':'#b08a50'}
    for x, y, r in ((9,21,0),(24,22,1),(11,26,1),(22,27,0),(8,29,1),(26,29,0),(16,29,1)): st(im, [[".GGg","GLGg","Gggd",".dd."],[".Gg.","GLgd",".dd."]][r], x, y, G)
    for x in range(11, 26): st(im, ["c"], x, 21+(x % 3 == 0), G); st(im, ["c"], x, 26-(x % 4 == 0), G)
still('ofer', ["...hhhhh...","..hhhhhhh..","..hsSSSSs..","..hSeSSeS..","..dsSSSSd..","..hhSddhh..","...hhhhh...",".cCCCCCCCc.","ccCCCCCCCcc","cCCCCCCCCCc","sCCCCCCCCCs","SnCCCCCCCnS",".nCCCCCCCn.",".nCCCCCCCn.",".ppPP.PPpp.",".pPPP.PPPp.",".oooo.oooo."], {**SK,'h':'#6a5a50','c':'#54503f','C':'#79745a','n':'#3f3c30','p':'#3a3340','P':'#50475a','o':'#2f2226'}, 0, stones)
def plate(im, f, z):
    if z: st(im, ["GGGGGGG",".gwwwg.","..ggg.."], 23, 22+f, {'G':'#e8e0d0','g':'#a89c90','w':'#fff8e8'})
still('judite', ["...gggggg..","..gGGGGGgg.","..gGgggggg.","..gsSSSSs..","..gSeSSeS..","..gsSSSSs..","..ggSddSg..","..rrrrrrr..",".rRRRRRRRr.","rRRWWWWRRr.","rRWWWWWWRsS","rRWWWWWWrsS","rrWWWWWWRr.",".rWWWWWWRr.",".rWWWWWWRRr","rRWWwWWWRRr","rRWWwWWWRRr","rRRWWWWRRRr","rrRRRRRRRrr","...oo..oo.."], {**SK,'g':'#6a5a7a','G':'#94849e','r':'#6b3038','R':'#994a48','W':'#e6dcc8','w':'#b8ac9c','o':'#3a2420'}, 0, plate)
def scale(im, f, z):
    if z: P = {'g':'#c98a2a','G':'#ffd860'}; st(im, ["....G....","GGGGGGGGG","g...g...g","g...g...g","GGG.g.GGG",".g..g..g.","....g....","....g...."] if f else ["....G....","....GGGGG","GGGGg...g","g...g...g","g...g.GGG","GGG.g..g.",".g..g....","....g...."], 23, 15, P)
still('abner', ["...kkkkk...","...kKKKk...","...kKKKk...","..kkkkkkk..","..hsSSSSs..","..hSeSSeS..","..dsSSSSs..","..wwSddww..","..wWWWWWw..","...wWWWw...",".kKKwWwKKk.","kKKKkWkKKKk","kKKKkkkKKKs","kKKKKKKKKsS","sKKKKyKKKk.","SkKKKyKKKk.",".kKKKyKKKk.",".kKKKyKKKk.",".kKKKKKKKk.",".kKKKKKKKk.",".kKKKKKKKk.","..oo...oo.."], {**SK,'k':'#2f2438','K':'#4e3c58','h':'#cfc8d2','w':'#a9a2b0','W':'#ece8ee','y':'#c98a2a','o':'#1f1620'}, -2, scale)
still('jubal', ["....hhhh....","..hhHHhhhh..","..hHhhhhhh..",".hhsSSSSsh..",".hhSqSSqSh..",".hhsqSSqs...","..hdSSSS....","...wWddW....","..gwWWWWg...",".gGGwWWGGg..","gGGGGwGGGGg.","gGGgGGGgGGg.","gGGgGGGgGGg.","sGGgGGGgGGs.","SgGgGGGgGgS.",".gGGGGGGGg..",".gGGGGGGGg..",".ggGGggGGg..","..pp..pp....","..oo..ooo..."], {**SK,'h':'#7a5a3a','H':'#a88458','q':'#5c3a58','g':'#3f4a3a','G':'#5f6e52','w':'#8a8478','W':'#c8c2b0','p':'#3a3340','o':'#2f2226'})
def luz(x, y): return lambda im, f, z: z and st(im, [".ggg.","g...g",".kkk.","kFfFk" if f else "kfFfk","kFFFk",".kkk."], x, y+f, {'g':'#8f5a26','k':'#5a3218','f':'#ff9a3a','F':'#ffe9a0'})
IS = {**SK,'s':'#c98a64','S':'#f0bd94','d':'#9a6248','h':'#4a1f24','H':'#8a3f38','y':'#6a3a4a','Y':'#a8626a','v':'#8a6a3a','V':'#c8a25a','w':'#e8dcc4','o':'#3a2420'}
ISCA = ["....hhhh....","...hHHHhh...","..hHhhhhhh..","..hhsSSSSh..","..hhSeSSeh..","..hhsSSSSh..","..hhdSSSd...",".hh.wwww....",".hhyYYYYYy..",".hyYYYYYYYy.",".hsYYVYYYys.","..SyVVVYYyS.","..SyYVYYYyS.","...yYYYYYy..","...vVVVVVv..","..yYYYyYYYy.","..yYYYyYYYy.","..yYYYyYYYy.",".yYYYYyYYYYy","...ss..ss...","...oo..oo..."]
still('isca', ISCA, IS)
CAD = {'k':'#4a2a20','K':'#8a5636','L':'#b87c4c'}
def cadeira(im, x): st(im, ["kK........","kK........","kKLLL.....","kK........","kK........","kKLLL.....","kK........","kK........","kLLLLLLLLk","kKKKKKKKKk","kK......kK","kK......kK","kK......kK","kK......kK","kK......kK"], x, 18, CAD)
def dorme(im, f, z):
    if z == 0: cadeira(im, 9)
    else: st(im, ["yYYYYYYy","yYYYYYYYy",".yyyyYYYy","......YYy","......YYy","......yYy","......ss.","......oo."], 14, 25, IS); luz(26, 26)(im, 0, 1)
still('isca_dorme', ["............","...hhhh.....","..hHHHhhh...","..hHhhhhhh..","..hhhsSSSs..","..hhsSeeSe..","..hhhdSSSs..","..hhwwddd...","..yYYYYYy...",".yYYYYYYYy..",".yYYVYYYsY..",".yYVVVYYSSs.",".yYYVYYYYy..",".yYYYYYYYy..","............","............","............","............","............"], {**IS,'e':'#9a6248'}, -1, dorme)
def so_luz(im, f, z):
    if z: cadeira(im, 9); luz(12, 20)(im, f, 1)
still('isca_luz', ["............"], IS, 0, so_luz)
still('menina', ["...hhhhh....","..hHHHhhh...",".hHhhhhhhh..",".hhsSSSSsh..",".hhSeSSeSh..",".hhsSSSSs...","..h.dSSd....","...yYYYy....","..yYYYYYy...","..sYYVYYs...","..SyYYYyS...","..yYYYYYy...",".yYYYYYYYy..","...ss.ss....","...oo.oo...."], {**IS,'y':'#3f6f8a','Y':'#6aa6c0','V':'#ffc850'}, 0, luz(24, 22))
AD = {**SK,'s':'#b8866a','S':'#dcae8c','d':'#8a5c48','k':'#241a2e','K':'#463654','H':'#cfc8d2','w':'#e8e0d8','o':'#2a1c24','c':'#4a2a20','C':'#8a5636','L':'#b87c4c'}
def senta(im, f, z):
    if not z: st(im, [r.replace('k','c').replace('K','C') for r in ["kK........","kKLLL.....","kK........","kK........","kKLLL.....","kK........","kK........","kLLLLLLLLk","kKKKKKKKKk","kK......kK","kK......kK","kK......kK","kK......kK","kK......kK"]], 8, 19, AD)
    else: st(im, ["kKKKKKKk","kKKKKKKKk",".kkkkKKKk","......KKk","......KKk","......kKk","......oo."], 13, 26, AD)
still('adina', ["...kkkkk....","..kKKKKKk...",".kKKkkkkKk..",".kKHHHHHKk..",".kKsSSSSkk..",".kkSeSSeSk..",".kksSSSSsk..","..kKdSSdk...","..kKKkkKk...",".kKKKwKKKk..",".kKKKwKKKs..",".kKKKKKKSS..",".kKKKKKKKk..",".kKKKKKKKk..","............","............","............","............"], AD, -1, senta)
still('zimri', ["....hhhhh...","..hhHHhhhh..","..hHhhhhhh..","..hhsSSsSS..","..hsSSssSS..","..hsSSssS...","...dSSssc...","..cCCCCcCc..",".cCCCCCCcC..",".cCCCCCCcc..",".cCCCCCCc...",".cCCCCCCc...",".ncCCCCn....",".nnCCCCn....","..pPPpPP....","..pPPpPP....","..pPP.PPp...","..ooo.ooo..."], {**SK,'h':'#3a3448','H':'#5c5470','c':'#6a4a3a','C':'#946a52','n':'#4a3228','p':'#3d4152','P':'#565c70','o':'#2f2226'})
def candle(im, f, z):
    if z: st(im, ["f","F","w","w","w"] if f else ["F","f","w","w","w"], 23, 10, {'f':'#ff9a3a','F':'#ffe9a0','w':'#efe6d0'})
still('hadassa', ["...wwwww.....","..wWWWWWw....",".wWWWWWWWw...",".wWWsSSSsw.S.",".wWsSeSSew.S.",".wWssSSSsw.s.",".wWwdSmS.wws.",".wWWwwwwwBBw.",".wWbBBBBBBb..",".wWbBBBBBb...","wWWbBBBBBb...","wWWbYYYYYb...","wWwbBBBYBb...",".wwbBBBYBb...","..bbBBBBBb...","..bBBbBBBb...","..bBBbBBBb...",".bBBBbBBBBb..",".bBBBbBBBBb..","...ss..ss...."], {**SK,'w':'#b8b0c8','W':'#efeaf4','b':'#3a4a7a','B':'#5a70a8','Y':'#ffd860','m':'#a03a3a'}, -1, candle)
MI = {**SK,'h':'#3a2a3a','H':'#5e4658','w':'#5a4a52','W':'#8a7478','a':'#8a6458','A':'#b98a70','D':'#5c3e44','o':'#ffe9a0','c':'#3a2430'}
still('mae', ["...hhhhh....","..hHHhaAA...","..hAAaAAAD..",".haAAAAAAD..",".haoAAAoAD..",".haAAAAADD..","..haAccAD...","...aAAAAD...","..aaAAADaA..",".aAAALADAAa.",".aAALAcDAAa.","aAaAALADDaAa","aA.aAAAcD.aA","aA.aALAAD.aA","aA.aAAAAD.aA",".A.aAAAAD.A.","..aAAAAAAD..",".aAAAaAAAAD.",".aAAAaAAAADD","aaAAAAAAAADD"], {**MI,'L':'#e0b890'})
OIL = {'z':'#33283c','w':'#cfc4d8','W':'#fbf6ee','s':'#a8704e','S':'#d8a478','d':'#7e4c3a','e':'#1a0f1e','g':'#c98a2a','G':'#ffd860','r':'#a08a70','R':'#e0d0b0','k':'#7a6a6a','j':'#8a4a2a','J':'#c9793f'}
def oil(im, f, z):
    if z: st(im, ["..f..",".fFf.",".gGg.","gGFGg",".gGg.","..g.."] if f else [".f...",".fFf.",".gGg.","gGFGg",".gGg.","..g.."], 25, 14, {'g':'#c98a2a','G':'#ffd860','f':'#ff9a3a','F':'#fff6d0'})
still('sem', ["....wwww....","..wwWWWWw...","..wWWWWWWw..","..wsSSSSsw..","..wSeSSeSw..","..wsSSSSsw..","..wwSddSww..","..wWWWWWWw..","..wWWWWWWw..",".rRwWWWWwRr.","rRRRwWWwRRrz","rRRRRwwRRRzz","rRrRRRRRRrz.","rRrRRggRRr..","zRrRRRRRRr..","zrrRRRRRRr..",".rRRRRRRRr..",".rRRRrRRRr..",".rRRRrRRRr..",".rRRRrRRRRr.","rRRRRrRRRRr.","...ss...ss.."], OIL, -1, oil)

# ---------------------------------------------------------------- PARADAS: fogueira, tábua, sandálias, dono do nada
def fire(f):
    im = cv(24, 26); P = {'k':'#3a2028','K':'#6b3f2a','L':'#96603a','r':'#c23a1c','o':'#ff7a24','y':'#ffc850','w':'#fff6c0','g':'#6d6a74','G':'#98949c'}
    F = [["....r.....","...ro.....","...royr...","..royyo...","..oywyor..",".roywwyor.",".oywwwyor.","..oywwyo.."],["......r...",".....or...","...ryor...","..royyo...","..oywyor..",".roywwyor.",".oywwwyo..","..oywwyo.."],["..........","...r..r...","...ror....","..oyyor...",".roywyo...",".oywwyor..",".oywwwyor.","..oywwyo.."],[".....r....","....r.....","....oyr...","..royyo...","..oywyo...",".roywwyor.",".oywwwyor.","..oywwyo.."]][f]
    st(im, F, 7, 12, P); st(im, ["..LKk....kKL..","...LKKkkKKL...","gG.kKLKKLKk.gG","GgG.kk..kk.GgG"], 5, 20, P); return outline(im)
sheet('fogueira', [fire(f) for f in range(4)])
# Dag deitado e sentando (acordar), 24x20
DP = {'h':'#4a2a35','H':'#7d4a44','k':'#2f1a2a','s':'#f0b98d','S':'#ffd9b0','d':'#c98468','e':'#2a1230','b':'#2f68b8','B':'#5fa0e6','n':'#1f3f80','g':'#ffc850','G':'#ffe9a0','p':'#3a2c50','P':'#54426e','o':'#8a4a34'}
im = cv(24, 20); st(im, [".hhHHhh...............","hHHhhhhh..............","hhhhsSSs.gBBBb........","khhsdSSdggBBBbbPPpp.o.",".khsSSSsgsbbbbbPPPPpoo"], 1, 14, DP); a = outline(im)
im = cv(24, 20); st(im, ["...hh.hh.h..","..hHHhHHhh..",".hHHhhhhhhh.",".hhhhhhhsSh.",".hhhhsSSSSs.",".khhsSdSSds.","..khdSSSSs..","...kdsSSss..","...gggggg...","...bBBBbs...","..sbBBBbPPp.","..s.nbbPPPpo"], 4, 7, DP); sheet('dag_chao', [a, outline(im)])
# pássaro (a torre vira pássaros no fim) e pano esticado
sheet('passaro', [outline(np.array(Image.fromarray(x)), '#00000000') if False else x for x in [(lambda r: (lambda im: (st(im, r, 0, 1, {'w':'#fff6e0','g':'#e0c090'}), im)[1])(cv(9, 6)))(r) for r in (["ww.....ww",".www.www.","...wgw...","....g...."],[".........","...wgw...",".wwwgwww.","ww..g..ww"])]])

# ---------------------------------------------------------------- RETRATOS 40x40
def bgp(c):
    I = Image.new('RGBA', (40, 40)); d = ImageDraw.Draw(I); d.rectangle((0,0,39,39), fill=(*hx(c), 255))
    for r in range(0, 40, 2): d.line((0, r, 39, r), fill=(*[min(255, v+9) for v in hx(c)], 255))
    for k in range(6): d.line((0, 39-k, 39, 39-k), fill=(*[int(v*(.6+k*.06)) for v in hx(c)], 255))
    return I, d, (lambda s: (*hx(s), 255))
def base(d, C, sk, cl, ch, fw=11, top=7, jaw=33, neck=True):
    s, l, dk = sk
    d.ellipse((3,31,36,54), fill=C(INK)); d.ellipse((4,32,35,54), fill=C(cl)); d.arc((4,32,35,54), 200, 270, fill=C(ch), width=2)
    if neck: d.rectangle((16,27,24,35), fill=C(dk))
    d.ellipse((20-fw-1,top,20+fw+1,jaw+1), fill=C(INK)); d.ellipse((20-fw,top+1,20+fw,jaw), fill=C(s)); d.ellipse((20-fw+3,top+4,20+fw,jaw-2), fill=C(l)); d.arc((20-fw+1,top+2,20+fw,jaw), 70, 140, fill=C(dk), width=1)
def eyes(d, C, iris, brow, y=20, tilt=0, lid=0, xs=(14, 23), white='#ffffff', sad=0):
    for k, x in enumerate(xs):
        d.rectangle((x, y+lid, x+4, y+4), fill=C(white)); d.rectangle((x+1+(k == 0), y+lid, x+3+(k == 0), y+4), fill=C(iris)); d.point((x+2+(k == 0), y+1+lid), fill=(255,255,255,255)); d.line((x-1, y-1+lid, x+4, y-1+lid), fill=C(INK))
        a, b = (tilt, -tilt) if k == 0 else (-tilt, tilt); d.line((x-1, y-4+(-a if not sad else a), x+4, y-4+(-b if not sad else b)), fill=C(brow), width=2)
def nose(d, C, dk, m='#7a3434', w=4, y=26, my=30, smile=0):
    d.point((21, y), fill=C(dk)); d.point((22, y), fill=C(dk)); d.point((22, y-1), fill=C(dk)); d.line((20-w//2, my, 20+w//2+1, my), fill=C(m))
    if smile: d.point((20-w//2-1, my-smile), fill=C(m)); d.point((20+w//2+2, my-smile), fill=C(m))
def f_abrao():
    I, d, C = bgp('#3a3a34'); d.rectangle((0,1,11,39), fill=C('#5a4630')); d.rectangle((1,2,10,39), fill=C('#c8ac78')); d.rectangle((2,2,3,39), fill=C('#ecd8a4')); d.rectangle((8,2,10,39), fill=C('#8a7450')); d.rectangle((1,8,10,10), fill=C('#c05a40')); d.rectangle((3,0,4,1), fill=C('#a8703c')); d.rectangle((8,0,9,1), fill=C('#a8703c'))
    base(d, C, ('#b5785a','#d9a07a','#8a5644'), '#5b5f52', '#83886f', 12, 5); d.line((9,34,22,40), fill=C('#c05a40'), width=2)
    d.polygon([(8,23),(11,25),(14,28),(26,28),(29,25),(33,22),(33,33),(27,39),(20,40),(13,39),(8,33)], fill=C('#b4acb8')); d.polygon([(12,29),(29,29),(27,36),(20,39),(14,36)], fill=C('#e6e0e6')); d.line((17,31,23,31), fill=C('#8a4a44')); [d.line((x,33,x+(x-20)//5,37), fill=C('#b4acb8')) for x in (16,20,24)]
    d.polygon([(7,19),(7,10),(12,4),(20,2),(28,4),(33,10),(33,19),(31,13),(27,8),(14,8),(10,13)], fill=C('#b4acb8')); d.line([(10,10),(14,6),(22,4)], fill=C('#efeaf0'), width=2)
    eyes(d, C, '#3a4a5a', '#d8d0dc', 19, 0, 1); d.point((21,26), fill=C('#8a5644')); d.point((22,26), fill=C('#8a5644')); d.line((15,11,25,11), fill=C('#b5785a')); d.line((12,25,15,26), fill=C('#b5785a')); d.line((26,26,29,25), fill=C('#b5785a')); return I
def f_isca():
    I, d, C = bgp('#3a4a5a'); d.polygon([(4,40),(5,14),(11,4),(28,3),(35,13),(36,40)], fill=C('#4a1f24')); base(d, C, ('#c98a64','#f0bd94','#9a6248'), '#6a3a4a', '#a8626a', 11, 6); d.polygon([(13,33),(20,37),(27,33),(26,36),(20,40),(14,36)], fill=C('#e8dcc4'))
    d.polygon([(7,26),(6,13),(12,4),(26,2),(34,10),(34,26),(31,18),(29,11),(20,9),(15,13),(11,16),(9,22)], fill=C('#4a1f24')); d.line([(10,12),(14,7),(23,5)], fill=C('#8a3f38'), width=2); d.line([(31,9),(33,17)], fill=C('#8a3f38')); d.line([(6,28),(7,39)], fill=C('#8a3f38'))
    eyes(d, C, '#4a5a3a', '#4a1f24', 20, 0, 1); nose(d, C, '#9a6248', '#9a4444', 5, 26, 30); d.line((14,26,17,26), fill=C('#dca47c')); d.line((24,26,27,26), fill=C('#dca47c')); return I
def f_adina():
    I, d, C = bgp('#4a3040'); d.polygon([(2,40),(4,14),(12,2),(28,2),(36,14),(38,40)], fill=C('#241a2e')); base(d, C, ('#b8866a','#dcae8c','#8a5c48'), '#241a2e', '#463654', 11, 7); d.polygon([(8,22),(8,12),(14,6),(26,6),(32,12),(32,22),(30,14),(24,11),(16,11),(10,14)], fill=C('#cfc8d2')); d.line([(5,30),(6,14),(13,4),(27,4),(33,12)], fill=C('#463654'), width=2)
    d.polygon([(8,33),(14,32),(20,36),(26,32),(33,33),(34,40),(6,40)], fill=C('#241a2e')); d.line([(9,35),(20,38),(31,35)], fill=C('#463654'))
    eyes(d, C, '#5a4a3a', '#cfc8d2', 20, 1, 1); nose(d, C, '#8a5c48', '#8a4444', 5, 26, 30, 1); [d.line(q, fill=C('#b8866a')) for q in ((12,26,15,27),(26,27,29,26),(14,28,15,31),(27,28,26,31),(16,14,24,14))]; return I
def f_ofir():
    I, d, C = bgp('#5a4420'); base(d, C, ('#c28a68','#e6b590','#94614a'), '#8a5a24', '#d89a3c', 11, 7); d.polygon([(7,20),(6,10),(12,3),(20,4),(27,1),(34,8),(34,19),(30,13),(24,12),(20,14),(15,11),(10,15)], fill=C('#5a2f20')); d.line([(10,10),(15,6),(24,5)], fill=C('#96583a'), width=2); d.line((13,33,20,38), fill=C('#ffd070')); d.line((20,38,28,33), fill=C('#ffd070'))
    eyes(d, C, '#4a3a2a', '#5a2f20', 20, 0); nose(d, C, '#94614a', '#8a3a3a', 7, 26, 30, 1); d.line((18,31,23,31), fill=(255,255,255,255)); return I
def f_sem():
    I, d, C = bgp('#5a3a1a')
    for r, a in ((19,30),(15,40),(11,50)): d.ellipse((33-r,8-r,33+r,8+r), outline=(255,208,96,255) if r == 11 else (120,80,40,255))
    base(d, C, ('#a8704e','#d8a478','#7e4c3a'), '#a08a70', '#e0d0b0', 11, 6); d.polygon([(6,26),(6,12),(12,4),(26,3),(34,11),(34,26),(31,17),(26,9),(14,10),(9,17)], fill=C('#cfc4d8')); d.line([(9,12),(14,6),(24,5)], fill=C('#fbf6ee'), width=2)
    d.polygon([(8,23),(13,26),(17,28),(24,28),(28,26),(33,23),(32,36),(26,40),(14,40),(9,36)], fill=C('#cfc4d8')); d.polygon([(12,28),(29,28),(27,38),(20,40),(14,38)], fill=C('#fbf6ee')); d.line((17,30,23,30), fill=C('#7a3434')); [d.line((x,32,x+(x-20)//5,38), fill=C('#cfc4d8')) for x in (15,18,22,25)]
    eyes(d, C, '#8a5a1a', '#fbf6ee', 19, 1, 0, sad=1); d.line((13,25,16,26), fill=C('#a8704e')); d.line((25,26,28,25), fill=C('#a8704e')); d.point((21,25), fill=C('#7e4c3a')); d.point((22,25), fill=C('#7e4c3a')); return I
for n in ('abrao','isca','adina','ofir','sem'): globals()['f_'+n]().save(f'{OUT}/face_{n}.png')
