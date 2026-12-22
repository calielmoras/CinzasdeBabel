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

# ---------------------------------------------------------------- BOAZ
BP = {'h':'#2a1c24','H':'#4f3a3c','s':'#b5785a','S':'#d9a07a','d':'#8a5644','e':'#1a0f1e','b':'#3a2830','B':'#5a4040','c':'#5b5f52','C':'#83886f','n':'#3f4239','l':'#8a5a30','L':'#c08a4a','p':'#3b3346','P':'#544a5e','o':'#3a2420'}
BH = ["..hhhhhh..",".hHHHhhhh.",".hHhhhhhh.",".hhsSSSSs.",".hsSeSSeS.",".dsSSSSSs.",".bbSddSbb.",".bBBBBBBb.","..bBBBBb.."]
BHB = ["..hhhhhh..",".hHHHhhhh.",".hHhhhhhh.",".hhhhhhhh.",".hhhhhhhs.",".dhhhhhhs.",".bbhhhhbb.",".bbbbbbbb.","..bbbbbb.."]
BT = {'idle': ["..cCCLCCCc..",".cCCLCCCCCc.",".cCLCCCCCCc.",".sLCCCCCCns.",".SnCCCCCCnS.",".Sdlllllll S".replace(' ','d')[:12],"..nCCCCCCn.."],
      'run': [["..cCCLCCCc..",".cCCLCCCCCc.","ccCLCCCCCCcc","ssLCCCCCCnSS","S.nCCCCCCn.S","..llllllll..","..nCCCCCCn.."],["..cCCLCCCc..",".cCCLCCCCCc.",".cCLCCCCCcc.",".sLCCCCCCsS.","..nCCCCCCSS.","..llllllll..","..nCCCCCCn.."]],
      'air': ["S.cCCLCCCc.S","ScCCLCCCCCcS",".cCLCCCCCCc.","..LCCCCCCn..","..nCCCCCCn..","..llllllll..","..nCCCCCCn.."], 'climb': ["..cCCCCCCcSS",".cCCCCCCCCsS",".cCCCCCCCc..",".sCCCCCCCsSS","..nCCCCCnSS.","..llllllll..","..nCCCCCCn.."]}
BSIT = ["..cCCLCCCc..",".cCCLCCCCCc.",".cCLCCCCCCc.",".sLCCCCCCns.",".SSCCCCCSSd.","..llllllll..",".pPPPPPPPPoo",".pppppppPPoo"]
DO = {'a':'#6b3f2a','A':'#96603a','L':'#c08a50','d':'#43241e','g':'#ffc850','k':'#2a1420','q':'#3a1c18'}
DOOR = ["dLLLLLLLLLLd","dAaAAaAAaAAd","dAaAAaAAaAAd","dddddddddddd","dAaAAaAAaAAd","dAaAAaAAaAAd","dAaAAaAAgAAd","dAaAAaAgkgAd","dAaAAaAAgAAd","dAaAAaAAaAAd","dAaAAaAAaAAd","dddddddddddd","dAaAAaAAaAAd","dAaAAaAAaAAd","dAaqAaAAaqAd","dqaqqaAqaqqd","dqqqqqqqqqqd"]
def door_back(im, k, ty): st(im, DOOR, 6 if k < 10 else 5, ty-7+(1 if k in (4, 7) else 0), DO)
boaz = dict(head=BH, headb=BHB, tor=BT, pal=BP, back=door_back, sit=BSIT, sitback=lambda im: st(im, DOOR, 5, 15, DO))
sheet('boaz', person(boaz)); b2 = {k: v for k, v in boaz.items() if k not in ('back', 'sitback')}; sheet('boaz2', person(b2))

