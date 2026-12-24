# Cenas sem controle: a queda que abre o jogo (cenas.gd põe o prólogo antes dela e a deixa mais lenta) e o desabamento que o encerra. Tudo em 320x184.
class_name Cine
extends RefCounted

const FALL = 480            # 8 s a 60 quadros por segundo; o baque da música cai aqui
const COLLAPSE = 1560
const W_ = 320
# planos da queda: alto e aberto · Dag de perto, sem sentidos · os olhos · Dag se estica e alcança a lanterna · visto do chão
const CUT = [0, 100, 220, 262, 422, 480]
const PEGA = 262 + 22 * 5   # quadro em que a mão fecha na lanterna
const PERTO = 830           # desabamento: até aqui, de longe; depois Dag de perto; depois a praça
const PRACA = 1080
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
		for n in ["ceu", "torre", "nuvens", "cidade"]: _art("queda_" + n)
	end = {"fall": FALL, "collapse": COLLAPSE}.get(k, 1 << 30)
	if k == "collapse":
		for i in 150: bits.append({"s": randf(), "x": randf_range(-1, 1), "v": randf_range(0.6, 1.8), "b": i % 3 == 0, "p": randf() * TAU})

func step() -> bool:
	t += 1
	if kind == "fall":
		wall += 11.0
		if t == PEGA: g.play_sfx("lamp"); g.pad.buzz(0.3, 0.2, 0.15)
	if kind == "collapse":
		if t in [400, 800]: g.shake = 40; g.play_sfx("slam"); g.pad.buzz(0.5, 1.0, 0.6)
		if t > 400 and t < 900 and t % 46 == 0: g.play_sfx("crumble"); g.shake = maxi(g.shake, 10)
		if t == PRACA + 120: g.play_sfx("free"); g.shake = 10; g.pad.buzz(0.6, 0.4, 0.3)
	return t >= end

func draw() -> void:
	match kind:
		"fall": _fall()
		"collapse": _collapse()
		"dawn": _dawn()

# luzes somadas por cima do desenho: [x, y, raio, cor, força]
func glows() -> Array:
	var c := Color("#ffc050")
	if kind == "fall":
		if t < CUT[1]:
			var m = mini_pos(); return [[m.x + 3, m.y - 6, 16, c, 0.5], [m.x + 3, m.y - 6, 5, Color("#fff0c0"), 0.6]] if t < 92 else []
		if t < CUT[1] + 14: return []                       # ainda dentro das nuvens
		if t < CUT[2]: return _lamp_glow(_f_solto(), 34, 0.34)
		if t < CUT[3]: return []
		if t < CUT[4]:
			var k = clampf((t - PEGA) / 12.0, 0, 1); var pulse = maxf(0.0, 1.0 - absf(t - PEGA - 6) / 14.0)
			return _lamp_glow(_f_acorda(), 34 + 22 * k + 40 * pulse, 0.34 + 0.2 * k + 0.3 * pulse)
		var s = star(); return [[s.x, s.y, 26 + (t - CUT[4]) * 0.5, c, 0.55], [s.x, s.y, 9, Color("#fff6d8"), 0.9]]
	if kind == "collapse" and t > PERTO: return [[g._lamp_pos.x, g._lamp_pos.y, 34, c, 0.28]]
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

# ---------- a queda ----------
func _f_solto() -> int: return mini(int((t - CUT[1]) / 5), int(q.solto) - 1)
func _f_acorda() -> int: return int(q.solto) + mini(int((t - CUT[3]) / 5), int(q.acorda) - 1)
# um quadro do boneco grande, com o quadril em c
func _dag(f: int, c: Vector2) -> void:
	var w = int(q.w); var h = int(q.h); var n = int(q.cols)
	g.world.draw_texture_rect_region(g.tex.dag_queda, Rect2((c - Vector2(q.ox, q.oy)).round(), Vector2(w, h)), Rect2(f % n * w, int(f / n) * h, w, h))
func _lamp_glow(f: int, r: float, a: float) -> Array:
	var l = pos() + Vector2(q.lan[f][0], q.lan[f][1]); return [[l.x, l.y, r, Color("#ffc050"), a], [l.x, l.y, r * 0.35, Color("#fff0c0"), a]]
