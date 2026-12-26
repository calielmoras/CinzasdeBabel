# As cenas da história: a abertura (o prólogo e a corda) e as que marcam cada virada (entrar na torre, Abrão decidir subir, a chama do impulso, o mural inteiro, a despedida).
# O desabamento e o epílogo estão em cine.gd. Legendas em tools/story.js (CENAS); desenhos de perto em tools/art_cenas.py; música em tools/musica/cenas.py.
class_name Cenas
extends Cine

const PROLOGO = 2640         # 44 s antes de a corda aparecer
const CORDA = 840            # 14 s: a trouxa desce; o corte da corda cai no impacto da música
# começo de cada plano do prólogo: a pergunta · ninguém responde · o primeiro tijolo · a torre cresce · as janelas · o topo
const PLANO = [0, 360, 840, 1260, 1860, 2310, PROLOGO]
const PERTO_ = 250           # a corda: de longe até aqui; depois de perto; depois o telhado
const TELHADO = 470
const DUR = {"torre": 540, "abrao": 660, "chama": 690, "mural": 600, "despedida": 560}
const MUSICA = {"fall": "abertura", "torre": "torre", "abrao": "memoria", "chama": "luz", "mural": "mural", "despedida": "memoria"}
const TOC = [0, 62, 78]      # a batida dos dois: uma, espera, duas
const OURO := Color("#ffc050")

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
	end = PROLOGO + CORDA if k == "fall" else int(DUR[k])
	for n in ["queda_ceu", "queda_torre", "cena_lama", "cena_fachada"]: _art(n)
	for n in ["city"]: _bg(n, 0)
	for n in ["abrao", "mao", "lanterna", "chama", "trouxa"]: if not g.tex.has("cena_" + n): g.tex["cena_" + n] = load("res://art/spr/cena_%s.png" % n)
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
		"abrao":
			if t == 208: g.play_sfx("lamp", 0.9)
			if t == 566: g.play_sfx("land", 0.7); _treme(5)
		"chama":
			if t == 6: g.play_sfx("torch", 0.7)
			if t == 292: g.play_sfx("gain"); _treme(18); g.pad.buzz(0.6, 0.6, 0.5)
			if t in DASH: g.play_sfx("dash"); _treme(5); g.pad.buzz(0.25, 0.0, 0.08)
			if t == 588: g.play_sfx("gold"); _treme(10)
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
	var a = t - PROLOGO; _faixas(1.0 - smoothstep(0, 60, a)); wall += 1.7
	if a in [560, 590]: g.play_sfx("hop", 0.8)
	if a == 540: g.play_sfx("land", 0.8)
	if a in [700, 730, 760, 790]: g.play_sfx("hold", 1.2)

# ---------- desenho ----------
func draw() -> void:
	match kind:
		"fall":
			if t >= PROLOGO: _corda(t - PROLOGO)
			else: _prologo()
		"torre": _torre()
		"abrao": _abrao()
		"chama": _chama()
		"mural": _mural()
		"despedida": _despedida()
	for q in pts: _r(round(q.x), round(q.y), q.s, q.s, Color(q.c, q.c.a * minf(1.0, q.life / 12.0)))

var _luzes: Array = []       # luzes do quadro que acabou de ser desenhado
func _luz(x: float, y: float, r: float, a: float, c := OURO) -> void: _luzes.append([x, y, r, c, a])
func glows() -> Array:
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
		0: _pergunta(a); _veu(maxf(1.0 - a / 60.0, (a - n + 30) / 30.0))
		1: _tempestade(a); _abre(a, n, 36)
		2: _lama(a); _abre(a, n, 30)
		3: _cresce(a); _abre(a, n, 26)
		4: _lampadas(a, n); _veu(1.0 - a / 26.0)
		5: _topo(a, n)

# 1: um morro à noite. Gente de braços erguidos, e um cajado que bate na pedra: tem alguém aí?
const CAJADO = [100, 128, 156, 226, 250, 274]
func _gente(x: float, y: float, h: float, br: float, c: Color) -> void:      # uma silhueta; br: quanto os braços estão erguidos
	_r(x - 2, y - h, 4, 4, c); _r(x - 3, y - h + 4, 6, h - 7, c); _r(x - 4, y - 5, 8, 5, c)
	for d in [-1, 1]: for k in 7: _r(x + d * (3 + k * 0.6) - 0.5, y - h + 6 - k * lerpf(-0.9, 1.25, br), 2, 2, c)
