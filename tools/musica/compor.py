# TRILHA DE BABEL — partituras. Temas:
#   DAG   desce como quem cai e para num grau que não resolve ("quem sou eu?"). Só resolve no final.
#   SINAR lamento em segunda aumentada, sempre voltando ao mesmo lugar.
#   BOAZ  passos pesados, três notas iguais e um tropeço.   NOA  salta e foge.   ICABODE  cantochão que anda de lado.
#   SEM   quartas que sobem; cada repetição começa um grau acima, sem nunca chegar.
import sys
from multiprocessing import Pool
from motor import Song
DAG ="5:1.5 3:.5 2:1 1:1 | 2:3 r:1 | 5:1.5 3:.5 4:1 1:1 | 2:4"
DAG2="5:1.5 6:.5 5:1 3:1 | 4:2 2:2 | 3:1.5 2:.5 1:1 7,:1 | 2:4"
DAGF="5:1.5 3:.5 2:1 1:1 | 2:2 5:2 | 8:1.5 7:.5 5:1 3:1 | 2:2 1:2"
SIN ="1:1 2:.5 3:.5 2:1 1:1 | 7,:1 1:3 | 3:1 4:.5 5:.5 4:1 3:1 | 2:2 1:2"
SIN2="5:1.5 6:.5 5:1 4:1 | 3:1 2:1 3:2 | 4:1 3:.5 2:.5 1:1 2:1 | 1:4"
BOA ="1:1 1:1 1:1 5,:1 | 1:1 2:1 3:2 | 3:1 3:1 2:1 1:1 | 7,:2 1:2"
NOA6="5:.5 8:1 7:.5 5:1 | 6:.5 5:1 3:.5 2:1 | 3:.5 5:1 4:.5 3:.5 2:.5 | 1:2 r:1"
NOA ="5:.5 8:.75 7:.25 5:.5 6:.5 5:.5 3:.5 2:.5 | 3:.5 5:.5 4:.5 3:.5 2:1 r:1 | 5:.5 8:.75 9:.25 8:.5 7:.5 5:.5 6:.5 4:.5 | 5:3 r:1"
ICA ="1:2 2:1 1:1 | 3:2 2:2 | 4:2 3:1 2:1 | 1:4"
SEM ="1:2 4:2 | 5:3 4:1 | 2:2 5:2 | 6:4 | 3:2 6:2 | 7:3 6:1 | 5:2 4:2 | 5:4"

def title():
    s=Song('title',66,24,root=62,mode='aeol',rev=3.4,seed=3,lufs=-20)
    P="1 5 3 7 1 4 6 5"
    s.arp('harp',P,0,'0245 3425',.5,o=-1,v=.42); s.mel('piano',DAG+' | '+DAG2,0,1,.5,1.4)
    s.pad('viola',"1 4 6 5",4,center=60,v=.33); s.bass('cb',P,8,'1:4',v=.45)
    s.arp('harp',P,8,'0245 6542',.5,o=-1,v=.45); s.mel('recT',DAG+' | '+DAG2,8,0,.62,dbl=('solov',12,.35)); s.pad(['cello','viola','violin'],P,8,center=64,v=.36)
    Q="4 1 6 3 4 5 1sus 1"; s.arp('harp',Q,16,'0243 5342',.5,o=-1,v=.42); s.pad(['cello','viola','violin'],Q,16,center=62,v=.42); s.bass('cb',Q,16,'1:4',v=.45)
    s.mel('solov',"8:2 7:1 5:1 | 5:4 | 6:2 5:1 3:1 | 3:2 2:2 | 4:2 5:1 6:1 | 5:4 | 2:4 | r:4",16,0,.5); s.mel('piano',"r:4 | r:2 5:1 3:1 | 2:4 | r:4 | r:4 | r:4 | 5:1.5 3:.5 2:1 1:1 | 2:4",16,1,.42,1.4)
    s.perc('gong',5,0,.4,send=.6); s.perc('gong',5,32,.4,send=.6); return s