# ---------------------------------------------------------------- NOA
NP = {'t':'#a8306a','T':'#e05a90','y':'#ffc850','Y':'#fff0a0','h':'#1f1626','s':'#8a4f36','S':'#b87450','d':'#653626','e':'#1a0f1e','w':'#ffffff','v':'#2f6a6a','V':'#4fa098','c':'#e8c890','C':'#fff0cf','m':'#8a2a3a','p':'#7a3a20','P':'#b8602e','o':'#2f2030','r':'#d84a3a','g':'#8fd0c0'}
NH = ["...tTTTt..","..tTyTTyT.",".tTyTTyTTt",".tyTTyTTTt","tThhsSSSs.","tThsSeSSe.",".tyhSSSSS.","..ydsSmS.."]
NHB = ["...tTTTt..","..tTyTTyT.",".tTyTTyTTt",".tyTTyTTTt","tTyTTyTTt.","tTTyTTyts.",".tTTyTTss.","..yttttt.."]
def ntor(am):
    a, b, g = ('y','r','g') if am else ('V','V','V')
    return {'idle': [".vVcCCcVv.","svVCcCCVvs",f"sV{a}V{b}V{g}VVs",f"SVV{b}V{a}VVvS","..yyyyyy..",".pPPPPPPp."],
      'run': [[".vVcCCcVv.","svVCcCCVVs",f"sV{a}V{b}V{g}VVS",f"S.V{b}V{a}VV.S","..yyyyyy..",".pPPPPPPp."],[".vVcCCcVv.",".sVCcCCVs.",f".s{a}V{b}V{g}VSS",f"..V{b}V{a}VVS.","..yyyyyy..",".pPPPPPPp."]],
      'air': ["SvVcCCcVvS","svVCcCCVvs",f".V{a}V{b}V{g}VV.",f"..V{b}V{a}VVv.","..yyyyyy..",".pPPPPPPp."], 'climb': [".vVVVVVVsS",".vVVVVVVVS",".sVVVVVVv.",".SVVVVVsSS","..yyyyyy..",".pPPPPPPp."]}
def nsit(am):
    T = ntor(am)['idle'][:4]; return T+["..yyyyyy..",".pPPPPPPo.","ppPPPPPPoo"]
CL_ = {'r':'#d8434a','R':'#ff8a7a','w':'#f6e6bc','W':'#fffbe8','d':'#8a2a3a'}
def roll(im, k, ty):                                          # pano listrado enrolado nas costas
    st(im, [".rrwwrrww.","rRRWWRRWWr","rRRWWRRWWr",".ddwwddww."], 9, ty-1, CL_)
noa = dict(head=NH, headb=NHB, tor=ntor(True), pal=NP, sit=nsit(True)); sheet('noa', person(noa))
sheet('noa2', person(dict(head=NH, headb=NHB, tor=ntor(False), pal=NP, sit=nsit(False), back=roll, sitback=lambda im: st(im, [".rrwwrr.","rRRWWRRr","rRRWWRRr",".ddwwdd."], 7, 27, CL_))))

# ---------------------------------------------------------------- ICABODE
IP = {'h':'#8d8898','H':'#c5c0cc','s':'#c4997c','S':'#e6c3a2','d':'#947058','e':'#1a0f1e','r':'#262446','R':'#3d3a6a','l':'#5c5892','y':'#c98a2a','Y':'#ffd860','b':'#5a2430','B':'#8a3a40','q':'#e8d8b0','k':'#8a8aa0','o':'#4a3428','w':'#efe6d0'}
IH = ["...sSSSs.","..sSSSSSs","..sSSSSSs","..hsSSSSs","..hSeSSeS","..dsSSSSs","...HddHH.","...hHHHh.","....hHh.."]
IHB = ["...sSSSs.","..sSSSSSs","..sSSSSSs","..hsSSSSs","..hhsssss","..dhhssss","...hhhhh.","...hhhhh.","....hhh.."]
def itor(bk):
    B1, B2, B3 = ("bBBBb","bBYBb","bqqqb") if bk else ("RRlRR","RRlRR","RRlRR")
    return {'idle': [".rRwwwRr.","rRRRwRRRr","rR"+B1+"Rr","rR"+B2+"Rr","sR"+B3+"Rs","SrRklRRrS",".rRRkRRr.",".yYyyyYy.",".rRRRRRr."],
      'run': [[".rRwwwRr.","rRRRwRRRr","rR"+B1+"RR","sR"+B2+"Rs","S."+B3+".S",".rRklRRr.",".rRRkRRr.",".yYyyyYy.",".rRRRRRr."],[".rRwwwRr.",".rRRwRRr.",".r"+B1+"Rr",".s"+B2+"sS",".r"+B3+"r.",".rRklRRr.",".rRRkRRr.",".yYyyyYy.",".rRRRRRr."]],
      'air': ["SrRwwwRrS","sRRRwRRRs",".R"+B1+"R.",".r"+B2+"r.",".r"+B3+"r.",".rRklRRr.",".rRRkRRr.",".yYyyyYy.",".rRRRRRr."], 'climb': [".rRRRRRsS",".rRRRRRRS",".rRRRRRr.",".sRRRRRsS",".SrRRRrS.",".rRRRRRr.",".rRRRRRr.",".yYyyyYy.",".rRRRRRr."]}
