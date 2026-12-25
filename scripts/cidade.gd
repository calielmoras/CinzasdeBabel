# BABEL — a cidade que responde a Dag: o sino, os urubus, os ratos, as portas, os lampiões, as velas e o poço.
# Nada aqui mexe na física nem fecha caminho. O que fica aceso vai em talked ("luz<sala>:<n>", "velas"), que já é salvo com a jornada.
class_name Cidade
extends RefCounted

const T := 8
# onde os urubus pousam: [x, pés, lado]
const URUBUS := {
	"0-1": [[86, 60, 1], [107, 57, -1], [130, 62, 1], [352, 64, -1]],
	"0-2": [[84, 80, 1], [379, 78, 1], [424, 77, -1], [437, 81, 1], [508, 72, -1], [526, 72, -1]],
	"0-3": [[300, 72, -1], [690, 56, 1], [708, 56, -1], [742, 144, 1]],
	"0-4": [[269, 36, -1], [288, 34, 1], [381, 32, -1], [404, 35, 1], [366, 136, -1], [388, 136, 1]],
	"0-5": [[143, 83, 1], [160, 81, -1], [180, 87, 1]]}
# ratos: colunas em pontos; tocas: onde eles somem (portas abertas, entulho)
const RATOS := {"0-2": [150, 166, 290, 460, 690], "0-3": [180, 190, 372, 390, 500, 620], "0-4": [66, 180, 250, 300, 420, 520], "0-5": [104, 120]}
const TOCAS := {"0-2": [98, 198, 354, 516, 614, 664], "0-3": [95, 157, 292, 594, 665, 755], "0-4": [30, 208, 236, 372, 466, 540], "0-5": [50, 178]}
# portas onde se bate: [x, linha do chão, janela x, janela y, já acesa na pintura]
const PORTAS := {
	"0-1": [[33, 120, 40, 84, false], [340, 120, 351, 98, false]],
	"0-2": [[98, 152, 79, 122, false], [198, 152, 211, 106, false], [354, 152, 357, 108, false], [516, 152, 494, 114, false], [614, 152, 627, 98, false]],
	"0-3": [[95, 152, 99, 100, false], [157, 152, 120, 116, true], [292, 152, 282, 92, false], [594, 152, 597, 100, false], [665, 152, 682, 98, false]],
	"0-5": [[50, 152, 79, 116, false]]}
const SINO := Vector2(144, 69)      # de onde pende o sino da sala 0-4
const CORDA := 138.0                # ponta da corda
const POCO := 228.0                 # meio do poço da sala 0-3
const BORDA := 135.0
const VELAS := 334.0
const BATIDA := [0, 46, 60]         # uma, espera, duas

var m                               # o jogo
var salas := {}                     # sala -> bichos e peças dela; na troca de sala, a de trás continua como estava
var asas_t := 0

func _init(game) -> void: m = game

func enter() -> void:
	if m._floor_n(m.idx) != 0: salas = {}; return
	if not m.tex.has("urubu"):
		for n in ["urubu", "rato", "sino_cidade", "balde", "peixe"]: m.tex[n] = load("res://art/spr/" + n + ".png")
		for n in ["sino_grande", "asas", "urubu", "rato", "agua", "corda"]: m.sfx[n] = load("res://audio/sfx_" + n + ".wav")
	var id: String = m.room.id; var s := {"aves": [], "ratos": [], "portas": [], "sino": null, "poco": -1, "som": [], "acende": -1}
	for q in URUBUS.get(id, []): s.aves.append({"x0": float(q[0]), "y0": float(q[1]), "f0": q[2], "x": float(q[0]), "y": float(q[1]), "f": q[2], "vx": 0.0, "vy": 0.0, "m": "pousa", "t": randi() % 200, "wait": 0})
	for x in RATOS.get(id, []): s.ratos.append({"x0": float(x), "x": float(x), "y": _chao(x), "f": 1 if randf() < 0.5 else -1, "m": "fareja", "t": randi() % 200, "toca": 0.0, "a": 1.0})
	for q in PORTAS.get(id, []): s.portas.append({"x": float(q[0]), "y": float(q[1]), "jx": q[2], "jy": q[3], "lit": q[4], "t": -1})
	if id == "0-4": s.sino = {"a": 0.0, "v": 0.0, "cd": 0, "puxa": 0.0, "toques": []}
	salas[id] = s
	for i in m.lights.size(): if m.talked.has("luz%s:%d" % [id, i]): m.lights[i].on = true

func _aqui():
	return salas.get(m.room.id) if m.room != null else null

