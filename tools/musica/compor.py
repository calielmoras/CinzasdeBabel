# TRILHA DE BABEL — partituras. Uma distopia trágica: o peso do que cada um fez, e uma torre que cresce em cima disso. Temas:
#   DAG   desce como quem cai e para num grau que não resolve ("quem sou eu?"). Só resolve no final.
#   SINAR lamento em segunda aumentada, sempre voltando ao mesmo lugar.
#   ABRAO  passos pesados, três notas iguais e um tropeço.   NOA  salta e foge.   ICABODE  cantochão que anda de lado.
#   SEM   quartas que sobem; cada repetição começa um grau acima, sem nunca chegar.
#   CULPA um semitom que aperta e solta, no grave. Na loucura é só o que sobra.
#   BATIDA uma, espera, duas: a porta que alguém não abriu (Song.batida). Liga o título, a conversa com Sem, a luta e o final.
# O peso sobe com os andares: tambor distante na cidade, coro nos fornos, metais na divisão, tudo junto na luta.
# As três partes da luta (boss, boss2, boss3) têm o mesmo tamanho e a mesma harmonia: o jogo troca de uma para outra no meio do compasso.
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
NAIPE=['cello','viola','violin']; CORO=['coroO','coroO','coroA']

def title():                                                    # um coração, uma pergunta ao piano, e a torre inteira respondendo
    s=Song('title',63,28,root=62,mode='aeol',rev=3.8,seed=3,lufs=-19)
    P="1 5 6 7 1 4 6 5M"; Q="1 1 5 4 6 7 1 5M"
    s.pulso(0,12,.42); s.bass('cbtr',"1 1 6 5",0,'1:4',v=.4); s.pad('coroO',P,0,center=55,v=.36,lo=45,hi=66); s.mel('piano',DAG+' | '+DAG2,0,1,.5,1.4); s.note('glass',86,10,6,.3); s.note('glass',81,26,5,.3)
    s.arp('cellosp',P,8,'0.0. 0.00 0.0. 0010',.25,o=-1,v=.36,ring=.8); s.bass('cb',P,8,'1:4',v=.55); s.mel('horn',DAG+' | '+DAG2,8,-1,.52); s.pad(['vlatr','vlntr','vlntr'],P,8,center=66,v=.36,lo=56); s.pad('coroO',P,8,center=57,v=.42,lo=45,hi=69)
    s.groove({'bom':'x...............'},8,8,v=.45); s.groove({'tai':'x.....o.x..o..o.'},12,4,v=.42); s.sobe(16,7,.8,.8); s.batida(7,.5,45); s.batida(26,.55)
    for b in (16,20): s.golpe(b,.85)
    s.mel('tpt',SEM,16,0,.56); s.mel('violin',SEM,16,1,.6,dbl=('horn',-12,1.)); s.pad(['coroA','coroA','coroA'],Q,16,center=66,v=.6,lo=55,hi=80); s.bass('tuba',Q,16,'1:4',v=.6); s.bass('orgFP',Q,16,'1:4',v=.5); s.pad(['tbn','cello','viola'],Q,16,center=55,v=.5,lo=46,hi=70)
    s.arp('cellosp',Q,16,'0020 0310 0020 0132',.25,o=-1,v=.5,ring=.8); s.groove({'tai':'x.....x.x..x..x.','bom':'x.......x.......','cx':'....-..-....-.oo'},16,8,v=.55)
    s.golpe(24,.7,4); s.pulso(24,4,.45); s.mel('piano',"5:1.5 3:.5 2:1 1:1 | 2:4 | r:4 | r:4",24,1,.46,1.4); s.pad('coroO',"1 b2M 1 1",24,center=55,v=.38,lo=45,hi=66); s.bass('cb',"1 1 1 1",24,'1:4',v=.45); s.note('solov',86,101,8,.26); return s
def sinar():                                                    # a cidade das cinzas: lamento, vento e tambores que não chegam
    s=Song('sinar',66,32,root=62,mode='hij',rev=3.8,seed=5,lufs=-20.5)
    P="1 1 7 1 4 4 2 1"
    for b in (0,8,16,24): s.bass('cb',P,b,'1:4',v=.5); s.pad('coroO',P,b,center=55,v=.3 if b<16 else .42,n=2 if b<8 else 3,lo=45,hi=67)
    s.arp('harp',P,0,'0..2 ..4.',.5,o=-1,v=.34); s.arp('harp',P,8,'0.32 .4.2',.5,o=-1,v=.36); s.mel('cello',SIN+' | '+SIN2,4,0,.58)
    s.mel('solov',"r:4 | r:2 5:2 | r:4 | r:2 3:2",12,1,.3); s.mel('oboe',SIN,12,0,.4)
    s.arp('cellosp',P,16,'0... 0..0 0... 0.10',.25,o=-1,v=.34,ring=.9); s.mel('violin',SIN+' | '+SIN2,16,0,.54,dbl=('solov',12,.6)); s.pad(['vlatr','vlntr'],P,16,center=64,v=.3,n=2,lo=57)
    s.mel('horn',"1:3 2:1 | 1:4 | 1:3 7,:1 | 1:4",20,-1,.46); s.mel('recT',"5:2 4:1 3:1 | 2:4 | r:2 1:1 2:1 | 1:4",28,0,.42); s.mel('cello',SIN,24,0,.5,dbl=('coroA',0,.75)); s.pad('vlatr',P,24,center=60,v=.24,n=2,lo=52)
    s.groove({'tai':'x.......o.......'},8,24,v=.36); s.groove({'tai':'......o.....o.o.','frm':'....-.......-.-.'},16,10,v=.4); s.groove({'bom':'x...............'},16,8,v=.42)
    for b in (0,12,24): s.note('tub',62,b*4,4,.36)
    s.perc('gongs',8,0,.5,send=.6,g=.5); s.sobe(16,6,.45); s.perc('gongs',8,64,.55,send=.6,g=.5); s.cochicho(10,.3,-.5,0); s.cochicho(29,.3,.5,1); return s
