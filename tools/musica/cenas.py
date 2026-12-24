# Música das cenas (scripts/cenas.gd), no compasso de um tempo por segundo: cada entrada cai no quadro em que a imagem muda.
# Usa o mesmo motor da trilha (motor.py), mas com instrumentos calculados aqui, sem baixar amostra nenhuma. Só os 8 s finais da abertura são a gravação da queda (fonte/music_fall.ogg).
# Uso: python3 tools/musica/cenas.py [abertura luz torre memoria mural]
import os,sys,numpy as np,soundfile as sf
from multiprocessing import Pool
from scipy.signal import butter,sosfilt,lfilter
import motor
from motor import Song,SR
from compor import DAG,DAG2
R=np.random.default_rng(12)
def filt(x,f,k='low',o=2): return sosfilt(butter(o,f,k,fs=SR,output='sos'),x)
def nivel(x,alvo=.12): return (x/(np.sqrt((x[:int(1.2*SR)]**2).mean())+1e-9)*alvo).astype(np.float32)
hz=lambda m:440*2**((m-69)/12)
def corda(m,T=4.,brilho=.5):                                    # corda beliscada (Karplus-Strong), oitava a oitava
    p=int(SR/hz(m)); n=int(T*SR); e=np.zeros(n); e[:p]=filt(R.uniform(-1,1,p),min(9000,hz(m)*(6+10*brilho))); a=.5; g=.9985 if m<60 else .9965
    y=lfilter([1.],np.concatenate([[1.],np.zeros(p-1),[-g*a,-g*(1-a)]]),e); return nivel(y*np.minimum(1,np.arange(n)/60))
def arco(m,T=7.,n=5,corte=5.):                                  # naipe de arcos: várias serras desafinadas, com vibrato e sopro de crina
    t=np.arange(int(T*SR))/SR; y=0
    for k in range(n): f=hz(m)*2**((R.normal(0,5)+5*np.sin(2*np.pi*(4.6+.5*R.random())*t+R.random()*6)*np.minimum(1,t/1.2))/1200); ph=np.cumsum(f)/SR+R.random(); y=y+2*(ph%1)-1
    y=filt(filt(y,min(7000,hz(m)*corte)),max(40,hz(m)*.7),'high',1)+filt(R.normal(0,1,len(t)),[1500,5000],'band')*.12; return nivel(y)
def sino(m,T=6.,ps=((.5,.5,1.),(1,1,1.),(1.19,.5,.7),(1.5,.35,.6),(2,.6,.5),(2.74,.3,.35),(3.76,.2,.22))):
    t=np.arange(int(T*SR))/SR; return nivel(sum(a*np.sin(2*np.pi*hz(m)*f*t+R.random()*6)*np.exp(-t*3.2/(T*d)) for f,a,d in ps)*np.minimum(1,t/.003))
def vidro(m,T=7.): t=np.arange(int(T*SR))/SR; return nivel(sum(a*np.sin(2*np.pi*hz(m)*f*t+R.random()*6)*(1+.25*np.sin(2*np.pi*(3+f)*t)) for f,a in((1,1),(2.01,.25),(3.0,.08))))
def martelo(m,T=5.): t=np.arange(int(T*SR))/SR; return nivel(sum(np.sin(2*np.pi*hz(m)*k*np.sqrt(1+.0004*k*k)*t)*np.exp(-t*(.55+.33*k)*(hz(m)/260)**.4)/k**1.5 for k in range(1,9))*np.minimum(1,t/.004))
def tambor(f0,T,ruido=.2): t=np.arange(int(T*SR))/SR; y=np.sin(2*np.pi*np.cumsum(f0*(1+1.3*np.exp(-t*26)))/SR)*np.exp(-t*5/T)+ruido*filt(R.normal(0,1,len(t)),900)*np.exp(-t*22); return (y/np.abs(y).max()).astype(np.float32)
def gongo(T=7.): t=np.arange(int(T*SR))/SR; y=sum(np.sin(2*np.pi*(62*r+.8*np.sin(t*1.7))*t+R.random()*6)*np.exp(-t*(.5+.16*k)) for k,r in enumerate((1,1.48,2.09,2.56,3.39,4.1,5.4,6.7)))*np.minimum(1,t/.05); return (y/np.abs(y).max()).astype(np.float32)
def prepara():
    N=lambda f,a,b,p=2: (np.arange(a,b,p),np.arange(a,b,p).astype(float),[f(m) for m in range(a,b,p)])
    motor.C.update(harp=(np.arange(38,92,2),np.array([69+12*np.log2(SR/(int(SR/hz(m))+.5)/440) for m in range(38,92,2)]),[corda(m) for m in range(38,92,2)]),cello=N(lambda m:arco(m,corte=4.),36,64),viola=N(arco,48,76),violin=N(lambda m:arco(m,corte=4.5),60,96),solov=N(lambda m:arco(m,n=2,corte=6.),60,92),cb=N(lambda m:arco(m,corte=6.),24,50),
        glass=N(vidro,62,98,3),tub=N(sino,46,92,3),piano=N(martelo,36,92),bd=(None,None,[tambor(46,1.6),tambor(62,.9)]),gong=(None,None,[gongo()]))
