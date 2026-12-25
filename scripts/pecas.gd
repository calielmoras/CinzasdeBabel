# BABEL — desenho das peças dos quebra-cabeças. Cada grupo tem cor e forma próprias: a mesma na placa, no olho e no que eles abrem.
class_name Pecas
extends RefCounted

const T := 8
const COR := [Color("#ffcf6b"), Color("#6ad0ff"), Color("#ff8a9a"), Color("#a6e07a"), Color("#c49aff"), Color("#f0ead8")]
const MW := 96               # tamanho do mural
const MH := 56
var m                        # o jogo

func _init(game) -> void: m = game

func sim(g: int, x: float, y: float, on: bool) -> void: m.spr("simbolos", g * 2 + (1 if on else 0), 8, x - 4, y - 4)

# atrás de tudo: o mural da profecia e as marcas das peças na parede
func back() -> void:
	var mu = m.ROOMS[m.idx].def.get("mural")
	if mu != null: mural(int(mu.n) - 1, mu.x * T, mu.y * T, m.mural_t / 60.0)

func mural(k: int, x: float, y: float, lit: float) -> void:
	var g = m.world; var src = Rect2(k * MW, 0, MW, MH)
	m._rect(g, x - 3, y - 3, MW + 6, MH + 6, Color("#1a0f1e")); m._rect(g, x - 2, y - 2, MW + 4, MH + 4, Color("#5a3a34").lerp(Color("#c98a3a"), lit)); m._rect(g, x - 1, y - 1, MW + 2, MH + 2, Color("#1a0f1e"))
	g.draw_texture_rect_region(m.tex.mural, Rect2(x, y, MW, MH), src, Color(0.2, 0.17, 0.26))
	if lit <= 0: return
	for c in range(0, MW, 4):                                  # a luz abre do meio para as pontas
		var a = clampf(lit * 1.8 - absf(c + 2 - MW / 2.0) / (MW / 2.0) * 0.8, 0, 1)
		if a > 0: g.draw_texture_rect_region(m.tex.mural, Rect2(x + c, y, 4, MH), Rect2(src.position.x + c, 0, 4, MH), Color(1, 1, 1, a))

func draw() -> void:
	var r = m.room; var g = m.world; var t: int = m.t
	for q in r.gates: _gate(r, q)
	for q in r.shade: m.spr("sombra", (2 if q.lit else 0) + (0 if q.solid else 1), 8, q.x * T, q.y * T)
	for q in r.wplates:
		var c: Color = COR[q.g]; var y: int = q.y + (1 if q.on else 0)
		m._rect(g, q.x, q.y + 1, q.w, 1, Color("#1a0f1e")); m._rect(g, q.x + 1, y - 1, q.w - 2, 1, Color("#1a0f1e")); m._rect(g, q.x + 1, y, q.w - 2, 2 - (1 if q.on else 0), c if q.on else c.darkened(0.3)); m._rect(g, q.x + 2, y, q.w - 4, 1, c.lightened(0.45 if q.on else 0.1))
		sim(q.g, q.x + q.w / 2.0, q.y + 7, q.on)
		if r.slow > 0 and not r.solved: _slow(r, q, c)
	for q in r.movers: if q.g >= 0: sim(q.g, q.px + q.w * 4, q.py + 5, r.grp[q.g] or r.solved)
	for q in r.winds: if q.has("g"): _mouth(r, q)
	for q in r.beams: _beam(q, t)
	for q in r.emit: m.spr("farol", ["R", "L", "U", "D"].find(q.d) + (0 if q.g < 0 or r.grp[q.g] or r.solved else 4), 16, q.x * T - 4, q.y * T - 4); if q.g >= 0: sim(q.g, q.x * T + 4, q.y * T + 4, r.grp[q.g])
	for q in r.mirrors: m.spr("espelho", int(q.r) + (2 if q.fix else 0), 16, q.x * T - 4, q.y * T - 4)
	for q in r.eyes: m.spr("olho", 1 if q.on else 0, 16, q.x * T - 4, q.y * T - 4); m._rect(g, q.x * T + 3, q.y * T + 3, 2, 2, COR[q.g] if q.on else COR[q.g].darkened(0.35)); sim(q.g, q.x * T + 4, q.y * T - 9, q.on)
	for q in r.torches: m.spr("facho", 1 + int(t / 7 + q.x) % 3 if q.on else 0, 16, q.x * T - 4, q.y * T + 8 - 23)
	for q in r.blocks: m.spr("tijolo", 0, 16, q.x, q.y)
	for q in r.gain: if not q.got: m.spr("chama", int(t / 6) % 4, 24, q.x - 6, q.y - 8 + sin(t / 20.0) * 1.5)