def sand():                                                     # andar 1: a subida começa, com pressa de alguma coisa que vem atrás
    s=Song('sand',96,36,root=62,mode='aeol',rev=2.6,seed=6,lufs=-18.5)
    P="1 5 6 7 1 4 6 5M"; Q="6 7 1 1 6 7 4 5M"
    for b,p in ((0,P),(8,P),(16,Q),(24,P)): s.arp('cellosp',p,b,'0.00 1.0. 0.02 .010',.25,o=-1,v=.44,ring=.8); s.bass('cbpz',p,b,'1:1.5 1:1.5 5:1',v=.55)
    s.arp('strum',P,8,'0.21 .213',.5,v=.4,ring=1.5); s.mel('recT',DAG+' | '+DAG2,8,0,.62); s.pad(['cello','viola'],P,8,center=57,v=.34); s.mel('horn',"r:4 | r:4 | r:4 | r:2 5:2 | r:4 | r:4 | 6:4 | 5:4",0,-1,.4)
    s.mel('violin',"3:1 5:1 8:2 | 7:1 9:1 7:2 | 8:3 7:1 | 5:4 | 3:1 5:1 8:2 | 7:1 9:1 10:2 | 8:2 6:2 | 5:4",16,0,.54,dbl=('horn',-12,.95)); s.pad('coroA',Q,16,center=62,v=.44,lo=52,hi=76); s.bass('tuba',Q,16,'1:4',v=.42)
    s.mel('tpt',DAG+' | '+DAG2,24,0,.48,dbl=('viola',0,.9)); s.pad(['cello','vlatr','vlntr'],P,24,center=62,v=.38); s.pad('coroO',P,24,center=57,v=.36,lo=46,hi=68)
    s.arp('cellosp',"1 5 6 7",32,'0.00 1.0. 0.02 .010',.25,o=-1,v=.36,ring=.8); s.mel('piano',DAG,32,1,.42,1.5); s.bass('cb',"1 5 6 7",32,'1:4',v=.45)
    s.groove({'fr':'x.....x...x.....','frm':'....-......-..-.'},4,28,v=.5); s.groove({'dum':'x.....x...o.....','tek':'....o.......o.-.'},8,24,v=.42); s.groove({'tai':'x..x..x...x...o.'},16,16,v=.5); s.groove({'bom':'x...............','cxp':'....x.......x.xx'},16,16,v=.45)
    s.sobe(16,5); s.golpe(16,.65,4); s.sobe(24,4); s.golpe(24,.6,4); return s
def kiln():                                                     # andar 2, os fornos: trabalho forçado, bigorna e coro de homens
    s=Song('kiln',104,40,root=57,mode='phr',rev=2.4,seed=7,lufs=-18.5)
    P="1 1 2 1 1 6 2 1"; Q="4 1 6 2 4 1 2 5m"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,P)): s.arp('cellosp',p,b,'0.00 2.00 0.00 1.02',.25,o=-1,v=.48,ring=.8); s.bass('cbsp',p,b,'1:.5 1:1 1:.5 1:1 5:1',v=.55,gain=1.1)
    s.mel('bsn',BOA,4,0,.6,dbl=('cello',0,.8)); s.mel('tbn',BOA+' | '+BOA,8,0,.58,dbl=('tuba',-12,.9)); s.pad('coroO',P,8,center=52,v=.44,n=2,lo=43,hi=62)
    s.mel('horn',"1:3 2:1 | 3:4 | 6:3 5:1 | 4:4 | 1:3 2:1 | 3:2 5:2 | 6:2 4:2 | 5:4",16,0,.56); s.pad('coroA',Q,16,center=60,v=.5,lo=48,hi=74); s.pad(['cello','vlatr'],Q,16,center=57,v=.38); s.bass('orgFP',Q,16,'1:4',v=.4)
    s.arp('tbnst',P,24,'0... ..0. ..0. ....',.25,o=0,v=.5,ring=1.); s.arp('hornst',P,24,'2... ..2. ..2. ....',.25,o=0,v=.5,ring=1.); s.mel('tranh',BOA+' | '+BOA,24,1,.46,1.6); s.pad('vlntr',P,24,center=69,v=.32); s.bass('tuba',P,24,'1:4',v=.5)
    s.mel('tbn',BOA+' | '+BOA,32,0,.62,dbl=('coroA',0,1.1)); s.mel('violin',"5:4 | 5:2 4:2 | 6:4 | 5:4 | 5:4 | 4:4 | 6:2 4:2 | 5:4",32,1,.46); s.pad(['cello','viola'],P,32,center=57,v=.42)
    s.groove({'anv':'x.......-.......','fr':'x.....x.....o...'},0,40,v=.52); s.groove({'dum':'x..x..x...x.....','tek':'....o.......o.o.'},8,32,v=.45); s.groove({'tai':'x.....x.....x.o.','anf':'............x...'},16,24,v=.55); s.groove({'bom':'x.......x.......'},24,16,v=.5)
    for b in (16,24,32): s.sobe(b,5); s.golpe(b,.7,4)
    return s
def aqua():                                                     # andar 3, o aqueduto: a água que afogou todo mundo ainda está aqui
    s=Song('aqua',104,48,beats=3,root=62,mode='aeol',rev=3.8,seed=8,lufs=-19.5)
    P="1 6 4 1 6 4 7 1"; Q="4 1 6 5M 4 7 1 5M"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,P)): s.arp('harp',p,b,'024354',.5,o=-1,v=.4)
    for b in (0,8,24,40): s.bass('cb',P,b,'1:3',v=.5)
    s.pad('coroO',P,0,center=57,v=.32,n=2,lo=46,hi=68); s.mel('flute',NOA6+' | '+NOA6.replace('1:2 r:1','5:2 r:1'),8,0,.48,dbl=('psal',12,.6)); s.pad(['cello','viola'],P,8,center=57,v=.34)
    s.mel('cello',"6:2 5:1 | 5:3 | 3:2 1:1 | 2:3 | 6:2 5:1 | 4:1 5:1 7:1 | 8:3 | 7:3".replace('7:3','#7:3'),16,0,.58); s.pad(['cello','vlatr','vlntr'],Q,16,center=62,v=.36); s.bass('cb',Q,16,'1:3',v=.55); s.pad('coroO',Q,16,center=60,v=.4,lo=48,hi=72)
    s.mel('chime',"5:3 | 6:3 | 6:3 | 5:3 | 3:3 | 6:3 | 4:3 | 5:3",24,1,.4,2.); s.mel('solov',"r:3 | r:3 | 4:1 5:1 6:1 | 5:3 | r:3 | r:3 | 4:1 3:1 2:1 | 1:3",24,1,.4); s.pad('coroA',P,24,center=62,v=.34,lo=52,hi=74)
    s.mel('violin',"6:2 5:1 | 5:3 | 3:2 1:1 | 2:3 | 6:2 5:1 | 4:1 5:1 7:1 | 8:3 | #7:3",32,1,.58,dbl=('horn',-12,1.)); s.pad('coroA',Q,32,center=65,v=.54,lo=53,hi=79); s.bass('tuba',Q,32,'1:3',v=.55); s.arp('cellosp',Q,32,'000200 001000',.25,o=-1,v=.44,ring=.8); s.pad(['cello','viola'],Q,32,center=55,v=.42)
    s.mel('flute',NOA6+' | '+NOA6,40,0,.46,dbl=('glass',12,.6)); s.pad(['cello','viola'],P,40,center=57,v=.32)
    s.groove({'frm':'o...-.-.o.-.'},8,24,v=.42); s.groove({'tai':'x.....o.....'},16,8,v=.4); s.groove({'tai':'x...x.o.x.o.','bom':'x...........','cxp':'....x...x.xx'},32,8,v=.52); s.sobe(32,6,.7); s.golpe(32,.75); s.golpe(40,.5,8)
    s.perc('ocean',0,0,.35,pan=-.4,g=.45); s.perc('ocean',2,48,.35,pan=.4,g=.45); s.perc('ocean',1,96,.4,g=.5); return s
