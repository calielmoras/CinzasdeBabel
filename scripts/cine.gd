# O que as cenas têm em comum, o desabamento e o epílogo. A abertura e as cenas do meio estão em cenas.gd. Tudo em 320x184.
class_name Cine
extends RefCounted

const COLLAPSE = 1560
const W_ = 320
const PERTO = 830           # desabamento: até aqui, de longe; depois Dag de perto; depois o chão
const PRACA = 1080
const SALA = [215, 372]      # no chão: neste trecho, a outra ponta da corda
var kind = ""
var t = 0
var end = 0
var g                        # main.gd
var wall = 0.0
var bits: Array = []
var q: Dictionary = {}       # data/queda.json: tamanho dos quadros e onde a lanterna está em cada um

func _init(main, k: String) -> void:
	g = main; kind = k; q = JSON.parse_string(FileAccess.get_file_as_string("res://data/queda.json"))
	for n in ["ruin", "sand"]: _bg(n, 0)
	for i in [1, 2, 3]: _bg("ruin", i)
	if k == "fall":
		for n in ["ceu", "torre", "cidade"]: _art("queda_" + n)
	end = {"collapse": COLLAPSE}.get(k, 1 << 30)
	if k == "collapse":
		for i in 150: bits.append({"s": randf(), "x": randf_range(-1, 1), "v": randf_range(0.6, 1.8), "b": i % 3 == 0, "p": randf() * TAU})

func step() -> bool:
	t += 1
	if kind == "collapse":
		if t in [400, 560, 800]: g.shake = 40; g.play_sfx("slam"); g.pad.buzz(0.5, 1.0, 0.6)
		if t > 400 and t < 900 and t % 46 == 0: g.play_sfx("crumble"); g.shake = maxi(g.shake, 10)
		if t == PERTO + PEGA: g.play_sfx("hold", 0.7); g.shake = 14; g.pad.buzz(0.6, 0.8, 0.3)
		if t == PRACA + 150: g.play_sfx("land"); g.pad.buzz(0.3, 0.2, 0.2)
		if t in [PRACA + 178, PRACA + 200]: g.play_sfx("hold", 1.2); g.pad.buzz(0.2, 0.2, 0.08)      # dois puxões: chegou
		if t == PRACA + SALA[1] - 30: g.play_sfx("crumble"); g.shake = 20
		if t == PRACA + SALA[1] + 24: g.play_sfx("slam"); g.shake = 30; g.pad.buzz(0.5, 1.0, 0.6)
	return t >= end

func draw() -> void:
	match kind:
		"collapse": _collapse()
		"dawn": _dawn()

# luzes somadas por cima do desenho: [x, y, raio, cor, força]
func glows() -> Array:
	var c := Color("#ffc050")
	if kind == "collapse" and t > PERTO and not _na_sala(): return [[g._lamp_pos.x, g._lamp_pos.y, 34, c, 0.28]]
	if kind == "dawn": return [[JANELA.x + 6, JANELA.y + 6, 46 + sin(t / 9.0) * 2, c, 0.45], [JANELA.x + 6, JANELA.y + 6, 16, Color("#fff0c0"), 0.5]]
	return []

func _r(x, y, w, h, c: Color) -> void: g._rect(g.world, x, y, w, h, c)
var cache = {}
func _bg(n: String, i: int) -> Texture2D: return _art("%s_%d" % [n, i])
func _ceu(n: String, c := Color.WHITE) -> void:             # o céu e uma beirada em volta, para o tremor da tela não mostrar o fim do desenho
	var x := _bg(n, 0); g.world.draw_texture(x, Vector2.ZERO, c)
	for q in [[-5, 0, 5, 184, 0, 0, 1, 184], [320, 0, 5, 184, 319, 0, 1, 184], [0, -5, 320, 5, 0, 0, 320, 1], [0, 184, 320, 5, 0, 183, 320, 1]]: g.world.draw_texture_rect_region(x, Rect2(q[0], q[1], q[2], q[3]), Rect2(q[4], q[5], q[6], q[7]), c)
func _art(k: String) -> Texture2D:                          # guarda a textura: solta antes do desenho, ela viraria branco
	if not cache.has(k): cache[k] = load("res://art/bg/%s.png" % k)
	return cache[k]