# pedra lenta: um pavio de luz de cada lado mostra quanto falta para ela subir
func _slow(r, q: Dictionary, c: Color) -> void:
	var k: float = q.k / float(r.slow); var h := int(ceilf(12 * k)); var hot: bool = q.k > 0 and q.k < 40 and int(q.k / 5) % 2 == 0
	for x in [q.x - 4, q.x + q.w + 2]:
		m._rect(m.world, x - 1, q.y - 12, 4, 14, Color("#1a0f1e")); m._rect(m.world, x, q.y - 11, 2, 12, Color("#3a2a3a"))
		if h > 0: m._rect(m.world, x, q.y + 1 - h, 2, h, Color.WHITE if hot else c.lightened(0.2))

func _gate(r, q: Dictionary) -> void:
	var g = m.world; var a: float = q.get("a", 1.0 if q.solid else 0.0); a = move_toward(a, 1.0 if q.solid else 0.0, 0.14); q.a = a
	var x: float = q.x * T; var y: float = q.y * T; var w: float = q.w * T; var h: float = q.h * T; var c: Color = COR[q.g]
	if a < 1:                                                  # vazio: só o contorno pontilhado, para saber onde a grade volta
		for i in range(0, int(w), 4): m._rect(g, x + i, y, 2, 1, Color(c, 0.35)); m._rect(g, x + i, y + h - 1, 2, 1, Color(c, 0.35))
		for i in range(0, int(h), 4): m._rect(g, x, y + i, 1, 2, Color(c, 0.35)); m._rect(g, x + w - 1, y + i, 1, 2, Color(c, 0.35))
	if q.w > q.h:                                              # ponte: corre da esquerda para a direita
		var n := int(roundf(w * a))
		for i in range(0, n, 8): g.draw_texture_rect_region(m.tex.ferro, Rect2(x + i, y, minf(8, n - i), 8), Rect2(16, 0, minf(8, n - i), 8)); if q.h > 1: for j in range(1, q.h): g.draw_texture_rect_region(m.tex.ferro, Rect2(x + i, y + j * 8, minf(8, n - i), 8), Rect2(24, 0, minf(8, n - i), 8))
	else:                                                      # grade: desce do teto
		var n := int(roundf(h * a))
		for j in range(0, n, 8): for i in q.w: g.draw_texture_rect_region(m.tex.ferro, Rect2(x + i * 8, y + n - 8 - j, 8, 8), Rect2(8 if j == 0 else 0, 0, 8, 8))
	if a > 0.4: m._rect(g, x + w / 2 - 5, y + h / 2 - 5, 10, 10, Color("#1a0f1e")); m._rect(g, x + w / 2 - 4, y + h / 2 - 4, 8, 8, Color("#3a2a3a"))
	sim(q.g, x + w / 2, y + h / 2, r.grp[q.g])

func _mouth(r, q: Dictionary) -> void:                         # de onde sai o vento ligado por uma placa
	var on: bool = Phys.wind_on(r, q); var x: float = (q.x + q.w / 2.0) * T; var y: float = (q.y + q.h) * T - 4
	if not q.get("up", 0): x = q.x * T + 4 if q.fx > 0 else (q.x + q.w) * T - 4; y = (q.y + q.h / 2.0) * T
	m._rect(m.world, x - 5, y - 5, 10, 10, Color("#1a0f1e")); m._rect(m.world, x - 4, y - 4, 8, 8, Color("#3a2a3a")); sim(int(q.g), x, y, on)