def wood():                                                     # andar 4, os andaimes: passos em cima de você, e a madeira range
    s=Song('wood',112,40,root=59,mode='aeol',rev=2.2,seed=9,lufs=-18.5)
    P="1 1 6 7 1 4 2 5M"; Q="6 7 1 1 6 7 4 5M"; D="1 5 6 7 1 4 6 5M"
    F="1:.75 3:.25 5:1 4:.5 3:.5 2:1 | 1:.5 7,:.5 1:1 r:2 | 1:.75 3:.25 6:1 5:.5 4:.5 3:1 | 2:2 r:2 | 1:.75 3:.25 5:1 8:1 7:.5 5:.5 | 6:1 4:1 r:2 | 4:.5 3:.5 2:.5 1:.5 7,:1 2:1 | 2:2 r:2"
    for b,p in ((0,P),(8,P),(16,Q),(24,D),(32,P)): s.arp('cellopz',p,b,'0.2. 1.20 .3.2 1...',.25,o=-1,v=.52,ring=1.2)
    s.pad('vlntr',"1 1 1 1",0,2,center=71,v=.26,n=2); s.mel('bsn',F,8,0,.6); s.pad('vlatr',P,8,center=62,v=.3,n=2)
    s.arp('cellosp',Q,16,'0.00 0.10 0.00 .032',.25,o=-1,v=.46,ring=.8); s.mel('horn',"3:3 1:1 | 2:4 | 3:2 5:2 | 5:4 | 3:3 1:1 | 2:2 4:2 | 6:3 4:1 | 5:4",16,0,.54,dbl=('viola',12,.8)); s.pad('coroO',Q,16,center=57,v=.46,lo=46,hi=70); s.bass('tuba',Q,16,'1:4',v=.45)
    s.mel('strum',DAG+' | '+DAG2,24,1,.5,1.4); s.mel('tbn',"1:4 | r:4 | 6,:4 | 7,:4 | 1:4 | 4,:4 | 6,:4 | 5,:4",24,-1,.42); s.pad('vlatr',D,24,center=62,v=.32,n=2); s.bass('cbpz',D,24,'1:2 5:2',v=.55)
    s.mel('violin',F,32,1,.54,dbl=('bsn',-12,1.)); s.pad('coroA',P,32,center=62,v=.44,lo=52,hi=74); s.pad(['cello','viola'],P,32,center=55,v=.42); s.bass('tuba',P,32,'1:4',v=.5); s.arp('hornst',P,32,'2... ..2. .... ..2.',.25,o=-1,v=.45,ring=1.)
    s.bass('cbpz',P,8,'1:2 5:2',v=.55); s.groove({'log':'x..o..x...o.-...','shk':'-.o.-.o.'},4,36,v=.5); s.groove({'frm':'....x.......x..-','logh':'...-...-..-...-.'},8,32,v=.45); s.groove({'tai':'x..x......x...x.'},16,8,v=.48); s.groove({'tai':'x..x..x...x.x...','bom':'x...............','cx':'....x.......x.--'},32,8,v=.5)
    s.sobe(16,5); s.golpe(16,.6,4); s.sobe(32,6); s.golpe(32,.75); return s
def city():                                                     # andar 5, os calados: marcha fúnebre para gente que virou pedra
    s=Song('city',72,32,root=60,mode='phr',rev=3.6,seed=10,lufs=-19.5)
    P="1 1 6 7 1 6 2 1"; Q="6 3 4 1 6 3 2 5m"
    for b,p in ((0,P),(8,P),(16,Q),(24,P)): s.bass('cb',p,b,'1:3 5:1',v=.52)
    s.pad('coroO',P,0,center=53,v=.4,lo=43,hi=65); s.arp('tranh',P,0,'0..2 .1.3',.5,o=-1,v=.4,ring=1.7); s.arp('tranh',P,8,'0..2 .1.3',.5,o=-1,v=.4,ring=1.7)
    s.mel('cello',BOA+' | '+"5:2 4:1 3:1 | 3:4 | 4:2 2:2 | 1:4",8,0,.62); s.pad('viola',P,8,center=60,v=.3); s.mel('horn',"r:4 | r:4 | r:4 | r:4 | r:2 5:2 | 3:4 | r:2 4:2 | 3:4",8,-1,.42)
    s.mel('violin',"6:3 5:1 | 5:4 | 4:2 3:2 | 3:1 2:1 1:2 | 6:3 7:1 | 7:4 | 6:2 4:2 | 5:4",16,1,.56,dbl=('solov',0,.7)); s.pad(['coroA','coroA','coroA'],Q,16,center=64,v=.56,lo=52,hi=78); s.pad(['cello','viola'],Q,16,center=55,v=.44); s.bass('orgFP',Q,16,'1:4',v=.45); s.mel('tbn',"3:4 | 3:4 | 1:4 | 1:4 | 3:4 | 5:4 | 4:4 | 5,:4",16,-1,.46)
    s.mel('tbn',BOA+' | '+"5:2 4:1 3:1 | 3:4 | 4:2 2:2 | 1:4",24,-1,.56,dbl=('cello',12,1.)); s.pad(['vlatr','vlntr'],P,24,center=66,v=.3,n=2,lo=58); s.pad('coroO',P,24,center=55,v=.4,lo=43,hi=67)
    s.groove({'cxp':'x..xx...x..xx.xx'},0,32,v=.36); s.groove({'bom':'x...............'},0,32,v=.48); s.groove({'tai':'x.......x.....o.'},8,24,v=.45); s.groove({'tai':'....o.......o.oo'},16,8,v=.5)
    for b in (0,8,16,24): s.note('tubL' if b==16 else 'tub',72,b*4,4,.4)
    s.sobe(16,6,.65); s.golpe(16,.8); s.golpe(24,.5,8); s.cochicho(5,.3,.6,2); s.cochicho(29,.3,-.6,3); return s
