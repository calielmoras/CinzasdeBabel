# As cenas da história: o prólogo que vem antes da queda e as que marcam cada virada (entrar na torre, Boaz decidir subir, a chama do impulso, Natã, o mural inteiro, a despedida).
# A queda e o desabamento continuam em cine.gd. Legendas em tools/story.js (CENAS); desenhos de perto em tools/art_cenas.py; música em tools/musica/cenas.py.
class_name Cenas
extends Cine

const PROLOGO = 2640         # 44 s antes de Dag aparecer
const QUEDA = 840            # a queda, que antes levava 8 s, leva 14
# começo de cada plano do prólogo: a porta no escuro · a água · o primeiro tijolo · a torre cresce · as lâmpadas · o topo
const PLANO = [0, 360, 840, 1260, 1860, 2310, PROLOGO]
# quadro da cena -> quadro da queda (cine.gd): devagar no céu, quase parando quando a mão vai fechar na lanterna; os 8 s da orquestra terminam no impacto
const TEMPO = [[0, 0], [210, 100], [430, 220], [515, 262], [610, 340], [700, 372], [750, 422], [840, 480]]
const DUR = {"torre": 540, "boaz": 660, "chama": 690, "nata": 690, "mural": 600, "despedida": 560}
const MUSICA = {"fall": "abertura", "torre": "torre", "boaz": "memoria", "chama": "luz", "nata": "memoria", "mural": "mural", "despedida": "memoria"}
const TOC = [0, 62, 78]      # a batida dos dois: uma, espera, duas
const OURO := Color("#ffc050")

var vt = 0.0                 # tempo da queda, já esticado
var box: Control
var bars: Array = []
var cap: Label
var tip: Label
var hold_bar: ColorRect
var big: Label
var small: Label
var tip_t = 0
var pts: Array = []          # partículas soltas da cena

func _init(main, k: String) -> void:
	super(main, k)
	end = PROLOGO + QUEDA if k == "fall" else int(DUR[k])
	for n in ["queda_ceu", "queda_torre", "cena_lama", "cena_fachada"]: _art(n)
	for n in ["city", "kiln"]: _bg(n, 0)
	for n in ["boaz", "nata", "mao", "lanterna", "chama"]: if not g.tex.has("cena_" + n): g.tex["cena_" + n] = load("res://art/spr/cena_%s.png" % n)
	_caixa(); tip_t = 270 if k == "fall" else 150

# faixas pretas, legenda e aviso, na camada da interface
func _caixa() -> void:
	box = Control.new(); box.size = Vector2(W_, 184); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.ui.add_child(box); g.ui.move_child(box, 0)
	for i in 2: var b = ColorRect.new(); b.color = Color.BLACK; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(b); bars.append(b)
	var mk = func(f: Font, size: int, col: Color, y: int, h: int, al: int) -> Label:
		var l: Label = g._lbl("", f, size, col, al); l.position = Vector2(6, y); l.size = Vector2(W_ - 12, h); box.add_child(l); return l
	cap = mk.call(g.font_vt, 14, g.INK, 160, 18, HORIZONTAL_ALIGNMENT_CENTER); tip = mk.call(g.font_vt, 9, g.DIM, 1, 10, HORIZONTAL_ALIGNMENT_RIGHT)
	big = mk.call(g.font_px, 26, g.GOLD, 62, 30, HORIZONTAL_ALIGNMENT_CENTER); small = mk.call(g.font_vt, 12, g.INK, 94, 14, HORIZONTAL_ALIGNMENT_CENTER); big.modulate.a = 0; small.modulate.a = 0
	hold_bar = ColorRect.new(); hold_bar.color = g.GOLD; hold_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(hold_bar); _faixas(1.0); _legenda()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(box): box.queue_free()

func _faixas(k: float) -> void:
	bars[0].size = Vector2(W_, 14 * k); bars[1].size = Vector2(W_, 28 * k + 1); bars[1].position = Vector2(0, 184 - 28 * k)
	for b in bars: b.visible = k > 0.0

func aviso() -> void: tip_t = 120     # quem aperta o botão fica sabendo como pular

func _legenda() -> void:
	var s = t / 60.0; var a = 0.0
	for q in g.S.CENAS.get(kind, []):
		if s >= q[0] and s < q[1]: cap.text = q[2]; a = minf(1.0, minf((s - q[0]) / 0.5, (q[1] - s) / 0.4)); break
	cap.modulate.a = a
	tip.text = g.tr_("Segure {k:jump} para pular"); tip_t = maxi(0, tip_t - 1); tip.modulate.a = 1.0 if g.ok_hold > 0 else minf(1.0, tip_t / 30.0)
	hold_bar.size = Vector2(maxf(0, (g.ok_hold - 6) / 30.0) * 80, 1); hold_bar.position = Vector2(W_ - 86, 11); hold_bar.visible = g.ok_hold > 6

func _bate(n: float, vol := 0.8) -> void: g.play_sfx("knock", n); g.pad.buzz(0.15 * vol, 0.0, 0.05)
func _treme(n: int) -> void: g.shake = maxi(g.shake, n)
func _claro() -> float: return 1.0 if g.flash_on else 0.35      # clarões mais fracos para quem os desligou

