// Gera os efeitos e as músicas em WAV (síntese offline), espelhando o synth da versão web.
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
    const x = Math.random() * 2 - 1, y = b0 * x + b2 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y;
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
  tired: b => tone(b, 0, 200, 0.2, 'triangle', 0.25, 150)
};
for (const k in SFX) { const b = sfxBuf(0.9); SFX[k](b); let e = b.length; while (e > 100 && Math.abs(b[e - 1]) < 1e-4) e--; writeWav('sfx_' + k, b.slice(0, e + 50)); }

// ---------- música ----------
const SC = { minor: [0, 2, 3, 5, 7, 8, 10], dorian: [0, 2, 3, 5, 7, 9, 10], phryg: [0, 1, 3, 5, 7, 8, 10], major: [0, 2, 4, 7, 9], lydian: [0, 2, 4, 6, 7, 9, 11] };
const THEMES = {
  title: { root: 110, sc: 'minor', bpm: 70, lead: 'sine', dens: 0.25 }, sand: { root: 110, sc: 'dorian', bpm: 92, lead: 'triangle', dens: 0.45 },
  kiln: { root: 98, sc: 'phryg', bpm: 100, lead: 'square', dens: 0.4 }, aqua: { root: 123.5, sc: 'dorian', bpm: 96, lead: 'triangle', dens: 0.5 },
  wood: { root: 110, sc: 'minor', bpm: 104, lead: 'triangle', dens: 0.5 }, city: { root: 92.5, sc: 'phryg', bpm: 88, lead: 'square', dens: 0.35 },
  split: { root: 103.8, sc: 'minor', bpm: 110, lead: 'sawtooth', dens: 0.45 }, market: { root: 116.5, sc: 'phryg', bpm: 112, lead: 'triangle', dens: 0.55 },
  garden: { root: 130.8, sc: 'lydian', bpm: 96, lead: 'sine', dens: 0.5 }, dark: { root: 82.4, sc: 'minor', bpm: 66, lead: 'sine', dens: 0.2 },
  summit: { root: 130.8, sc: 'major', bpm: 84, lead: 'triangle', dens: 0.45 }, ending: { root: 130.8, sc: 'lydian', bpm: 60, lead: 'sine', dens: 0.3 }
};
Object.assign(THEMES, { boss: { root: 87.3, sc: 'phryg', bpm: 138, lead: 'square', dens: 0.6, drums: 2 }, heart: { root: 146.8, sc: 'major', bpm: 58, lead: 'sine', dens: 0.3 } });
const DR = { sand: 1, kiln: 1, aqua: 1, wood: 1, city: 1, split: 2, market: 2, garden: 1 };
const PROGS = { minor: [0, 5, 2, 6, 0, 5, 3, 4], dorian: [0, 3, 0, 6, 0, 3, 5, 4], phryg: [0, 1, 0, 6, 0, 1, 3, 1], major: [0, 3, 1, 4, 0, 2, 3, 4], lydian: [0, 1, 0, 4, 5, 1, 3, 4] };
// piano elétrico / kalimba: harmônicos com quedas diferentes
function pluck(buf, t0, f, dur, vol, br) { [[1, 1, 1], [2, .45 * br, .6], [3, .22 * br, .4], [4.02, .16 * br, .25], [6.8, .08 * br, .08]].forEach(([m, v, d]) => f * m < SR / 2.2 && tone(buf, t0, f * m, dur * d, 'sine', vol * v, 0, 0.004)); }
function pad(buf, t0, f, dur, vol) { for (const d of [-.35, 0, .4]) { const s0 = Math.floor(t0 * SR), n = Math.floor(dur * 1.25 * SR); let p = d, lp = 0; for (let i = 0; i < n && s0 + i < buf.length; i++) { p += (f + d) / SR; const x = i / n, e = Math.min(1, x * 4) * Math.min(1, (1 - x) * 4); lp += (osc('sawtooth', p) - lp) * .09; buf[s0 + i] += lp * e * vol; } } }
for (const name in THEMES) {
  const th = THEMES[name], sp = 60 / th.bpm / 4, bars = 16, L = bars * 16 * sp, dr = th.drums || DR[name] || 0, prog = PROGS[th.sc];
  const buf = new Float32Array(Math.ceil((L + 5) * SR)), dry = new Float32Array(buf.length);
  let seed = name.length * 977 + name.charCodeAt(0) * 131 + 3; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  const S = SC[th.sc], note = (deg, oct) => { const n = S.length, o = Math.floor(deg / n), i = ((deg % n) + n) % n; return th.root * Math.pow(2, (S[i] + 12 * (o + oct)) / 12); };
  // motivo de 2 compassos, repetido e variado (A A' B A)
  const motif = () => { const m = []; let d = 7 + Math.floor(rnd() * 3); for (let k = 0; k < 32; k += 2) if (rnd() < th.dens * (k % 8 === 0 ? 1.7 : k % 4 === 0 ? 1.1 : .7)) { d += Math.floor(rnd() * 5) - 2; d = Math.max(5, Math.min(13, d)); m.push([k, d, rnd() < .4 ? 6 : 3]); } return m; };
  const A = motif(), Bm = motif(), arp = [0, 2, 4, 7, 4, 2, 4, 2];
  for (let bar = 0; bar < bars; bar++) {
    const t = bar * 16 * sp, ch = prog[Math.floor(bar / 2) % 8 === 7 && bar % 2 ? 4 : bar % 8], sec = Math.floor(bar / 4);
    [0, 2, 4].forEach(d => pad(buf, t, note(ch + d, 1), sp * 16, .085));
    const bass = name === 'boss' ? [0, 2, 3, 6, 8, 10, 11, 14] : dr ? [0, 6, 8, 14] : [0, 8];
    bass.forEach((s, k) => { tone(dry, t + s * sp, note(ch + (k % 4 === 3 ? 4 : 0), 0) , sp * (dr ? 3 : 7), 'triangle', .2, 0, .01); tone(dry, t + s * sp, note(ch, 0), sp * 2, 'square', dr > 1 ? .05 : .02, 0, .01); });
    if (sec > 0 || !dr) for (let s = 0; s < 16; s += dr ? 2 : 4) pluck(buf, t + s * sp, note(ch + arp[(s / 2 + bar) % 8], 2), sp * 5, .045, .6);
    const src = sec === 2 ? Bm : A;
    for (const [k, d, l] of src) if (Math.floor(k / 16) === bar % 2) { const q = d + (sec === 1 && k > 24 ? 2 : 0) + (sec === 2 ? 1 : 0), f = note(q, 1); pluck(buf, t + (k % 16) * sp, f, sp * l * 2.2, .15, 1); if (th.lead !== 'sine') tone(buf, t + (k % 16) * sp, f, sp * l, th.lead, .028, 0, .02); }
    if (dr) for (let s = 0; s < 16; s++) {
      if (dr > 1 ? s % 4 === 0 : s === 0 || s === 10) tone(dry, t + s * sp, 130, .16, 'sine', .42, 42);
      if (s === 4 || s === 12) noise(dry, t + s * sp, .13, dr > 1 ? .3 : .17, dr > 1 ? 1300 : 700, .8);
      if (s % 2 === 0 || (dr > 1 && rnd() < .3)) noise(dry, t + s * sp, .035, s % 4 === 2 ? .15 : .08, 6500, .9);
      if (name === 'boss' && bar % 4 === 3 && s > 11) noise(dry, t + s * sp, .16, .5, 240, 1);
    }
  }
  const out = Float32Array.from(buf);                       // eco + reverberação curta
  for (const [ds, fb] of [[sp * 3, .36], [.113, .22], [.071, .2]]) { const D = Math.floor(ds * SR); let lp = 0; for (let i = D; i < out.length; i++) { lp += (out[i - D] - lp) * .45; out[i] += lp * fb; } }
  for (let i = 0; i < out.length; i++) out[i] = (out[i] + dry[i]) * .9;
  const n = Math.floor(L * SR), loop = out.slice(0, n);
  for (let i = n; i < out.length; i++) loop[i - n] += out[i];
  let pk = 0; for (const v of loop) pk = Math.max(pk, Math.abs(v)); const g = .8 / pk; for (let i = 0; i < n; i++) loop[i] *= g;
  writeWav('music_' + name, loop);
}
console.log('ok', fs.readdirSync(OUT).filter(f => f.endsWith('.wav')).length, 'arquivos');