# um quadro do boneco grande, com o quadril em c
func _dag(f: int, c: Vector2) -> void:
	var w = int(q.w); var h = int(q.h); var n = int(q.cols)
	g.world.draw_texture_rect_region(g.tex.dag_queda, Rect2((c - Vector2(q.ox, q.oy)).round(), Vector2(w, h)), Rect2(f % n * w, int(f / n) * h, w, h))

# abaixo das nuvens, com a parede da torre passando ao lado; far: 0 no alto, 1 perto do chão
func _muro(far: float) -> void:
	_ceu("ruin")
	for c in 8:                                             # nuvens rasgadas que passam
		var sp = 2.0 + g.hsh(c, 2) * 4.0; var y: float = 210.0 - fmod(wall * sp * 0.16 + g.hsh(c, 5) * 270, 270.0); var w: float = 50 + g.hsh(c, 7) * 70; var x: float = g.hsh(c, 9) * 210 - 40
		for j in 4: _r(x + j * 8, y + j * 3, w - j * 17, 3, Color(1, 0.82, 0.76, 0.08 + 0.04 * j))
	var col = Color("#6a5088").lerp(Color("#8a5f4c"), far); var wx = 236
	for r in range(-1, 14):
		var row = int(wall / 16.0) + r; var y = r * 16 - fmod(wall, 16.0); var sh: float = g.hsh(row, 1) * 0.16; var deck = row % 9 == 0; var lit = g.hsh(row, 6) < 0.6
		_r(wx + (3 if deck else 6), y, 100, 16, col.darkened(0.16 + sh)); _r(wx + 60, y, 60, 16, col.darkened(0.34 + sh))
		_r(wx + 6, y, 100, 1, col.darkened(0.5)); _r(wx + 6, y + 1, 2, 15, col.lightened(0.42)); _r(wx + 8, y + 1, 1, 15, col.lightened(0.18))
		for k in 4: _r(wx + 6 + k * 26 + (13 if row % 2 else 0), y, 1, 16, col.darkened(0.5))
		if deck: _r(wx - 2, y, 110, 5, col.lightened(0.24)); _r(wx - 2, y, 110, 1, col.lightened(0.5)); _r(wx - 2, y + 5, 110, 2, col.darkened(0.55))
		if g.hsh(row, 4) < 0.24:
			_r(wx + 28, y + 1, 10, 14, col.darkened(0.66)); _r(wx + 30, y + 4, 6, 10, Color("#ffcf6b") if lit else col.darkened(0.74))
			if lit: _r(wx + 32, y + 4, 1, 10, Color("#8a5a3a"))

# ---------- o desabamento ----------
const PEGA = 150             # quadros depois de PERTO em que a corda segura Dag
const FORA = 560             # o andar mais alto se solta; os outros vêm atrás, um por vez
func _na_sala() -> bool: return t >= PRACA + SALA[0] and t < PRACA + SALA[1]
# a torre inteira: a pergunta se apaga de cima para baixo, ela se inclina para o lado vazio e cai andar por andar
func _tower(cx: float, base: float) -> void:
	var lit = 1.0 - clampf(t / 380.0, 0, 1) * 1.05; var lean = pow(clampf((t - 400) / 260.0, 0, 1), 1.7) * 1.15
	for i in 14:
		var w = 150 - i * 9; var y = base - (i + 1) * 13.0; var h = i / 13.0; var a = maxf(0.0, t - FORA - (13 - i) * 20.0); if i < 2: a = 0.0
		var x = cx - w / 2.0 + pow(i, 1.6) * lean + (sin(t * 1.7 + i) if t > 400 and a <= 0.0 else 0.0) + a * (0.7 + h * 1.5); y += lean * i * 0.9 + a * a * 0.034
		if y > base + 4: continue
		var n = 1 if a <= 0.0 else 3                          # ao soltar-se, o andar parte em três
		for p in n:
			var ww = float(w) / n; var px = x + p * (ww + a * 0.35); var py = y + (absf(p - 1) * a * 0.12 if n > 1 else 0.0)
			var c = Color("#4b2b3a").lerp(Color("#8a4a5e"), h); c = c.lerp(Color("#ffcf6b"), 0.62 * clampf(1.0 - absf(h - lit) * 7.0, 0, 1))
			_r(px, py, ww, 13, c); _r(px, py, ww, 1, c.lightened(0.35)); _r(px + ww - 8.0 / n, py + 1, 8.0 / n, 12, c.darkened(0.25)); _r(px, py + 11, ww, 2, c.darkened(0.35))
			for k in int(ww / 10) - (1 if n == 1 else 0): _r(px + 6 + k * 10, py + 4, 3, 5, Color("#ffe9a0") if h < lit else c.darkened(0.45))