# ---------- passo ----------
func step() -> bool:
	t += 1; _legenda()
	for q in pts: q.x += q.vx; q.y += q.vy; q.vy += q.get("g", 0.0); q.life -= 1
	pts = pts.filter(func(q): return q.life > 0)
	match kind:
		"fall": _passo_abertura()
		"torre":
			if t < 104 and t % 15 == 0 and t > 20: g.play_sfx("hop", 0.8)
			if t in [150, 470]: _treme(26); g.play_sfx("slam", 0.6); g.pad.buzz(0.3, 0.7, 0.5)
			if t in range(150, 190) and t % 2 == 0: _po(randf_range(96, 204), 22 + randf() * 8)
		"boaz":
			if t == 208: g.play_sfx("lamp", 0.9)
			if t == 566: g.play_sfx("land", 0.7); _treme(5)
		"chama":
			if t == 6: g.play_sfx("torch", 0.7)
			if t == 292: g.play_sfx("gain"); _treme(18); g.pad.buzz(0.6, 0.6, 0.5)
			if t in DASH: g.play_sfx("dash"); _treme(5); g.pad.buzz(0.25, 0.0, 0.08)
			if t == 588: g.play_sfx("gold"); _treme(10)
		"nata":
			for q in TOC: if t in [96 + q, 446 + q]: _bate(1.0 if t < 330 else 0.8); _treme(2)
		"mural":
			if t < 470 and t % 58 == 20: g.play_sfx("lamp", 0.7 + t / 900.0)
			if t == 492: g.play_sfx("mural")
		"despedida":
			for q in TOC: if t in [250 + q, 392 + q]: _bate(0.75 if t < 380 else 1.15)
	return t >= end

func _po(x: float, y: float) -> void: pts.append({"x": x, "y": y, "vx": randf_range(-0.2, 0.2), "vy": 0.2, "g": 0.05, "life": 50, "c": Color("#d9b99a", 0.6), "s": 1 + randi() % 2})

func _passo_abertura() -> void:
	if t < PROLOGO:
		if t in [100, 128, 156, 226, 250, 274]: _bate(0.5 if t < 200 else 0.44); _treme(4 if t < 200 else 2); for i in 7: _po(randf_range(100, 220), 24)
		if t == PLANO[1] + 154: _treme(8)
		if t == PLANO[2] + 128: g.play_sfx("thud", 0.8); _treme(9); g.pad.buzz(0.2, 0.5, 0.2); for i in 16: pts.append({"x": randf_range(116, 196), "y": 150.0, "vx": randf_range(-1.1, 1.1), "vy": randf_range(-0.9, -0.1), "g": 0.05, "life": 34, "c": Color("#a8807a"), "s": 1 + i % 2})
		var a = t - PLANO[3]
		if a > 40 and a < 560 and _fiada(a) != _fiada(a - 1): g.play_sfx("brick", 0.7); _treme(3); for i in 4: pts.append({"x": randf_range(98, 222), "y": 147.0, "vx": randf_range(-0.6, 0.6), "vy": -0.3, "g": 0.02, "life": 26, "c": Color("#c9a08a", 0.8), "s": 2})
		if t > PLANO[4] and t < PLANO[5] - 30 and (t - PLANO[4]) % 46 == 30: g.play_sfx("lamp", 0.75 + (t - PLANO[4]) / 900.0)
		if t == PROLOGO - 74: g.play_sfx("crystal", 0.6)
		return
	var a = t - PROLOGO; var v0 = vt; _faixas(1.0 - smoothstep(0, 60, a))
	for i in TEMPO.size() - 1: if a >= TEMPO[i][0] and a <= TEMPO[i + 1][0]: vt = lerpf(TEMPO[i][1], TEMPO[i + 1][1], (a - TEMPO[i][0]) / float(TEMPO[i + 1][0] - TEMPO[i][0]))
	wall += 11.0 * (vt - v0)
	if v0 < PEGA and vt >= PEGA: g.play_sfx("lamp"); g.pad.buzz(0.3, 0.2, 0.15)

# faz f() com o relógio da queda no lugar do relógio da cena
func _na_queda(f: Callable) -> void: var r = t; t = int(vt); f.call(); t = r

# ---------- desenho ----------
func draw() -> void:
	match kind:
		"fall":
			if t >= PROLOGO: _na_queda(_fall)
			else: _prologo()
		"torre": _torre()
		"boaz": _boaz()
		"chama": _chama()
		"nata": _nata()
		"mural": _mural()
		"despedida": _despedida()
	for q in pts: _r(round(q.x), round(q.y), q.s, q.s, Color(q.c, q.c.a * minf(1.0, q.life / 12.0)))

var _luzes: Array = []       # luzes do quadro que acabou de ser desenhado
func _luz(x: float, y: float, r: float, a: float, c := OURO) -> void: _luzes.append([x, y, r, c, a])
func glows() -> Array:
	if kind == "fall" and t >= PROLOGO: var r = t; t = int(vt); var l = super.glows(); t = r; return l
	var o = _luzes; _luzes = []; return o

func _veu(a: float, c := Color.BLACK) -> void: if a > 0: _r(-6, -6, W_ + 12, 196, Color(c, minf(1.0, a)))
# aparece em n quadros e some nos n últimos
func _abre(a: float, dur: float, n := 24.0, c := Color.BLACK) -> void: _veu(maxf(1.0 - a / n, 1.0 - (dur - a) / n), c)
func _spr(n: String, f: int, fw: int, x: float, y: float, m := Color.WHITE) -> void: var q: Texture2D = g.tex[n]; g.world.draw_texture_rect_region(q, Rect2(round(x), round(y), fw, q.get_height()), Rect2(f * fw, 0, fw, q.get_height()), m)

func _prologo() -> void:
	var i = 0
	while t >= PLANO[i + 1]: i += 1
	var a = t - PLANO[i]; var n = PLANO[i + 1] - PLANO[i]
	match i:
		0: _porta(a); _veu(maxf(1.0 - a / 60.0, (a - n + 30) / 30.0))
		1: _agua(a); _abre(a, n, 36)
		2: _lama(a); _abre(a, n, 30)
		3: _cresce(a); _abre(a, n, 26)
		4: _lampadas(a, n); _veu(1.0 - a / 26.0)
		5: _topo(a, n)

