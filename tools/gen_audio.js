// Gera os efeitos sonoros em WAV, por síntese. Uso: node tools/gen_audio.js [nomes...]. A música vem de tools/musica.
const fs = require('fs'), path = require('path');
const SR = 32000, OUT = path.join(__dirname, '..', 'audio');
fs.mkdirSync(OUT, { recursive: true });

function writeWav(name, buf) {
  const n = buf.length, b = Buffer.alloc(44 + n * 2);
  b.write('RIFF', 0); b.writeUInt32LE(36 + n * 2, 4); b.write('WAVE', 8); b.write('fmt ', 12);
  b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(SR, 24);
  b.writeUInt32LE(SR * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 2, 40);
  let peak = 0; for (const v of buf) peak = Math.max(peak, Math.abs(v));
  const g = peak > 0.95 ? 0.95 / peak : 1;
  for (let i = 0; i < n; i++) b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, buf[i] * g)) * 32767), 44 + i * 2);
  fs.writeFileSync(path.join(OUT, name + '.wav'), b);
}
let seed = 1; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;      // ruído sempre igual
const osc = (type, ph) => {
  const p = ph - Math.floor(ph);
  if (type === 'sine') return Math.sin(p * 2 * Math.PI);
  if (type === 'square') return p < 0.5 ? 0.6 : -0.6;
  if (type === 'sawtooth') return (2 * p - 1) * 0.6;
  return 4 * Math.abs(p - 0.5) - 1; // triangle
};
// tom com envelope (ataque linear, queda exponencial), frequência com rampa exponencial opcional
function tone(buf, t0, f, dur, type, vol, f2, atk) {
  atk = atk || 0.005; const s0 = Math.floor(t0 * SR), n = Math.floor((dur + 0.05) * SR); let ph = 0;
  for (let i = 0; i < n; i++) {
    const t = i / SR, idx = s0 + i; if (idx >= buf.length) break;
    const fr = f2 ? f * Math.pow(f2 / f, Math.min(1, t / dur)) : f; ph += fr / SR;
    let env = t < atk ? vol * t / atk : vol * Math.pow(0.0001 / vol, Math.min(1, (t - atk) / Math.max(0.001, dur - atk)));
    buf[idx] += osc(type, ph) * env;
  }
}
function noise(buf, t0, dur, vol, freq, q) {
  q = q || 1; const s0 = Math.floor(t0 * SR), n = Math.floor(dur * SR);
  // passa-banda simples (biquad)
  const w = 2 * Math.PI * freq / SR, al = Math.sin(w) / (2 * q), a0 = 1 + al;
  const b0 = al / a0, b2 = -al / a0, a1 = -2 * Math.cos(w) / a0, a2 = (1 - al) / a0;
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  for (let i = 0; i < n; i++) {
    const x = rnd() * 2 - 1, y = b0 * x + b2 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y;
    buf[s0 + i] += y * vol * Math.pow(0.0001 / vol, i / n) * 2;
  }
}
const sfxBuf = d => new Float32Array(Math.ceil(d * SR));
const SFX = {
  jump: b => tone(b, 0, 330, 0.12, 'square', 0.3, 520),
  walljump: b => { tone(b, 0, 300, 0.1, 'square', 0.25, 620); noise(b, 0, 0.06, 0.4, 2500); },
  dash: b => { noise(b, 0, 0.22, 0.8, 1400, 0.7); tone(b, 0, 880, 0.18, 'triangle', 0.3, 1760); },
  land: b => noise(b, 0, 0.06, 0.5, 400),
  die: b => { tone(b, 0, 440, 0.5, 'sawtooth', 0.35, 55); noise(b, 0, 0.4, 0.5, 300); },
  respawn: b => [523, 659, 784].forEach((f, i) => tone(b, i * 0.05, f, 0.18, 'sine', 0.3)),
  spring: b => tone(b, 0, 200, 0.3, 'square', 0.3, 900),
  crystal: b => [1046, 1318, 1568].forEach((f, i) => tone(b, i * 0.04, f, 0.25, 'sine', 0.3)),
  refill: b => tone(b, 0, 1318, 0.08, 'sine', 0.15),
  crumble: b => noise(b, 0, 0.25, 0.5, 250, 2),
  word: b => [784, 988, 1175, 1568].forEach((f, i) => tone(b, i * 0.09, f, 0.6, 'triangle', 0.3)),
  free: b => { [392, 587, 784, 1175].forEach((f, i) => tone(b, i * 0.06, f, 0.5, 'sine', 0.3)); noise(b, 0, 0.3, 0.3, 3000); },
  talk: b => tone(b, 0, 600, 0.04, 'square', 0.12),
  blip: b => tone(b, 0, 660, 0.06, 'square', 0.18),
  select: b => tone(b, 0, 880, 0.1, 'square', 0.2, 1320),
  lamp: b => tone(b, 0, 660, 0.4, 'sine', 0.3, 990),
  hop: b => tone(b, 0, 400, 0.08, 'square', 0.15, 600),
  seal: b => { [523, 784, 1046].forEach((f, i) => tone(b, i * 0.03, f, 0.5, 'triangle', 0.25)); noise(b, 0, 0.1, 0.3, 900); },
  gate: b => { noise(b, 0, 0.7, 0.9, 160, 1.2); [262, 392, 523, 784].forEach((f, i) => tone(b, 0.1 + i * 0.1, f, 0.5, 'triangle', 0.25)); },
  slam: b => { noise(b, 0, 0.5, 1.2, 110, 0.8); tone(b, 0, 110, 0.4, 'sine', 0.8, 34); noise(b, 0, 0.12, 0.6, 1200); },
  roar: b => { for (const d of [0, 3, 7.3]) tone(b, 0, 62 + d, 0.85, 'sawtooth', 0.3, 44, 0.12); noise(b, 0, 0.8, 0.6, 260, 0.8); },
  aim: b => { tone(b, 0, 196, 0.35, 'square', 0.18, 392); },
  beam: b => { for (const f of [220, 331, 443]) tone(b, 0, f, 0.6, 'sawtooth', 0.22, f * 0.7); noise(b, 0, 0.55, 0.8, 2600, 0.6); },
  gold: b => [880, 1108, 1318, 1760].forEach((f, i) => tone(b, i * 0.05, f, 0.6, 'sine', 0.22)),
  hit: b => { noise(b, 0, 0.3, 1.0, 700, 0.6); tone(b, 0, 160, 0.35, 'square', 0.4, 60); [784, 1175].forEach((f, i) => tone(b, 0.03 + i * 0.05, f, 0.5, 'triangle', 0.3)); },
  brick: b => { noise(b, 0, 0.14, 0.6, 520, 1.5); },
  bell: b => [[1, .4, 1.2], [2.76, .2, .7], [5.4, .1, .4], [.5, .2, 1]].forEach(([m, v, d]) => tone(b, 0, 587 * m, d * .7, 'sine', v)),
  key: b => [1318, 1760, 2093].forEach((f, i) => tone(b, i * 0.06, f, 0.35, 'triangle', 0.25)),
  door: b => { noise(b, 0, 0.35, 0.9, 220, 1.2); noise(b, 0.02, 0.05, 0.6, 1800); tone(b, 0, 120, 0.25, 'square', 0.25, 60); },
  plate: b => { noise(b, 0, 0.08, 0.6, 500); tone(b, 0.03, 392, 0.2, 'square', 0.2, 784); },
  tick: b => tone(b, 0, 1200, 0.03, 'square', 0.14),
  wrong: b => { tone(b, 0, 196, 0.4, 'sawtooth', 0.3, 98); tone(b, 0, 208, 0.4, 'sawtooth', 0.3, 104); },
  tired: b => tone(b, 0, 200, 0.2, 'triangle', 0.25, 150),
  // peças da versão 5
  push: b => { noise(b, 0, 0.26, 0.5, 210, 1.4); noise(b, 0.05, 0.16, 0.22, 620, 1.2); },
  thud: b => { noise(b, 0, 0.22, 1.1, 140, 0.9); tone(b, 0, 96, 0.22, 'sine', 0.6, 44); noise(b, 0, 0.05, 0.4, 1500); },
  press: b => { noise(b, 0, 0.05, 0.6, 700); tone(b, 0.01, 262, 0.16, 'triangle', 0.35, 330); tone(b, 0.06, 524, 0.2, 'sine', 0.16); },
  bars: b => { for (let i = 0; i < 5; i++) noise(b, i * 0.045, 0.07, 0.55, 1900 - i * 160, 3); tone(b, 0, 150, 0.3, 'square', 0.16, 90); noise(b, 0.22, 0.14, 0.8, 200, 1); },
  mirror: b => { tone(b, 0, 1480, 0.28, 'sine', 0.22, 1865); tone(b, 0.03, 2217, 0.3, 'sine', 0.12); noise(b, 0, 0.05, 0.3, 3200); },
  eye: b => { [659, 988, 1319].forEach((f, i) => tone(b, i * 0.05, f, 0.5, 'sine', 0.24)); tone(b, 0, 330, 0.35, 'triangle', 0.18); },
  torch: b => { noise(b, 0, 0.34, 0.7, 900, 0.6); noise(b, 0.04, 0.3, 0.4, 2600, 0.8); tone(b, 0, 220, 0.25, 'triangle', 0.18, 440); },
  knock: b => { noise(b, 0, 0.03, 0.7, 900, 1.4); tone(b, 0, 210, 0.13, 'sine', 0.6, 150); tone(b, 0, 430, 0.06, 'triangle', 0.25, 330); },
  hold: b => { noise(b, 0, 0.1, 0.8, 260, 1.2); tone(b, 0, 130, 0.18, 'square', 0.22, 92); tone(b, 0.07, 196, 0.22, 'triangle', 0.24); },
  // a cidade
  sino_grande: b => { [[.5, .3, 3.2], [1, .42, 2.8], [1.19, .16, 2.2], [1.5, .13, 1.7], [2, .2, 1.6], [2.74, .1, 1], [4.07, .06, .6]].forEach(([m, v, d]) => { tone(b, 0, 196 * m, d, 'sine', v); tone(b, 0, 196 * m * 1.004, d * .9, 'sine', v * .5); }); noise(b, 0, 0.05, 0.5, 1700); },
  asas: b => { for (let i = 0; i < 6; i++) noise(b, i * 0.085, 0.075, 0.75 - i * 0.1, 480 - i * 25, 0.8); },
  urubu: b => { noise(b, 0, 0.26, 0.9, 900, 2.5); tone(b, 0, 150, 0.24, 'sawtooth', 0.3, 105, 0.04); },
  rato: b => [0, 0.07, 0.16].forEach((t, i) => tone(b, t, 2300 + i * 260, 0.05, 'triangle', 0.22, 3000)),
  agua: b => { noise(b, 0, 0.22, 0.6, 1100, 0.9); tone(b, 0.02, 420, 0.12, 'sine', 0.3, 900); tone(b, 0.12, 620, 0.1, 'sine', 0.2, 1250); },
  corda: b => { for (let i = 0; i < 4; i++) { noise(b, i * 0.13, 0.06, 0.8, 700 + i * 60, 3); tone(b, i * 0.13, 240 + i * 14, 0.07, 'sawtooth', 0.2, 200); } },
  gain: b => { [262, 392, 523, 784, 1047, 1319, 1568].forEach((f, i) => { tone(b, i * 0.09, f, 0.9, 'triangle', 0.22); tone(b, i * 0.09, f * 1.003, 0.9, 'sine', 0.16); }); noise(b, 0, 0.9, 0.35, 1600, 0.5); },
  mural: b => { [196, 294, 392, 587].forEach((f, i) => { tone(b, i * 0.16, f, 1.7 - i * 0.16, 'sine', 0.22, 0, 0.25); tone(b, i * 0.16, f * 1.004, 1.7 - i * 0.16, 'triangle', 0.1, 0, 0.3); }); [1175, 1568, 1760].forEach((f, i) => tone(b, 0.7 + i * 0.14, f, 0.9, 'sine', 0.09)); }
};
const only = process.argv.slice(2);
for (const k in SFX) { if (only.length && !only.includes(k)) continue; seed = k.length * 977 + k.charCodeAt(0) * 131 + 3; const b = sfxBuf(k === 'sino_grande' ? 3.4 : 2); SFX[k](b); let e = b.length; while (e > 100 && Math.abs(b[e - 1]) < 1e-4) e--; writeWav('sfx_' + k, b.slice(0, e + 50)); }