func _pergunta(a: float) -> void:
	g.world.draw_texture_rect_region(_art("queda_ceu"), Rect2(-6, 0, W_ + 12, 184), Rect2(0, 20, W_, 184)); _veu(0.12, Color("#05071a"))
	for i in 46: _r(g.hsh(i, 1) * 320, g.hsh(i, 2) * 110 + 14, 1, 1, Color(1, 0.96, 0.85, 0.35 + 0.5 * absf(sin(a / 40.0 + i * 2.1))))
	var c := Color("#0b0814"); var morro := func(x: float) -> float: return 146.0 - 22.0 * exp(-pow((x - 160) / 74.0, 2))
	for x in range(-6, 328, 2): var y: float = morro.call(x); _r(x, y, 2, 190 - y, c); _r(x, y, 2, 1, Color("#3a3558"))
	var sobe = smoothstep(30, 90, a)
	for i in 11: var x = 74.0 + i * 17.0 + g.hsh(i, 4) * 5; if absf(x - 160) > 14: _gente(x, morro.call(x) + 1, 15 + g.hsh(i, 6) * 4, clampf(sobe * 1.4 - g.hsh(i, 3) * 0.4, 0, 1) * (0.92 + 0.08 * sin(a / 13.0 + i)), c)
	var bate = 0.0
	for q in CAJADO: if a >= q - 12 and a < q: bate = sin((a - q + 12) / 12.0 * PI)
	_gente(160, 125, 21, 0.25, c); _r(172, 101 - bate * 7, 2, 25, c); _r(171, 100 - bate * 7, 4, 3, c)                      # o mais velho, com o cajado
	for q in CAJADO: var k = a - q; if k >= 0 and k < 40: g.world.draw_arc(Vector2(173, 126), 4 + k * 3.4, PI, TAU, 40, Color("#ffe0a0", 0.45 * (1.0 - k / 40.0)), 1.0)
	_luz(148, 128, 40 + sin(a / 6.0) * 2, 0.2, Color("#ff9a4a"))
# 2: a tempestade, e o céu vazio. Nem o relâmpago mostra alguém
func _tempestade(a: float) -> void:
	var raio = maxf(maxf(0.0, 1.0 - absf(a - 154) / 6.0), maxf(0.0, 1.0 - absf(a - 172) / 16.0)) * _claro()
	g.world.draw_texture_rect_region(_art("queda_ceu"), Rect2(-6, 0, W_ + 12, 184), Rect2(0, 60, W_, 184)); _veu(0.62 - 0.5 * raio, Color("#070a1c")); _veu(0.3 * raio, Color("#a8b8e8"))
	for j in 11: var x: float = fposmod(g.hsh(j, 1) * 460 + a * (0.5 + g.hsh(j, 3) * 0.5), 460.0) - 90; for m in 3: _r(x + m * 9, 8 + j * 7 + m * 3, 104 - m * 20, 4, Color("#05060f", 0.42))
	var c := Color("#07060f"); _r(-6, 142, W_ + 12, 48, c); _r(-6, 142, W_ + 12, 1, Color("#2c2a48")); var fica = smoothstep(200, 400, a)
	for i in 13: var x = 40.0 + i * 20 + g.hsh(i, 4) * 6; if i != 6: _gente(x - 60 * fica * (1 if i < 6 else -1) * -1.0 * g.hsh(i, 7), 143, 14 + g.hsh(i, 6) * 4, 1.0 - smoothstep(180 + i * 9, 240 + i * 9, a), Color(c, 1.0 - 0.9 * fica * g.hsh(i, 9)))
	_gente(162, 143, 18, 0.9, c); _r(172, 122, 2, 21, c)
	for s in 90: var yy: float = fmod(a * (6.0 + g.hsh(s, 3) * 5) + g.hsh(s, 8) * 220, 220.0) - 20; _r(fposmod(g.hsh(s, 5) * 340 + yy * 0.3, 330.0), yy, 1, 9 + g.hsh(s, 6) * 10, Color(0.7, 0.8, 1.0, 0.12 + 0.16 * g.hsh(s, 7)))