def split():                                                    # andar 6, a divisão: Dag sozinho. Sete tempos, sempre faltando um
    s=Song('split',132,56,beats=3.5,root=61,mode='aeol',rev=2.4,seed=11,lufs=-17.5)
    P="1 1 6 6 4 4 5M 5M"; Q="3 3 7 7 1 1 6 5M"
    M="5:1 8:1 7:1.5 | 5:3.5 | 6:1 5:1 3:1.5 | 1:3.5 | 4:1 6:1 5:1.5 | 4:3.5 | 5:1 4:1 2:1.5 | 2:3.5"; V="3:2 5:1.5 | 7:3.5 | 7:2 6:1.5 | 5:3.5 | 5:2 6:1.5 | 8:3.5 | 6:3.5 | 5:3.5"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,Q),(48,P)): s.arp('cellosp',p,b,'0202130',.5,o=-1,v=.5,ring=.8); s.bass('cbsp',p,b,'1:1 5:1 1:.5 1:1',v=.55)
    s.arp('vlasp',P,8,'.4.4.54',.5,o=0,v=.36,ring=.8); s.mel('recT',M,8,0,.6); s.pad('coroO',P,0,center=54,v=.32,n=2,lo=44,hi=66)
    s.mel('horn',V,16,-1,.6,dbl=('violin',12,.8)); s.pad(['cello','viola'],Q,16,center=57,v=.42); s.bass('tuba',Q,16,'1:3.5',v=.45)
    s.mel('strum',M,24,1,.46,1.5); s.mel('cello',"1:3.5 | 5:3.5 | 6:3.5 | 3:3.5 | 4:3.5 | 6:3.5 | 5:3.5 | 5:3.5",24,-1,.5); s.pad(['vlatr','vlntr'],P,24,center=68,v=.34,n=2,lo=58)
    for b in (32,40): s.mel('violin',V,b,1 if b==40 else 0,.6,dbl=('tpt' if b==40 else 'horn',-12,.95)); s.pad('coroA',Q,b,center=64,v=.5 if b==32 else .6,lo=52,hi=80); s.bass('tuba',Q,b,'1:3.5',v=.6); s.bass('orgFP',Q,b,'1:3.5',v=.42); s.pad(['tbn','cello','viola'],Q,b,center=56,v=.44,lo=46,hi=70); s.arp('vlasp',Q,b,'.4.4.54',.5,o=0,v=.42,ring=.8)
    s.mel('recT',M,48,0,.56,dbl=('cello',0,.8)); s.pad('coroO',P,48,center=55,v=.38,n=2,lo=44,hi=66)
    s.groove({'dum':'x.......x.....','tek':'....o.......o.'},4,52,v=.5); s.groove({'tai':'x...x...x..o..'},16,8,v=.48); s.groove({'shk':'-.-.o.-.-.o.-.'},8,48,v=.45); s.groove({'tai':'x...x...x.oxoo','bom':'x.......x.....','cx':'....x.......x.'},32,16,v=.58); s.groove({'cla':'x.............'},40,1,v=.6)
    for b in (16,32,40): s.sobe(b,5,.7); s.golpe(b,.75,4 if b==16 else 2)
    return s
def market():                                                   # andar 7, o mercado: a feira onde cada um vendia a própria culpa, em transe
    s=Song('market',124,48,root=62,mode='hij',rev=2.,seed=12,lufs=-18)
    P="1 1 2 1 1 7 2 1"; Q="4 4 1 1 7 7 2 1"; N1=NOA+' | '+NOA.replace('5:3 r:1','1:3 r:1')
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,P)): s.arp('cellosp',p,b,'0.01 0.20 .010 2.10',.25,o=-1,v=.44,ring=.8); s.bass('cbpz',p,b,'1:1.5 1:.5 5:2',v=.6)
    s.arp('strum',P,8,'0.21 2.12',.5,v=.44,ring=1.3); s.mel('tranh',N1,8,0,.56,1.3); s.pad('coroO',P,8,center=55,v=.34,n=2,lo=45,hi=66)
    X="4:1 5:.5 6:.5 5:1 4:1 | 3:.5 5:.5 4:3 | 3:1 4:.5 5:.5 4:1 3:1 | 2:.5 3:.5 1:3 | 7,:1 1:.5 2:.5 3:1 2:1 | 1:.5 2:.5 7,:3 | 2:1 3:.5 4:.5 3:1 2:1 | 1:4"
    s.mel('sax',X,16,0,.52); s.pad(['cello','vlatr'],Q,16,center=57,v=.36); s.mel('horn',"1:4 | 6,:4 | 5,:4 | 1:4 | 7,:4 | 7,:4 | 2:4 | 1:4",16,-1,.42)
    s.mel('violin',N1,24,0,.54,dbl=('psal',12,.4)); s.arp('hornst',P,24,'2..2 ..2. .... 2...',.25,o=-1,v=.45,ring=1.); s.pad('coroO',P,24,center=57,v=.4,lo=45,hi=68)
    s.mel('violin',X,32,1,.58,dbl=('tpt',-12,.95)); s.pad('coroA',Q,32,center=62,v=.54,lo=52,hi=77); s.bass('tuba',Q,32,'1:4',v=.55); s.pad(['tbn','cello','viola'],Q,32,center=55,v=.42,lo=46,hi=70)
    s.mel('sax',N1,40,0,.48,dbl=('strum',0,.9)); s.pad(['cello','vlatr','vlntr'],P,40,center=62,v=.34)
    s.groove({'dum':'x..x....x.......','tek':'......x.....x...','ka':'..-..-....-..-.-'},2,46,v=.55); s.groove({'tam':'....o.......o...','clap':'............x...'},8,40,v=.45); s.groove({'tai':'x..x..x.x..x..o.'},16,8,v=.45); s.groove({'tai':'x..x..x.x..x.oxo','bom':'x...............','cx':'....x..-....x.oo'},32,8,v=.55); s.groove({'fr':'x.......x.......'},24,24,v=.45)
    s.sobe(16,4); s.sobe(32,5,.7); s.golpe(32,.75,4); s.cochicho(0,.35,-.6,0); s.cochicho(24,.35,.6,2); s.cochicho(41,.35,0,3); return s