# 1: por dentro de uma porta fechada. Chove. A luz é a que passa por baixo
func _porta(a: float) -> void:
	_r(-6, -6, W_ + 12, 196, Color("#040309")); var k = 0.55 + 0.1 * sin(a / 7.0) + 0.08 * sin(a / 2.3); var some = smoothstep(290, 318, a)
	for j in 9: _r(94 + j * 15, 20, 1, 108, Color("#1a2238", 0.35 * k))
	_r(90, 16, 140, 4, Color("#0c0f1c")); _r(88, 16, 4, 114, Color("#0c0f1c")); _r(228, 16, 4, 114, Color("#0c0f1c"))
	for j in 9: _r(92 - j * 5, 131 + j * 3, 136 + j * 10, 3, Color("#4a6a9a", (0.2 - j * 0.021) * k))
	_r(92, 129, 136, 2, Color("#9ac0ea", 0.95 * k)); _luz(160, 130, 70, 0.10 * k, Color("#6a9ae0"))
	for q in [[134, 13], [160, 12]]:                       # alguém está em pé do outro lado. Depois, não está
		var x: float = q[0] + sin(a / 31.0) * 1.5
		_r(x, 129, q[1], 2, Color(Color("#040309"), 1.0 - some)); for j in 9: _r(x + (x - 154) * 0.06 * j - 1, 131 + j * 3, q[1] + 2 + j * 0.6, 3, Color(Color("#040309"), 0.7 * (1.0 - some)))
	for j in 26: var u = fmod(a * (0.004 + g.hsh(j, 2) * 0.006) + g.hsh(j, 5), 1.0); _r(96 + g.hsh(j, 7) * 128, 131 + u * 22, 2 + u * 3, 1, Color("#a8c8f0", 0.4 * k * (1.0 - u)))      # a água entra
# 2: a água, sem margem. Num relâmpago, alguma coisa boia lá longe
func _agua(a: float) -> void:
	var raio = maxf(maxf(0.0, 1.0 - absf(a - 156) / 5.0), maxf(0.0, 1.0 - absf(a - 170) / 13.0)) * _claro(); var calma = smoothstep(210, 340, a); var hz = 78
	for j in 13: _r(-6, j * 6, W_ + 12, 6, Color("#05060f").lerp(Color("#1c2744"), j / 12.0).lerp(Color("#6a7694"), calma * j / 12.0 * 0.55).lerp(Color("#c8d4f4"), raio * 0.7))
	for j in 7: var x: float = fposmod(g.hsh(j, 1) * 420 + a * (0.2 + g.hsh(j, 3) * 0.3), 460.0) - 90; for m in 3: _r(x + m * 9, 14 + j * 7 + m * 3, 96 - m * 20, 3, Color("#03040a", 0.45))
	var by = hz - 6 + sin(a / 26.0) * 1.6; var bc = Color("#05060f").lerp(Color("#101830"), 0.4) if raio < 0.05 else Color("#04050c")
	if raio > 0.02 or calma > 0.1:                         # um casco escuro, com um telhado só
		var al = maxf(minf(1.0, raio * 2.0), calma * 0.75); for m in 5: _r(214 - (4 - m) * 1.5 + (0 if m < 4 else 2), by + m * 1.6, 44 + (4 - m) * 3 - (0 if m < 4 else 4), 2, Color(bc, al))
		_r(222, by - 4, 28, 4, Color(bc, al)); _r(225, by - 6, 22, 2, Color(bc, al))
	for r in 15:                                            # ondas em fileiras, maiores perto de quem olha
		var u = r / 14.0; var y = hz + pow(u, 1.6) * 100; var h = 8 + u * 22; var amp = (1.0 + u * 11.0) * (1.0 - 0.7 * calma)
		var c = Color("#0b1122").lerp(Color("#182a48"), 0.5 + 0.5 * sin(r * 2.1)).lerp(Color("#44506e"), calma * (1.0 - u) * 0.6).lerp(Color("#9ab0dc"), raio * 0.4 * (1.0 - u * 0.5)); var cr = c.lightened(0.16 + 0.12 * (1.0 - calma))
		for i in 41:
			var x = i * 8 - 4; var o = sin(x / (18.0 + u * 34.0) + a / (17.0 + r) + r * 1.9) + 0.45 * sin(x / (9.0 + u * 13.0) - a / 13.0 + r)
			var yy = round(y + o * amp); _r(x, yy, 8, h, c); if o < -0.35: _r(x, yy, 8, 1, cr)
	for s in int(70 * (1.0 - calma)): var y: float = fmod(a * (6.0 + g.hsh(s, 3) * 5) + g.hsh(s, 8) * 220, 220.0) - 20; _r(fposmod(g.hsh(s, 5) * 340 - y * 0.22, 330.0), y, 1, 9 + g.hsh(s, 6) * 10, Color(0.7, 0.8, 1.0, 0.12 + 0.16 * g.hsh(s, 7)))
# 3: a água baixou. Uma mão preta de piche põe o primeiro tijolo
func _lama(a: float) -> void:
	g.world.draw_texture(_art("cena_lama"), Vector2.ZERO); for q in [[-5, 0], [320, 319]]: g.world.draw_texture_rect_region(_art("cena_lama"), Rect2(q[0], 0, 5, 184), Rect2(q[1], 0, 1, 184))
	var u = smoothstep(40, 128, a); var x = lerpf(230, 108, u); var y = lerpf(18, 68, smoothstep(60, 128, a)); var s = smoothstep(176, 262, a)
	if a >= 128: _r(118, 149, 80, 4, Color("#1c1220", 0.55)); _r(122, 153, 66, 2, Color("#1c1220", 0.3))
	_spr("cena_mao", 0, 290, x, y - 76); _spr("cena_mao", 1 if a < 158 else 2, 290, x + s * 250, y - 76 - s * 120)
	if a > 262: for i in 5: _r(130 + i * 13 + sin(a / 30.0 + i) * 2, 108 - fmod(a * 0.12 + i * 7, 26.0), 1, 1, Color("#ffe0b8", 0.35))
