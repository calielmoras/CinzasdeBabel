# Cenas sem controle: a queda de 8 segundos que abre o jogo e o desabamento que o encerra. Tudo em 320x184.
class_name Cine
extends RefCounted

const FALL = 480            # 8 s a 60 quadros por segundo; o baque da música cai aqui
const COLLAPSE = 1560
var kind = ""
var t = 0
var end = 0
var warned = 0              # primeira tecla avisa, a segunda pula
var g                        # main.gd
var wall = 0.0
var bits: Array = []

func _init(main, k: String) -> void:
	g = main; kind = k
	for n in (SKIES if k == "fall" else ["ruin", "sand"]): _bg(n, 0)
	for i in [2, 3]: _bg("ruin", i)
	end = {"fall": FALL, "collapse": COLLAPSE}.get(k, 1 << 30)
	if k == "collapse":
		for i in 150: bits.append({"s": randf(), "x": randf_range(-1, 1), "v": randf_range(0.6, 1.8), "b": i % 3 == 0, "p": randf() * TAU})

func step() -> bool:
	t += 1
	if warned > 0: warned -= 1
	if kind == "fall": wall += 5.0 + 7.0 * minf(1.0, t / 300.0)
	if kind == "collapse":
		if t in [400, 800]: g.shake = 40; g.play_sfx("slam"); g.pad.buzz(0.5, 1.0, 0.6)
		if t > 400 and t < 900 and t % 46 == 0: g.play_sfx("crumble"); g.shake = maxi(g.shake, 10)
		if t == 1200: g.play_sfx("free"); g.shake = 10; g.pad.buzz(0.6, 0.4, 0.3)
	return t >= end

func draw() -> void:
	match kind:
		"fall": _fall()
		"collapse": _collapse()
		"dawn": _dawn()

func _r(x, y, w, h, c: Color) -> void: g._rect(g.world, x, y, w, h, c)
var cache = {}
func _bg(n: String, i: int) -> Texture2D:                   # guarda a textura: solta antes do desenho, ela viraria branco
	var k = "%s_%d" % [n, i]
	if not cache.has(k): cache[k] = load("res://art/bg/%s.png" % k)
	return cache[k]

# ---------- a queda ----------
const SKIES = ["summit", "dark", "garden", "market", "split", "city", "wood", "aqua", "kiln", "sand", "ruin"]
const BRICK = {"summit": "#b8a4c8", "dark": "#2c3a5c", "garden": "#8a9a6a", "market": "#b0705a", "split": "#7a5a9a", "city": "#6a5a86", "wood": "#7a5440", "aqua": "#4a7a80", "kiln": "#7a3a34", "sand": "#c08a54", "ruin": "#7a5648"}
func _fall() -> void:
	var u = t / float(FALL); var k = minf(u * 1.06, 1.0) * (SKIES.size() - 1); var i = mini(int(k), SKIES.size() - 2); var f = smoothstep(0.35, 0.9, k - i)
	g.world.draw_texture(_bg(SKIES[i], 0), Vector2.ZERO)
	g.world.draw_texture(_bg(SKIES[i + 1], 0), Vector2.ZERO, Color(1, 1, 1, f))
	for c in 9:                                             # nuvens que sobem rasgadas pela velocidade
		var sp = 3.0 + g.hsh(c, 2) * 5.0; var y: float = 200.0 - fmod(wall * sp * 0.16 + g.hsh(c, 5) * 260, 260.0); var w: float = 40 + g.hsh(c, 7) * 70; var x: float = g.hsh(c, 9) * 230 - 30
		for j in 4: _r(x + j * 7, y + j * 5, w - j * 14, 4, Color(1, 0.96, 0.92, 0.10 + 0.03 * c / 3.0))
	var near = clampf((t - 392) / 88.0, 0, 1)               # a cidade chegando
	if near > 0:
		var e = 1.0 - pow(1.0 - near, 1.6)
		for l in [2, 3]: g.world.draw_texture(_bg("ruin", l), Vector2(-60 * l, lerpf(230 + l * 40, -28.0 - l * 2, e)))
	# a parede da torre passa à direita, andar por andar
	var col = Color(BRICK[SKIES[i]]).lerp(Color(BRICK[SKIES[i + 1]]), f); var wx = 232
	for r in range(-1, 14):
		var row = int(wall / 16.0) + r; var y = r * 16 - fmod(wall, 16.0); var sh: float = g.hsh(row, 1) * 0.16
		_r(wx + (3 if row % 9 == 0 else 6), y, 100, 16, col.darkened(0.16 + sh))
		_r(wx + 6, y, 100, 1, col.darkened(0.5)); _r(wx + 6, y + 1, 3, 15, col.lightened(0.25))
		for q in 4: _r(wx + 6 + q * 26 + (13 if row % 2 else 0), y, 1, 16, col.darkened(0.5))
		if row % 9 == 0: _r(wx - 2, y, 110, 5, col.lightened(0.2)); _r(wx - 2, y + 5, 110, 2, col.darkened(0.55))
		if g.hsh(row, 4) < 0.24: _r(wx + 30, y + 2, 8, 12, col.darkened(0.62)); _r(wx + 32, y + 4, 4, 8, Color("#ffcf6b") if g.hsh(row, 6) < 0.6 else col.darkened(0.7))
	for s in 26:                                            # riscos de vento
		var y: float = 200.0 - fmod(wall * (1.4 + g.hsh(s, 3)) + g.hsh(s, 8) * 300, 300.0); _r(g.hsh(s, 5) * 320, y, 1, 14 + g.hsh(s, 6) * 26, Color(1, 1, 1, 0.10 + 0.16 * g.hsh(s, 7)))
	var p = pos()
	for q in 22:                                            # a luz da lanterna deixa um fio
		var yy = p.y - 16 - q * 8; _r(p.x + 17 + sin((t - q * 2) / 9.0) * (2 + q * 0.4), yy, 2 if q < 9 else 1, 8, Color(1, 0.84, 0.45, 0.75 * (1.0 - q / 22.0)))
	g.world.draw_set_transform(p, sin(t / 34.0) * 0.34, Vector2.ONE)
	g.world.draw_texture_rect_region(g.tex.dag_queda, Rect2(-24, -24, 48, 48), Rect2(48 * (int(t / 4) % 2), 0, 48, 48))
	var lp = Vector2(18, -21 + sin(t / 5.0)); _r(lp.x - 3, lp.y - 4, 7, 9, Color("#1a0f1e")); _r(lp.x - 2, lp.y - 2, 5, 5, Color("#ffd860")); _r(lp.x - 1, lp.y - 1, 3, 3, Color.WHITE)
	g.world.draw_set_transform(Vector2.ZERO)

