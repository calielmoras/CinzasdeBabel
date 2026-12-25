# Motor de orquestra: toca amostras com expressão, reverbera, mixa e grava em OGG com emenda perfeita.
import os,re,numpy as np,soundfile as sf
from scipy.signal import fftconvolve,butter,sosfiltfilt,sosfilt
SR=44100; S=os.environ.get('AMOSTRAS',os.path.join(os.path.dirname(os.path.abspath(__file__)),'amostras'))+'/'
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','audio')
C={}
def load(n):
    if n not in C:
        z=np.load(S+'npz/'+n+'.npz'); C[n]=(z['nota'],z['real'],[z[f'x{i}'].astype(np.float32)/32767*4 for i in range(len(z['nota']))])
    return C[n]
SUS={'bowpsal','recT','recB','oca','glass','bowvib','org','orgP','sax','cello','cellotr','viola','violin','vlntr','solov','cb','horn','bsn','flute','tbn','orgF','orgFP','tpt','tuba','cbtr','vlatr','oboe','coroA','coroO'}
# ganho, panorama, envio de reverberação, ataque
MIX={'harp':(1.0,-.25,.35,.002),'psal':(.55,.3,.4,.002),'bowpsal':(.42,.35,.55,.05),'tranh':(.75,-.35,.3,.002),'strum':(.8,.25,.22,.002),'recT':(.62,.12,.4,.03),'recB':(.75,-.1,.4,.03),'oca':(.55,.2,.45,.02),
 'chime':(.7,.1,.6,.002),'glass':(.35,-.3,.7,.3),'bowvib':(.45,.3,.7,.2),'tub':(.6,-.2,.7,.002),'tubL':(.7,-.2,.7,.002),'org':(.4,0,.6,.06),'orgP':(.6,0,.5,.06),'sax':(.42,.2,.4,.03),'bala':(.8,.35,.3,.002),'piano':(1.15,0,.35,.001),
 'cello':(.62,-.2,.4,.09),'cellopz':(.95,-.2,.3,.001),'cellotr':(.55,-.2,.4,.08),'cellosp':(.8,-.25,.28,.004),'viola':(.5,.2,.45,.11),'violin':(.46,-.35,.5,.12),'vlntr':(.42,-.35,.5,.1),'vlnsp':(.62,-.35,.3,.004),'solov':(.5,-.1,.5,.06),
 'cb':(.75,.08,.25,.08),'cbpz':(1.3,.05,.15,.001),'horn':(.55,.3,.5,.05),'bsn':(.62,.2,.35,.03),'flute':(.45,.1,.45,.03),'tbn':(.5,.35,.45,.04),
 'orgF':(.42,0,.6,.04),'orgFP':(.62,0,.5,.05),'tpt':(.4,.15,.5,.03),'tuba':(.62,.2,.4,.04),'hornst':(.7,.3,.5,.004),'tbnst':(.6,.35,.45,.004),'tubast':(.75,.2,.4,.004),'cbtr':(.7,.08,.3,.06),'vlatr':(.5,.2,.45,.09),'vlasp':(.65,.2,.3,.004),'cbsp':(.95,.08,.25,.004),'oboe':(.45,-.1,.45,.03),
 'coroA':(.62,0,.75,.12),'coroO':(.62,0,.75,.18),'tmp':(1.1,-.1,.45,.001)}