# 4: cada tijolo novo entra por baixo, e a torre sobe
func _fiada(a: float) -> int: return int(150.0 * pow(clampf((a - 30) / 530.0, 0, 1), 1.5) / 10.0)
func _cresce(a: float) -> void:
	var f = a * a / 60000.0 * 3.4 + a / 260.0; var L = ["ruin", "sand", "city", "ruin"]; var i = int(f) % 3; var k = smoothstep(0.35, 1.0, fmod(f, 1.0))      # os dias passam cada vez mais depressa
	_ceu(L[i]); _ceu(L[i + 1], Color(1, 1, 1, k))
	var escuro = (k if i == 1 else (1.0 - k if i == 2 else 0.0)); var tom = Color(1, 0.92, 0.88).lerp(Color("#6a6cae"), escuro)
	var alt = 10.0 + _fiada(a) * 10.0 + 6.0 * smoothstep(0, 40, a); var T_ := _art("queda_torre"); g.world.draw_texture_rect_region(T_, Rect2(85, round(148 - alt), 150, alt), Rect2(0, 0, 150, alt), tom)
	if escuro > 0.4: _luz(160, 148 - alt * 0.5, 60, 0.12 * escuro)
	_r(-6, 148, W_ + 12, 42, Color("#3a2430").lerp(Color("#171430"), escuro)); _r(-6, 148, W_ + 12, 1, Color("#e0a878").lerp(Color("#4a4a86"), escuro))
	for q in 14:                                            # a fila, dos dois lados, um tijolo por pessoa
		var d = 1 if q % 2 else -1; var u = fmod(q / 14.0 + a * 0.0017, 1.0); if a < 60 + q * 14: continue
		var x = 160 - d * lerpf(176, 44, u); g.spr("peregrino", int(a / 6 + q) % 4, 20, x - 10, 151 - 23 + (q % 3), d < 0, Color(0.34, 0.24, 0.34, minf(1.0, (1.0 - u) * 9))); _r(round(x) + d * 5 - 2, 151 - 14 + (q % 3), 5, 3, Color("#c2684a", minf(1.0, (1.0 - u) * 9)))
# 5: noite; uma luz por vez, sempre um pouco mais acima
func _lampadas(a: float, n: float) -> void: _noite(456.0 * (1.0 - smoothstep(20, n, a)), lerpf(96, 168, smoothstep(60, n, a)), a / (n - 30.0))
func _noite(cy: float, tx: float, prog: float) -> void:
	g.world.draw_texture_rect_region(_art("queda_ceu"), Rect2(-6, 0, W_ + 12, 184), Rect2(0, cy * 0.5, W_, 184)); g.world.draw_texture(_art("queda_torre"), Vector2(round(tx), 14 - round(cy)))
	for i in 27:
		var p = _degrau(i); var y = p.y + 14 - cy; if y < -10 or y > 194 or prog * 27.0 < i: continue
		var nova = clampf(1.0 - (prog * 27.0 - i) / 1.4, 0, 1); _r(round(tx + p.x) - 1, round(y) - 2, 3, 4, Color("#ffd878")); _r(round(tx + p.x), round(y) - 1, 1, 2, Color.WHITE); _luz(tx + p.x, y, 13 + 16 * nova, 0.42 + 0.3 * nova)
func _degrau(i: int) -> Vector2: var y = 618.0 - i * 22.0; var hw = 33 + 27 * pow(clampf((y - 34) / 606.0, 0, 1), 1.25); return Vector2(76 + sin(i * 0.8) * hw * 0.82, y)
# 6: o topo. Uma brasa que ninguém olha e uma estrela que não aguenta
func _topo(a: float, n: float) -> void:
	_noite(0, 168, 1.0); var fx = 244; for i in 3: _r(fx - 2 + i * 2, 45 - (int(a / 6) + i * 2) % 3, 1, 3, Color("#ff9a4a")); _luz(fx, 44, 15 + sin(a / 5.0) * 2, 0.5, Color("#ff8a3a"))
	for i in 4: var q = fmod(a + i * 13, 52.0); _r(fx + sin(i * 2 + a / 12.0) * 3 + q * 0.3, 42 - q * 0.6, 1, 1, Color("#ffb060", 0.8 * (1.0 - q / 52.0)))
	var u = smoothstep(60, n - 74, a); var s = Vector2(98, 34); var cai = clampf((a - n + 74) / 40.0, 0, 1)
	if cai <= 0.0: s.x += sin(a * 1.9) * u * 1.4
	var br = (0.35 + 0.65 * u) * (0.7 + 0.3 * sin(a / (9.0 - 5.0 * u))) * (1.0 - cai); var L = 1 + int(u * 5 * br)
	_r(round(s.x) - L, round(s.y), L * 2 + 1, 1, Color("#fff0c0", br)); _r(round(s.x), round(s.y) - L, 1, L * 2 + 1, Color("#fff0c0", br)); _luz(s.x, s.y, 8 + 26 * u, 0.6 * br)
	if cai > 0.0 and cai < 1.0: _luz(s.x, s.y, 34 + 90 * cai, 0.8 * (1.0 - cai) * _claro(), Color("#fff0c0"))      # apaga-se: o que vem a seguir já é a queda