# um monte de escombros; k: quanto dele já caiu
func _ruinas(x0: float, x1: float, base: float, alto: float, k: float, c: Color, seed_ := 0) -> void:
	var n = int((x1 - x0) / 7)
	for i in n:
		var u = (i + 0.5) / n; var h = alto * k * (0.35 + 0.65 * sin(u * PI)) * (0.55 + 0.75 * g.hsh(i, 40 + seed_)); var rows = int(h / 5)
		for r in rows:
			var x = x0 + i * 7 + (3 if r % 2 else 0) + g.hsh(i, r + seed_) * 3; var y = base - (r + 1) * 5; var cc = c.darkened(g.hsh(r, i + seed_) * 0.32).lightened(0.12 * r / maxf(1, rows))
			_r(x, y, 7 + g.hsh(r, i) * 4, 5, cc); _r(x, y, 7, 1, cc.lightened(0.28))
		if rows > 3 and g.hsh(i, 77 + seed_) < 0.2: _r(x0 + i * 7, base - rows * 5 - 9, 3, 12, c.darkened(0.45)); _r(x0 + i * 7 - 3, base - rows * 5 - 9, 9, 2, c.darkened(0.3))      # um caibro, uma viga
# Sinar, do lado que a torre poupou
func _casas(base: float, escuro: float) -> void:
	for i in 7:
		var x = -8 + i * 11; var h = 9 + int(g.hsh(i, 3) * 13); var c = Color("#5a3a44").lerp(Color("#2a1c30"), escuro); _r(x, base - h, 10, h, c); _r(x, base - h, 10, 1, c.lightened(0.3))
		if g.hsh(i, 5) < 0.75: _r(x + 3, base - h + 3, 2, 3, Color("#ffcf6b"))

func _collapse() -> void:
	if t < PERTO:                                           # de longe
		_ceu("ruin"); var k = clampf((t - FORA - 60) / 230.0, 0, 1)
		_r(-6, 170, W_ + 12, 20, Color("#2a1c2c")); _r(-6, 170, W_ + 12, 1, Color("#c79a7a")); _tower(158, 170); _ruinas(150, 318, 172, 46, k, Color("#6a4450")); _casas(170, 0.3)
		for b in bits:
			var t0: float = 400 + (1.0 - b.s) * 400; var a: float = t - t0
			if a < 0: continue
			var x: float = 158 + b.x * (75 - b.s * 60) + pow(b.s * 13, 1.6) * 0.5; var y: float = 170 - b.s * 182
			if b.b: x += absf(b.x) * a * 0.8; y += 0.02 * a * a * b.v - a * 0.4; if y < 170: _brick(x, y, 4)
			else: _faisca(x - a * 0.55 * b.v + sin(a / 14.0 + b.p) * 5, y - a * 0.4 * b.v + 0.004 * a * a, a)      # as palavras voltam para o lado da cidade
		if t > 430: for i in 15: var a = float(t - 430 - i * 9); if a > 0.0: _r(round(172 - a * (0.32 + g.hsh(i, 2) * 0.25)), 166 - absf(sin(a / 4.0 + i)) * 2, 2, 4, Color("#1a0f1e"))      # quem conseguiu sair a tempo
		if t > 500: for j in 14: var al = minf(0.42, (t - 500) / 420.0); var r = 10 + minf(26, (t - 500) * 0.09) + g.hsh(j, 4) * 8; g.world.draw_circle(Vector2(140 + j * 14 + sin(t / 17.0 + j) * 4, 176 - r * 0.4), r, Color(0.62, 0.46, 0.46, al))
	elif t < PRACA:                                         # de perto: Dag cai no meio dos tijolos, até a corda esticar
		_ceu("ruin"); var a = float(t - PERTO); var d = maxf(0.0, a - PEGA)
		for b in bits:
			var y: float = fposmod(b.s * 260 - minf(a, PEGA) * b.v * 3.2 + d * b.v * 2.4, 240) - 24; var x: float = 160 + b.x * 170 + sin(a / 22.0 + b.p) * 6
			if b.b: _brick(x, y, 5)
			else: _faisca(x, 184 - y, a + b.p * 9)
		var c = Vector2(164 + sin(a / 40.0) * 8, lerpf(-40, 104, smoothstep(0, 60, a)) + sin(a / 19.0) * 4)
		if d > 0.0: c.y += 26.0 * exp(-d / 22.0) * sin(d / 7.0) + d * 0.12; c.x = 164 + sin(a / 40.0) * 8 * exp(-d / 40.0)
		var chega = clampf((a - PEGA + 14) / 14.0, 0, 1); if chega > 0.0: g.world.draw_line(Vector2(166, -10), Vector2(166, -10).lerp(c + Vector2(-6, -10), chega), Color("#5a4228"), 4.0); g.world.draw_line(Vector2(166, -10), Vector2(166, -10).lerp(c + Vector2(-6, -10), chega), Color("#e8c484"), 2.0)
		var f = int(q.solto) + int(q.acorda) + int(t / 6) % int(q.calma); _dag(f, c); g._lamp_pos = c + Vector2(q.lan[f][0], q.lan[f][1])
	elif _na_sala(): _sala(float(t - PRACA - SALA[0]))
	else: _chao(float(t - PRACA))