func _chao(x: float) -> float:
	var tx := clampi(int(x) / T, 0, m.room.w - 1)
	for ty in range(12, m.room.h): if m.room.grid[ty][tx] == "#": return ty * T
	return m.room.h * T

# ---------- o que Dag pode fazer com o botão ----------
# a coisa ao alcance de Dag: {k, i, at (onde aparece o convite), txt}
func near() -> Dictionary:
	var s = _aqui()
	if s == null or m.no_talk or m.p == null or m.p.dead or not m.p.on_ground: return {}
	var x: float = m.p.x + 3; var feet: float = m.p.y + m.p.h
	if s.sino != null and absf(x - SINO.x) < 12 and feet > CORDA: return {"k": "sino", "i": 0, "at": Vector2(SINO.x, feet - 42), "txt": "tocar o sino"}
	if m.room.id == "0-3" and s.poco < 0 and absf(x - POCO) < 22 and feet > BORDA + 8: return {"k": "poco", "i": 0, "at": Vector2(POCO, 94), "txt": "puxar o balde"}
	if m.room.id == "0-4" and not m.talked.has("velas") and absf(x - VELAS - 11) < 18 and feet > 120: return {"k": "velas", "i": 0, "at": Vector2(VELAS + 11, 96), "txt": "acender as velas"}
	for i in m.lights.size():
		var q = m.lights[i]
		if not q.on and absf(x - q.x) < 9 and absf(feet - q.y - 42) < 12: return {"k": "luz", "i": i, "at": Vector2(q.x, q.y - 22), "txt": "acender"}
	for i in s.portas.size():
		var q = s.portas[i]
		if q.t < 0 and absf(x - q.x) < 9 and absf(feet - q.y) < 4: return {"k": "porta", "i": i, "at": Vector2(q.x, q.y - 42), "txt": "bater na porta"}
	return {}

func use() -> bool:
	var q := near()
	if q.is_empty(): return false
	var s = _aqui()
	match q.k:
		"sino": s.sino.puxa = 1.0; m.play_sfx("corda", 1.3); m.sq = Vector2(0.8, 1.2); _toca(s, 1.0 if m.p.facing > 0 else -1.0)
		"poco": s.poco = 0; m.play_sfx("corda")
		"velas": m.talked["velas"] = true; m.play_sfx("torch"); for i in 5: m.burst(VELAS + 1 + i * 5, 120 - i % 3, Color("#ffcf6b"), 4)
		"luz": _acende(q.i)
		"porta": s.portas[q.i].t = 0; _bate(s, 0)
	return true

func _acende(i: int) -> void:
	var q = m.lights[i]; q.on = true; m.talked["luz%s:%d" % [m.room.id, i]] = true
	m.play_sfx("lamp"); m.burst(q.x, q.y, Color("#ffcf6b"), 10); m.rings.append({"x": q.x, "y": q.y, "r": 2.0, "v": 1.6, "life": 14.0, "c": Color("#ffcf6b")})

# a batida dos dois irmãos, daqui a tantos quadros
func _bate(s: Dictionary, quando: int, tom := 1.0) -> void:
	for k in BATIDA: s.som.append([quando + k, "knock", tom])

# ---------- o sino ----------
func _toca(s: Dictionary, lado: float) -> void:
	var b = s.sino
	if b.cd > 0: return
	b.cd = 12; b.v += lado * 0.085; m.shake = maxi(m.shake, 7); m.pad.buzz(0.3, 0.5, 0.2); m.play_sfx("sino_grande")
	var c := SINO + Vector2(0, 16)
	for i in 3: m.rings.append({"x": c.x, "y": c.y, "r": 8.0 + i * 9, "v": 3.4 + i * 0.5, "life": 26.0, "c": Color("#ffe08a")})
	for i in 12: m.parts.append({"x": randf_range(122, 166), "y": 69.0, "vx": randf_range(-0.2, 0.2), "vy": randf() * 0.4, "life": 30.0 + randf() * 20, "c": Color("#c9b48c"), "s": 1})
	for q in s.aves: _espanta(q, c.x, 4 + int(absf(q.x - c.x) / 14.0))
	for q in s.ratos: _corre(s, q, c.x)
	for n in m.people:                                    # quem está por perto leva um susto e olha para o sino
		n.f = 1 if c.x > n.x else -1
		if not n.has("chao"): n["chao"] = n.feet
		n["pulo"] = -1.5
	# uma, espera, duas: a cidade reconhece a batida e responde
	b.toques.append(m.t); b.toques = b.toques.slice(-3)
	if b.toques.size() == 3 and s.acende < 0:
		var d1: int = b.toques[1] - b.toques[0]; var d2: int = b.toques[2] - b.toques[1]
		if d2 <= 45 and d1 >= d2 * 1.6 and d1 <= 180: s.acende = 0; b.toques = []; _bate(s, 80, 0.9); _bate(s, 170, 1.15)