def fall():                                                     # fora de ALL: a gravação está em fonte/music_fall.ogg e entra no fim da abertura (cenas.py)
    s=Song('fall',60,3,root=62,mode='aeol',rev=3.6,seed=4,loop=False,tail=4.,lufs=-17)
    for k,(m,t) in enumerate([(74,0),(77,.6),(81,1.3),(84,2.2),(86,3.2),(89,4.2)]): s.note('vlntr',m,t,8-t,.35+k*.05,swell=0)
    for k in range(32): 
        t=k*.25; m=[86,81,77,74,72,69,65,62][k%8]-(k//8)*5; s.note('harp',m,t,.6,.3+k*.013)
    for k in range(16): s.note('cellosp',38+(k//4)*[0,1,3,5][k//4]//3,4+k*.25,.2,.35+k*.035)
    s.mel('solov',"5:1.5 3:.5 2:1 1:1 | 2:2.6",0,1,.5); s.note('cellotr',38,3,5,.6,swell=0); s.note('cb',38,4,4,.6,swell=0)
    s.perc('cym',6,4.4,.8,send=.4,g=.6)
    for ins,i,g in (('bd',3,1.8),('gong',3,.8),('giant',4,1.6),('timp',8,1.2)): s.perc(ins,i,8.0,1.,send=.6,g=g)
    s.note('tubL',50,8,3,.6); s.note('glass',86,8.6,3,.4); return s
def sinar():
    s=Song('sinar',70,32,root=62,mode='hij',rev=3.2,seed=5,lufs=-21)
    P="1 1 7 1 4 4 2 1"
    for b in (0,8,16,24): s.bass('cb',P,b,'1:4',v=.42)
    s.arp('harp',P,0,'0..2 ..4.',.5,o=-1,v=.38); s.arp('harp',P,8,'0.32 .4.2',.5,o=-1,v=.38); s.arp('harp',P,24,'0.32 .4.2',.5,o=-1,v=.38)
    s.mel('recB',SIN+' | '+SIN2,4,0,.62); s.mel('bowpsal',"r:4 | r:2 5:2 | r:4 | r:2 3:2",8,1,.3)
    s.mel('solov',SIN+' | '+SIN2,16,1,.48); s.pad(['cello','viola'],P,8,center=58,v=.28); s.pad(['cello','viola','violin'],P+' '+P,16,center=60,v=.3)
    s.mel('recT',"5:2 4:1 3:1 | 2:4 | r:2 1:1 2:1 | 1:4",26,0,.45)
    s.groove({'fr':'x.......o.......'},8,24,v=.42); s.groove({'frm':'....-.......-.-.'},16,14,v=.4)
    for b in (0,12,24): s.note('tub',62,b*4,4,.32)
    for b in (6,15,22,30): s.perc('nep',0,b*4+2,.28,pan=.5,send=.8,g=.5)
    s.perc('ocean',0,0,.25,pan=-.3,g=.4); s.perc('ocean',1,64,.25,pan=.3,g=.4); return s
def sand():
    s=Song('sand',88,32,root=62,mode='dor',rev=2.2,seed=6)
    P="1 4 1 7 1 4 3 5"; Q="3 7 4 1 3 7 4 5"
    s.arp('strum',P,0,'0.21 .213',.5,v=.45,ring=1.6); s.arp('strum',P,8,'0.21 .213',.5,v=.45,ring=1.6); s.arp('strum',Q,16,'0.21 3213',.5,v=.45,ring=1.6); s.arp('strum',P,24,'0.21 .213',.5,v=.48,ring=1.6)
    s.bass('cbpz',"1 4 3 5",4,'1:1.5 5:1.5 1:1',v=.6); s.bass('cbpz',P,8,'1:1.5 5:1.5 1:1',v=.6) ; s.bass('cbpz',Q,16,'1:1.5 5:1.5 8:1',v=.6); s.bass('cbpz',P,24,'1:1.5 5:1.5 1:1',v=.6)
    s.mel('recT',DAG+' | '+DAG2,8,0,.66); s.mel('harp',"r:2 5:.5 3:.5 2:.5 1:.5",3,1,.4)
    s.mel('flute',"3:1 5:1 7:2 | 7:1 6:1 5:2 | 4:1 5:1 6:1 5:1 | 3:4 | 3:1 5:1 8:2 | 7:1 6:1 5:1 7:1 | 6:2 4:2 | 5:4",16,0,.5); s.pad(['cello','viola'],Q,16,center=60,v=.34)
    s.mel('recT',DAG+' | '+DAG2,24,0,.62,dbl=('psal',12,.35)); s.pad(['cello','viola','violin'],P,24,center=62,v=.34)
    s.groove({'fr':'x.....o...x.....','frm':'....-......-..-.'},4,28,v=.5); s.groove({'shk':'-.-.o.-.'},8,24,v=.5); s.groove({'dum':'x.....x...o.....','tek':'....o.......o.-.'},16,16,v=.42); return s
def kiln():
    s=Song('kiln',100,32,root=57,mode='phr',rev=2.,seed=7)
    P="1 1 2 1 1 7 2 1"; Q="4 1 6 2 4 1 2 5m"
    for b,p in ((0,P),(8,P),(16,Q),(24,P)):
        s.arp('cellosp',p,b,'0.00 2.00 0.00 1.02',.25,o=-1,v=.46,ring=.8); s.bass('cbpz',p,b,'1:1.5 1:1.5 5:1',v=.6)
    s.mel('bsn',BOA,4,0,.62); s.mel('bsn',BOA+' | '+BOA,8,0,.62,dbl=('cello',0,.7)); 
    s.mel('horn',"1:3 2:1 | 3:4 | 6:3 5:1 | 2:4 | 1:3 2:1 | 3:2 5:2 | 6:2 5:2 | 5:4",16,0,.5); s.pad('viola',Q,16,center=60,v=.36)
    s.mel('tranh',BOA+' | '+BOA,24,1,.5,1.6); s.mel('cello',"5:4 | 5:2 4:2 | 6:4 | 5:4 | 5:4 | 4:4 | 6:2 5:2 | 1:4",24,0,.42); s.pad('vlntr',P,24,center=66,v=.26)
    s.groove({'anv':'x.......-.......','fr':'x.....x.....o...'},0,32,v=.5); s.groove({'dum':'x..x..x...x.....','tek':'....o.......o.o.','ka':'..-...-..-....-.'},8,24,v=.5); s.groove({'bd':'x...............','anf':'............x...'},16,16,v=.5); return s
def aqua():
    s=Song('aqua',108,40,beats=3,root=62,mode='dor',rev=3.2,seed=8,lufs=-19.5)
    P="1 3 4 1 6 4 7 1"; Q="4 7 3 6 4 7 1 1"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,P)): s.arp('harp',p,b,'024354',.5,o=-1,v=.42)
    s.mel('psal',NOA6+' | '+NOA6,8,0,.5,1.3,trans=12); s.mel('flute',NOA6+' | '+NOA6.replace('1:2 r:1','5:2 r:1'),8,0,.5)
    s.mel('oca',"6:2 5:1 | 4:2 r:1 | 5:2 7:1 | 3:3 | 6:2 5:1 | 4:1 5:1 7:1 | 8:3 | r:3",16,0,.5); s.pad(['cello','viola'],Q,16,center=60,v=.36); s.bass('cb',Q,16,'1:3',v=.42)
    s.mel('chime',"5:3 | 7:3 | 6:3 | 5:3 | 3:3 | 6:3 | 4:3 | 5:3",24,1,.4,2.); s.bass('cbpz',P,24,'1:2 5:1',v=.5); s.pad(['cello','viola','violin'],P,24,center=62,v=.3)
    s.mel('flute',NOA6+' | '+NOA6,32,0,.52,dbl=('bowpsal',12,.4)); s.bass('cbpz',P,32,'1:2 5:1',v=.55); s.pad(['cello','viola'],P,32,center=60,v=.32)
    s.groove({'frm':'o...-.-.o.-.'},8,32,v=.42); s.groove({'shd':'..-...-.....'},16,24,v=.45); s.perc('ocean',0,0,.3,g=.4); s.perc('ocean',2,60,.3,g=.4); return s
def wood():
    s=Song('wood',104,32,root=59,mode='aeol',rev=1.8,seed=9)
    P="1 1 6 7 1 4 2 5"; Q="3 7 6 5 3 7 4 5m"
    for b,p in ((0,P),(8,P),(16,Q),(24,P)): s.arp('cellopz',p,b,'0.2. 1.20 .3.2 1...',.25,o=-1,v=.52,ring=1.2)
    s.mel('bsn',"1:.75 3:.25 5:1 4:.5 3:.5 2:1 | 1:.5 7,:.5 1:1 r:2 | 1:.75 3:.25 6:1 5:.5 4:.5 3:1 | 2:2 r:2 | 1:.75 3:.25 5:1 8:1 7:.5 5:.5 | 6:1 4:1 r:2 | 4:.5 3:.5 2:.5 1:.5 7,:1 2:1 | 1:2 r:2",8,0,.6)
    s.mel('strum',DAG+' | '+DAG2,16,1,.52,1.4); s.pad(['cello','viola'],Q,16,center=57,v=.36); s.mel('recB',"r:4 | r:2 2:.5 3:.5 5:1 | r:4 | r:2 5:.5 4:.5 2:1 | r:4 | r:2 7:.5 5:.5 3:1 | r:4 | 2:2 r:2",16,0,.5)
    s.mel('bsn',"1:.75 3:.25 5:1 4:.5 3:.5 2:1 | 1:.5 7,:.5 1:1 r:2 | 1:.75 3:.25 6:1 5:.5 4:.5 3:1 | 2:2 r:2 | 1:.75 3:.25 5:1 8:1 7:.5 5:.5 | 6:1 4:1 r:2 | 4:.5 3:.5 2:.5 1:.5 7,:1 2:1 | 1:2 r:2",24,0,.56,dbl=('bala',12,.8)); s.pad('viola',P,24,center=62,v=.3)
    s.bass('cbpz',P,8,'1:2 5:2',v=.55); s.bass('cbpz',Q,16,'1:2 5:2',v=.55); s.bass('cbpz',P,24,'1:2 5:2',v=.55)
    s.groove({'log':'x..o..x...o.-...','shk':'-.o.-.o.'},4,28,v=.5); s.groove({'frm':'....x.......x..-','logh':'...-...-..-...-.'},16,16,v=.45); return s
def city():
    s=Song('city',80,32,root=60,mode='phr',rev=2.8,seed=10,lufs=-19.5)
    P="1 2 1 7 1 6 2 1"; Q="6 3 4 1 6 3 2 5m"
    for b,p in ((0,P),(8,P),(16,Q),(24,P)): s.arp('tranh',p,b,'0..2 .1.3',.5,o=-1,v=.45,ring=1.7); s.bass('cb',p,b,'1:3 5:1',v=.45)
    s.mel('cello',BOA+' | '+"5:2 4:1 3:1 | 2:4 | 3:2 2:1 1:1 | 1:4",8,0,.6); s.pad('viola',P,8,center=62,v=.28)
    s.mel('solov',"6:3 5:1 | 5:4 | 4:2 3:2 | 3:1 2:1 1:2 | 6:3 7:1 | 8:4 | 7:2 6:2 | 5:4",16,0,.5); s.pad(['cello','viola'],Q,16,center=58,v=.38); s.mel('cello',"3:4 | 3:4 | 1:4 | 1:4 | 3:4 | 5:4 | 4:4 | 2:4",16,0,.38)
    s.mel('recB',BOA+' | '+"5:2 4:1 3:1 | 2:4 | 3:2 2:1 1:1 | 1:4",24,0,.6,dbl=('cello',0,.6)); s.pad(['viola','violin'],P,24,center=66,v=.28)
    s.groove({'dum':'x.....o.x.......','tek':'....o.......o..-'},4,28,v=.42); s.groove({'fr':'x...............'},0,32,v=.45); s.groove({'tams':'........-.......'},8,24,v=.4)
    for b in (0,8,16,24): s.note('tub',60,b*4,4,.3)
    return s
def split():
    s=Song('split',126,48,beats=3.5,root=61,mode='aeol',rev=2.,seed=11,lufs=-18.5)
    P="1 1 6 6 4 4 5m 5m"; Q="3 3 7 7 1 1 6 5m"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,P)): s.arp('cellosp',p,b,'0202130',.5,o=-1,v=.5,ring=.8); s.bass('cbpz',p,b,'1:1 5:1 1:1.5',v=.6)
    s.mel('recT',"5:1 8:1 7:1.5 | 5:3.5 | 6:1 5:1 3:1.5 | 1:3.5 | 4:1 6:1 5:1.5 | 4:3.5 | 5:1 4:1 2:1.5 | 2:3.5",8,0,.62)
    s.mel('violin',"3:2 5:1.5 | 7:3.5 | 7:2 6:1.5 | 5:3.5 | 5:2 6:1.5 | 8:3.5 | 6:3.5 | 5:3.5",16,0,.5); s.pad(['cello','viola'],Q,16,center=58,v=.4)
    s.mel('strum',"5:1 8:1 7:1.5 | 5:3.5 | 6:1 5:1 3:1.5 | 1:3.5 | 4:1 6:1 5:1.5 | 4:3.5 | 5:1 4:1 2:1.5 | 2:3.5",24,1,.5,1.5); s.mel('cello',"1:3.5 | 5:3.5 | 6:3.5 | 5:3.5 | 4:3.5 | 6:3.5 | 5:3.5 | 7:3.5",24,-1,.45)
    s.mel('violin',"3:2 5:1.5 | 7:3.5 | 7:2 6:1.5 | 5:3.5 | 5:2 6:1.5 | 8:3.5 | 6:3.5 | 5:3.5",32,0,.52,dbl=('horn',-12,.8)); s.pad(['cello','viola'],Q,32,center=58,v=.42)
    s.mel('recT',"5:1 8:1 7:1.5 | 5:3.5 | 6:1 5:1 3:1.5 | 1:3.5 | 4:1 6:1 5:1.5 | 4:3.5 | 5:1 4:1 2:1.5 | 2:3.5",40,0,.6,dbl=('violin',0,.6))
    s.groove({'dum':'x.......x.....','tek':'....o.......o.'},4,44,v=.5); s.groove({'fr':'x.......x.....','shk':'-.-.o.-.-.o.-.'},16,32,v=.5); s.groove({'bd':'x.............'},32,16,v=.55); return s