def isit(bk): return itor(bk)['idle'][:6]+[".yYyyyYyr.","rRRRRRRRRr","rrRRRRRRoo"]
for n, bk in (('icabode', True), ('icabode2', False)): sheet(n, person(dict(head=IH, headb=IHB, tor=itor(bk), pal=IP, robe=True, sit=isit(bk))))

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
def bag(im, f, z):
    if not z: st(im, ["....aa...","..aaAAa..",".aAAAAAa.",".aALAAAAa",".aAAAAAAa","..aaaaaa."], 9, 23+f, {'a':'#7a5030','A':'#a87848','L':'#d8b078'}); st(im, ["G","g","g"], 11, 20+f, {'G':'#e8e8f0','g':'#9a9aac'}); st(im, ["bb","bb"], 15, 22+f, {'b':'#d9703e'})
still('lia', [".oo.....oo.","oOOoooooOOo",".oooOOOooo.","..oOOooooo.","..oosSSSso.","..osSeSSeo.","..ossSSSs..","...dsSmS...","...yYYYy...","..yYYYYYy..","..sYyYyYs..","..SyYYYyS..","...pPpPp...","...pp.pp...","...kk.kk..."], {**SK,'s':'#e0a884','S':'#ffd6b4','o':'#a8442e','O':'#e07a4a','m':'#a03a3a','y':'#3f6f8a','Y':'#6aa6c0','p':'#5a4636','P':'#7a604a','k':'#2f2226'}, 1, bag)
still('zimri', ["....hhhhh...","..hhHHhhhh..","..hHhhhhhh..","..hhsSSsSS..","..hsSSssSS..","..hsSSssS...","...dSSssc...","..cCCCCcCc..",".cCCCCCCcC..",".cCCCCCCcc..",".cCCCCCCc...",".cCCCCCCc...",".ncCCCCn....",".nnCCCCn....","..pPPpPP....","..pPPpPP....","..pPP.PPp...","..ooo.ooo..."], {**SK,'h':'#3a3448','H':'#5c5470','c':'#6a4a3a','C':'#946a52','n':'#4a3228','p':'#3d4152','P':'#565c70','o':'#2f2226'})
def candle(im, f, z):
    if z: st(im, ["f","F","w","w","w"] if f else ["F","f","w","w","w"], 23, 10, {'f':'#ff9a3a','F':'#ffe9a0','w':'#efe6d0'})
still('hadassa', ["...wwwww.....","..wWWWWWw....",".wWWWWWWWw...",".wWWsSSSsw.S.",".wWsSeSSew.S.",".wWssSSSsw.s.",".wWwdSmS.wws.",".wWWwwwwwBBw.",".wWbBBBBBBb..",".wWbBBBBBb...","wWWbBBBBBb...","wWWbYYYYYb...","wWwbBBBYBb...",".wwbBBBYBb...","..bbBBBBBb...","..bBBbBBBb...","..bBBbBBBb...",".bBBBbBBBBb..",".bBBBbBBBBb..","...ss..ss...."], {**SK,'w':'#b8b0c8','W':'#efeaf4','b':'#3a4a7a','B':'#5a70a8','Y':'#ffd860','m':'#a03a3a'}, -1, candle)
CLAY = {'a':'#8a6458','A':'#b98a70','L':'#e0b890','d':'#5c3e44','o':'#ffe9a0','c':'#3a2430','x':'#5a1f24'}
still('nata', ["....aaaa....","...aALAAa...","..aALAAAAd..","..aAoAAoAd..","..aAoAAoAd..","..aAAAAAdd..","...aAAxxd...","...aAAxAd...","..aaAAAdda..",".aAAALAAdAa.",".aAALAcAdAa.","aAaAALAAddAa","aA.aAAcAd.aA","aA.aALAAd.aA","aA.aAAAAd.aA",".A.aAAAAd.A.","...aAAAAd...","...aAdaAd...","...aA.aAd...","...aA.aAd...","..aAA.aAAd.."], CLAY)
OIL = {'w':'#cfc4d8','W':'#fbf6ee','s':'#a8704e','S':'#d8a478','d':'#7e4c3a','e':'#1a0f1e','g':'#c98a2a','G':'#ffd860','r':'#a08a70','R':'#e0d0b0','k':'#7a6a6a','j':'#8a4a2a','J':'#c9793f'}
def oil(im, f, z):
    if z: st(im, ["..f..",".fFf.",".gGg.","gGFGg",".gGg.","..g.."] if f else [".f...",".fFf.",".gGg.","gGFGg",".gGg.","..g.."], 25, 14, {'g':'#c98a2a','G':'#ffd860','f':'#ff9a3a','F':'#fff6d0'})