# no chão: desta vez a corda chega inteira. Dois puxões
func _chao(a: float) -> void:
	_ceu("ruin"); _ceu("sand", Color(1, 1, 1, clampf(a / 480.0, 0, 1) * 0.7)); var gy = 158.0; var fim = maxf(0.0, a - SALA[1]); var cai = pow(clampf((fim - 4) / 24.0, 0, 1), 2.0)
	var w = Color("#5a3a48"); if cai < 1.0: for r in 9: _r(236 + r * 2 + cai * r * 6, gy - (r + 1) * 14 * (1.0 - cai) - 6, 50 - r * 3, 15, w.darkened(g.hsh(r, 2) * 0.25)); _r(236 + r * 2 + cai * r * 6, gy - (r + 1) * 14 * (1.0 - cai) - 6, 50 - r * 3, 1, w.lightened(0.3))      # a última parede
	_ruinas(176, 330, gy + 2, 62, 1.0 + 0.15 * cai, Color("#6e4854"), 5); _casas(gy, 0.0); _r(-6, gy, W_ + 12, 40, Color("#312838")); _r(-6, gy, W_ + 12, 1, Color("#c9b48c"))
	for b in bits: if not b.b: _faisca(160 + b.x * 170 + sin(a / 22.0 + b.p) * 6 - a * 0.2, fposmod(b.s * 190 + a * b.v * 0.3, 190), a + b.p * 9)
	var x = 130.0; var y = lerpf(-14, gy, minf(1.0, a / 150.0)); var pux = 0.0
	for k in [178, 200]: if a >= k and a < k + 12: pux = sin((a - k) / 12.0 * PI)
	if fim <= 0.0:
		var ant = Vector2(x + 5, y - 13 + pux * 4)
		for s in range(1, 21): var u = s / 20.0; var onda = sin(u * 9.0 - (a - 178) * 0.5) * 3.0 * exp(-(a - 178) / 22.0) if a > 178 else sin(a / 26.0) * u * 2; var no = Vector2(x + 5 + onda, ant.y).lerp(Vector2(x + 7 + onda, -8), 0); no.y = lerpf(y - 13 + pux * 4, -8, u); g.world.draw_line(ant, no, Color("#e8c484"), 1.0); ant = no
	else:                                                   # ela desce toda, e fica no chão
		for s in 26: var u = s / 25.0; var yy = minf(gy - 1 - g.hsh(s, 3) * 3, -190.0 * (1.0 - u) + fim * fim * 0.12); _r(x + 8 + sin(s * 1.7) * minf(9, fim * 0.4), yy, 3, 2, Color("#e8c484") if s % 2 else Color("#a8803e"))
	g.spr("dag", (9 if a < 150 else 0) if fim <= 0.0 else (14 if g.tex.dag.get_width() > 14 * 20 else 0), 20, x - 10, y - 19 + pux); _r(x - 3, y - 7 + pux, 6, 2, Color("#ff8a2a")); for i in 4: _r(x - 5 - i * 2, y - 7 + sin(t / 7.0 - i), 2, 2, Color("#ff8a2a").lerp(Color("#ffd860"), i / 4.0))
	g._lamp_pos = Vector2(x + 6, y - 5); _r(x + 4, y - 8, 5, 7, Color("#1a0f1e")); _r(x + 5, y - 6, 3, 3, Color("#ffd860"))
	if fim > 14.0: for j in 12: var r = 6 + minf(24, (fim - 14) * 0.8) * (0.6 + g.hsh(j, 4) * 0.5); g.world.draw_circle(Vector2(196 + j * 11, gy - 2), r, Color(0.8, 0.66, 0.6, maxf(0.0, 0.34 - (fim - 14) / 300.0)))
	var v = maxf(1.0 - absf(a - SALA[0]) / 12.0, 1.0 - fim / 14.0 if fim > 0.0 else 0.0); if v > 0.0: _r(-6, -6, W_ + 12, 196, Color(0, 0, 0, v))