def ruido(s,a,b,faixa,g,ondas=0.):                              # chuva, vento, mar: ruído filtrado com entrada e saída lentas
    n=int((b-a)*SR); t=np.arange(n)/SR; e=np.minimum(1,np.minimum(t/1.2,(b-a-t)/1.6)); e*=1-ondas*.5*(1+np.sin(2*np.pi*t/5.3))
    for c in(-.7,.7): s.put((filt(R.normal(0,1,n),faixa,'band')*e).astype(np.float32),a,g,c,.15)
def abertura():
    s=Song('abertura',60,58,1,root=62,mode='aeol',rev=3.8,seed=31,loop=False,tail=4.,lufs=-19)
    # 0 a 6: a porta. Só chuva e um tom grave
    ruido(s,0,13.2,[700,7000],.05); ruido(s,0,14,[60,300],.10,.6); s.note('cb',26,.8,6.2,.5); s.note('cello',38,2.5,4.5,.25)
    # 6 a 14: a água; trovão em 8,6
    s.note('cb',26,6,7.6,.7); s.note('cello',45,6.4,6,.4); s.note('viola',53,8.7,4.6,.35); s.perc('bd',0,8.75,1.,send=.7,g=1.6); s.perc('gong',0,8.8,.6,send=.6,g=.7); ruido(s,8.6,12.4,[40,240],.30)
    s.mel('solov','5:1.5 3:.5 2:1 1:2',10,1,.32)
    # 14 a 21: o tijolo. Quase nada: vidro, e uma nota de piano quando ele encosta (16,1)
    s.note('glass',74,14,6.6,.4); s.note('glass',81,15.4,5.4,.25); s.note('piano',38,16.13,4,.75); s.note('piano',50,16.13,4,.5); s.mel('piano','2:1 3:1 2:2',17.6,1,.36,rel=2)
    # 21 a 31: a torre. As quartas de Sem, um grau acima a cada volta, com o tambor chegando mais perto
    for k in range(20): s.note('cello',[38,38,41,43,45][k//4],21+k*.5,.42,.36+k*.014,rel=.2)
    for k in range(10): s.perc('bd',0 if k%2==0 else 1,21+k,.45+k*.045,send=.35,g=1.2)
    for k in range(8): s.perc('bd',1,27+k*.5,.4+k*.04,pan=.25,send=.35)
    s.mel('viola','1:1 4:1 5:1.6',21.4,0,.42); s.mel('violin','2:1 5:1 6:1.6',24.4,0,.5); s.mel('violin','3:1 6:1 7:1.8',27.2,0,.6,dbl=('solov',12,.7)); s.note('cb',26,21,5,.6); s.note('cb',31,26,4.8,.7); s.perc('gong',0,30.9,.8,send=.6,g=.9)
    # 31 a 38,5: uma lâmpada por vez, cada sino um grau acima
    for k,m in enumerate((62,65,67,69,72,74,77,79,81,84)): s.note('tub',m,31.5+k*.767,3,.34+.012*k,pan=(-1)**k*.4)
    s.arp('harp','1 1 6 6 4 4 5',31,'0245',.25,o=0,v=.34); s.note('cb',38,31,3.8,.4); s.note('cb',34,35,3.4,.4); s.note('viola',57,31,7,.28); s.note('violin',74,33,5.4,.26)
    # 38,5 a 44: o topo. Vento e uma nota só, que para antes de a luz cair
    ruido(s,38,47,[300,1400],.045,.7); s.note('glass',86,38.6,4.2,.42); s.note('violin',86,39.4,3.4,.3,rel=.5); s.mel('piano','5:1.5 3:.5 2:1',39.6,1,.32,rel=2); s.note('tub',93,42.8,2,.35)
    # 44 a 50: a queda começa sem pressa
    s.note('cb',26,44.4,6,.5); s.note('cello',50,45,5.4,.4); s.note('viola',57,46,4.4,.4); s.note('violin',69,47,3.4,.42)
    for k in range(20): s.note('harp',[86,81,77,74][k%4]-(k//4)*2,45+k*.25,.7,.24+k*.009)
    s.mel('solov','5:1.5 3:.5 2:1 1:1.4',45.6,1,.42)
    # 50 a 58: a orquestra gravada; o impacto dela cai no segundo 58
    x,sr=sf.read(os.path.join(os.path.dirname(os.path.abspath(__file__)),'fonte','music_fall.ogg')); assert sr==SR; x[:3000]*=np.linspace(0,1,3000)[:,None]; i=50*SR; x=x[:s.N-i]; s.dry[i:i+len(x)]+=(x*1.25).astype(np.float32); return s
def luz():                                                      # a chama do impulso: 11,5 s. O clarão é em 4,87; os impulsos em 8,2 8,6 9,0 9,4; o nome em 9,8
    s=Song('luz',60,12,1,root=62,mode='ion',rev=3.4,seed=32,loop=False,tail=3.,lufs=-18); s.note('glass',81,.2,4.4,.35); s.note('glass',86,1.6,3.2,.3); s.note('cb',38,.4,4.3,.4); s.mel('harp','5:.5 6:.5 8:.5 9:.5 10:.5 12:.5',.8,0,.34)
    s.note('cello',57,2.9,1.9,.4,swell=.8); s.note('viola',61,2.9,1.9,.4,swell=.8); s.note('violin',64,2.9,1.9,.45,swell=.8)
    for k in range(14): s.note('harp',62+[0,4,7,12][k%4]+12*(k//4),3.8+k*.075,1.2,.25+k*.02)
    s.perc('gong',0,4.87,.8,send=.6); s.perc('bd',0,4.87,1.,send=.5,g=1.5); s.note('cb',26,4.87,3,.7); s.pad(['cello','viola','violin'],'1',4.87,3.1,center=66,v=.6,n=3); s.note('violin',86,4.9,3,.4); s.mel('solov','5:.9 3:.4 2:.6 5:1.2',4.95,1,.6)
    for k in range(12): s.note('harp',[74,78,81,86][k%4],4.95+k*.25,1,.34)
    for k,t in enumerate((8.2,8.6,9.0,9.4)): s.note('tub',[69,74,78,81][k],t,1.5,.5); s.perc('bd',1,t,.7+.08*k,send=.3); s.note('cello',[45,47,50,52][k],t,.35,.5)
    s.perc('bd',0,9.8,1.,send=.5,g=1.4); s.pad(['cello','viola','violin'],'1',9.8,2.6,center=69,v=.6); s.note('cb',38,9.8,2.6,.6); s.mel('harp','1:.12 3:.12 5:.12 8:.12 10:.12 12:.12 15:2',9.8,0,.45); return s
def torre():                                                    # a entrada: 9 s. A torre treme em 2,5 e a vista sobe de 3,5 a 7,9
    s=Song('torre',60,9,1,root=62,mode='aeol',rev=4.,seed=33,loop=False,tail=4.,lufs=-19); s.note('cb',26,0,8.6,.6); s.note('cello',38,1.2,7,.35); ruido(s,0,9,[200,900],.03,.5); s.perc('gong',0,2.5,.9,send=.6); s.perc('bd',0,2.5,1.,send=.6,g=1.4)
    for k,m in enumerate((50,57,62,65,69,74,77)): s.note(['cello','viola','viola','violin','violin','violin','violin'][k],m,3.6+k*.62,5.2-k*.62,.36+k*.03)
    for k in range(18): s.note('harp',[50,57,62,65][k%4]+12*(k//6),3.6+k*.25,1.4,.28+k*.008)
    s.mel('solov','5:1.5 3:.5 2:1.6',5.2,1,.42); s.perc('gong',0,7.83,.6,send=.7,g=.7); return s
def memoria():                                                  # Boaz e Natã: 12 s, piano com espaço para a batida na porta
    s=Song('memoria',60,12,1,root=62,mode='aeol',rev=4.,seed=34,loop=False,tail=4.,lufs=-22); s.note('cb',26,0,6,.4); s.note('cb',34,6,5.8,.4); s.pad(['cello','viola'],'1 6 4 1',0,3,center=57,v=.32)
    s.mel('piano','1:.7 1:.7 1:.9 5,:1.2',.4,0,.5,rel=2.2); s.mel('piano','3:.7 2:.7 1:1.6',4.4,0,.44,rel=2.2); s.mel('piano','1:.7 1:.7 2:.8 3:2',8.2,0,.46,rel=2.4); s.mel('solov','r:.1 5:1.4 3:.6 2:2',7.8,0,.28); return s
def mural():                                                    # o mural inteiro: 10 s, uma figura por sino; as marcas de dedo em 7,5
    s=Song('mural',60,10,1,root=62,mode='hij',rev=4.2,seed=35,loop=False,tail=4.,lufs=-20); s.note('cb',38,0,7.4,.4); s.note('cello',50,.5,7,.3)
    for k,m in enumerate((62,63,66,67,69,70,74,75)): s.note('tub',m,.35+k*.966,3,.36+k*.02,pan=(-1)**k*.35); s.note('harp',m+12,.35+k*.966+.24,2,.3); s.note('harp',m+7,.35+k*.966+.48,2,.24)
    s.note('viola',57,2.4,5,.3); s.note('violin',74,4.4,3.2,.32); s.perc('bd',0,8.2,.8,send=.6); s.note('cb',27,7.6,3,.5); s.note('cello',39,7.6,3,.4); s.note('glass',86,8.2,3,.3); return s
ALL=[abertura,luz,torre,memoria,mural]
def run(f): prepara(); return f().done()
if __name__=='__main__':
    A=[f for f in ALL if not sys.argv[1:] or f.__name__ in sys.argv[1:]]
    with Pool(4) as p:
        for r in p.imap_unordered(run,A,1): print('%-9s %6.1fs pico %.2f  %.1f LUFS  %d KB'%r,flush=True)