# ---------- a entrada na torre ----------
func _parede(cy: float) -> void:
	var x := _art("cena_fachada"); g.world.draw_texture(x, Vector2(0, -round(cy))); for q in [[-6, 0], [320, 319]]: g.world.draw_texture_rect_region(x, Rect2(q[0], -round(cy), 6, 760), Rect2(q[1], 0, 1, 760))
func _torre() -> void:
	var a = float(t); var cy = 598.0 * (1.0 - smoothstep(214, 474, a)); _parede(cy); var feet = 746.0 - cy
	if feet < 210:
		var x = lerpf(18, 150, clampf(a / 104.0, 0, 1)); _r(104, feet - 1, 92, 1, Color("#c98a5a", 0.5)); _luz(150, feet - 20, 64, 0.16, Color("#ff9a4a"))
		_dag_pe(x, feet, 3 + int(a / 5) % 6 if a < 104 else (14 if a > 160 else 0), 1)
	for i in 22: var y = fposmod(g.hsh(i, 3) * 200 + a * 0.25 - cy * 0.6, 200.0) - 8; _r(fposmod(g.hsh(i, 4) * 330 + sin(a / 50.0 + i) * 9, 330.0), y, 1, 1, Color("#ffe0c0", 0.4))
	var w = smoothstep(330, 474, a)                         # lá em cima, só nuvem
	for i in 8: var x = fposmod(i * 61 + a * (0.3 + g.hsh(i, 2) * 0.3), 440.0) - 90; for m in 4: _r(x + m * 8, 12 + (i % 4) * 16 + m * 3 - 40 * (1.0 - w), 110 - m * 20, 3, Color("#e8c8e0", 0.16 * w))
	_abre(a, end, 26)

# Dag de corpo inteiro numa cena, com o cachecol e a lanterna do jogo
func _dag_pe(x: float, feet: float, fr: int, dir: int, m := Color.WHITE) -> void:
	g.spr("dag", fr, 20, x - 10, feet - 19, dir < 0, m)
	for i in 6: _r(round(x - dir * (3 + i * 2)), round(feet - 7 + sin(t / 7.0 - i * 0.9) * (0.4 + i * 0.25)), 2, 2, Color("#ff8a2a").lerp(Color("#ffd860"), i / 5.0) * m)
	_r(round(x) - 3, round(feet) - 7, 6, 2, Color("#ff8a2a") * m); var l = Vector2(round(x + dir * 6), round(feet - 5)); _r(l.x - 2, l.y - 3, 5, 7, Color("#1a0f1e")); _r(l.x - 1, l.y - 1, 3, 3, Color("#ffd860")); _r(l.x, l.y, 1, 1, Color.WHITE); _luz(l.x, l.y, 30, 0.42)

# ---------- Boaz decide subir ----------
func _boaz() -> void:
	var a = float(t); var perto = a >= 260 and a < 450
	if perto: _boaz_perto(a - 260); _abre(a - 260, 190, 16); return
	_parede(598); var feet = 148.0; _luz(150, feet - 20, 60, 0.14, Color("#ff9a4a"))
	if a < 260:                                             # três anos, sentado ao lado do portão
		var u = clampf(a / 196.0, 0, 1); var f = 11.0 * (1.0 - pow(1.0 - u, 1.7)); var noite = 0.5 - 0.5 * cos(f * TAU) if u < 1.0 else 0.35 * smoothstep(196, 220, a)
		for q in 5:                                         # quem passa e entra sem olhar
			var w = fmod(a * 0.021 + q * 0.21, 1.0); if u < 0.95: g.spr("peregrino", int(a / 3 + q) % 4, 20, lerpf(-20, 150, w) - 10, feet - 21, false, Color(0.16, 0.1, 0.16, 0.75 * minf(1.0, (1.0 - w) * 6)))
		g.spr("boaz", 12 if fmod(a, 80) > 40 else 13, 36, 236 - 18, feet - 33, true)
		_veu(0.62 * noite, Color("#0a0c2c")); if fmod(f, 4.0) > 3.0 and u < 1.0: for s in 40: _r(g.hsh(s, 5) * 320, fmod(a * 7 + g.hsh(s, 8) * 200, 200.0), 1, 9, Color(0.7, 0.8, 1, 0.25))
		if a > 200: var x = lerpf(-14, 150, clampf((a - 200) / 54.0, 0, 1)); _dag_pe(x, feet, 3 + int(a / 4) % 6, 1, Color(1, 1, 1, clampf((254 - a) / 8.0, 0, 1)))
		_abre(a, 260, 18)
	else:                                                   # levanta, anda até a soleira, para. E passa
		var b = a - 450; _veu(0.3, Color("#0a0c2c")); var x = 236.0; var fr = 1 if fmod(b, 50) > 25 else 0
		if b > 16 and b < 84: x = lerpf(236, 192, (b - 16) / 68.0); fr = 2 + int(b / 6) % 6
		elif b >= 84 and b < 116: x = 192
		elif b >= 116: x = lerpf(192, 150, (b - 116) / 60.0); fr = 2 + int(b / 7) % 6
		g.spr("boaz", fr, 36, x - 18, feet - 33, true, Color(1, 1, 1, clampf((196 - b) / 20.0, 0, 1))); _abre(b, 210, 18)

func _boaz_perto(a: float) -> void:
	_r(-6, -6, W_ + 12, 196, Color("#100c1a")); var lx = lerpf(-60, 390, smoothstep(26, 120, a))      # a lanterna passa por ele
	for r in range(-1, 14): for c in 9: var v: float = g.hsh(r, c); _r(c * 42 - (21 if r % 2 else 0) - 8, r * 14, 41, 13, Color("#2a1e30").lerp(Color("#8a5a3e"), 0.75 * maxf(0.0, 1.0 - absf(c * 42 - lx) / 130.0)).darkened(v * 0.2))
	_r(-6, 152, W_ + 12, 40, Color("#18101e")); _tabua(98, 34, 118); _spr("cena_boaz", 0 if a < 52 else (1 if a < 80 else (2 if a < 138 else 3)), 112, 112, 40)
	var esc = 0.5 * (1.0 - maxf(0.0, 1.0 - absf(160 - lx) / 150.0)); _veu(esc, Color("#0a0818"))
	_luz(lx, 116, 110, 0.34); _luz(lx, 116, 30, 0.22)