func _beam(q: Dictionary, t: int) -> void:
	var g = m.world; var a: float = 0.75 + 0.1 * sin(t / 7.0)
	if q.h:                                                    # luz deitada: dá para andar em cima dela
		var x: float = q.x0 * T + 4; var w: float = (q.x1 - q.x0) * T; var y: float = q.y0 * T + 2
		m._rect(g, x, y - 1, w, 5, Color("#ffcf6b", 0.18)); m._rect(g, x, y, w, 3, Color("#ffcf6b", a)); m._rect(g, x, y, w, 1, Color("#fffbe0"))
		for i in int(w / 14): var k = fposmod(i * 14 + t * 0.9 * (1 if q.d == "R" else -1), w); m._rect(g, x + k, y + 1, 3, 1, Color.WHITE)
	else:                                                      # luz em pé: sobe-se por dentro
		var y: float = q.y0 * T + 4; var h: float = (q.y1 - q.y0) * T; var x: float = q.x0 * T
		m._rect(g, x - 2, y, 12, h, Color("#ffcf6b", 0.16)); m._rect(g, x + 1, y, 6, h, Color("#ffcf6b", 0.35)); m._rect(g, x + 3, y, 2, h, Color("#fffbe0", a))
		for i in int(h / 11): var k = fposmod(i * 11 - t * 1.3, h); m._rect(g, x - 1 + m.hsh(i, 3) * 9, y + k, 1, 3, Color("#fffbe0", 0.8))

func glows() -> void:
	var r = m.room; var t: int = m.t
	for q in r.beams:
		var n: int = maxi(1, (q.x1 - q.x0 + q.y1 - q.y0) / 4)
		for i in n + 1: m._glow(lerpf(q.x0, q.x1, i / float(n)) * T + 4, lerpf(q.y0, q.y1, i / float(n)) * T + 4, 20, Color("#ffc850"), 0.2)
	for q in r.eyes: if q.on: m._glow(q.x * T + 4, q.y * T + 4, 22, COR[q.g], 0.5)
	for q in r.wplates: if q.on: m._glow(q.x + q.w / 2.0, q.y, 18, COR[q.g], 0.35)
	for q in r.torches: if q.on: m._glow(q.x * T + 4, q.y * T - 6, 40 + sin(t / 6.0 + q.x) * 2, Color("#5a9aff"), 0.42)
	for q in r.gain: if not q.got: m._glow(q.x + 6, q.y + 6, 60 + sin(t / 8.0) * 5, Color("#ffc040"), 0.6)
	var mu = m.ROOMS[m.idx].def.get("mural")
	if mu != null and m.mural_t > 0: m._glow(mu.x * T + MW / 2.0, mu.y * T + MH / 2.0, 90, Color("#ffc850"), 0.22 * m.mural_t / 60.0 + (0.4 * sin(m.mural_t / 60.0 * PI)))

# o que ilumina a sala escura
func lights(L: Array) -> void:
	var r = m.room
	for q in r.torches: L.append(Vector4(q.x * T + 4, q.y * T, q.r * T if q.on else 14, 0))
	for q in r.gain: if not q.got: L.append(Vector4(q.x + 6, q.y + 6, 70, 0))
	for q in r.eyes: L.append(Vector4(q.x * T + 4, q.y * T + 4, 26 if q.on else 14, 0))
	for q in r.mirrors: L.append(Vector4(q.x * T + 4, q.y * T + 4, 18, 0))
	for q in r.wplates: L.append(Vector4(q.x + q.w / 2.0, q.y, 20 if q.on else 13, 0))
	for q in r.beams: for i in 3: L.append(Vector4(lerpf(q.x0, q.x1, i / 2.0) * T + 4, lerpf(q.y0, q.y1, i / 2.0) * T + 4, 40, 0))
	if r.boaz.m == 2: L.append(Vector4(r.boaz.x, r.boaz.y - 10, 30, 0))
	var mu = m.ROOMS[m.idx].def.get("mural")
	if mu != null: L.append(Vector4(mu.x * T + MW / 2.0, mu.y * T + MH / 2.0, 34 + 40 * m.mural_t / 60.0, 0))