# a resposta: batidas ao longe e todos os lampiões da cidade acesos, um a um
func _responde(s: Dictionary) -> void:
	if s.acende < 0: return
	s.acende += 1
	if s.acende == 250:
		for r in m.ROOMS:
			if int(r.floor.n) != 0: continue
			var n := 0
			for q in r.def.get("deco", []): if q[0] == "lamp": m.talked["luz%s:%d" % [r.def.id, n]] = true; n += 1
		m.toast("A cidade respondeu", "uma batida, uma espera, duas batidas"); m.write_save()
	if s.acende >= 250 and (s.acende - 250) % 30 == 0:
		for i in m.lights.size(): if not m.lights[i].on: _acende(i); return
		s.acende = -1

# ---------- bichos ----------
func _espanta(q: Dictionary, de: float, espera := 0) -> void:
	if q.m != "pousa": return
	q.m = "susto"; q.t = 0; q.wait = espera; q.f = 1 if q.x >= de else -1

func _ave(s: Dictionary, q: Dictionary, dag: Vector2, vivo: bool) -> void:
	q.t += 1
	match q.m:
		"pousa":
			var d := Vector2(q.x, q.y - 6) - dag
			if vivo and absf(d.x) < 58 and absf(d.y) < 74:
				_espanta(q, dag.x)
				for o in s.aves: if o != q and absf(o.x - q.x) < 90: _espanta(o, dag.x, 5 + int(absf(o.x - q.x) / 5.0))      # o bando vai junto
		"susto":
			if q.t < q.wait + 7: return
			q.m = "voa"; q.t = 0; q.vx = q.f * randf_range(0.7, 1.1); q.vy = -1.5
			for i in 3: m.parts.append({"x": q.x + randf_range(-5, 5), "y": q.y - 8, "vx": randf_range(-0.4, 0.4), "vy": -0.3, "life": 40.0, "c": Color("#463a5c"), "s": 1, "up": true})
			if asas_t == 0: asas_t = 9; m.play_sfx("asas", randf_range(0.9, 1.15)); if randf() < 0.6: m.play_sfx("urubu", randf_range(0.85, 1.1))
		"voa":
			q.vx = move_toward(q.vx, q.f * 2.3, 0.03); q.vy = lerpf(q.vy, -0.85 + sin(q.t / 16.0) * 0.3, 0.03); q.x += q.vx; q.y += q.vy
			if q.y < -24 or q.x < m.cam.x - 60 or q.x > m.cam.x + m.W + 60: q.m = "longe"; q.t = 0
		"longe":                                              # volta ao poleiro quando Dag já não está olhando
			if q.t > 900 and (q.x0 < m.cam.x - 40 or q.x0 > m.cam.x + m.W + 40): q.x = q.x0; q.y = q.y0; q.f = q.f0; q.m = "pousa"

# foge para a toca mais perto que não obrigue a passar por Dag
func _corre(s: Dictionary, q: Dictionary, de: float) -> void:
	if q.m in ["corre", "some", "toca"]: return
	var tocas: Array = TOCAS[m.room.id]; var lado := 1.0 if q.x >= de else -1.0; var boas := tocas.filter(func(x): return (x - q.x) * lado > 0)
	if boas.is_empty(): boas = tocas.duplicate()
	boas.sort_custom(func(a, b): return absf(a - q.x) < absf(b - q.x))
	q.m = "corre"; q.t = 0; q.toca = float(boas[0]); q.f = 1 if q.toca > q.x else -1
	if randf() < 0.7: m.play_sfx("rato", randf_range(0.9, 1.2))