# a porta de Boaz, vista de lado
func _tabua(x: float, y: float, h: float, risco := false) -> void:
	_r(x - 1, y - 1, 15, h + 2, Color("#1a0f1e")); _r(x, y, 13, h, Color("#7a4a2c")); _r(x, y, 2, h, Color("#b57a48")); _r(x + 10, y, 3, h, Color("#573220"))
	for i in 3: _r(x, y + 14 + i * (h - 32) / 2.0, 13, 5, Color("#3a2a2a")); _r(x, y + 14 + i * (h - 32) / 2.0, 13, 1, Color("#8a7a70"))
	if risco: for i in 9: _r(x - 1, y + 30 + i * 4 + (i % 3), 2 + i % 2, 1, Color("#2a1614"))

# ---------- a chama ----------
const DASH = [492, 516, 540, 564]
const PONTOS = [Vector2(52, 138), Vector2(128, 100), Vector2(236, 118), Vector2(150, 62), Vector2(270, 34)]
func _chama() -> void:
	var a = float(t)
	if a < 176: _chama_desce(a); _abre(a, 176, 14)
	elif a < 292: _chama_olhos(a - 176); _veu(1.0 - (a - 176) / 8.0); _veu((a - 280) / 12.0 * _claro(), Color("#fff6d8"))
	elif a < 476: _chama_dentro(a - 292); _veu((1.0 - (a - 292) / 26.0) * _claro(), Color("#fff6d8")); _veu((a - 462) / 14.0)
	else: _chama_voo(a - 476); _veu(1.0 - (a - 476) / 10.0); _veu((a - end + 24) / 24.0)

func _chama_desce(a: float) -> void:
	_r(-6, -6, W_ + 12, 196, Color("#080612")); var u = smoothstep(0, 128, a); var c = Vector2(160 + sin(a / 19.0) * 66 * (1.0 - u), lerpf(-26, 54, u) + sin(a / 9.0) * 2)
	var perto = clampf(1.0 - (c - Vector2(160, 104)).length() / 150.0, 0, 1)
	for i in 6: _r(-6, 152 + i * 6, W_ + 12, 6, Color("#2a1826").lerp(Color("#8a4c34"), perto * (1.0 - i / 6.0) * 0.6))
	for i in 18: _r(160 - 60 + i * 7, 153, 3, 1, Color("#ffc070", 0.4 * perto * (1.0 - absf(i - 9) / 9.0)))
	_spr("cena_lanterna", 0 if a < 34 else 1, 72, 124, 62 - 2 * smoothstep(110, 160, a), Color(0.55, 0.52, 0.78).lerp(Color.WHITE, perto))
	for i in 9: var q = a - i * 5; if q > 0: var v = smoothstep(0, 128, q); _r(160 + sin(q / 19.0) * 66 * (1.0 - v) + sin(i * 3.0) * 3, lerpf(-26, 54, v) - i * 2, 2 if i < 4 else 1, 2 if i < 4 else 1, Color("#ffb84a", 0.7 * (1.0 - i / 9.0)))
	_spr("cena_chama", int(a / 5) % 8, 48, c.x - 24, c.y - 44); _luz(c.x, c.y - 14, 74 + sin(a / 5.0) * 4, 0.42, Color("#ff9a3a")); _luz(c.x, c.y - 14, 26, 0.4)

func _chama_olhos(a: float) -> void:
	_r(-6, -6, W_ + 12, 196, Color("#1a0c10").lerp(Color("#ffb040"), a / 116.0 * 0.5)); var h = int(46 * smoothstep(0, 9, a)) * 2; var y0 = 84 - h / 2
	g.world.draw_texture_rect_region(g.tex.dag_olhos, Rect2(0, y0, W_, h), Rect2(0, (4 if a > 74 else (5 if int(a / 9) % 2 else 6)) * 92 + (92 - h) / 2, W_, h)); _r(0, y0, W_, h, Color(1.0, 0.62, 0.2, 0.10 + 0.22 * a / 116.0))
	_r(0, y0 - 2, W_, 2, Color("#ffc850")); _r(0, y0 + h, W_, 2, Color("#ffc850"))
	for i in 24: var y = 190.0 - fmod(a * (1.2 + g.hsh(i, 3) * 2) + g.hsh(i, 8) * 200, 200.0); _r(g.hsh(i, 5) * 320, y, 1 + i % 2, 1 + i % 2, Color("#ffe08a", 0.8))
	_luz(160, 170, 150, 0.12 + 0.3 * a / 116.0, Color("#ff9a3a"))