func pos() -> Vector2:
	if t < CUT[2]:
		var a = t - CUT[1]; return Vector2(116 + sin(a / 40.0) * 7, lerpf(40, 116, smoothstep(0, 34, a)) + sin(a / 17.0) * 3)
	var b = t - CUT[3]; return Vector2(114 + sin(b / 34.0) * 6, 122 + sin(b / 15.0) * 3 - 10 * smoothstep(20, 60, b) + 14 * smoothstep(110, 160, b))
func mini_pos() -> Vector2: return Vector2(98 + sin(t / 19.0) * 5, lerpf(-14, 74, smoothstep(4, 62, t)) + 30 * smoothstep(62, 100, t))
func star() -> Vector2:
	var u = (t - CUT[4]) / float(FALL - CUT[4]); return Vector2(lerpf(44, 132, u), lerpf(-24, 150, pow(u, 1.25)))

func _fall() -> void:
	if t < CUT[1]: _alto()
	elif t < CUT[2] or (t >= CUT[3] and t < CUT[4]): _perto()
	elif t < CUT[3]: _olhos()
	else: _do_chao()

# 1: o céu inteiro, a torre sem ninguém no topo, e uma luz pequena caindo
func _alto() -> void:
	var cy = 440.0 * smoothstep(10, 104, t)
	g.world.draw_texture(_art("queda_ceu"), Vector2(0, -round(cy * 0.985)))
	g.world.draw_texture(_art("queda_torre"), Vector2(168, 14 - round(cy * 1.04)))
	var m = mini_pos().round(); g.spr("dag_mini", int(t / 5) % 4, 22, m.x - 11, m.y - 11)
	for i in 5:                                             # faíscas que ficam para trás e somem
		var a = fmod(t + i * 7, 35.0)
		if a < t: _r(m.x + 2 + sin(i * 2.4 + t / 9.0) * 4, m.y - 10 - a * 1.5, 1, 1, Color(1, 0.86, 0.5, 0.8 * (1.0 - a / 35.0)))
	var n = 486.0 - cy                                      # o mar de nuvens sobe até engolir a tela
	if t > 78: n -= pow((t - 78) / 22.0, 2.0) * 90.0
	g.world.draw_texture(_art("queda_nuvens"), Vector2(-40 - t * 0.3, round(n)))
	if n + 148 < 184: _r(0, round(n) + 148, W_, 184, Color("#74477e"))

# 2 e 4: abaixo das nuvens, ao lado da parede da torre
func _perto() -> void:
	_ceu("ruin")
	var far = clampf((t - CUT[1]) / float(CUT[4] - CUT[1]), 0, 1)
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
	for s in 22:                                            # riscos de vento
		var y: float = 200.0 - fmod(wall * (1.4 + g.hsh(s, 3)) + g.hsh(s, 8) * 300, 300.0); _r(g.hsh(s, 5) * 320, y, 1, 14 + g.hsh(s, 6) * 26, Color(1, 1, 1, 0.08 + 0.14 * g.hsh(s, 7)))
	_dag(_f_solto() if t < CUT[2] else _f_acorda(), pos())
	var k = t - PEGA
	if t >= CUT[3] and k >= 0 and k < 26:                    # a luz volta para a mão
		var f = _f_acorda(); var l = pos() + Vector2(q.lan[f][0], q.lan[f][1])
		for i in 12:
			var a = i / 12.0 * TAU + 0.2; var d = 10 + k * 2.2; _r(round(l.x + cos(a) * d), round(l.y + sin(a) * d), 2, 2, Color(1, 0.88, 0.5, 1.0 - k / 26.0))
	if t < CUT[1] + 20:                                     # saindo das nuvens
		var n = 24 - (t - CUT[1]) * 15.0; _r(0, 0, W_, maxf(0, n + 160), Color("#74477e"))
		for i in 9: g.world.draw_circle(Vector2(i * 42 - 8, n + 160 + (i % 3) * 7), 26, Color("#74477e"))