still('sem', ["....wwww....","..wwWWWWw...","..wWWWWWWw..","..wsSSSSsw..","..wSeSSeSw..","..wsSSSSsw..","..wwSddSww..","..wWWWWWWw..","..wWWWWWWw..",".rRwWWWWwRr.","rRRRwWWwRRrs","rRRRRwwRRRss","rRrRRRRRRrs.","rRrRRggRRr..","sRrRRRRRRr..","SrrRRRRRRr..",".rRRRRRRRr..",".rRRRrRRRr..",".rRRRrRRRr..",".rRRRrRRRRr.","rRRRRrRRRRr.","...ss...ss.."], OIL, -1, oil)

# ---------------------------------------------------------------- PARADAS: fogueira, tábua, sandálias, dono do nada
def fire(f):
    im = cv(24, 26); P = {'k':'#3a2028','K':'#6b3f2a','L':'#96603a','r':'#c23a1c','o':'#ff7a24','y':'#ffc850','w':'#fff6c0','g':'#6d6a74','G':'#98949c'}
    F = [["....r.....","...ro.....","...royr...","..royyo...","..oywyor..",".roywwyor.",".oywwwyor.","..oywwyo.."],["......r...",".....or...","...ryor...","..royyo...","..oywyor..",".roywwyor.",".oywwwyo..","..oywwyo.."],["..........","...r..r...","...ror....","..oyyor...",".roywyo...",".oywwyor..",".oywwwyor.","..oywwyo.."],[".....r....","....r.....","....oyr...","..royyo...","..oywyo...",".roywwyor.",".oywwwyor.","..oywwyo.."]][f]
    st(im, F, 7, 12, P); st(im, ["..LKk....kKL..","...LKKkkKKL...","gG.kKLKKLKk.gG","GgG.kk..kk.GgG"], 5, 20, P); return outline(im)
sheet('fogueira', [fire(f) for f in range(4)])
im = cv(24, 32); P = {'a':'#5a4a4e','A':'#86747a','L':'#b8a6a4','d':'#3a2c34','g':'#f0d8a0'}
st(im, ["...LLLLLLLL...","..LAAAAAAAAd..",".LAAAAAAAAAAd.",".LAggAgAggAAd.",".LAAAAAAAAAAd.",".LAgAggAgAgAd.",".LAAAAAAAAAAd.",".LAggAggAAgAd.",".LAAAAAAAAAad.",".LAgAgAggAAad.",".LAAAAAAAAaad.",".LAggAAgAgAad.",".LAAAAAAAaaad.",".LAAAaAAAaaad.",".aaaaaaaaaaad.","LAAAAAAAAAAAad","aaaaaaaaaaaaad"], 5, 14, P); sheet('tabua', [outline(im)])
im = cv(36, 12); P = {'a':'#7a4a30','A':'#b07a4a','r':'#d8434a','y':'#ffc850'}
for i, (x, s) in enumerate(((2,1),(8,1),(15,1),(21,1),(27,0),(31,0))): st(im, [".r..","aAAa","aaaa"] if s else ["r..","aAa"], x, 8 if s else 9, P)
st(im, ["y","y","r"], 13, 7, P); sheet('sandalias', [outline(im)])
# Dag deitado e sentando (acordar), 24x20
DP = {'h':'#4a2a35','H':'#7d4a44','k':'#2f1a2a','s':'#f0b98d','S':'#ffd9b0','d':'#c98468','e':'#2a1230','b':'#2f68b8','B':'#5fa0e6','n':'#1f3f80','g':'#ffc850','G':'#ffe9a0','p':'#3a2c50','P':'#54426e','o':'#8a4a34'}
im = cv(24, 20); st(im, [".hhHHhh...............","hHHhhhhh..............","hhhhsSSs.gBBBb........","khhsdSSdggBBBbbPPpp.o.",".khsSSSsgsbbbbbPPPPpoo"], 1, 14, DP); a = outline(im)
im = cv(24, 20); st(im, ["...hh.hh.h..","..hHHhHHhh..",".hHHhhhhhhh.",".hhhhhhhsSh.",".hhhhsSSSSs.",".khhsSdSSds.","..khdSSSSs..","...kdsSSss..","...gggggg...","...bBBBbs...","..sbBBBbPPp.","..s.nbbPPPpo"], 4, 7, DP); sheet('dag_chao', [a, outline(im)])
# Dag em queda, grande (para a cena de abertura): 40x40, 2 quadros
def bigfall(f):
    I = Image.new('RGBA', (48, 48)); d = ImageDraw.Draw(I); C = lambda s: (*hx(s), 255); w = [0, 1][f]
    d.line([(27,16),(37,5+w),(41,3+w)], fill=C(DP['s']), width=4); d.line([(17,17),(7,9-w),(4,9-w)], fill=C(DP['s']), width=4); d.line([(26,16),(33,9)], fill=C(DP['B']), width=6); d.line([(18,17),(11,12)], fill=C(DP['b']), width=6)
    d.line([(21,27),(14,37+w),(9,43)], fill=C(DP['p']), width=5); d.line([(27,27),(35,34),(36,43-w)], fill=C(DP['P']), width=5); d.ellipse((5,40,11,45), fill=C(DP['o'])); d.ellipse((33,41-w,39,46-w), fill=C(DP['o']))
    d.polygon([(16,14),(28,13),(30,28),(18,30)], fill=C(DP['b'])); d.polygon([(19,14),(27,13),(28,26),(22,27)], fill=C(DP['B'])); d.line([(17,25),(30,23)], fill=C(DP['g']), width=2)
    d.ellipse((13,2,33,20), fill=C(DP['s'])); d.ellipse((16,5,33,19), fill=C(DP['S']))
    d.polygon([(12,12),(9,4-w),(15,3),(14,-3),(21,1),(26,-4+w),(28,1),(35,-1),(33,8),(27,6),(24,9),(20,6),(17,12),(14,15)], fill=C(DP['h'])); d.line([(13,6),(18,3),(24,3)], fill=C(DP['H']), width=2)
    for x in (21, 28): d.line((x, 12, x+3, 12), fill=C(DP['e']), width=1); d.point((x, 11), fill=C(DP['e']))
    d.line((24,16,26,16), fill=C('#8a3a3a')); d.polygon([(16,15),(28,17),(30,15),(29,19),(18,19)], fill=C(DP['g']))
    return outline(np.array(I))