def market():
    s=Song('market',116,40,root=62,mode='hij',rev=1.8,seed=12,lufs=-18.5)
    P="1 1 2 1 1 7 2 1"; Q="4 4 1 1 7 7 2 1"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,P)): s.arp('strum',p,b,'0.21 2.12',.5,v=.5,ring=1.3); s.bass('cbpz',p,b,'1:1.5 1:.5 5:2',v=.6)
    s.mel('tranh',NOA+' | '+NOA.replace('5:3 r:1','1:3 r:1'),8,0,.56,1.3); s.mel('sax',"4:1 5:.5 6:.5 5:1 4:1 | 3:.5 4:.5 5:3 | 3:1 4:.5 5:.5 4:1 3:1 | 2:.5 3:.5 1:3 | 7,:1 1:.5 2:.5 3:1 2:1 | 1:.5 2:.5 7,:3 | 2:1 3:.5 4:.5 3:1 2:1 | 1:4",16,0,.5)
    s.mel('recT',NOA+' | '+NOA.replace('5:3 r:1','1:3 r:1'),24,0,.6,dbl=('psal',12,.4)); s.pad(['cello','viola'],Q,16,center=60,v=.3)
    s.mel('sax',NOA+' | '+NOA.replace('5:3 r:1','1:3 r:1'),32,0,.48,dbl=('strum',0,.9)); s.pad(['cello','viola','violin'],P,32,center=62,v=.34)
    s.groove({'dum':'x..x....x.......','tek':'......x.....x...','ka':'..-..-....-..-.-'},2,38,v=.55); s.groove({'tam':'....o.......o...','clap':'............x...'},8,32,v=.5); s.groove({'shk':'-.o.-.o.'},16,24,v=.5); s.groove({'fr':'x.......x.......'},24,16,v=.45); return s
