// Verificador de mapas: espinhos presos em algo, nascimento/personagens no chão, saída aberta, etc.
const {FLOORS}=require('./levels.js');let bad=0,n=0,area=0;
for(const f of FLOORS)for(const r of f.rooms){const m=r.map,W=m[0].length,H=m.length,at=(x,y)=>(m[y]||'')[x]||'#',S=c=>'#CABZH'.includes(c)&&c!='';n++;area+=W*H/920;
const B=(k,x,y)=>{bad++;console.log(r.id,k,x+','+y)};if(m.some(l=>l.length!=W))B('largura',0,0);
if(m.join('').split('P').length!=2)B('P',0,0);
for(let y=0;y<H;y++)for(let x=0;x<W;x++){const c=at(x,y);
if(c=='^'&&!S(at(x,y+1)))B('^ solto',x,y);if(c=='v'&&!S(at(x,y-1)))B('v solto',x,y);if(c=='<'&&!S(at(x+1,y)))B('< solto',x,y);if(c=='>'&&!S(at(x-1,y)))B('> solto',x,y);
if('PNESQ'.includes(c)&&!S(at(x,y+1)))B(c+' sem chao',x,y);if('PN'.includes(c)&&S(at(x,y-1)))B(c+' sem teto livre',x,y);}
// ponto de retorno: chão firme de 3+ blocos, longe do início, fora de sala de uma tela, sem espinho/inimigo colado
const px=m.join('').indexOf('P')%W,py=Math.floor(m.join('').indexOf('P')/W);
for(let y=0;y<H;y++)for(let x=0;x<W;x++)if(at(x,y)=='L'){const F=k=>'#='.includes(at(x+k,y+1));if(!F(0)||!(F(-1)&&F(1)))B('L sem apoio',x,y);if(W==40&&H==23&&r.id!='5-6')B('L em sala de uma tela',x,y);if(Math.hypot(x-px,y-py)<14)B('L colada no inicio',x,y);
for(let i=-1;i<2;i++)for(let j=-1;j<2;j++)if('^v<>E'.includes(at(x+i,y+j)))B('L junto de perigo',x,y);for(const q of r.rotors||[])if(Math.hypot(q.x-x,q.y-y)<q.r+1.5)B('L junto de brasa',x,y);}
if(r.exit=='right'&&!m.some(l=>l[W-1]!='#'))B('sem saida',0,0);if(r.exit=='up'&&!/[^#]/.test(m[0]))B('sem saida',0,0);}
console.log(n,'salas, area =',area.toFixed(1),'telas, problemas:',bad);process.exit(bad?1:0);