sheet('dag_queda', [bigfall(0), bigfall(1)])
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
def f_boaz():
    I, d, C = bgp('#3a3a34'); d.rectangle((1,2,12,39), fill=C('#43241e')); d.rectangle((2,3,11,39), fill=C('#96603a')); [d.line((x,3,x,39), fill=C('#6b3f2a')) for x in (4,8)]; d.rectangle((2,14,11,15), fill=C('#43241e'))
    base(d, C, ('#b5785a','#d9a07a','#8a5644'), '#5b5f52', '#83886f', 12, 5); d.line((9,34,22,40), fill=C('#c08a4a'), width=3)
    d.polygon([(8,24),(11,25),(14,28),(26,28),(29,25),(33,23),(32,33),(26,38),(14,38),(9,33)], fill=C('#2a1c24')); d.polygon([(12,29),(28,29),(26,35),(20,37),(14,35)], fill=C('#4f3a3c')); d.line((17,31,23,31), fill=C('#8a4a44'))
    d.polygon([(7,18),(7,9),(13,3),(27,3),(33,9),(33,18),(31,12),(24,9),(14,9),(10,13)], fill=C('#2a1c24')); d.line([(11,8),(16,5),(23,5)], fill=C('#5a4648'), width=2)
    eyes(d, C, '#3a2a2a', '#2a1c24', 19, 0, 1); d.point((21,26), fill=C('#8a5644')); d.point((22,26), fill=C('#8a5644')); d.line((28,21,30,25), fill=C('#e8b898')); return I
def f_noa():
    I, d, C = bgp('#6a2448'); base(d, C, ('#8a4f36','#b87450','#653626'), '#2f6a6a', '#4fa098', 11, 7); 
    d.polygon([(6,40),(4,20),(8,16),(11,28),(12,40)], fill=C('#a8306a')); d.polygon([(6,22),(6,11),(12,3),(25,2),(33,9),(34,19),(30,13),(12,14)], fill=C('#a8306a')); d.polygon([(8,18),(8,11),(14,5),(24,4),(31,9),(32,14),(12,12)], fill=C('#e05a90'))
    for a, b in (((10,8),(18,13)),((17,4),(26,12)),((25,3),(33,12))): d.line([a, b], fill=C('#ffc850'), width=2)
    d.line([(6,24),(8,38)], fill=C('#ffc850')); d.line([(11,15),(10,20)], fill=C('#1f1626'), width=2); eyes(d, C, '#2a6a4a', '#1f1626', 20, 1); nose(d, C, '#653626', '#8a2a3a', 5, smile=1); d.line((18,31,23,31), fill=(255,255,255,255))
    d.ellipse((30,24,34,30), outline=C('#ffd860')); 
    for x, c in ((12,'#ffd860'),(17,'#d84a3a'),(23,'#8fd0c0'),(28,'#ffd860')): d.line((x,33,x,36), fill=C('#c98a2a')); d.rectangle((x-1,36,x+1,39), fill=C(c))
    return I