def garden():                                                   # andar 8, os jardins: bonito demais, e alguma coisa apodrece embaixo
    s=Song('garden',92,48,beats=3,root=60,mode='harm',rev=4.2,seed=13,lufs=-20)
    P="1 6 4 5 1 b2M 4 5"; Q="6 4 1 5 6 b2M 5 5"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,P)): s.arp('harp',p,b,'0..2.4' if b in(0,40) else '024.42',.5,o=-1,v=.4)
    s.pad('glass',"1 1 1 1",0,2,center=79,v=.24,n=2,lo=74,hi=88); s.pad('coroO',P,0,center=57,v=.32,n=2,lo=46,hi=68); T="5:2 3:1 | 3:3 | 4:1 3:1 1:1 | 2:3 | 3:2 5:1 | 4:3 | 6:1 4:1 1:1 | 2:3".replace('4:3 |','b2:3 |')
    s.mel('oca',T,8,0,.5,dbl=('chime',12,.7)); s.bass('cb',P,8,'1:3',v=.46); s.pad(['cello','viola'],P,8,center=57,v=.32)
    s.mel('solov',"3:2 1:1 | 6:3 | 5:2 3:1 | 2:3 | 3:2 6:1 | b2':3 | 7:3 | 5:3",16,1,.46); s.pad(['cello','viola','violin'],Q,16,center=62,v=.36); s.bass('cb',Q,16,'1:3',v=.5); s.pad('coroO',Q,16,center=60,v=.36,lo=48,hi=72)
    s.mel('violin',T,24,0,.52,dbl=('coroA',0,.8)); s.bass('cb',P,24,'1:3',v=.5); s.pad(['cello','vlatr'],P,24,center=57,v=.36); s.arp('cellosp',P,24,'0...0...0.1.',.25,o=-1,v=.34,ring=.9)
    s.mel('violin',"3:2 1:1 | 6:3 | 5:2 3:1 | 2:3 | 3:2 6:1 | b2':3 | 7:3 | 5:3",32,1,.56,dbl=('horn',-12,1.)); s.pad('coroA',Q,32,center=64,v=.56,lo=52,hi=79); s.bass('tuba',Q,32,'1:3',v=.55); s.bass('orgFP',Q,32,'1:3',v=.4); s.pad(['cello','viola'],Q,32,center=55,v=.42); s.arp('cellosp',Q,32,'0.0.0.0.0.1.',.25,o=-1,v=.42,ring=.9)
    s.mel('oca',T,40,0,.44,dbl=('glass',12,.7)); s.bass('cb',P,40,'1:3',v=.44); s.pad('vlntr',P,40,center=69,v=.22,n=2)
    s.groove({'frm':'o.......-...'},16,24,v=.36); s.groove({'tai':'x.......o...'},24,8,v=.38); s.groove({'tai':'x.....o.x.o.','bom':'x...........'},32,8,v=.5); s.sobe(32,6,.65); s.golpe(32,.7); s.golpe(40,.45,8); s.cochicho(5,.3,.5,1); s.cochicho(41,.35,-.5,2); return s
def dark():                                                     # andar 9, a escuridão antiga: o porão do dilúvio
    s=Song('dark',56,24,root=57,mode='phr',rev=5.2,seed=14,lufs=-21.5,tail=9)
    s.bass('orgFP',"1 1 1 2 1 1 6 7 1 2 2 1",0,'1:8',per=2,o=-2,v=.42); s.pulso(0,24,.42,passo=4)
    for i,b in enumerate((0,30,62)): s.perc('didg',i,b,.45,pan=-.2+.2*i,send=.5,g=.6)
    s.mel('coroO',ICA,2,-1,.44); s.mel('org',ICA,8,0,.4,dbl=('org',7,.5)); s.mel('coroO',ICA,8,0,.42,dbl=('coroO',-12,1.)); s.mel('cello',"5:2 4:1 3:1 | 2:4 | 1:2 2:1 7,:1 | 1:4",14,0,.52)
    s.metal(16,'1',7.5,.55); s.metal(18,'2',7.5,.6); s.mel('coroA',"5:4 | 6:2 5:2 | 6:4 | 4:2 5:2",16,0,.5,dbl=('coroA',-12,.9)); s.batida(7,.5,46); s.batida(23,.5); s.golpe(16,.6,1); s.golpe(18,.65,1); s.golpe(20,.7,2); s.sobe(20,7,.6)
    for b,m in ((1,76),(5.5,81),(10,77),(13,72),(22,76)): s.note('bowvib',m,b*4,5,.42)
    for b,i in ((3,0),(7,3),(12,1),(21,2)): s.perc('cym',i,b*4+1,.4,pan=.4,send=.7,g=.38)
    for b,i,p in ((4.5,0,-.7),(6.5,1,.7),(12,2,-.5),(14.5,3,.6),(20.5,1,-.7),(22,0,.7)): s.cochicho(b,.5,p,i)
    s.note('vlntr',81,44,8,.22); s.note('vlntr',82,46,6,.2); s.mel('piano',"5:1.5 3:.5 2:1 1:1 | 2:4",12,1,.34,1.8); s.mel('piano',"r:2 5:.5 3:.5 2:1",22,1,.3,1.8); return s