def garden():
    s=Song('garden',96,40,beats=3,root=60,mode='lyd',rev=3.4,seed=13,lufs=-20)
    P="1 2M 1 5 6 2M 4 5"; Q="3 6 2M 5 3 6 5 1"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,P)): s.arp('harp',p,b,'0..2.4',.5,o=-1,v=.42); 
    for b,p in ((8,P),(16,Q),(24,P),(32,P)): s.arp('psal',p,b,'..3.5.',.5,o=0,v=.3)
    s.mel('oca',"5:2 3:1 | #4:3 | 3:1 2:1 1:1 | 2:3 | 3:2 5:1 | 6:3 | 5:1 3:1 1:1 | 2:3".replace('#4','4'),8,0,.52); s.mel('flute',"5:2 6:1 | 8:3 | 6:2 4:1 | 5:3 | 5:2 6:1 | 8:2 9:1 | 7:3 | 8:3",16,0,.5); s.pad(['cello','viola'],Q,16,center=60,v=.34)
    s.mel('solov',"5:2 3:1 | 4:3 | 3:1 2:1 1:1 | 2:3 | 3:2 5:1 | 6:3 | 5:1 3:1 1:1 | 2:3",24,1,.44); s.bass('cbpz',P,24,'1:3',v=.5); s.pad(['cello','viola'],P,24,center=60,v=.32)
    s.mel('oca',"5:2 3:1 | 4:3 | 3:1 2:1 1:1 | 2:3 | 3:2 5:1 | 6:3 | 5:1 3:1 2:1 | 1:3",32,0,.5,dbl=('glass',12,.7)); s.pad(['cello','viola','violin'],P,32,center=62,v=.3); s.bass('cbpz',P,32,'1:3',v=.5)
    s.groove({'shd':'....-...-...'},8,32,v=.4); s.groove({'fcym':'x...........'} if False else {'frm':'o.......-...'},16,24,v=.36); return s