# 3: acorda
const PISCA = [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4]
func _olhos() -> void:
	var a = t - CUT[2]; var f: int = PISCA[a] if a < PISCA.size() else (5 if int(a / 6) % 2 else 6)
	_r(0, 0, W_, 184, Color("#0d0816"))
	for s in 20:
		var y: float = 200.0 - fmod(a * (9.0 + g.hsh(s, 3) * 9) + g.hsh(s, 8) * 260, 260.0); _r(g.hsh(s, 5) * 320, y, 1, 20 + g.hsh(s, 6) * 40, Color(0.65, 0.5, 0.9, 0.18 + 0.2 * g.hsh(s, 7)))
	var h = int(46 * smoothstep(0, 5, a)) * 2; var y0 = 92 - h / 2
	g.world.draw_texture_rect_region(g.tex.dag_olhos, Rect2(0, y0, W_, h), Rect2(0, f * 92 + (92 - h) / 2, W_, h)); _r(0, y0 - 2, W_, 2, Color("#ffc850")); _r(0, y0 + h, W_, 2, Color("#ffc850"))

# 5: visto dos telhados. Lia vê primeiro
func _do_chao() -> void:
	var u = (t - CUT[4]) / float(FALL - CUT[4]); _ceu("ruin"); g.world.draw_texture(_bg("ruin", 1), Vector2.ZERO)
	var s = star(); var d = Vector2(-0.45, -0.89)
	for i in 9: _r(round(s.x + d.x * i * 5), round(s.y + d.y * i * 5), maxi(1, 4 - i / 3), maxi(1, 5 - i / 2), Color(1, 0.8, 0.42, 0.75 * (1.0 - i / 9.0)))
	_r(round(s.x) - 2, round(s.y) - 2, 5, 5, Color("#ffd860")); _r(round(s.x) - 1, round(s.y) - 1, 3, 3, Color.WHITE)
	g.world.draw_texture(_art("queda_cidade"), Vector2(0, 88)); var l = lerpf(0.30, 0.85, u * u)
	g.spr("lia", 0 if t < CUT[4] + 30 else 1, 36, 217 - 18, 124 - 33, true, Color(l, l * 0.86, l * 0.95))
	if t > FALL - 8: _r(0, 0, W_, 184, Color(1, 0.97, 0.88, (t - FALL + 8) / 8.0))

# ---------- o desabamento ----------
func _tower(cx: float, base: float, top_cut: float, lit: float, jit: float) -> void:
	for i in 14:
		var w = 150 - i * 9; var y = base - (i + 1) * 13; var h = i / 13.0
		if h > top_cut: continue
		var x = cx - w / 2.0 + (randf_range(-1, 1) * jit if h > top_cut - 0.3 else 0.0); var on = h > lit
		var c = Color("#4b2b3a").lerp(Color("#8a4a5e"), h); c = c.lerp(Color("#ffcf6b"), 0.62 * clampf(1.0 - absf(h - lit) * 7.0, 0, 1))
		_r(x, y, w, 13, c); _r(x, y, w, 1, c.lightened(0.35)); _r(x + w - 8, y + 1, 8, 12, c.darkened(0.25)); _r(x, y + 11, w, 2, c.darkened(0.35))
		for q in int(w / 10) - 1: _r(x + 6 + q * 10, y + 4, 3, 5, Color("#ffe9a0") if on else c.darkened(0.45))