func _rato(s: Dictionary, q: Dictionary, dag: Vector2, vivo: bool) -> void:
	q.t += 1
	match q.m:
		"fareja":
			if vivo and absf(q.x - dag.x) < 46 and absf(q.y - dag.y) < 40: _corre(s, q, dag.x)
			elif q.t % 170 == 0 and randf() < 0.5: q.f = -q.f
		"corre", "volta":
			var alvo: float = q.toca if q.m == "corre" else q.x0; var v := 1.9 if q.m == "corre" else 0.8
			q.f = 1 if alvo > q.x else -1; q.x = move_toward(q.x, alvo, v); q.a = minf(1.0, q.a + 0.1)
			if q.m == "corre" and q.t % 7 == 0: m.dust(q.x - q.f * 5, q.y, 1)
			if q.m == "volta" and vivo and absf(q.x - dag.x) < 60 and absf(q.y - dag.y) < 40: q.m = "fareja"; _corre(s, q, dag.x)
			elif q.x == alvo: q.m = "some" if q.m == "corre" else "fareja"; q.t = 0
		"some":
			q.a = maxf(0.0, q.a - 0.12)
			if q.a == 0.0: q.m = "toca"; q.t = 0
		"toca": if q.t > 300 and absf(q.x - dag.x) > 130 and absf(q.x0 - dag.x) > 90: q.m = "volta"; q.t = 0
	q.y = move_toward(q.y, _chao(q.x), 2.5)

# ---------- quadro a quadro ----------
func update() -> void:
	var s = _aqui()
	if s == null: return
	if asas_t > 0: asas_t -= 1
	var dag := Vector2(m.p.x + 3, m.p.y + 5); var vivo: bool = m.state == "play" and not m.p.dead
	for q in s.aves: _ave(s, q, dag, vivo)
	for q in s.ratos: _rato(s, q, dag, vivo)
	for q in s.som: q[0] -= 1
	for q in s.som: if q[0] < 0: m.play_sfx(q[1], q[2])
	s.som = s.som.filter(func(q): return q[0] >= 0)
	for q in s.portas: _porta(s, q)
	if s.poco >= 0: _poco(s)
	if s.sino != null: _sino(s, dag, vivo)
	for n in m.people:
		if not n.has("pulo"): continue
		n.feet += n.pulo; n.pulo += 0.25
		if n.feet >= n.chao: n.feet = n.chao; n.erase("pulo")

func _sino(s: Dictionary, dag: Vector2, vivo: bool) -> void:
	var b = s.sino
	if b.cd > 0: b.cd -= 1
	b.v = (b.v - b.a * 0.009) * 0.986; b.a = clampf(b.a + b.v, -0.62, 0.62); b.puxa = maxf(0.0, b.puxa - 0.05)
	# de corpo: quem salta contra o sino também o toca
	if vivo and not m.p.on_ground and b.cd == 0 and absf(dag.x - SINO.x - sin(b.a) * 16) < 13 and dag.y > SINO.y and dag.y < SINO.y + 28 and absf(b.v) < 0.03:
		_toca(s, 1.0 if m.p.vx > 0 or (m.p.vx == 0 and dag.x < SINO.x) else -1.0); m.p.vx *= -0.4
	_responde(s)

# ninguém abre no começo; com a subida, as janelas passam a responder
func _porta(s: Dictionary, q: Dictionary) -> void:
	if q.t < 0: return
	q.t += 1; var k: int = m.city_stage()
	if q.t == 150 and k == 2: _bate(s, 0, 1.2)            # de dentro, a mesma batida
	if q.t > (230 if k == 0 else 420): q.t = -1

func _poco(s: Dictionary) -> void:
	s.poco += 1
	match s.poco:
		44, 154: m.play_sfx("agua", 0.9 if s.poco == 44 else 1.2); for i in 7: m.parts.append({"x": POCO + randf_range(-5, 5), "y": BORDA - 2, "vx": randf_range(-0.5, 0.5), "vy": -randf() * 1.3, "life": 22.0, "c": Color("#9fd0ff"), "s": 1})
		70: m.play_sfx("corda", 1.1)
		112: m.play_sfx("hop", 1.3)
		175: s.poco = -1

# ---------- desenho ----------
func draw() -> void:
	var s = _aqui()
	if s == null: return
	var g = m.world; var t: int = m.t
	for q in s.portas: if q.t >= 0: _janela(q)
	if m.room.id == "0-3": _desenha_poco(s)
	if s.sino != null: _desenha_sino(s.sino)
	if m.room.id == "0-4" and m.talked.has("velas"):
		for i in 5: var y := 119 - i % 3 - (t / 6 + i * 3) % 2; m._rect(g, VELAS + i * 5, y, 2, 3, Color("#ffb040")); m._rect(g, VELAS + i * 5, y + 1, 1, 2, Color("#fff6d0"))
	for q in s.ratos:
		if q.m == "toca": continue
		var fr := 3 + int(q.t / 4) % 3
		if q.m == "fareja": fr = 2 if q.t % 230 > 180 else int(q.t / 9) % 2
		m.spr("rato", fr, 18, q.x - 9, q.y - 11, q.f < 0, Color(1, 1, 1, q.a))
	for q in s.aves:
		match q.m:
			"pousa": m.spr("urubu", 2 if q.t % 260 > 200 else (1 if q.t % 90 > 60 else 0), 28, q.x - 14, q.y - 20, q.f < 0)
			"susto": m.spr("urubu", 3 if q.t >= q.wait else 0, 28, q.x - 14, q.y - 20, q.f < 0)
			"voa": m.spr("urubu", 4 + (int(q.t / 4) % 4 if q.t < 70 or q.t % 80 < 32 else 1), 28, q.x - 14, q.y - 16, q.f < 0)      # bate as asas e depois plana