# lá em cima, com o jardim já caindo: Salá sente os dois puxões, encosta a testa na corda e só então solta
func _sala(a: float) -> void:
	_r(-6, -6, W_ + 12, 196, Color("#141a26")); var n = float(SALA[1] - SALA[0]); var rui = smoothstep(n - 40, n, a)
	for r in range(-1, 14): for c in 9: var v: float = g.hsh(r, c + 3); var q0 = v * 90 + 40; var ca = maxf(0.0, a - q0); _r(c * 40 - (20 if r % 2 else 0) - 8, r * 14 + ca * ca * 0.05, 39, 13, Color("#24323a").lerp(Color("#3a5a50"), v * 0.6))
	for i in 9: var x = i * 38 + 6; var L = 20 + g.hsh(i, 1) * 34; for k in int(L / 4): _r(x + sin(k * 0.8 + t / 22.0 + i) * 2, k * 4, 2, 4, Color("#4a7a58").darkened(g.hsh(k, i) * 0.4))
	var y = 136.0 + rui * rui * 70.0; _r(-6, y, 196, 60, Color("#3a2c3a")); _r(-6, y, 196, 2, Color("#7a9a6a")); for i in 14: _r(i * 14 - 4, y + 10 + (i % 3) * 9, 12, 7, Color("#4e3a48"))
	var pux = 0.0
	for k in [14, 36]: if a >= k and a < k + 12: pux = sin((a - k) / 12.0 * PI)
	var solta = maxf(0.0, a - 118.0); var testa = smoothstep(58, 92, a); var wx = 128.0
	g.world.draw_set_transform(g._off + Vector2(wx, y + 3), testa * 0.10); _spr_("sala", 1 if a > 70 else 0, 104, -52, -66 + pux * 2); g.world.draw_set_transform(g._off)
	var hx_ = wx + 44 + testa * 1; var hy = y - 9 + pux * 3 + testa * 5                         # a corda, daqui para baixo
	for k in 18: var yy = hy + k * 4 + solta * solta * 0.14; if yy < 190: _r(hx_ + sin(k * 0.9 - a * 0.5) * (2.0 * pux + 0.4), yy, 2, 4, Color("#e8c484") if k % 2 else Color("#a8803e"))
	for i in 20: var b = fmod(a + i * 13, 70.0); _r(g.hsh(i, 5) * 320, b * b * 0.05, 3 + i % 3, 3, Color("#6a5a5e", 0.8))
	var v = maxf(1.0 - a / 12.0, (a - n + 12) / 12.0); if v > 0.0: _r(-6, -6, W_ + 12, 196, Color(0, 0, 0, minf(1.0, v)))
func _spr_(n: String, f: int, fw: int, x: float, y: float) -> void: var s: Texture2D = g.tex[n]; g.world.draw_texture_rect_region(s, Rect2(round(x), round(y), fw, s.get_height()), Rect2(f * fw, 0, fw, s.get_height()))