func _chama_dentro(a: float) -> void:
	_r(-6, -6, W_ + 12, 196, Color("#3a1430")); var c = Vector2(160, 118 - 22 * smoothstep(0, 170, a) + sin(a / 17.0) * 2)
	for i in 20:                                            # raios que giram devagar
		var an = i / 20.0 * TAU + a * 0.006; var an2 = an + 0.13 + 0.05 * sin(a / 14.0 + i); var R = 260.0; var col = Color("#ff9a3a", 0.30) if i % 2 else Color("#ffd070", 0.24)
		g.world.draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(an), sin(an)) * R, c + Vector2(cos(an2), sin(an2)) * R]), col)
	for i in 3: var r = fmod(a * 1.6 + i * 60, 180.0); g.world.draw_arc(c, r, 0, TAU, 48, Color("#ffe9a0", 0.5 * (1.0 - r / 180.0)), 2.0)
	for i in 34: var y = 190.0 - fmod(a * (0.8 + g.hsh(i, 3) * 2.2) + g.hsh(i, 8) * 200, 200.0); _r(160 + (g.hsh(i, 5) - 0.5) * 260 + sin(a / 20.0 + i) * 5, y, 1 + i % 2, 2 + i % 3, Color("#fff0b0", 0.75))
	var f = int(q.solto) + int(q.acorda) + int(a / 7) % int(q.calma); _dag(f, c + Vector2(14, 14)); var l = c + Vector2(14, 14) + Vector2(q.lan[f][0], q.lan[f][1]); _luz(l.x, l.y, 90 + sin(a / 6.0) * 8, 0.26); _luz(l.x, l.y, 22, 0.55, Color("#fff0c0"))

func _chama_voo(a: float) -> void:
	var col = Color("#4a2a44"); _r(-6, -6, W_ + 12, 196, Color("#1c1026")); var sc = a * 1.4
	for r in range(-1, 17): for lado in 2:                  # um poço da torre, subindo
		var row = r - int(sc / 12.0); var y = r * 12 + fmod(sc, 12.0) - 12; var w = 34 + int(g.hsh(row, 3 + lado) * 14); var x0 = -6 if lado == 0 else 326 - w; var cc = col.darkened(g.hsh(row, lado) * 0.3); _r(x0, y, w, 12, cc); _r(x0, y, w, 1, cc.lightened(0.25)); _r(x0 + w - 1 if lado == 0 else x0, y, 1, 12, cc.lightened(0.35))
	var b = a + 476; var n = 0
	while n < 4 and b >= DASH[n]: n += 1
	for i in n:                                             # o rastro de cada impulso
		var u0 = clampf((b - DASH[i]) / 7.0, 0, 1); var p0: Vector2 = PONTOS[i]; var p1: Vector2 = p0.lerp(PONTOS[i + 1], u0); var al = clampf(1.0 - (b - DASH[i] - 14) / 60.0, 0, 1)
		g.world.draw_line(p0, p1, Color("#ff8a2a", 0.55 * al), 9.0); g.world.draw_line(p0, p1, Color("#ffd860", 0.85 * al), 5.0); g.world.draw_line(p0, p1, Color(1, 1, 1, al), 2.0)
		if b - DASH[i] < 16: g.world.draw_arc(p0, 4 + (b - DASH[i]) * 1.6, 0, TAU, 28, Color("#fff0b0", 1.0 - (b - DASH[i]) / 16.0), 2.0)
		_luz(p1.x, p1.y, 40, 0.5 * al)
	if n < 4 or b < DASH[3] + 8:
		var at: Vector2 = PONTOS[0]; var voa = false
		if n > 0: var u1 = clampf((b - DASH[n - 1]) / 7.0, 0, 1); at = PONTOS[n - 1].lerp(PONTOS[n], u1); voa = u1 < 1.0
		var dir = 1 if n == 0 or PONTOS[n].x > PONTOS[n - 1].x else -1; g.spr("dag", 13 if voa else 9, 20, at.x - 10, at.y - 12, dir < 0); _luz(at.x, at.y, 34, 0.6)
	var k = clampf((b - 584) / 14.0, 0, 1); _r(-6, 58, W_ + 12, 54 * k, Color(0, 0, 0, 0.6 * k)); big.text = "Impulso de luz"; small.text = g.tr_("{k:dash} + direção. Recarrega no chão"); big.modulate.a = k; small.modulate.a = clampf((b - 604) / 16.0, 0, 1)
	if b > end - 24: big.modulate.a = (end - b) / 24.0; small.modulate.a = big.modulate.a

# ---------- Natã e Boaz, um de cada lado ----------
func _nata() -> void:
	var a = float(t); var hoje = a >= 330; var b = a - 330 if hoje else a; var bat = false
	for i in 3: bat = bat or (b - (116 if hoje else 96) - TOC[i] >= -5 and b - (116 if hoje else 96) - TOC[i] < 4)
	if not hoje:                                            # aquela noite: fogo do lado de fora, escuro do lado de dentro
		g.world.draw_texture_rect_region(_bg("kiln", 0), Rect2(-6, 0, 170, 184), Rect2(0, 0, 170, 184))
		for i in 5: g.world.draw_texture_rect_region(_bg("kiln", 2), Rect2(-6, 34 + 0, 166, 120), Rect2(10, 64, 166, 120), Color(1, 1, 1, 0.25))
		for i in 7: var y = fposmod(-a * (0.3 + g.hsh(i, 2) * 0.3) + i * 34, 210.0) - 30; for m in 3: _r(g.hsh(i, 4) * 110 - 10 + m * 7, y + m * 4, 74 - m * 15, 4, Color("#1a0a10", 0.28))
		for i in 26: var y = 160.0 - fmod(a * (0.7 + g.hsh(i, 3) * 1.6) + g.hsh(i, 8) * 170, 170.0); _r(g.hsh(i, 5) * 154 + sin(a / 14.0 + i) * 3, y, 1 + i % 2, 1 + i % 2, Color("#ffb84a", 0.9))
		_r(160, -6, 170, 196, Color("#0c0812")); _luz(40, 150, 100, 0.34 + 0.05 * sin(a / 4.0), Color("#ff6a2a"))
		for i in 3: _r(174 + i * 5, 153 + i * 2, 60 - i * 14, 1, Color("#ff8a3a", 0.35 - i * 0.1))
	else:                                                   # hoje: a mesma porta, no andar dos que viraram pedra
		_r(-6, -6, W_ + 12, 196, Color("#1a1c2c")); for r in range(-1, 13): for c in 9: _r(c * 42 - (21 if r % 2 else 0) - 8, r * 14, 41, 13, Color("#30344a").darkened(g.hsh(r, c + 3) * 0.28 + 0.12))
		for i in 6: _r(232 + i * 16, 152 - (i + 1) * 14, 100, 14, Color("#41465e").darkened(0.1)); _r(232 + i * 16, 152 - (i + 1) * 14, 100, 1, Color("#8a90ac"))      # a escada por onde Dag segue
	_r(-6, 152, W_ + 12, 40, Color("#1c1018") if not hoje else Color("#20222f")); _r(-6, 152, W_ + 12, 1, Color("#7a4030") if not hoje else Color("#6a708c"))
	var some = smoothstep(232, 300, a) if not hoje else 0.0
	_spr("cena_nata", (2 if not hoje else 0) + (0 if bat or (hoje and b > 236) else 1), 112, 72 - some * 30, 42, Color(1, 1, 1, 1.0 - some)); _tabua(156, 32, 120, true)
	if hoje:
		var u = clampf((b - 10) / 250.0, 0, 1); var i = u * 6.0; var x = 226 + i * 16; var y = 152 - minf(6, ceil(i)) * 14; if u < 1.0: _dag_pe(x, y, 3 + int(b / 7) % 6, 1)
	_spr("cena_boaz", 0 if not hoje and not (bat or b > 176) else (1 if not hoje or b < 200 else (2 if b < 262 else 3)), 112, 170, 40)
	if hoje: _veu(0.42 * clampf((b - 10) / 250.0, 0, 1), Color("#080a18"))
	_abre(b, 330 if not hoje else 360, 26)