func _desenha_sino(b: Dictionary) -> void:
	var fr := clampi(4 + int(round(rad_to_deg(b.a) / 8.0)), 0, 8); var g = m.world
	var x0: float = SINO.x + sin(b.a) * 25; var y0: float = SINO.y + 25; var y1: float = CORDA + b.puxa * 7
	for y in range(int(y0), int(y1)):
		var u := (y - y0) / (y1 - y0); var x := roundf(lerpf(x0, SINO.x, u) + sin(u * PI) * b.v * 40)
		m._rect(g, x - 1, y, 2, 1, Color("#8a6a3a") if (y / 2) % 2 else Color("#c0a060"))
	m._rect(g, SINO.x - 2, y1, 4, 4, Color("#1a0f1e")); m._rect(g, SINO.x - 1, y1, 2, 3, Color("#d8434a"))
	m.spr("sino_cidade", fr, 48, SINO.x - 24, SINO.y - 4)

func _desenha_poco(s: Dictionary) -> void:
	var k: int = s.poco; var y := 128.0; var g = m.world      # o balde desce, some atrás da borda, volta com um peixe, e o peixe pula de volta
	if k >= 0: y = 128 + smoothstep(0, 40, k) * 24 - smoothstep(70, 108, k) * 24
	m._rect(g, POCO, 117, 1, minf(y, BORDA) - 117, Color("#c0a060"))
	var h := minf(10.0, BORDA - (y - 1))
	if h > 0: g.draw_texture_rect_region(m.tex.balde, Rect2(POCO - 5, round(y) - 1, 11, round(h)), Rect2(0, 0, 11, round(h)))
	if k > 112 and k < 154:
		var u := (k - 112) / 42.0; m.spr("peixe", int(k / 4) % 2, 12, POCO - 6 + sin(u * PI) * 13, 124 + u * 8 - sin(u * PI) * 30, u > 0.5)

func _janela(q: Dictionary) -> void:
	var g = m.world; var x: int = q.jx; var y: int = q.jy; var k: int = m.city_stage(); var acesa: bool
	if k == 0: acesa = q.t > 90 and q.t < 190 if not q.lit else q.t < 90      # alguém espia e apaga; ou só apaga
	else: acesa = q.t > 80
	if not acesa: if q.lit: m._rect(g, x, y, 8, 10, Color("#0c0812")); return
	for j in 10: m._rect(g, x, y + j, 8, 1, Color("#ffbf5a").lerp(Color("#d9702e"), j / 12.0))
	if q.t > 100:                                         # um rosto na janela
		var f := 0 if q.t % 60 < 40 else 1
		m._rect(g, x + 2 + f, y + 3, 4, 4, Color("#2b1a2e")); m._rect(g, x + 1 + f, y + 7, 6 - f, 3, Color("#2b1a2e")); if q.t % 70 > 5: m._rect(g, x + 3, y + 4, 1, 1, Color("#ffe9a0")); m._rect(g, x + 5, y + 4, 1, 1, Color("#ffe9a0"))
	m._rect(g, x + 3, y, 1, 3, Color("#312838")); m._rect(g, x, y + 5, 1, 1, Color("#312838")); m._rect(g, x + 7, y + 5, 1, 1, Color("#312838"))

func glows() -> void:
	var s = _aqui()
	if s == null: return
	if s.sino != null:
		m._glow(SINO.x, SINO.y + 16, 26 + absf(s.sino.v) * 160, Color("#ffcf6b"), 0.16 + minf(0.4, absf(s.sino.v) * 4))
		if m.talked.has("velas"): m._glow(VELAS + 11, 119, 40 + sin(m.t / 7.0) * 3, Color("#ffa040"), 0.4)
	for q in s.portas: if q.t > 90 and (q.t < 190 or m.city_stage() > 0): m._glow(q.jx + 4, q.jy + 5, 24, Color("#ffb050"), 0.35)