# 3: no outro dia. Uma mão suja de barro põe o primeiro tijolo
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
	var alt = 58.0 + _fiada(a) * 6.8 + 6.0 * smoothstep(0, 40, a); var T_ := _art("queda_torre"); g.world.draw_texture_rect_region(T_, Rect2(85, round(148 - alt), 150, alt), Rect2(0, 0, 150, alt), tom)
	if escuro > 0.4: _luz(160, 148 - alt * 0.5, 60, 0.12 * escuro)
	_r(-6, 148, W_ + 12, 42, Color("#3a2430").lerp(Color("#171430"), escuro)); _r(-6, 148, W_ + 12, 1, Color("#e0a878").lerp(Color("#4a4a86"), escuro))
	for q in 14:                                            # a fila, dos dois lados, um tijolo por pessoa
		var d = 1 if q % 2 else -1; var u = fmod(q / 14.0 + a * 0.0017, 1.0); if a < 60 + q * 14: continue
		var barro = q % 3 != 0 and a > 330 + q * 12      # quem já gastou todas as palavras
		var x = 160 - d * lerpf(176, 44, u); g.spr("peregrino", int(a / 6 + q) % 4, 20, x - 10, 151 - 23 + (q % 3), d < 0, Color(0.95, 0.6, 0.45, minf(1.0, (1.0 - u) * 9)) if barro else Color(0.34, 0.24, 0.34, minf(1.0, (1.0 - u) * 9))); _r(round(x) + d * 5 - 2, 151 - 14 + (q % 3), 5, 3, Color("#c2684a", minf(1.0, (1.0 - u) * 9)))
		var s = fmod(a * 0.013 + q * 0.31, 1.0); if not barro and u < 0.95: _r(lerpf(x, 160, s), 128 - s * 46 - sin(s * PI) * 12, 2, 1, Color("#ffe08a", 0.9 * (1.0 - s)))      # a palavra que a pergunta custou
# 5: noite; a torre pergunta sozinha, uma janela por vez, sempre um pouco mais acima
func _lampadas(a: float, n: float) -> void: _noite(456.0 * (1.0 - smoothstep(20, n, a)), lerpf(96, 168, smoothstep(60, n, a)), a / (n - 30.0))
func _noite(cy: float, tx: float, prog: float) -> void:
	g.world.draw_texture_rect_region(_art("queda_ceu"), Rect2(-6, 0, W_ + 12, 184), Rect2(0, cy * 0.5, W_, 184)); g.world.draw_texture(_art("queda_torre"), Vector2(round(tx), 14 - round(cy)))
	for i in 27:
		var p = _degrau(i); var y = p.y + 14 - cy; if y < -10 or y > 194 or prog * 27.0 < i: continue
		var nova = clampf(1.0 - (prog * 27.0 - i) / 1.4, 0, 1); _r(round(tx + p.x) - 1, round(y) - 2, 3, 4, Color("#ffd878")); _r(round(tx + p.x), round(y) - 1, 1, 2, Color.WHITE); _luz(tx + p.x, y, 13 + 16 * nova, 0.42 + 0.3 * nova)
func _degrau(i: int) -> Vector2: var y = 618.0 - i * 22.0; var hw = 33 + 27 * pow(clampf((y - 34) / 606.0, 0, 1), 1.25); return Vector2(76 + sin(i * 0.8) * hw * 0.82, y)
# 6: o topo. Uma luz aparece acima das nuvens, onde não devia ter ninguém, e desce devagar
func _topo(a: float, n: float) -> void:
	_noite(0, 168, 1.0); var u = smoothstep(50, n, a); var x = 98 + sin(a / 38.0) * 3; var y = lerpf(-14, 66, u); _fio(x, -8, x, y, 0.8 * u + 0.2)
	_r(round(x) - 1, round(y), 3, 4, Color("#ff9a3a")); _r(round(x), round(y) + 1, 1, 2, Color("#fff0c0")); _luz(x, y + 2, 14 + 10 * u, 0.4 + 0.3 * u)
	for i in 5: var w = 84 - i * 9; _r(x - w / 2.0 + sin(a / 60.0 + i) * 8, -4 + i * 4, w, 4, Color("#3a3260", 0.5))