def dark():
    s=Song('dark',58,20,root=57,mode='phr',rev=4.8,seed=14,lufs=-23,tail=8)
    s.bass('orgP',"1 1 1 2 1 1 6 7 1 1",0,'1:8',per=2,o=-1,v=.4)
    for i,b in enumerate((0,24,52)): s.perc('didg',i,b,.4,pan=-.2+.2*i,send=.5,g=.6)
    s.mel('recB',ICA,2,0,.52); s.mel('org',"1:2 2:1 1:1 | 3:2 2:2 | 4:2 3:1 2:1 | 1:4",8,0,.4,dbl=('org',7,.55)); s.mel('recB',"5:2 4:1 3:1 | 2:4 | 1:2 2:1 7,:1 | 1:4",14,0,.5)
    for b,m in ((1,76),(5.5,81),(10,77),(13,72),(17.5,76)): s.note('bowvib',m,b*4,5,.42)
    for b,i in ((3,0),(7,3),(12,1),(18,2)): s.perc('cym',i,b*4+1,.35,pan=.4,send=.7,g=.35)
    s.mel('piano',"5:1.5 3:.5 2:1 1:1 | 2:4",12,1,.32,1.8); s.mel('piano',"r:2 5:.5 3:.5 2:1",19,1,.26,1.8)
    for b in (0,40): s.perc('gong',5,b,.4,send=.7,g=.8)
    return s