func _brick(x: float, y: float, s: int) -> void: _r(round(x), round(y), s + 3, s, Color("#93483a")); _r(round(x), round(y), s + 3, 1, Color("#e09a6a"))
# uma palavra que volta para quem a gastou
func _faisca(x: float, y: float, a: float) -> void:
	if x > -4 and x < 324 and y > -4 and y < 188: var k = 0.6 + 0.4 * sin(a / 5.0); _r(round(x) - 1, round(y), 3, 1, Color("#ffd070", k)); _r(round(x), round(y) - 1, 1, 3, Color("#fff0c0", k))

# ---------- cem anos depois ----------
const JANELA := Vector2(262, 122)
func _dawn() -> void:
	_ceu("sand"); var gy = 164.0; var fala: String = g.end_lines[g.end_i] if g.end_i < g.end_lines.size() else ""
	_ruinas(-20, 150, gy + 2, 84, 1.0, Color("#9a6e62"), 9); _ruinas(40, 190, gy + 3, 34, 1.0, Color("#7a5450"), 3)
	for i in 26: var x = g.hsh(i, 6) * 170 - 6; _r(x, gy - 6 - g.hsh(i, 8) * 44 * sin(clampf((x + 20) / 170.0, 0, 1) * PI), 3, 2, Color("#7a9a5a"))      # o mato já tomou conta
	_r(-6, gy, W_ + 12, 30, Color("#5a4038")); _r(-6, gy, W_ + 12, 1, Color("#ecc890"))
	for q in [148, 166]: var c := Color("#4a2c22"); _r(q, gy - 13, 2, 13, c); _r(q, gy - 6, 9, 2, c); _r(q + 7, gy - 5, 2, 5, c); _r(q, gy - 11, 6, 1, c)      # as duas cadeiras
	var w := Color("#a8745a"); _r(240, gy - 66, 86, 66, w); _r(236, gy - 70, 90, 5, w.lightened(0.25)); for r in 8: _r(240, gy - 60 + r * 8, 86, 1, w.darkened(0.18))
	_r(JANELA.x - 2, JANELA.y - 2, 16, 18, w.darkened(0.45)); _r(JANELA.x, JANELA.y, 12, 14, Color("#ffcf6b")); _r(JANELA.x + 3, JANELA.y + 5, 6, 8, Color("#fff4c8")); _r(JANELA.x - 3, JANELA.y + 15, 18, 2, w.lightened(0.35)); _r(290, gy - 32, 18, 32, w.darkened(0.5))
	_dag_x = move_toward(_dag_x, 238.0 if g.end_i >= 3 else 190.0, 0.7); var anda = absf(_dag_x - (238.0 if g.end_i >= 3 else 190.0)) > 0.5
	g.spr("menina", 1 if t % 74 > 40 else 0, 36, 256 - 18, gy - 33, true)
	g.spr("dag", 3 + int(t / 5) % 6 if anda else (1 if t % 80 > 50 else 0), 20, _dag_x - 10, gy - 19); for i in 5: _r(_dag_x - 4 - i * 2, gy - 7 + sin(t / 9.0 - i * 0.9), 2, 2, Color("#ff8a2a").lerp(Color("#ffd860"), i / 5.0))
	if fala.begins_with("Nas ruínas") or sai > 0:           # uma pedra se mexe, e alguém sai
		sai = mini(sai + 1, 400); var k = smoothstep(50, 150, sai); var px = 104.0 + smoothstep(150, 400, sai) * 26; var tremor = sin(sai * 1.3) * 1.0 if sai < 60 else 0.0
		g.spr("peregrino", int(sai / 8) % 4 if sai > 150 and sai < 400 else 0, 20, px - 10, gy - 23 + 14 * (1.0 - k) + 1, false, Color(0.95, 0.8, 0.72, k)); _r(94 + tremor - 14 * k, gy - 12 + 5 * k, 15, 10, Color("#8a5f56")); _r(94 + tremor - 14 * k, gy - 12 + 5 * k, 15, 1, Color("#d8a48a"))
	for i in 12: _r(fposmod(g.hsh(i, 1) * 330 + t * 0.12, 330.0), 20 + fposmod(g.hsh(i, 2) * 150 + sin(t / 50.0 + i) * 8, 150.0), 1, 1, Color("#fff0c8", 0.5))
var _dag_x = 120.0
var sai = 0