func _fio(x0: float, y0: float, x1: float, y1: float, al := 1.0, larg := 1.0) -> void: g.world.draw_line(Vector2(x0, y0), Vector2(x1, y1), Color("#e0b870", al), larg)

# ---------- a corda ----------
func _corda(a: float) -> void:
	if a < PERTO_:                                          # de longe, ao lado da torre inteira
		var cy = 440.0 * smoothstep(0, PERTO_ + 30, a); _noite(cy, 168, 1.0); var x = 98 + sin((a + 330) / 38.0) * 3; var y = lerpf(66, 92, smoothstep(0, 80, a)); _fio(x, -8, x, y)
		_r(round(x) - 2, round(y), 5, 5, Color("#ff9a3a")); _r(round(x) - 1, round(y), 3, 1, Color("#ffd070")); _r(round(x) + 2, round(y) + 3, 2, 3, Color("#fff0c0")); _luz(x + 2, y + 3, 24, 0.7); _veu((a - PERTO_ + 16) / 16.0)
	elif a < TELHADO:                                       # de perto: quem está dentro dorme
		var b = a - PERTO_; _muro(0.2 + b / 400.0); var x = 112 + sin(b / 46.0) * 9; var ang = sin(b / 46.0 + 0.5) * 0.05
		g.world.draw_set_transform(g._off + Vector2(x, -30), ang); _fio(0, -40, 0, 82 + sin(b / 30.0) * 2, 1.0, 2.0); _spr("cena_trouxa", int(b / 26) % 2, 48, -24, 80 + sin(b / 30.0) * 2); g.world.draw_set_transform(g._off)
		_luz(x + 17, 101, 40 + sin(b / 6.0) * 2, 0.34); _luz(x + 17, 101, 13, 0.4, Color("#fff0c0")); _abre(b, TELHADO - PERTO_, 16)
	else:                                                   # o telhado: uma menina vê, chega perto, olha para cima e corta a corda
		var b = a - TELHADO; _ceu("ruin"); g.world.draw_texture(_bg("ruin", 1), Vector2.ZERO); g.world.draw_texture(_art("queda_cidade"), Vector2(0, 88))
		var chao = 124.0; var y = lerpf(-30, chao, smoothstep(0, 74, b) * 0.4 + smoothstep(0, 74, b) * 0.6); var x = 212 + sin(b / 20.0) * 3 * (1.0 - smoothstep(40, 74, b)); var puxa = sin((b - 230) / 4.8) * (1.0 if b > 226 else 0.0)
		_fio(x + puxa * 1.5, -8, x, y - 24, 1.0, 1.0); g.spr("cena_trouxa", 0, 48, x - 24, y - 60 + 4, false, Color.WHITE, Vector2(0.5, 0.5)); _luz(x + 9, y - 6, 30, 0.5)
		var mx = lerpf(238, 229, smoothstep(96, 130, b)); var pula_ = absf(sin(b / 5.0)) * 2.0 if b > 96 and b < 130 else (absf(sin(b / 7.0)) * 3.0 if b < 60 else 0.0)
		g.spr("menina", 1 if b > 200 and int(b / 14) % 2 else 0, 36, mx - 18 - absf(puxa) * 2, chao - 33 - pula_, true, Color(0.86, 0.76, 0.82)); _luz(mx - 8, chao - 9, 24, 0.4)
		_veu(1.0 - b / 14.0); if b > CORDA - TELHADO - 8: _r(-6, -6, W_ + 12, 196, Color(1, 0.97, 0.88, (b - (CORDA - TELHADO - 8)) / 8.0 * _claro()))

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