def f_icabode():
    I, d, C = bgp('#232242'); base(d, C, ('#c4997c','#e6c3a2','#947058'), '#262446', '#5c5892', 10, 4, 33); d.polygon([(12,33),(20,39),(28,33),(26,40),(14,40)], fill=C('#efe6d0'))
    d.polygon([(9,18),(8,24),(12,27),(11,20)], fill=C('#8d8898')); d.polygon([(31,18),(32,24),(29,27),(29,20)], fill=C('#8d8898')); d.polygon([(12,27),(17,28),(24,28),(29,26),(27,34),(20,38),(14,33)], fill=C('#8d8898')); d.polygon([(15,29),(26,29),(24,34),(20,36),(16,33)], fill=C('#c5c0cc')); d.line((17,30,23,30), fill=C('#7a3434'))
    d.arc((12,7,22,14), 200, 280, fill=(255,240,220,255)); eyes(d, C, '#4a4a7a', '#8d8898', 18, 0, 1); d.line((16,14,24,14), fill=C('#c4997c')); d.point((21,25), fill=C('#947058')); d.point((22,25), fill=C('#947058')); d.line((13,24,16,25), fill=C('#c4997c')); d.line((25,25,28,24), fill=C('#c4997c'))
    for x in range(5, 36, 4): d.rectangle((x, 37-(abs(x-20)//7), x+2, 38-(abs(x-20)//7)), fill=C('#c98a2a'))
    return I
def f_sem():
    I, d, C = bgp('#5a3a1a')
    for r, a in ((19,30),(15,40),(11,50)): d.ellipse((33-r,8-r,33+r,8+r), outline=(255,208,96,255) if r == 11 else (120,80,40,255))
    base(d, C, ('#a8704e','#d8a478','#7e4c3a'), '#a08a70', '#e0d0b0', 11, 6); d.polygon([(6,26),(6,12),(12,4),(26,3),(34,11),(34,26),(31,17),(26,9),(14,10),(9,17)], fill=C('#cfc4d8')); d.line([(9,12),(14,6),(24,5)], fill=C('#fbf6ee'), width=2)
    d.polygon([(8,23),(13,26),(17,28),(24,28),(28,26),(33,23),(32,36),(26,40),(14,40),(9,36)], fill=C('#cfc4d8')); d.polygon([(12,28),(29,28),(27,38),(20,40),(14,38)], fill=C('#fbf6ee')); d.line((17,30,23,30), fill=C('#7a3434')); [d.line((x,32,x+(x-20)//5,38), fill=C('#cfc4d8')) for x in (15,18,22,25)]
    eyes(d, C, '#8a5a1a', '#fbf6ee', 19, 1, 0, sad=1); d.line((13,25,16,26), fill=C('#a8704e')); d.line((25,26,28,25), fill=C('#a8704e')); d.point((21,25), fill=C('#7e4c3a')); d.point((22,25), fill=C('#7e4c3a')); return I
def f_tirza():
    I, d, C = bgp('#34404e'); d.polygon([(6,40),(5,16),(12,5),(27,4),(35,14),(35,40)], fill=C('#5a3a34')); base(d, C, ('#c28a68','#e6b590','#94614a'), '#8b8794', '#c6c2c8', 10, 7); d.polygon([(8,30),(8,12),(14,5),(20,5),(13,14),(11,30)], fill=C('#5a3a34')); d.polygon([(20,5),(29,6),(33,14),(32,28),(29,14)], fill=C('#5a3a34')); d.line([(11,12),(16,7)], fill=C('#8a5c4a'), width=2)
    eyes(d, C, '#4a5a7a', '#5a3a34', 20, 1, 1, sad=1); [d.line((x,26,x+3,26), fill=C('#b87a70')) for x in (14,24)]; nose(d, C, '#94614a', w=3, my=30); d.rounded_rectangle((13,33,20,40), 2, fill=C('#e6a090')); d.rounded_rectangle((21,33,28,40), 2, fill=C('#e6b590')); [d.line((x,34,x,38), fill=C('#94614a')) for x in (15,18,23,26)]; d.point((17,33), fill=C('#bfe6ff')); d.point((25,34), fill=C('#bfe6ff')); return I
def f_ofer():
    I, d, C = bgp('#40403a'); base(d, C, ('#c28a68','#e6b590','#94614a'), '#54503f', '#79745a', 12, 7); d.polygon([(7,18),(8,9),(15,4),(27,4),(33,10),(33,18),(29,11),(18,10),(11,14)], fill=C('#6a5a50')); d.polygon([(8,25),(14,28),(26,28),(32,24),(30,33),(20,36),(10,33)], fill=C('#6a5a50')); d.line((17,30,23,30), fill=C('#7a3434')); eyes(d, C, '#4a4a3a', '#6a5a50', 20, 1, 1, sad=1); d.point((21,26), fill=C('#94614a')); d.point((22,26), fill=C('#94614a'))
    d.line((2,33,38,37), fill=C('#b08a50'), width=2)
    for x, y, r in ((4,34,5),(35,33,5),(14,38,4),(26,39,5)): d.ellipse((x-r,y-r+1,x+r,y+r), fill=C('#4a4650')); d.ellipse((x-r+1,y-r+2,x+r-1,y+r-1), fill=C('#98949c')); d.line((x-2,y-2,x,y-3), fill=C('#d8d4d6'))
    return I
def f_judite():
    I, d, C = bgp('#5a3a34'); base(d, C, ('#c28a68','#e6b590','#94614a'), '#6b3038', '#994a48', 12, 7, 34); d.polygon([(5,28),(6,11),(13,3),(27,3),(34,11),(35,28),(31,15),(9,15)], fill=C('#6a5a7a')); d.line([(9,11),(15,6),(25,6)], fill=C('#94849e'), width=2); d.line((9,15,31,15), fill=C('#94849e')); eyes(d, C, '#5a3a2a', '#5a4a4a', 21, 0, 0); nose(d, C, '#94614a', w=4, y=27, my=31); d.line((13,27,15,27), fill=C('#e09a80')); d.line((25,27,28,27), fill=C('#e09a80')); d.polygon([(14,36),(27,36),(30,40),(11,40)], fill=C('#e6dcc8')); return I
def f_abner():
    I, d, C = bgp('#2a2236'); base(d, C, ('#b98a70','#dcb494','#8a604c'), '#2f2438', '#4e3c58', 10, 9, 34); d.rectangle((9,0,31,11), fill=C('#2f2438')); d.rectangle((11,0,29,9), fill=C('#4e3c58')); d.rectangle((7,11,33,14), fill=C('#2f2438')); d.line((11,9,29,9), fill=C('#c98a2a')); d.polygon([(12,28),(28,28),(26,37),(20,40),(14,37)], fill=C('#ece8ee')); d.line((17,30,23,30), fill=C('#7a3434')); [d.line((x,32,x,37), fill=C('#a9a2b0')) for x in (16,20,24)]; eyes(d, C, '#3a3a4a', '#cfc8d2', 21, 1); d.point((21,26), fill=C('#8a604c')); d.point((22,26), fill=C('#8a604c')); return I
def f_jubal():
    I, d, C = bgp('#2f3a34'); base(d, C, ('#c28a68','#e2b592','#94614a'), '#3f4a3a', '#5f6e52', 11, 6); d.polygon([(5,24),(4,12),(8,13),(10,3),(16,6),(20,1),(26,5),(33,3),(32,10),(37,13),(33,24),(31,14),(25,11),(20,13),(14,11),(10,15)], fill=C('#7a5a3a')); d.line([(11,8),(17,8)], fill=C('#a88458'), width=2); d.line([(24,7),(30,7)], fill=C('#a88458')); eyes(d, C, '#5a4a4a', '#7a5a3a', 19, 1, 2, white='#f0d8d0', sad=1); [d.line((x,25,x+4,25), fill=C('#a06a70')) for x in (14,23)]; [d.line((x+1,26,x+3,26), fill=C('#b88070')) for x in (14,23)]; nose(d, C, '#94614a', w=3, y=27, my=31); d.ellipse((3,33,13,43), fill=C('#b87a24')); d.ellipse((4,34,11,42), fill=C('#ffcf50')); return I
def f_lia():
    I, d, C = bgp('#2f5a7a'); [d.ellipse(b, fill=C('#a8442e')) for b in ((1,2,13,14),(27,2,39,14))]; [d.ellipse(b, fill=C('#e07a4a')) for b in ((3,3,9,9),(29,3,35,9))]; base(d, C, ('#e0a884','#ffd6b4','#b87a5c'), '#3f6f8a', '#6aa6c0', 12, 8, 34); d.polygon([(7,22),(7,12),(14,5),(26,5),(33,12),(33,22),(30,15),(25,12),(22,16),(18,12),(14,16),(10,17)], fill=C('#a8442e')); d.line([(12,9),(18,7),(25,8)], fill=C('#e07a4a'), width=2)
    eyes(d, C, '#3a6a4a', '#a8442e', 20, 0); [d.rectangle((x+1,20,x+3,25), fill=C('#3a6a4a')) for x in (15,23)]; [d.point((x,21), fill=(255,255,255,255)) for x in (17,25)]; nose(d, C, '#b87a5c', '#a03a3a', 4, 27, 30, 1); [d.point(p, fill=C('#c98060')) for p in ((12,26),(14,27),(27,27),(29,26))]; return I
def f_zimri():
    I, d, C = bgp('#3a2f34'); [d.line((0,y,39,y), fill=C('#5a464a')) for y in range(4,40,7)]; [d.line((x+(y//7%2)*5,y,x+(y//7%2)*5,y+7), fill=C('#5a464a')) for y in range(4,40,7) for x in range(3,40,10)]
    base(d, C, ('#c28a68','#e6b590','#94614a'), '#6a4a3a', '#946a52', 11, 7); d.polygon([(7,22),(7,10),(14,3),(27,3),(34,11),(33,20),(29,11),(23,14),(18,10),(12,17),(9,24)], fill=C('#3a3448')); d.line([(11,9),(17,6),(24,6)], fill=C('#5c5470'), width=2); eyes(d, C, '#4a3a5a', '#3a3448', 20, 1, 0, sad=1)
    d.rounded_rectangle((14,27,29,34), 3, fill=C('#94614a')); d.rounded_rectangle((14,27,28,33), 3, fill=C('#e6b590')); [d.line((x,27,x,32), fill=C('#c28a68')) for x in (17,21,25)]; return I
def f_hadassa():
    I, d, C = bgp('#2a3a6a'); [d.line((20,14,20+int(26*math.cos(a)),14+int(26*math.sin(a))), fill=C('#4a5c94')) for a in np.arange(0,6.3,.39)]; d.polygon([(4,40),(5,14),(12,3),(28,3),(35,14),(36,40)], fill=C('#b8b0c8')); d.polygon([(7,40),(7,15),(13,5),(27,5),(33,15),(33,40)], fill=C('#efeaf4')); base(d, C, ('#c28a68','#e6b590','#94614a'), '#3a4a7a', '#5a70a8', 9, 9, 33); d.polygon([(4,40),(7,14),(11,16),(12,40)], fill=C('#efeaf4')); d.polygon([(29,16),(33,14),(36,40),(28,40)], fill=C('#efeaf4')); d.line([(12,17),(12,38)], fill=C('#b8b0c8')); d.line([(28,17),(28,38)], fill=C('#b8b0c8')); eyes(d, C, '#3a5a9a', '#6a4a3a', 20, 1, 0, sad=1); nose(d, C, '#94614a', '#a03a3a', 3, 26, 30); d.rectangle((19,30,22,31), fill=C('#5a1f24')); d.line((20,35,20,40), fill=C('#ffd860')); return I
def f_nata():
    I, d, C = bgp('#3a2c30'); d.ellipse((5,30,34,52), fill=C('#5c3e44')); d.ellipse((7,6,32,34), fill=C(INK)); d.ellipse((8,7,31,33), fill=C('#8a6458')); d.ellipse((9,8,27,28), fill=C('#b98a70')); d.ellipse((11,9,20,17), fill=C('#e0b890'))
    for x in (13, 23): d.rectangle((x-1,17,x+4,24), fill=C('#3a2430')); d.rectangle((x,18,x+3,23), fill=C('#ffd070')); d.rectangle((x+1,19,x+2,21), fill=(255,255,255,255))
    d.line([(21,27),(25,32)], fill=C('#5a1f24'), width=1); d.line([(12,10),(10,16),(13,20)], fill=C('#5c3e44')); d.line([(28,12),(26,16)], fill=C('#5c3e44')); d.line((17,28,21,28), fill=C('#3a2430')); return I
def f_tabua():
    I, d, C = bgp('#2e262e'); d.polygon([(6,38),(6,9),(10,4),(30,4),(34,9),(34,38)], fill=C('#5a4a4e')); d.polygon([(8,38),(8,10),(11,6),(29,6),(32,10),(32,38)], fill=C('#86747a')); d.line([(8,10),(11,6),(29,6)], fill=C('#c8b6b4')); r = np.random.default_rng(4)
    for y in range(11, 36, 5):
        x = 11
        while x < 28: w = int(r.integers(2, 6)); d.line((x,y,min(29,x+w),y), fill=C('#f0d8a0')); r.random() < .5 and d.line((x,y,x,y+2), fill=C('#f0d8a0')); x += w+2
    d.line([(24,6),(22,13),(25,19)], fill=C('#4a3a40')); return I
for n in ('boaz','noa','icabode','sem','tirza','ofer','judite','abner','jubal','lia','zimri','hadassa','nata','tabua'): globals()['f_'+n]().save(f'{OUT}/face_{n}.png')
# a porta de Boaz, que fica aberta com Natã (sala 5-6)
im = cv(14, 20); st(im, DOOR, 1, 2, DO); sheet('boaz_porta', [outline(im)])