def summit():
    s=Song('summit',84,32,root=62,mode='mix',rev=3.2,seed=15,lufs=-19)
    P="1 1 5 4 6 7 1 5"; Q="4 7 1 6 4 7 5 5M"
    for b,p in ((0,P),(8,P),(16,Q),(24,P)): s.arp('harp',p,b,'0245 6542',.5,o=-1,v=.42); s.bass('cb',p,b,'1:4',v=.46)
    s.mel('horn',SEM,8,-1,.5); s.pad(['cello','viola','violin'],P,0,center=62,v=.3); s.pad(['cello','viola','violin'],P,8,center=64,v=.36)
    s.mel('violin',"8:2 7:1 6:1 | 5:4 | 6:2 5:1 4:1 | 3:4 | 4:2 5:1 6:1 | 7:4 | 8:2 9:2 | 9:4",16,0,.48); s.pad(['cello','viola'],Q,16,center=60,v=.4); s.mel('horn',"1:4 | 7,:4 | 1:4 | 3:4 | 4:4 | 2:4 | 5:4 | 5:4",16,-1,.42)
    s.mel('horn',SEM,24,-1,.56,dbl=('violin',12,.7)); s.pad(['cello','viola'],P,24,center=60,v=.42); s.mel('chime',"8:4 | r:4 | 7:4 | r:4 | 8:4 | r:4 | 9:4 | r:4",24,0,.4,2)
    s.groove({'fr':'x.......o.......'},8,24,v=.45); s.groove({'bd':'x...............','tams':'....-.......-...'},16,16,v=.45)
    for b in (0,16): s.note('tub',62,b*4,4,.34)
    s.perc('cym',6,15*4-1,.4,g=.4); return s