# ---------- o mural inteiro ----------
func _mural() -> void:
	var a = float(t); _r(-6, -6, W_ + 12, 196, Color("#0a0c18")); var u = smoothstep(16, 470, a); var x = lerpf(40, -(1536 - 330), u); var luz = lerpf(60, 214, u); var T_: Texture2D = g.tex.mural; var tudo = smoothstep(484, 530, a)
	for i in 8:                                             # só acende o que Dag já descobriu
		var px = x + i * 192; if px < -200 or px > 330: continue
		var k = maxf(clampf((luz + 70 - px) / 80.0, 0, 1) * 0.9, tudo); var c = Color(0.13, 0.13, 0.22).lerp(Color.WHITE, k if g.murals.has(i + 1) else 0.0); g.world.draw_texture_rect_region(T_, Rect2(round(px), 32, 192, 112), Rect2(i * 96, 0, 96, 56), c)
	var fx = x + 7 * 192 + 112                               # marcas de dedo, por cima da última figura
	for i in 5: var y = 74 + [6, 1, 0, 3, 14][i]; for j in 13: _r(round(fx + i * 6 - j * 0.3), y + j * 3, 4 - j / 5, 3, Color("#0c0810", (0.97 - j * 0.04) * clampf((a - 440 - i * 5) / 24.0, 0, 1)))
	for i in 20: _r(fposmod(g.hsh(i, 2) * 330 + x * 0.2, 330.0), fposmod(g.hsh(i, 6) * 150 + a * 0.2, 150.0) + 10, 1, 1, Color("#ffe9b0", 0.45))
	if a < 480: _luz(luz, 96 + sin(a / 23.0) * 5, 92, 0.32); _luz(luz, 96 + sin(a / 23.0) * 5, 24, 0.3)
	else: _luz(fx + 12, 92, 60 + 70 * tudo, 0.3)
	_abre(a, end, 26)

# ---------- a despedida ----------
func _despedida() -> void:
	var a = float(t); var cy = 268.0; g.world.draw_texture_rect_region(_art("queda_ceu"), Rect2(-6, 0, W_ + 12, 184), Rect2(0, cy * 0.75, W_, 184)); g.world.draw_texture(_art("queda_torre"), Vector2(85, 14 - cy))
	for i in 5: var x = fposmod(i * 83 + a * 0.16 * (1 + i % 2), 420.0) - 70; for m in 3: _r(x + m * 8, 22 + i * 27 + m * 2, 70 - m * 18, 2, Color("#ffd0c0", 0.14))
	var sobe = _trilha(12.5 + 4.2 * _para(a, 250, 330, 470)); var desce = _trilha(12.5 - 3.3 * clampf(a / 540.0, 0, 1))
	for q in [[sobe, Color("#ffd860"), 1.0], [desce, Color("#ff9a4a"), 0.75]]:
		var p: Vector2 = q[0] + Vector2(85, 14 - cy); _r(round(p.x) - 1, round(p.y) - 1, 3, 3, q[1]); _r(round(p.x), round(p.y), 1, 1, Color.WHITE); _luz(p.x, p.y, 22, 0.75 * q[2], q[1]); _luz(p.x, p.y, 8, 0.6, Color("#fff0c0"))
	for i in 3:                                             # a batida desce e sobe pela parede
		for w in [[250, desce], [392, sobe]]: var k = a - w[0] - TOC[i]; if k >= 0 and k < 34: g.world.draw_arc(w[1] + Vector2(85, 14 - cy), 3 + k * 0.7, 0, TAU, 24, Color("#ffe9a0", 0.7 * (1.0 - k / 34.0)), 1.0)
	_abre(a, end, 30)
func _para(a: float, p0: float, p1: float, dur: float) -> float: return (minf(a, p0) + maxf(0.0, a - 482)) / dur if p1 > 0 else 0.0      # quem sobe para ao ouvir a batida e só segue depois de responder
func _trilha(i: float) -> Vector2: return _degrau(int(floor(i))).lerp(_degrau(int(floor(i)) + 1), i - floor(i))