def summit():                                                   # andar 10, o cume: procissão até quem mentiu primeiro
    s=Song('summit',84,40,root=62,mode='aeol',rev=3.4,seed=15,lufs=-18.5)
    P="1 1 5 4 6 7 1 5M"; Q="4 7 1 6 4 7 5 5M"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,P)): s.arp('cellosp',p,b,'0..0 0.0. 0..0 0.12',.25,o=-1,v=.42,ring=.8); s.bass('cb',p,b,'1:4',v=.52)
    s.pad('coroO',P,0,center=55,v=.42,lo=45,hi=67); s.mel('horn',SEM,8,-1,.58); s.pad(['cello','viola','violin'],P,8,center=62,v=.36); s.pad('coroO',P,8,center=57,v=.38,n=2,lo=45,hi=67)
    s.mel('violin',"8:2 7:1 6:1 | 5:2 4:2 | 5:2 3:1 1:1 | 3:4 | 4:2 5:1 6:1 | 7:4 | 9:2 8:2 | 9:4",16,0,.56,dbl=('oboe',0,.7)); s.pad(['cello','viola'],Q,16,center=57,v=.42); s.pad('coroA',Q,16,center=62,v=.42,lo=52,hi=76); s.mel('horn',"1:4 | 7,:4 | 1:4 | 3:4 | 4:4 | 2:4 | 5:4 | 5:4",16,-1,.46)
    s.mel('tpt',SEM,24,0,.56,dbl=('horn',-12,1.1)); s.mel('violin',SEM,24,1,.56); s.pad('coroA',P,24,center=66,v=.62,lo=55,hi=80); s.bass('tuba',P,24,'1:4',v=.6); s.bass('orgFP',P,24,'1:4',v=.48); s.pad(['tbn','cello','viola'],P,24,center=55,v=.46,lo=46,hi=70)
    s.mel('coroA',SEM,32,-1,.5,dbl=('cello',0,.9)); s.pad(['vlatr','vlntr'],P,32,center=66,v=.3,n=2,lo=57); s.mel('piano',"5:1.5 3:.5 2:1 1:1 | 3:4 | 2:4 | 4:4 | 5:1.5 3:.5 2:1 1:1 | 2:4 | 3:4 | 2:4",32,1,.4,1.5)
    s.groove({'cxp':'x..xx.x.x..xx.xx'},4,36,v=.4); s.groove({'bom':'x...............'},0,40,v=.48); s.groove({'tai':'x.....o.x...o...'},8,16,v=.46); s.groove({'tai':'x..x..x.x..xx.xx','bom':'........x.......','cx':'....x.......x.oo'},24,8,v=.56); s.groove({'tai':'x.......o.......'},32,8,v=.42)
    for b in (0,16,24,32): s.note('tubL' if b==24 else 'tub',62,b*4,4,.42)
    s.sobe(16,5); s.sobe(24,7,.8,.8); s.golpe(24,.9); s.golpe(28,.7); s.golpe(32,.6,8); return s
def sem():                                                      # a conversa antes da luta: ele não grita. As quartas dele agora descem, e o tema de Dag responde
    s=Song('sem',54,28,root=62,mode='aeol',rev=4.8,seed=20,lufs=-21.5,tail=9)
    P="1 1 5 4 6 7 1 5M"; R="1 5 6 7 1 4 6 5M"; D="8:2 5:2 | 4:3 5:1 | 7:2 4:2 | 6:4 | 6:2 3:2 | 2:3 3:1 | 5:2 4:2 | 2:4"
    s.pulso(0,24,.38); s.batida(7,.5,45); s.batida(15,.55,45); s.batida(25,.6,51); s.batida(27,.5,45); s.bass('orgP',P,0,'1:4',o=-1,v=.34); s.bass('cb',P,0,'1:4',v=.42); s.mel('cello',D,0,-1,.58)
    s.bass('cb',R,8,'1:4',v=.45); s.pad('coroO',R,8,center=55,v=.36,lo=45,hi=67); s.mel('piano',DAG+' | '+DAG2,8,1,.42,1.7); s.mel('cello',"r:4 | r:2 5,:2 | r:4 | r:2 7,:2 | r:4 | r:2 1:2 | r:4 | r:2 5,:2",8,0,.42)
    s.mel('violin',D,16,0,.52,dbl=('coroA',0,.8)); s.pad(['cello','viola'],P,16,center=55,v=.42); s.bass('orgFP',P,16,'1:4',v=.4); s.mel('horn',"r:4 | 1:4 | r:4 | 4:4 | r:4 | 2:4 | r:4 | 5:4",16,-1,.44); s.groove({'tai':'x.......o.......'},16,8,v=.36); s.sobe(16,6,.45); s.golpe(16,.5,8)
    s.pad('coroO',"1 b2M 1 5M",24,center=55,v=.36,lo=45,hi=66); s.bass('cbtr',"1 1 1 5",24,'1:4',v=.38); s.mel('piano',"8:2 5:2 | r:4 | 5:1.5 3:.5 2:1 1:1 | 2:4",24,1,.4,1.7); s.note('vlntr',86,96,8,.22); s.cochicho(26,.35,.6,1); return s
