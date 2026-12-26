import re,os,sys,subprocess,tempfile,urllib.request,urllib.parse,ssl,concurrent.futures as cf
S=os.environ.get('AMOSTRAS',os.path.join(os.path.dirname(os.path.abspath(__file__)),'amostras'))+'/'
def lista(repo,arq):                                            # nomes dos .wav do repositório, sem baixar o conteúdo
    if not os.path.exists(S+arq):
        os.makedirs(S,exist_ok=True)
        with tempfile.TemporaryDirectory() as d:
            subprocess.run(['git','clone','-q','--filter=blob:none','--no-checkout','--depth','1','https://github.com/sgossner/'+repo,d],check=True)
            L=subprocess.run(['git','-C',d,'-c','core.quotepath=off','ls-tree','-r','--name-only','HEAD'],check=True,capture_output=True,text=True).stdout
        open(S+arq,'w').write('\n'.join(l for l in L.splitlines() if l.lower().endswith('.wav')))
    return [l.strip() for l in open(S+arq)]
V=lista('VCSL','vcsl.txt'); O=lista('VSCO-2-CE','vsco.txt')
sel=lambda L,d,*rx:[p for p in L if d in p and all(re.search(r,p.split('/')[-1]) for r in rx)]
I={ # nome: (repo, lista)
 'harp':('VCSL',sel(V,'/Folk Harp/','v3')),'bowpsal':('VCSL',sel(V,'/LongBow/')),'psal':('VCSL',sel(V,'Psaltery, Bowed and Plucked/Pluck/')),'tranh':('VCSL',sel(V,'Dan Tranh/Normal','_f_')),
 'strum':('VCSL',sel(V,'Strumstick/Finger','vl2')),'recT':('VCSL',sel(V,'Tenor Recorder/SusVib')),'recB':('VCSL',sel(V,'Bass Recorder/SusVib')),'oca':('VCSL',sel(V,'Typical/Sustains/SusVib')),
 'kal':('VCSL',sel(V,'Kalimba, Tanzania')),'chime':('VCSL',sel(V,'/Hand Chimes/')),'glass':('VCSL',sel(V,'Wine Glasses/Sustains/Slow')),'bowvib':('VCSL',sel(V,'Vibraphone/Bowed')),
 'tub':('VCSL',sel(V,'/Tubular Bells 1/','_(p|pp)_')),'tubL':('VCSL',sel(V,'/Tubular Bells 1/','_(f|ff|fff)_')),'org':('VCSL',sel(V,'Pipe Organ/Quiet/')),'orgP':('VCSL',sel(V,'Pipe Organ/Quiet Pedal/')),'sax':('VCSL',sel(V,'Saxello/Vibrato')),
 'bala':('VCSL',sel(V,'Balafon/Soft','vl2')),'piano':('VCSL',sel(V,'Steinway B/Sus','vl2')),
 'darb':('VCSL',sel(V,'/Darbuka/')),'frame':('VCSL',sel(V,'/Frame Drum/')),'bd':('VCSL',sel(V,'/Bass Drum 2/','hit|roll_mp.wav|cresc')),'tamb':('VCSL',sel(V,'/Tambourine 1/')),'shk':('VCSL',sel(V,'/Shaker, Small/')),
 'anv':('VCSL',sel(V,'/Anvil/')),'gong':('VCSL',sel(V,'/Gong 1/')),'timp':('VCSL',sel(V,'/Timpani 1/')),'cym':('VCSL',sel(V,'/Suspended Cymbal 1/')),'log':('VCSL',sel(V,'/Slit Drum/')),'fcym':('VCSL',sel(V,'/Finger Cymbals/')),
 'nep':('VCSL',sel(V,'Hand Bells, Nepalese')),'ocean':('VCSL',sel(V,'/Ocean Drum/')),'didg':('VCSL',sel(V,'/Didgeridoo/','Sus')),'clap':('VCSL',sel(V,'/Claps/')),'tom':('VCSL',sel(V,'Legacy Toms/tenor_lower','_(f|mf)_')),
 'cello':('VSCO-2-CE',sel(O,'Cello Section/susvib')),'cellopz':('VSCO-2-CE',sel(O,'Cello Section/pizzT')),'cellotr':('VSCO-2-CE',sel(O,'Cello Section/trem')),'cellosp':('VSCO-2-CE',sel(O,'Cello Section/spic')),'viola':('VSCO-2-CE',sel(O,'Viola Section/susvib')),
 'violin':('VSCO-2-CE',sel(O,'Violin Section/susVib')),'vlntr':('VSCO-2-CE',sel(O,'Violin Section/Trem')),'vlnsp':('VSCO-2-CE',sel(O,'Violin Section/Spic')),'solov':('VSCO-2-CE',sel(O,'Solo Violin/Arco')),'cb':('VSCO-2-CE',sel(O,'Contrabass/SusVib')),'cbpz':('VSCO-2-CE',sel(O,'Contrabass/Pizz')),
 'horn':('VSCO-2-CE',sel(O,'F Horn/sus')),'bsn':('VSCO-2-CE',sel(O,'Bassoon/sus')),'flute':('VSCO-2-CE',sel(O,'Flute/susvib')),'tbn':('VSCO-2-CE',sel(O,'Tenor Trombone/sus')),'giant':('VSCO-2-CE',sel(O,'ethnic/giant')),
 # peso: metais, órgão cheio, tremolos e tambores de guerra
 'orgF':('VCSL',sel(V,'Pipe Organ/Loud/')),'orgFP':('VCSL',sel(V,'Pipe Organ/Loud Pedal/')),'tpt':('VSCO-2-CE',sel(O,'Trumpet/sus/')),'tuba':('VSCO-2-CE',sel(O,'Tuba/sus')),'hornst':('VSCO-2-CE',sel(O,'F Horn/stac')),'tbnst':('VSCO-2-CE',sel(O,'Tenor Trombone/stac')),'tubast':('VSCO-2-CE',sel(O,'Tuba/stac')),
 'cbtr':('VSCO-2-CE',sel(O,'Contrabass/Trem')),'vlatr':('VSCO-2-CE',sel(O,'Viola Section/trem')),'vlasp':('VSCO-2-CE',sel(O,'Viola Section/spic')),'cbsp':('VSCO-2-CE',sel(O,'Contrabass/Spic')),'oboe':('VSCO-2-CE',sel(O,'Oboe/Vib')),
 'snare':('VSCO-2-CE',sel(O,'snare/drum3_marching')),'troll':('VSCO-2-CE',sel(O,'Timpani/Rolls')),'gongs':('VSCO-2-CE',sel(O,'varMetal/Gong')),'clash':('VSCO-2-CE',sel(O,'Cymbals/clash')),'siren':('VCSL',sel(V,'/Siren')),
}
def get(a):
    n,repo,p=a; d=S+'wav/'+n; os.makedirs(d,exist_ok=True); f=d+'/'+p.split('/')[-1]
    if os.path.exists(f) and os.path.getsize(f)>1000: return 0
    u='https://raw.githubusercontent.com/sgossner/%s/master/%s'%(repo,urllib.parse.quote(p))
    for k in range(3):
        try:
            b=urllib.request.urlopen(u,timeout=40).read(); open(f+'.t','wb').write(b); os.rename(f+'.t',f); return len(b)
        except Exception as e: err=e
    print('falhou',p,err); return 0
if __name__=='__main__':
    J=[(n,r,p) for n,(r,L) in I.items() for p in L]; 
    for n,(r,L) in I.items():
        if not L: print('VAZIO',n)
    with cf.ThreadPoolExecutor(16) as ex: t=sum(ex.map(get,J))
    print(len(J),'arquivos',t//1000000,'MB baixados agora')