def boss():
    s=Song('boss',140,48,root=62,mode='harm',rev=2.2,seed=16,lufs=-17)
    P="1 1 5 6 6 5 1 5"; Q="1 5 6 5 4 b2 5 5"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,P)):
        s.arp('cellosp',p,b,'0020 0310 0020 0132',.25,o=-1,v=.5,ring=.7); s.bass('cbpz',p,b,'1:.75 1:.75 1:.5 5:1 1:1',v=.62)
    for b,p in ((8,P),(16,Q),(32,Q),(40,P)): s.arp('vlnsp',p,b,'..3. ..3. ..5. ..4.',.25,o=0,v=.4,ring=.7)
    s.mel('horn',SEM,8,-1,.62,dbl=('tbn',-12,.8)); s.pad('cellotr',P,8,center=50,v=.34,lo=38,hi=64)
    s.mel('violin',"8:3 7:1 | 7:2 5:2 | 6:3 8:1 | 7:4 | 8:2 9:1 10:1 | 9:3 8:1 | 7:2 9:2 | 9:4",16,0,.56,dbl=('solov',0,.6)); s.pad(['cello','viola'],Q,16,center=57,v=.44)
    s.mel('org',"1:2 4:2 | 5:3 4:1 | 2:2 5:2 | 6:4 | 3:2 6:2 | 7:3 6:1 | 5:2 4:2 | 5:4",24,0,.6,dbl=('org',-12,.8)); s.pad('vlntr',P,24,center=69,v=.32,lo=60,hi=86)
    s.mel('violin',"8:3 7:1 | 7:2 5:2 | 6:3 8:1 | 7:4 | 8:2 9:1 10:1 | 9:3 8:1 | 7:2 9:2 | 9:4",32,0,.58,dbl=('horn',-12,.9)); s.pad(['cello','viola'],Q,32,center=57,v=.48)
    s.mel('horn',SEM,40,-1,.66,dbl=('violin',24,.7)); s.pad(['cello','viola'],P,40,center=57,v=.46); s.mel('tbn',"1:4 | 1:4 | 5,:4 | 6,:4 | 6,:4 | 5,:4 | 1:4 | 5,:4",40,-1,.55)
    s.groove({'gia':'x..x..x...x.....','gis':'....o..-....o.-.'},0,48,v=.55); s.groove({'dum':'x...x...x...x...','tek':'..o...o...o...oo'},8,40,v=.45); s.groove({'bdf':'x...............','anf':'....x.......x...'},16,32,v=.5)
    for b in (7,15,23,31,39,47): s.perc('cym',4,b*4+1.5,.5,g=.5)
    for b in (0,16,32): s.note('tubL',62,b*4,4,.45)
    return s
def heart():
    s=Song('heart',56,16,root=62,mode='ion',rev=4.,seed=17,lufs=-22,tail=8)
    P="1 5 6 4 1 5 4 4"; s.mel('piano',DAG+' | '+DAG2,0,0,.46,1.7,trans=12); s.bass('piano',P,0,'1:2 5:2',o=-1,v=.36)
    s.mel('piano',DAG+' | '+DAG2,8,0,.44,1.7,trans=12); s.bass('piano',P,8,'1:1 5:1 8:1 5:1',o=-1,v=.34); s.pad(['cello','viola','violin'],P,8,center=62,v=.3); s.mel('recT',"r:4 | r:4 | r:4 | r:2 5:1 6:1 | 5:4 | r:4 | r:2 4:1 3:1 | 2:4",8,0,.4)
    s.perc('ocean',0,0,.25,g=.35); s.perc('ocean',2,32,.25,g=.35); return s