def loucura():                                                  # quem não aguentou o próprio pecado e virou monstro da torre: cinco tempos, dois semitons e muita voz
    s=Song('loucura',138,48,beats=5,root=61,mode='phr',rev=2.6,seed=21,lufs=-17.5)
    P="1 1 1 2 1 1 b5M 2"; Q="6 6 2 2 4 4 b5M 1"
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,P)): s.arp('cellosp',p,b,'0001 0002 0013 0.10 0100',.25,o=-1,v=.5,ring=.7); s.bass('cbsp',p,b,'1:1.5 1:1.5 1:1 1:1',v=.58)
    for b in range(0,48,8): s.note('vlntr',79,b*5,18,.28,swell=.5); s.note('vlntr',80,b*5+8,18,.28,swell=.5); s.note('vlatr',73,b*5+20,18,.3,swell=.5); s.note('vlatr',74,b*5+26,13,.3,swell=.5)      # enxame
    C="1:3 2:2 | 1:5 | 1:3 7,:2 | 1:5 | 1:3 2:2 | 3:5 | 2:3 1:2 | 1:5"
    s.mel('tbn',C,8,-1,.62,dbl=('tuba',-12,.9)); s.mel('coroA',C,16,0,.5,dbl=('coroA',-12,1.)); s.mel('horn',"6:3 5:2 | 4:5 | 4:3 2:2 | 1:5 | 4:3 6:2 | 8:5 | 6:3 5:2 | 5:5",16,-1,.6,dbl=('violin',24,.7)); s.bass('tuba',Q,16,'1:5',v=.5)
    s.mel('cello',DAG.replace('| 2:3 r:1','r:1 | 2:5').replace('4:1 1:1 | 2:4','4:1 1:1 r:1 | 2:5'),24,-1,.6); s.arp('hornst',P,24,'2.....2...2.....2...',.25,o=-1,v=.5,ring=1.); s.arp('tbnst',P,24,'0.....0...0.....0...',.25,o=-1,v=.5,ring=1.)
    s.mel('tpt',"6:3 5:2 | 4:5 | 4:3 2:2 | 1:5 | 4:3 6:2 | 8:5 | 6:3 5:2 | 5:5",32,0,.56,dbl=('horn',-12,1.)); s.pad('coroA',Q,32,center=64,v=.62,lo=52,hi=79); s.bass('tuba',Q,32,'1:5',v=.62); s.bass('orgFP',Q,32,'1:5',v=.5); s.pad(['tbn','cello','viola'],Q,32,center=55,v=.46,lo=46,hi=70)
    s.mel('tbn',C,40,-1,.58,dbl=('coroO',0,1.)); T1='x.....x...x.....x...'
    s.groove({'tai':T1},0,48,v=.55); s.groove({'taf':'....o..o......o..ooo','frm':'..-...-.-...-...-.-.'},8,40,v=.5); s.groove({'bom':'x...............x...','cx':'....x.......x..o....'},16,8,v=.5); s.groove({'bom':'x.....x.........x...','cx':'....x..ox...x..oxxoo','anf':'x.........x.........'},32,8,v=.6)
    for b,i,p in ((0,2,-.5),(12,3,.5),(30,2,.5),(44,3,-.4)): s.perc('siren',i,b*5,.35,pan=p,send=.7,g=.16,pitch=.5)
    for b in range(0,48,4): s.cochicho(b,.5,(-.7,.7,0)[b//4%3],b//4%4)
    for b in (8,16,32,40): s.sobe(b,5,.75); s.golpe(b,.8,2 if b==32 else 4)
    return s
def _luta(n):                                                   # mesma partitura, três pesos: 1 cordas e trompas, 2 entram coro e metais, 3 tudo, com o tema de Dag por cima
    s=Song(('boss','boss2','boss3')[n],150,48,root=62,mode='harm',rev=2.4,seed=16,lufs=(-17,-16.3,-15.6)[n]); P="1 1 5 4 6 5 1 5"; Dl="5:4 | 3:4 | 2:4 | 1:4 | 3:4 | 2:4 | 1:2 3:2 | 2:4"; Q="1 5 6 5 4 b2M 5 5"
    V="8:3 7:1 | 7:2 5:2 | 6:3 8:1 | 7:4 | 8:2 9:1 10:1 | 9:2 b9:2 | 7:2 9:2 | 9:4".replace('9:2 b9:2','b9:3 8:1')
    for b,p in ((0,P),(8,P),(16,Q),(24,P),(32,Q),(40,P)):
        s.arp('cellosp',p,b,'0020 0310 0020 0132',.25,o=-1,v=.52,ring=.7); s.bass('cbsp' if n else 'cbpz',p,b,'1:.75 1:.75 1:.5 5:1 1:1',v=.62)
        if n or b in (8,16,32): s.arp('vlasp',p,b,'..3. ..3. ..5. ..4.' if n<2 else '3343 3353 3343 5343',.25,o=0,v=.4,ring=.7)
        if n: s.bass('tuba',p,b,'1:4',v=.5+.06*n); s.arp('hornst',p,b,'2..2 ..2. .... ....',.25,o=-1,v=.5,ring=1.); s.arp('tbnst',p,b,'0..0 ..0. .... ....',.25,o=-1,v=.5,ring=1.)
        if n==2: s.bass('orgFP',p,b,'1:4',v=.5); s.pad('coroA',p,b,center=66,v=.62,lo=55,hi=81)
        s.golpe(b,.7+.1*n,2 if n else 4); s.sobe(b,5 if n<2 else 6,.7)
    s.mel('horn',SEM,8,-1,.62,dbl=('tbn',-12,.8)); s.pad('cellotr',P,8,center=50,v=.34,lo=38,hi=64)
    s.mel('violin',V,16,0,.58,dbl=('solov',0,.6)); s.pad(['cello','viola'],Q,16,center=57,v=.44); s.pad('vlntr',P,24,center=69,v=.32,lo=60,hi=86); s.mel('orgF' if n==2 else 'org',SEM,24,0,.6,dbl=('org',-12,.8))
    s.mel('violin',V,32,0,.6,dbl=('horn',-12,1.)); s.pad(['cello','viola'],Q,32,center=57,v=.48); s.mel('horn',SEM,40,-1,.66,dbl=('violin',24,.75)); s.pad(['cello','viola'],P,40,center=57,v=.46)
    if n==1: s.pad('coroO',P,0,center=57,v=.5,lo=45,hi=69); s.mel('coroA',SEM,8,0,.52,dbl=('coroA',-12,.9)); s.pad('coroA',Q,16,center=62,v=.5,lo=53,hi=77); s.pad('coroO',P,24,center=57,v=.46,lo=45,hi=69); s.pad('coroA',Q,32,center=64,v=.56,lo=53,hi=79); s.mel('tpt',SEM,40,0,.56); s.pad('coroA',P,40,center=64,v=.56,lo=53,hi=79)
    if n==2: s.mel('tpt',SEM,8,0,.6); s.mel('violin',Dl,0,1,.6,dbl=('tpt',-12,.8)); s.mel('tpt',V,32,0,.52); s.mel('tpt',SEM,40,0,.6); s.mel('violin',Dl,24,1,.64,dbl=('horn',-12,1.1))
    s.groove({'tai':'x..x..x...x.....','taf':'....o..-....o.-.'},0,48,v=.55+.03*n); s.groove({'dum':'x...x...x...x...','tek':'..o...o...o...oo'},8,40,v=.42); s.groove({'bom':'x...............','anf':'....x.......x...'},16,32,v=.52)
    if n: s.groove({'cx':'....x.......x.oo','bom':'......x...x.....'},0,48,v=.5)
    if n==2: s.groove({'tob':'xoooxoooxoooxoxx'},0,48,v=.42); s.groove({'cla':'x...............'},16,1,v=.7); s.groove({'cla':'x...............'},40,1,v=.7)
    for b in range(0,48,2): s.batida(b,.62+.08*n,s.chord((P if b//8 in(0,1,3,5) else Q).split()[b%8],-1)[0])      # quem bate agora é a luta
    for b in (0,16,32): s.note('tubL',62,b*4,4,.45+.05*n)
    return s
def boss(): return _luta(0)
def boss2(): return _luta(1)
def boss3(): return _luta(2)
def heart():                                                    # depois da luta: ninguém venceu. Só no fim da volta aparece um acorde claro
    s=Song('heart',54,24,root=62,mode='aeol',rev=4.8,seed=17,lufs=-21.5,tail=9)
    P="1 5 6 7 1 4 6 5M"; s.mel('piano',DAG+' | '+DAG2,0,0,.46,1.7,trans=12); s.bass('piano',P,0,'1:2 5:2',o=-1,v=.34); s.pad('coroO',P,0,center=57,v=.24,n=2,lo=48,hi=67)
    s.mel('cello',"8:2 5:2 | 4:3 5:1 | 3:4 | 2:4 | 5:2 8:2 | 6:3 4:1 | 3:4 | 2:4",8,-1,.56); s.bass('piano',P,8,'1:1 5:1 8:1 5:1',o=-1,v=.32); s.pad(NAIPE,P,8,center=62,v=.3); s.pad('coroA',P,8,center=62,v=.32,lo=52,hi=74)
    s.mel('solov',DAG+' | '+DAG2.replace('2:4','2:2 1:2'),16,1,.44); s.pad(NAIPE,"1 5 6 7 1 4 6 1M",16,center=62,v=.36); s.bass('cb',"1 5 6 7 1 4 6 1",16,'1:4',v=.44); s.pad('coroO',"1 5 6 7 1 4 6 1M",16,center=57,v=.36,lo=46,hi=69); s.mel('piano',"r:4 | r:2 5:1 3:1 | r:4 | r:4 | r:4 | r:4 | r:4 | r:4",16,1,.36,1.7)
    s.batida(7,.42,45); s.batida(23,.42); s.perc('ocean',0,0,.25,g=.35); s.perc('ocean',2,48,.25,g=.35); s.perc('gongs',8,32,.45,send=.7,g=.4); return s
def collapse():                                                 # a torre cai: catorze compassos presos aos quadros da cena (scripts/cine.gd)
    s=Song('collapse',72,14,root=62,mode='aeol',rev=3.8,seed=18,loop=False,tail=4,lufs=-15.5)
    P="1 6 4 5M 6 7 1M 1M"; s.pad(NAIPE,P,0,center=62,v=.5,gain=1.1); s.pad('coroA',P,0,center=66,v=.66,lo=55,hi=81); s.arp('cellosp',"1 6 4 5M 6 7",0,'0020 0310 0020 0132',.25,o=-1,v=.5,ring=.7); s.bass('cb',P,0,'1:4',v=.6); s.bass('tuba',P,0,'1:4',v=.62); s.bass('orgFP',P,0,'1:4',v=.55)
    s.mel('horn',"1:2 5:2 | 3:3 1:1 | 4:2 6:2 | 5:4 | 8:2 9:1 10:1 | 9:3 8:1 | 8:8",0,-1,.64); s.mel('tpt',"r:4 | r:4 | 4:2 6:2 | #7:4 | 8:2 9:1 10:1 | 9:3 8:1 | 8:8",0,0,.56); s.mel('violin',"5:1.5 3:.5 2:1 1:1 | 6:4 | 4:1.5 6:.5 8:1 6:1 | #7:4 | 8:2 9:1 10:1 | 9:3 8:1 | 8:8",0,1,.6)
    s.groove({'tai':'x..x..x...x..oxo','bom':'x.......x.......','cx':'....x.......x.oo'},0,6,v=.62)
    for b in (0,2,4,6): s.golpe(b,.95,2 if b in(0,6) else 1); s.perc('cym',5,b*4+2,.6,g=.5)
    s.mel('harp',"1:.5 3:.5 5:.5 8:.5 10:.5 12:.5 15:3",6,0,.5,2,trans=0); s.mel('piano',"5:1.5 3:.5 2:1 1:1 | 2:4 | 5:1.5 3:.5 2:1 1:1 | 2:4",8,1,.42,1.7); s.pad(['cello','viola'],"4 7 4 1",8,center=60,v=.3); s.pad('coroO',"4 7 4 1",8,center=57,v=.34,lo=46,hi=69); s.batida(9,.5); s.batida(12,.5); return s
def ending():                                                   # o amanhecer: tudo o que pesou volta mais leve, e o tema de Dag enfim resolve
    s=Song('ending',74,48,root=62,mode='ion',rev=3.4,seed=19,lufs=-19.5)
    P="1 5 6 4 1 5 4 5"; Q="6 3 4 1 6 3 4 5"
    s.mel('piano',DAG+' | '+DAG2,0,1,.46,1.5); s.arp('harp',P,0,'0..2 .4.2',.5,o=-1,v=.38); s.pad('coroO',P,0,center=57,v=.26,n=2,lo=48,hi=68)
    B='1 1 6 5 1 1 6 5'; I='1 5 4 1 1 5 4 5'; s.arp('harp',B,8,'0245 3425',.5,o=-1,v=.42); s.mel('cello',BOA+' | '+BOA,8,0,.58); s.pad('viola',B,8,center=62,v=.3); s.bass('cb',B,8,'1:4',v=.45)
    s.arp('strum',Q,16,'0.21 .213',.5,v=.42,ring=1.6); s.mel('recT',NOA+' | '+NOA,16,0,.54); s.bass('cbpz',Q,16,'1:1.5 5:1.5 1:1',v=.55); s.pad(['cello','viola'],Q,16,center=60,v=.34)
    s.mel('coroO',ICA+' | '+"5:2 4:1 3:1 | 2:2 3:2 | 4:2 3:1 2:1 | 2:4",24,0,.46,dbl=('org',0,.7)); s.arp('harp',I,24,'0..2 .4.2',.5,o=-1,v=.38); s.bass('cb',I,24,'1:4',v=.46); s.pad(['cello','viola'],I,24,center=57,v=.32); s.sobe(32,7,.7,.7)
    for b,p in ((32,P),(40,"1 5 6 4 1 5 4 1")): s.arp('harp',p,b,'0245 6542',.5,o=-1,v=.44); s.pad(NAIPE,p,b,center=64,v=.42); s.bass('cb',p,b,'1:4',v=.5); s.bass('tuba',p,b,'1:4',v=.45); s.pad('coroA',p,b,center=66,v=.5 if b==32 else .6,lo=55,hi=80)
    s.mel('violin',DAG+' | '+DAG2,32,0,.56,dbl=('flute',12,.5)); s.mel('violin',DAGF+' | '+DAGF,40,1,.56,dbl=('horn',-12,1.)); s.mel('tpt',DAGF+' | '+DAGF,40,0,.46); s.mel('piano',DAGF+' | '+DAGF,40,1,.42,1.5)
    s.groove({'fr':'x.......o.......','shk':'-...o...'},16,8,v=.42); s.groove({'tai':'x.......o...-...','bom':'x...............'},32,15,v=.46); s.batida(7,.42,45); s.batida(47,.5); s.golpe(32,.6,4); s.golpe(40,.7); return s
ALL=[title,sinar,sand,kiln,aqua,wood,city,split,market,garden,dark,summit,sem,loucura,boss,boss2,boss3,heart,collapse,ending]
def run(f): return f().done()
if __name__=='__main__':
    A=[f for f in ALL if not sys.argv[1:] or f.__name__ in sys.argv[1:]]
    with Pool(4) as p:
        for r in p.imap_unordered(run,A,1): print('%-9s %6.1fs pico %.2f  %.1f LUFS  %d KB'%r,flush=True)