func pos() -> Vector2:
	var e = clampf((t - 440) / 40.0, 0, 1)
	return Vector2(118 + sin(t / 70.0) * 22, lerpf(-30, 84, smoothstep(0, 70, t)) + sin(t / 23.0) * 5 + e * e * 74)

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
	g.world.draw_texture(_bg("ruin", 0), Vector2.ZERO); g.world.draw_texture(_bg("sand", 0), Vector2.ZERO, Color(1, 1, 1, dawn))
	if t < 830:                                             # de longe: a luz desce, e a torre solta o que segurava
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
	else:                                                   # de perto: Dag cai, e desta vez há quem segure
		var a = t - 830; var land = 370
		for b in bits:
			var y: float = fposmod(b.s * 260 - a * b.v * 3.2, 240) - 24 if a < land else b.s * 184 - (a - land) * b.v * 0.8 - 20
			var x: float = 160 + b.x * 170 + sin(a / 22.0 + b.p) * 6
			if b.b: if a < land: _brick(x, 184 - y, 5)
			else: _bird(x, y, a + b.p * 9)
		var k = clampf((a - land + 110) / 110.0, 0, 1); var gy = lerpf(262, 162, 1.0 - pow(1.0 - k, 2.0))
		if k > 0:
			g.world.draw_texture(_bg("ruin", 3), Vector2(-90, gy - 176)); _r(0, gy, W_, 60, Color("#312838")); _r(0, gy, W_, 1, Color("#c9b48c"))
			var sag = 0.0
			if a >= land: sag = 15.0 * exp(-(a - land) / 26.0) * cos((a - land) / 5.5) + 4.0
			for s in 41:
				var q = s / 20.0 - 1.0; var yy = gy - 21 + sag * (1.0 - q * q) + 2; var cc = Color("#d8434a") if int(s / 5) % 2 else Color("#f6e6bc"); _r(119 + s * 2, yy, 2, 4, cc); _r(119 + s * 2, yy + 3, 2, 1, cc.darkened(0.3))
			var bob = 1 if a > land and t % 50 > 25 else 0
			g.spr("boaz2", bob, 36, 112 - 18, gy - 33); g.spr("icabode2", bob, 36, 208 - 18, gy - 33, true); g.spr("noa2", 0 if (t / 12) % 2 else 1, 36, 238 - 18, gy - 33, true)
			g._lamp_pos = Vector2(160, gy - 24 + sag)
		if a < land:
			var y = lerpf(-30, 84, smoothstep(0, 60, a)) + sin(a / 19.0) * 5; var z = clampf((a - land + 34) / 34.0, 0, 1); y = lerpf(y, 134, z * z); g._lamp_pos = Vector2(172, y - 20)
			g.world.draw_set_transform(Vector2(160, y), sin(a / 30.0) * 0.3 * (1 - z)); g.world.draw_texture_rect_region(g.tex.dag_queda, Rect2(-24, -24, 48, 48), Rect2(48 * (int(t / 4) % 2), 0, 48, 48)); g.world.draw_set_transform(Vector2.ZERO)
		else: var sg = 15.0 * exp(-(a - land) / 26.0) * cos((a - land) / 5.5) + 4.0; g.spr("dag_chao", 0 if a < land + 120 else 1, 24, 160 - 12, gy - 21 + sg - 15)

const W_ = 320
func _brick(x: float, y: float, s: int) -> void: _r(round(x), round(y), s + 3, s, Color("#93483a")); _r(round(x), round(y), s + 3, 1, Color("#e09a6a"))
func _bird(x: float, y: float, a: float) -> void:
	if x > -10 and x < 330 and y > -10 and y < 190: g.spr("passaro", int(a / 7) % 2, 9, x, y)

# ---------- a cidade sem a sombra ----------
func _dawn() -> void:
	g.world.draw_texture(_bg("sand", 0), Vector2.ZERO)
	for l in [2, 3]: g.world.draw_texture(_bg("ruin", l), Vector2(-60 * l, -20.0 - l * 2), Color(1.12, 1.02, 0.96))
	for i in 9:
		var b = {"p": i * 1.7}; _bird(fmod(i * 47 + t * (0.25 + i % 3 * 0.08), 360.0) - 20, 26 + (i * 23) % 60 + sin(t / 30.0 + b.p) * 4, t + i * 5)