class Song:
    def __init__(s,name,bpm,bars,beats=4,root=62,mode='aeol',rev=2.6,seed=1,loop=True,tail=6.,lufs=-19.):
        s.n=name; s.sp=60./bpm; s.B=beats; s.bars=bars; s.root=root; s.mode=MODES[mode]; s.loop=loop; s.L=bars*beats*s.sp; s.N=int(round((s.L+tail)*SR)); s.dry=np.zeros((s.N,2),np.float32); s.wet=np.zeros((s.N,2),np.float32)
        s.rng=np.random.default_rng(seed); s.rev=rev; s.lufs=lufs
    def deg(s,d,o=0,acc=0): d-=1; return s.root+12*(o+d//7)+s.mode[d%7]+acc
    def put(s,x,t,g,pan,send):
        i=int(round(t*SR)); 
        i=max(0,i)
        if i>=s.N: return
        x=x[:s.N-i]; a=(pan+1)*np.pi/4; l,r=np.cos(a)*g*1.2,np.sin(a)*g*1.2
        s.dry[i:i+len(x),0]+=x*l; s.dry[i:i+len(x),1]+=x*r; s.wet[i:i+len(x),0]+=x*l*send; s.wet[i:i+len(x),1]+=x*r*send
    def note(s,ins,m,beat,dur,v=.7,pan=None,rel=None,swell=0,det=0,gain=1.):
        getattr(s,'log',[]).append((beat,dur,int(round(m)),ins)); nt,rl,xs=load(ins); k=int(np.argmin(np.abs(rl-m))); ratio=2**((m-rl[k]+det)/12); g,p,snd,atk=MIX[ins]; pan=p if pan is None else pan
        T=dur*s.sp; sus=ins in SUS; x=xs[k]; need=T+(rel or (.35 if sus else 1.6)); n=int(need*SR); src=np.arange(n)*ratio
        if sus and src[-1]>=len(x)-2:                              # sustenta com laço cruzado
            a,b=int(len(x)*.35),int(len(x)*.78); q=b-a; xf=min(q//2,int(.25*SR)); y=x[:b].copy(); w=np.linspace(0,1,xf); y[b-xf:b]=x[b-xf:b]*np.sqrt(1-w)+x[a-xf:a]*np.sqrt(w) if a>=xf else x[b-xf:b]
            idx=np.where(src<b,src,a+np.mod(src-b,q)); x=y; src=np.clip(idx,0,len(x)-2)
        n=len(src); ok=src<len(x)-2; src=src[ok]; n=len(src)
        i=src.astype(np.int64); f=(src-i).astype(np.float32); y=x[i]*(1-f)+x[i+1]*f
        t=np.arange(n)/SR; e=np.minimum(1,t/max(atk,.0005))
        R=rel or (.35 if sus else 1.4 if T<1.2 else 2.2); e*=np.where(t>T,np.exp(-(t-T)*(5/R)),1)
        if swell: e*=1+swell*np.sin(np.pi*np.minimum(1,t/max(T,.01)))-swell*.4
        e[-min(200,n):]*=np.linspace(1,0,min(200,n))
        s.put((y*e).astype(np.float32),beat*s.sp+s.rng.normal(0,.005 if not sus else .008),g*gain*(v**1.4)*(1+s.rng.normal(0,.04)),pan,snd)
    def mel(s,ins,txt,bar,o=0,v=.7,leg=.96,dbl=None,swell=.18,gain=1.,trans=0,rel=None):
        """'5:1.5 3:.5 | r:1 #4:1' graus da escala : tempos; ' sobe oitava, , desce"""
        b=bar*s.B
        for tk in txt.replace('|',' ').split():
            d,l=tk.split(':'); l=float(l); acc=0
            if d!='r':
                g=re.match(r"([#b]?)(\d+)([',]*)",d); acc={'#':1,'b':-1,'':0}[g[1]]; oc=g[3].count("'")-g[3].count(','); m=s.deg(int(g[2]),o+oc,acc)+trans
                s.note(ins,m,b,l*leg,v*(1.06 if abs(b%s.B)<1e-6 else 1),swell=swell if l>=1 else 0,gain=gain,rel=rel)
                if dbl: s.note(dbl[0],m+dbl[1],b,l*leg,v*dbl[2],swell=swell if l>=1 else 0)
            b+=l
        return b/s.B
    def chord(s,c,o=0):                                             # '1','4sus','57','b2','5M'
        g=re.match(r'([#b]?)(\d)(.*)',c); acc={'#':1,'b':-1,'':0}[g[1]]; d=int(g[2]); q=g[3]; r=s.deg(d,o,acc)
        t=s.deg(d+2,o,acc); f=s.deg(d+4,o,acc)
        if 'M' in q: t=r+4; f=r+7
        if 'm' in q: t=r+3; f=r+7
        if 'sus' in q: t=r+5
        if 'add' in q: return [r,t,f,s.deg(d+1,o+1,acc)]
        if '7' in q: return [r,t,f,s.deg(d+6,o,acc)]
        return [r,t,f]
    def pad(s,ins,prog,bar,per=1,center=62,v=.5,n=3,swell=.25,gain=1.,lo=48,hi=84):
        prev=None
        for k,c in enumerate(prog.split()):
            pcs=sorted({m%12 for m in s.chord(c)}); cand=[m for m in range(lo,hi) if m%12 in pcs]
            if prev is None: v0=sorted(sorted(cand,key=lambda m:abs(m-center))[:n])
            else:
                v0=[]; 
                for q in prev:
                    b=[m for m in cand if m not in v0]; v0.append(min(b,key=lambda m:abs(m-q)+.15*abs(m-center)))
                v0.sort()
                for pc in pcs[:n]:
                    if not any(m%12==pc for m in v0) and len(pcs)<=n: 
                        j=min(range(len(v0)),key=lambda i:min(abs(m-v0[i]) for m in cand if m%12==pc)); v0[j]=min((m for m in cand if m%12==pc and m not in v0),key=lambda m:abs(m-v0[j]))
            prev=sorted(v0)
            for j,m in enumerate(prev): s.note(ins if isinstance(ins,str) else ins[min(j,len(ins)-1)],m,(bar+k*per)*s.B,per*s.B*1.02,v,rel=.7,swell=swell,gain=gain)
    def bass(s,ins,prog,bar,pat='1:4',per=1,o=-2,v=.7,gain=1.):
        """pat: 'grau_do_acorde:dur' (1 fund., 5 quinta, 8 oitava, r pausa)"""
        for k,c in enumerate(prog.split()):
            r=s.chord(c,o)[0]; f=s.chord(c,o)[2]; b=(bar+k*per)*s.B
            while b<(bar+(k+1)*per)*s.B-1e-6:
                for tk in pat.split():
                    d,l=tk.split(':'); l=float(l)
                    if d!='r' and b<(bar+(k+1)*per)*s.B-1e-6: s.note(ins,{'1':r,'5':f,'8':r+12,'3':s.chord(c,o)[1]}[d],b,l*.95,v,gain=gain)
                    b+=l
    def arp(s,ins,prog,bar,pat='0123 2101',step=.5,per=1,o=0,v=.5,gain=1.,acc=.12,ring=2.5):
        """pat: índices no acorde aberto (0..6), '.' pausa"""
        P=pat.replace(' ','')
        for k,c in enumerate(prog.split()):
            ch=s.chord(c,o); L=[ch[0],ch[1],ch[2]]; L=sorted(L)+[m+12 for m in sorted(L)]+[ch[0]+24]
            for i in range(int(round(per*s.B/step))):
                q=P[i%len(P)]
                if q!='.': s.note(ins,L[int(q)],(bar+k*per)*s.B+i*step,step*ring,v+(acc if i%len(P)==0 else 0)-(.05 if i%2 else 0),gain=gain)
    def perc(s,ins,idx,beat,v=.7,pan=0,send=.2,pitch=1.,cut=None,g=1.):
        x=load(ins)[2][idx]
        if pitch!=1: q=np.arange(0,len(x)-2,pitch); i=q.astype(int); x=x[i]*(1-(q-i))+x[i+1]*(q-i)
        if cut: n=min(len(x),int(cut*SR)); x=x[:n]*np.minimum(1,np.linspace(6,0,n))
        s.put(x.astype(np.float32),beat*s.sp+s.rng.normal(0,.004),.5*g*v**1.5*(1+s.rng.normal(0,.05)),pan,send)
    def groove(s,kit,bar,n,step=.25,v=.7,every=1,var=0.):
        """kit: {'nome': padrão}. x forte, o médio, - fraco"""
        for name,P in kit.items():
            P=P.replace(' ',''); ins,ids,pan,send,g,*pt=KIT[name]
            for b in range(0,n,every):
                for i in range(int(round(s.B*every/step))):
                    q=P[i%len(P)]
                    if q=='.' and var and s.rng.random()<var: q=','
                    if q=='.': continue
                    s.perc(ins,ids[int(s.rng.integers(0,len(ids)))],(bar+b)*s.B+i*step,v*{'x':1.,'o':.75,'-':.5,',':.33}[q],pan,send,g=g,pitch=pt[0] if pt else 1.)
    # gestos que se repetem na trilha
    def golpe(s,bar,v=.8,gongo=2):                                  # a torre cai em cima
        b=bar*s.B; s.perc('bd',3,b,v,send=.5,g=1.9,pitch=.75); s.perc('giant',18,b,v,send=.5,g=1.6,pitch=.55); s.perc('gongs',gongo,b,v,send=.5,g=.55)
    def metal(s,bar,c='1',dur=4,v=.7,o=-2):                         # acorde de metais graves e órgão, que cresce
        r,_,f=s.chord(c,o)[:3]; b=bar*s.B
        for i,m,q in (('tuba',r,1.),('orgFP',r,.8),('tbn',r+12,1.),('tbn',f+12,.85),('horn',r+12,.9),('horn',f+12,.8),('cbtr',r,.8)): s.note(i,m,b,dur,v*q,swell=.5,rel=.9)
    def sobe(s,bar,k=5,v=.6,g=.6):                                  # prato que cresce e estoura no começo do compasso
        t=bar*s.B-{4:1.1,5:1.2,6:3.3,7:7.1}[k]/s.sp; s.perc('cym',k,t%(s.bars*s.B) if s.loop else max(0,t),v,send=.4,g=g)
    def pulso(s,bar,n,v=.5,passo=4,eco=.42):                        # coração: duas batidas e silêncio
        for k in range(int(n*s.B/passo)):
            for d,q in ((0,1.),(eco/s.sp,.7)): s.perc('bd',6,bar*s.B+k*passo+d,v*q,send=.2,g=1.6,pitch=.7)
    def batida(s,bar,v=.6,m=None):                                  # uma, espera, duas
        for k,d in enumerate((0,2,2.5)): b=bar*s.B+d; s.note('tmp',m or s.root-12,b,1.2,v+.05*k); s.perc('bd',4,b,v,send=.35,g=1.1); s.perc('log',4,b,v,send=.4,g=.5,pitch=.6)
    def cochicho(s,bar,v=.4,pan=0.,k=0): s.perc('sussurro',k,bar*s.B,v,pan=pan,send=.6,g=.5)
    def done(s,hp=32):
        n=int(s.rev*SR); r=np.random.default_rng(9); t=np.arange(n)/SR; ir=np.zeros((n,2))
        for ch in range(2):
            w=r.normal(0,1,n); dk=sosfilt(butter(2,3200,'low',fs=SR,output='sos'),w)*np.exp(-t*6.9/s.rev)+sosfilt(butter(2,3200,'high',fs=SR,output='sos'),w)*np.exp(-t*6.9/(s.rev*.45))*.5
            dk[:int(.012*SR)]=0; ir[:,ch]=dk
            for k in range(9): ir[int((.009+.007*k+r.random()*.004)*SR),ch]+=.9*(.8**k)*(1 if r.random()<.5 else -1)*9
        ir/=np.sqrt((ir**2).sum(0)); y=s.dry.astype(np.float64)
        w=sosfiltfilt(butter(2,160,'high',fs=SR,output='sos'),s.wet,axis=0)
        w=np.stack([fftconvolve(w[:,c],ir[:,c])[:s.N] for c in range(2)],1); y=y+w*1.15
        if s.loop:
            n=int(round(s.L*SR)); o=y[:n].copy(); tl=y[n:]; m=min(len(tl),n); o[:m]+=tl[:m]; y=o
            y=sosfiltfilt(butter(2,hp,'high',fs=SR,output='sos'),np.concatenate([y,y,y]),axis=0)[n:2*n]
        else: y=sosfiltfilt(butter(2,hp,'high',fs=SR,output='sos'),y,axis=0); y[-int(.4*SR):]*=np.linspace(1,0,int(.4*SR))[:,None]
        a=np.concatenate([y[-SR:],y]) if s.loop else np.pad(y,((SR,0),(0,0))); y=y+.4*sosfilt(butter(1,2500,'high',fs=SR,output='sos'),a,axis=0)[SR:]      # brilho, para o grave não abafar em caixa pequena
        import pyloudnorm as pl
        L=pl.Meter(SR).integrated_loudness(y); y*=10**((s.lufs-L)/20)
        # limitador suave de pico (com antecipação circular)
        pk=np.abs(y).max(1); from_=.80
        if pk.max()>from_:
            k=int(.004*SR); mx=pk.copy()
            for sh in range(0,k,16): mx=np.maximum(mx,np.maximum(np.roll(pk,sh),np.roll(pk,-sh)))
            g=np.minimum(1,from_/np.maximum(mx,1e-9)); win=np.hanning(int(.05*SR)); win/=win.sum(); g=fftconvolve(np.concatenate([g[-4000:],g,g[:4000]]) if s.loop else np.pad(g,4000,mode='edge'),win,'same')[4000:-4000]; y*=g[:,None]
        y=np.clip(y,-.89,.89).astype(np.float32); f=f'{OUT}/music_{s.n}.ogg'
        with sf.SoundFile(f,'w',SR,2,format='OGG',subtype='VORBIS',compression_level=.5) as h:
            for i in range(0,len(y),4096): h.write(y[i:i+4096])
        return s.n,round(len(y)/SR,1),round(float(np.abs(y).max()),2),round(float(pl.Meter(SR).integrated_loudness(y.astype(float))),1),os.path.getsize(f)//1024
MODES={'aeol':[0,2,3,5,7,8,10],'dor':[0,2,3,5,7,9,10],'phr':[0,1,3,5,7,8,10],'hij':[0,1,4,5,7,8,10],'lyd':[0,2,4,6,7,9,11],'ion':[0,2,4,5,7,9,11],'harm':[0,2,3,5,7,8,11],'mix':[0,2,4,5,7,9,10]}
KIT={ # nome: instrumento, amostras, pan, reverb, ganho
 'dum':('darb',[2,3],.1,.18,1.),'tek':('darb',[10,11],.3,.18,.7),'ka':('darb',[16,17],-.3,.18,.55),'fr':('frame',[5,6],-.15,.3,1.),'frm':('frame',[12,14],.25,.25,.7),'fs':('frame',[14,15],.2,.3,.8),
 'bd':('bd',[4,5],0,.25,1.3),'bdf':('bd',[2,3],0,.3,1.4),'tam':('tamb',[0],.4,.25,.4),'tams':('tamb',[5,6],.4,.25,.35),'shk':('shk',[4,6],-.45,.15,.35),'shd':('shk',[8,10],-.45,.15,.35),'anv':('anv',[0,3],.35,.4,.28),'anf':('anv',[1,4],.35,.45,.3),
 'log':('log',[1,4],-.35,.25,.9),'logh':('log',[1],.35,.25,.8),'clap':('clap',[0,1,2,3],.2,.3,.45),'tom':('tom',[2,3,4],-.2,.3,.9),'gia':('giant',[1,2],0,.35,1.3),'gis':('giant',[25,26],.2,.35,.9),'bell':('cym',[9],.4,.4,.25),
 'tai':('giant',[17,18,19],-.1,.45,1.5,.62),'taf':('giant',[25,26,27],.25,.4,1.,.8),'bom':('bd',[2,3],0,.45,1.7,.8),'cx':('snare',[2,3],.15,.35,.5),'cxp':('snare',[6,7,8,9],.15,.35,.45),'cor':('bd',[6,7],0,.2,1.5,.75),'tob':('tom',[0,1],-.3,.35,1.,.75),'cla':('clash',[0,3,4],.1,.5,.4)}