# ---------- Abrão decide subir ----------
func _abrao() -> void:
	var a = float(t); var perto = a >= 260 and a < 450
	if perto: _abrao_perto(a - 260); _abre(a - 260, 190, 16); return
	_parede(598); var feet = 148.0; _luz(150, feet - 20, 60, 0.14, Color("#ff9a4a"))
	if a < 260:                                             # sessenta anos, sentado ao lado do portão
		var u = clampf(a / 196.0, 0, 1); var f = 11.0 * (1.0 - pow(1.0 - u, 1.7)); var noite = 0.5 - 0.5 * cos(f * TAU) if u < 1.0 else 0.35 * smoothstep(196, 220, a)
		for q in 5:                                         # quem passa e entra sem olhar
			var w = fmod(a * 0.021 + q * 0.21, 1.0); if u < 0.95: g.spr("peregrino", int(a / 3 + q) % 4, 20, lerpf(-20, 150, w) - 10, feet - 21, false, Color(0.16, 0.1, 0.16, 0.75 * minf(1.0, (1.0 - w) * 6)))
		g.spr("abrao", 12 if fmod(a, 80) > 40 else 13, 36, 236 - 18, feet - 33, true)
		_veu(0.62 * noite, Color("#0a0c2c")); if fmod(f, 4.0) > 3.0 and u < 1.0: for s in 40: _r(g.hsh(s, 5) * 320, fmod(a * 7 + g.hsh(s, 8) * 200, 200.0), 1, 9, Color(0.7, 0.8, 1, 0.25))
		if a > 200: var x = lerpf(-14, 150, clampf((a - 200) / 54.0, 0, 1)); _dag_pe(x, feet, 3 + int(a / 4) % 6, 1, Color(1, 1, 1, clampf((254 - a) / 8.0, 0, 1)))
		_abre(a, 260, 18)
	else:                                                   # levanta, anda até a soleira, para. E passa
		var b = a - 450; _veu(0.3, Color("#0a0c2c")); var x = 236.0; var fr = 1 if fmod(b, 50) > 25 else 0
		if b > 16 and b < 84: x = lerpf(236, 192, (b - 16) / 68.0); fr = 2 + int(b / 6) % 6
		elif b >= 84 and b < 116: x = 192
		elif b >= 116: x = lerpf(192, 150, (b - 116) / 60.0); fr = 2 + int(b / 7) % 6
		g.spr("abrao", fr, 36, x - 18, feet - 33, true, Color(1, 1, 1, clampf((196 - b) / 20.0, 0, 1))); _abre(b, 210, 18)

func _abrao_perto(a: float) -> void:
	_r(-6, -6, W_ + 12, 196, Color("#100c1a")); var lx = lerpf(-60, 390, smoothstep(26, 120, a))      # a lanterna passa por ele
	for r in range(-1, 14): for c in 9: var v: float = g.hsh(r, c); _r(c * 42 - (21 if r % 2 else 0) - 8, r * 14, 41, 13, Color("#2a1e30").lerp(Color("#8a5a3e"), 0.75 * maxf(0.0, 1.0 - absf(c * 42 - lx) / 130.0)).darkened(v * 0.2))
	_r(-6, 152, W_ + 12, 40, Color("#18101e")); _rolo(98, 34, 118); _spr("cena_abrao", 0 if a < 52 else (1 if a < 80 else (2 if a < 138 else 3)), 112, 112, 40)
	var esc = 0.5 * (1.0 - maxf(0.0, 1.0 - absf(160 - lx) / 150.0)); _veu(esc, Color("#0a0818"))
	_luz(lx, 116, 110, 0.34); _luz(lx, 116, 30, 0.22)

# a tenda enrolada, em pé ao lado de Abrão
func _rolo(x: float, y: float, h: float) -> void:
	for q in [[3, -9], [10, -5]]: _r(x + q[0] - 1, y + q[1], 4, 14, Color("#1a0f1e")); _r(x + q[0], y + q[1] + 1, 2, 12, Color("#a8703c"))
	_r(x - 1, y - 1, 18, h + 2, Color("#1a0f1e")); _r(x, y, 16, h, Color("#c8ac78")); _r(x + 1, y, 3, h, Color("#ecd8a4")); _r(x + 11, y, 5, h, Color("#8a7450"))
	for i in 3: var yy = y + 12 + i * (h - 32) / 2.0; _r(x, yy, 16, 4, Color("#8a3a30")); _r(x, yy, 16, 1, Color("#c05a40"))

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