func _collapse() -> void:
	var dawn = clampf((t - 420) / 760.0, 0, 1)
	_ceu("ruin"); _ceu("sand", Color(1, 1, 1, dawn))
	if t < PERTO:                                           # de longe: a luz desce, e a torre solta o que segurava
		var cut = 1.01 - clampf((t - 400) / 400.0, 0, 1) * 1.05
		_tower(160, 170, cut, 1.0 - clampf(t / 380.0, 0, 1) * 1.05, 0.0 if t < 380 else 1.6)
		for b in bits:
			var t0: float = 400 + (1.0 - b.s) * 400; var a: float = t - t0
			if a < 0: continue
			var w: float = 75 - b.s * 60; var x: float = 160 + b.x * w; var y: float = 170 - b.s * 182
			if b.b: _brick(x + b.x * a * 0.4, y + 0.02 * a * a * b.v - a * 0.4, 4)
			else: _bird(x + b.x * a * 0.9 * b.v, y - a * 0.75 * b.v + sin(a / 14.0 + b.p) * 5, a)
		if t > 400: for q in 12: _r(160 - 100 + q * 17 + sin(t / 11.0 + q) * 4, 166 - g.hsh(q, 4) * minf(34, (t - 400) * 0.1), 24, 40, Color(0.85, 0.7, 0.6, minf(0.5, (t - 400) / 300.0)))
		for l in [3]: g.world.draw_texture(_bg("ruin", l), Vector2(-40, 2))
	elif t < PRACA:                                         # de perto: Dag cai com a lanterna no colo, no meio dos pássaros
		var a = t - PERTO
		for b in bits:
			var y: float = fposmod(b.s * 260 - a * b.v * 3.2, 240) - 24; var x: float = 160 + b.x * 170 + sin(a / 22.0 + b.p) * 6
			if b.b: _brick(x, 184 - y, 5)
			else: _bird(x, y, a + b.p * 9)
		var c = Vector2(164 + sin(a / 40.0) * 8, lerpf(-40, 112, smoothstep(0, 60, a)) + sin(a / 19.0) * 4 + pow(clampf((a - 214) / 36.0, 0, 1), 2) * 130); var f = int(q.solto) + int(q.acorda) + int(t / 6) % int(q.calma)
		_dag(f, c); g._lamp_pos = c + Vector2(q.lan[f][0], q.lan[f][1])
	else:                                                   # na praça: desta vez há quem segure
		var a = t - PRACA; var land = 120; var gy = 158
		for b in bits:
			if not b.b: _bird(160 + b.x * 170 + sin(a / 22.0 + b.p) * 6, b.s * 184 - maxf(0, a - land) * b.v * 0.8 - 20 - a * 0.1, a + b.p * 9)
		g.world.draw_texture(_bg("ruin", 3), Vector2(-90, gy - 176)); _r(-5, gy, W_ + 10, 60, Color("#312838")); _r(-5, gy, W_ + 10, 1, Color("#c9b48c"))
		var cx = 160 + sin(minf(a, 84) / 84.0 * PI * 2.0) * 13.0 * (1.0 - smoothstep(60, 84, a)); var sag = 0.0            # correm de um lado para o outro até acertar o lugar
		if a >= land: sag = 15.0 * exp(-(a - land) / 26.0) * cos((a - land) / 5.5) + 4.0
		var bob = 1 if a > land and t % 50 > 25 else 0; var run = a < 84
		g.spr("ofer", bob, 36, cx - 34 - 18, gy - 36); g.spr("tirza", 1 - bob, 36, cx + 34 - 18, gy - 36, true)
		for s in 41:
			var u = s / 20.0 - 1.0; var yy = gy - 21 + sag * (1.0 - u * u) + 2; var cc = Color("#d8434a") if int(s / 5) % 2 else Color("#f6e6bc"); _r(round(cx) - 41 + s * 2, yy, 2, 4, cc); _r(round(cx) - 41 + s * 2, yy + 3, 2, 1, cc.darkened(0.3))
		g.spr("boaz", 2 + int(t / 5) % 6 if run else bob, 36, cx - 50 - 18, gy - 33); g.spr("judite", bob, 36, cx + 50 - 18, gy - 33, true)
		g.spr("lia", int(t / 9) % 2, 36, 246 - 18, gy - 33 - (absf(sin(t / 7.0)) * 7 if a < land + 90 else 0.0), true)
		if a < land:
			var u = clampf((a - 40) / float(land - 40), 0, 1); var y = lerpf(-20, gy - 26, u * u); g._lamp_pos = Vector2(163, y - 6 if a > 40 else -60.0)
			if a > 40: g.spr("dag_mini", int(t / 5) % 4, 22, 160 - 11, y - 11)
		else: g.spr("dag_chao", 0 if a < land + 120 else 1, 24, 160 - 12, gy - 21 + sag - 15); g._lamp_pos = Vector2(160, gy - 24 + sag)

func _brick(x: float, y: float, s: int) -> void: _r(round(x), round(y), s + 3, s, Color("#93483a")); _r(round(x), round(y), s + 3, 1, Color("#e09a6a"))
func _bird(x: float, y: float, a: float) -> void:
	if x > -10 and x < 330 and y > -10 and y < 190: g.spr("passaro", int(a / 7) % 2, 9, x, y)

# ---------- a cidade sem a sombra ----------
func _dawn() -> void:
	_ceu("sand")
	for l in [2, 3]: g.world.draw_texture(_bg("ruin", l), Vector2(-60 * l, -20.0 - l * 2), Color(1.12, 1.02, 0.96))
	for i in 9:
		var b = {"p": i * 1.7}; _bird(fmod(i * 47 + t * (0.25 + i % 3 * 0.08), 360.0) - 20, 26 + (i * 23) % 60 + sin(t / 30.0 + b.p) * 4, t + i * 5)