def collapse():
    s=Song('collapse',72,14,root=62,mode='aeol',rev=3.6,seed=18,loop=False,tail=4,lufs=-17)
    P="1 6 4 5M 6 7 1M 1M"; s.pad(['cello','viola','violin'],P,0,center=62,v=.5,gain=1.1); s.arp('cellosp',"1 6 4 5M 6 7",0,'0020 0310 0020 0132',.25,o=-1,v=.45,ring=.7); s.bass('cb',P,0,'1:4',v=.6)
    s.mel('horn',"1:2 5:2 | 3:3 1:1 | 4:2 6:2 | 5:4",0,-1,.6); s.mel('violin',"5:1.5 3:.5 2:1 1:1 | 5:4 | 4:1.5 6:.5 8:1 6:1 | #7:4 | 8:2 9:1 10:1 | 9:3 8:1 | 8:8",0,0,.6)
    s.groove({'gia':'x..x..x...x.....','bdf':'x.......x.......'},0,6,v=.6)
    for b in (0,2,4,6): s.perc('gong',3 if b in(0,6) else 2,b*4,.7,send=.6,g=.7); s.perc('cym',5,b*4+2,.5,g=.5)
    s.mel('harp',"1:.5 3:.5 5:.5 8:.5 10:.5 12:.5 15:3",6,0,.5,2,trans=0); s.mel('piano',"5:1.5 3:.5 2:1 1:1 | 2:4 | 5:1.5 3:.5 2:1 1:1 | 2:4",8,1,.42,1.7); s.pad(['cello','viola'],"4 7 4 1",8,center=60,v=.3); return s
def ending():
    s=Song('ending',74,48,root=62,mode='ion',rev=3.,seed=19,lufs=-20)
    P="1 5 6 4 1 5 4 5"; Q="6 3 4 1 6 3 4 5"
    s.mel('piano',DAG+' | '+DAG2,0,1,.46,1.5); s.arp('harp',P,0,'0..2 .4.2',.5,o=-1,v=.38)
    s.arp('harp',P,8,'0245 3425',.5,o=-1,v=.42); s.mel('cello',BOA+' | '+BOA,8,0,.56); s.pad('viola',P,8,center=62,v=.28); s.bass('cbpz',P,8,'1:2 5:2',v=.5)
    s.arp('strum',Q,16,'0.21 .213',.5,v=.45,ring=1.6); s.mel('recT',NOA+' | '+NOA,16,0,.56); s.bass('cbpz',Q,16,'1:1.5 5:1.5 1:1',v=.55); s.pad(['cello','viola'],Q,16,center=60,v=.3)
    s.mel('org',ICA+' | '+"5:2 4:1 3:1 | 2:2 3:2 | 4:2 3:1 2:1 | 2:4",24,0,.34); s.mel('recB',ICA+' | '+"5:2 4:1 3:1 | 2:2 3:2 | 4:2 3:1 2:1 | 2:4",24,0,.5); s.arp('harp',P,24,'0..2 .4.2',.5,o=-1,v=.38); s.bass('cb',P,24,'1:4',v=.42)
    for b,p in ((32,P),(40,"1 5 6 4 1 5 4 1")): s.arp('harp',p,b,'0245 6542',.5,o=-1,v=.44); s.pad(['cello','viola','violin'],p,b,center=64,v=.4); s.bass('cb',p,b,'1:4',v=.48)
    s.mel('violin',DAG+' | '+DAG2,32,0,.52,dbl=('flute',12,.5)); s.mel('violin',DAGF+' | '+DAGF,40,0,.54,dbl=('horn',-12,.7)); s.mel('piano',DAGF+' | '+DAGF,40,1,.42,1.5)
    s.groove({'fr':'x.......o.......','shk':'-...o...'},16,8,v=.42); s.groove({'fr':'x.......o...-...','bd':'x...............'},32,14,v=.42); return s
ALL=[title,sinar,sand,kiln,aqua,wood,city,split,market,garden,dark,summit,boss,heart,collapse,ending]
def run(f): return f().done()
if __name__=='__main__':
    A=[f for f in ALL if not sys.argv[1:] or f.__name__ in sys.argv[1:]]
    with Pool(4) as p:
        for r in p.imap_unordered(run,A,1): print('%-9s %6.1fs pico %.2f  %.1f LUFS  %d KB'%r,flush=True)
