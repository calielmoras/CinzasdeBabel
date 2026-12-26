# BABEL — desenho e som da luta contra Sem. As regras estão em boss.gd; aqui nada muda o resultado da luta.
class_name BossDraw
extends RefCounted

const RED := Color("#ff5a3a")
const GOLD := Color("#ffd860")
const PALE := Color("#fff6c8")
const SEA_A := Color("#2f6a9a")
const SEA_B := Color("#9fe0f0")
var m                        # o jogo
var trail: Array = []        # rastro do risco e da queda
var ghost := 1.0             # vida mostrada em claro, que desce atrás da de verdade
var bars := 0.0              # faixas de cinema na chegada e nas mudanças de parte

func _init(game) -> void: m = game

func hud() -> void:
	var b = m.boss
	m.boss_box.visible = b != null and b.mode not in ["intro", "ergue", "dead"]
	if b == null: return
	if b.health() >= 1.0: ghost = 1.0
	_life()

# a barra: o que falta em dourado, e em claro o pedaço que acabou de sair
const BAR := 200
func _life() -> void:
	var k: float = m.boss.health()
	if m.boss.hurt_t == 0 or m.boss.mode == "change": ghost = move_toward(ghost, k, 0.006)
	m.boss_bar[1].size.x = roundf((BAR - 2) * ghost); m.boss_bar[2].size.x = roundf((BAR - 2) * k); m.boss_bar[3].size.x = m.boss_bar[2].size.x

# ---------- som, tremor e faíscas ----------
func event(e: String) -> void:
	var b = m.boss; var h: Vector2 = b.heart()
	match e:
		"boss:go": m.play_sfx("gate"); m.shake = 16; hud(); _ring(h, PALE, 5.0)
		"boss:hit":
			m.play_sfx("hit"); m.shake = 16; m.pad.buzz(0.6, 0.9, 0.25); m.hitstop = 0 if m.no_talk else (22 if b.mode == "dead" else 7); m.sq = Vector2(0.7, 1.3); hud()
			m.burst(h.x, h.y, Color("#ffe08a"), 34); _ring(h, PALE, 4.5)
			if b.mode == "change": m.play_sfx("gate", 0.7); m.shake = 30; m.play_music(m.LUTA[b.phase + 1], 1.2)
		"boss:phase": m.play_sfx("gate", 0.8); m.shake = 22; hud(); _ring(h, RED, 5.0)
		"boss:dead":
			m.play_sfx("free"); m.play_sfx("gold"); m.shake = 40; m.stop_music(1.2); hud()
			for i in 90: m.parts.append({"x": h.x + randf_range(-12, 12), "y": h.y + randf_range(-12, 12), "vx": randf_range(-1.2, 1.2), "vy": -randf() * 2.4, "life": 60.0 + randf() * 80, "c": Color("#ffe08a") if i % 3 else Color.WHITE, "s": 1 + i % 2, "up": true})
		"boss:blink": for i in 10: m.parts.append({"x": h.x + randf_range(-6, 6), "y": h.y + randf_range(-10, 10), "vx": randf_range(-0.6, 0.6), "vy": -randf() * 1.2, "life": 18.0, "c": GOLD, "s": 1, "up": true})
		"boss:risco", "boss:queda", "boss:raio": m.play_sfx("aim", 1.0 + b.phase * 0.08)
		"boss:preces", "boss:anel", "boss:chuva": m.play_sfx("torch", 0.8)
		"boss:rush": m.play_sfx("dash", 0.7); m.shake = 5
		"boss:slam":
			m.play_sfx("slam"); m.shake = 12; m.pad.buzz(0.2, 0.6, 0.15)
			for i in 16: m.parts.append({"x": b.x + randf_range(-8, 8), "y": 151.0, "vx": randf_range(-1.8, 1.8), "vy": -randf() * 1.8, "life": 26.0, "c": (SEA_B if b.phase == 2 else Color("#f0b86e")) if i % 2 else Color("#93483a"), "s": 2})
		"boss:fire": m.play_sfx("beam", 1.2); m.shake = 8
		"boss:flood": m.play_sfx("beam", 0.7); m.shake = 12
		"boss:gold": m.play_sfx("gold")
		"boss:guard": m.play_sfx("plate", 1.3); _ring(h, GOLD, 2.6)
		"boss:orbs": m.play_sfx("bell", 1.3)
		_:
			if e.begins_with("boss:knock:"):
				var q := e.substr(11).split(","); m.play_sfx("knock", 0.8); m.shake = 4
				var dx := 18.0 if q[0] == "-1" else 302.0
				for i in 5: m.parts.append({"x": dx, "y": randf_range(Boss.BAND[int(q[1])][0], Boss.BAND[int(q[1])][1]), "vx": -float(q[0]) * randf() * 1.4, "vy": -randf() * 0.8, "life": 18.0, "c": SEA_B, "s": 1})
			elif e.begins_with("boss:brick:"):
				if randi() % 3 == 0: m.play_sfx("brick")
				for i in 4: m.parts.append({"x": float(e.substr(11)), "y": 150.0, "vx": randf_range(-1, 1), "vy": -randf() * 1.5, "life": 18.0, "c": Color("#d9703e"), "s": 1 + i % 2})

func _ring(at: Vector2, c: Color, v: float) -> void: m.rings.append({"x": at.x, "y": at.y, "r": 5.0, "v": v, "life": 18.0, "c": c})

# ---------- fundo ----------
func sky() -> void:
	var b = m.boss; var k: float = b.phase
	if b.mode == "change": k += clampf(b.t / 84.0, 0, 1)
	if b.mode == "dead": k = maxf(0, 2 - b.t / 60.0)
	if b.mode in ["intro", "ergue"]: k = 0.0
	m._rect(m.world, -4, -4, m.W + 8, m.H + 8, Color(0.75, 0.22, 0.2, 0.36 * clampf(k, 0, 1) * (1 - clampf(k - 1, 0, 1))))
	if k > 1: m._rect(m.world, -4, -4, m.W + 8, m.H + 8, Color(0.05, 0.05, 0.22, 0.7 * clampf(k - 1, 0, 1)))

# ---------- Sem ----------
func _frame(b) -> int:
	var tel: int = Boss.TEL[b.phase]; var two := int(m.t / 7) % 2
	match b.mode:
		"intro": return 12
		"ergue": return 12 if b.t < 26 else (0 if b.t < 60 else 2 + two)
		"change": return 10 if b.t < 26 else 2 + two
		"dead": return 10 if b.y < Boss.FLOOR else 11
		"risco": return 5 if b.t <= tel else 6
		"queda": return 2 + two if b.t <= tel else 7
		"raio": return 4
		"preces", "anel", "chuva", "portas": return 2 + two
		"aberto": return 10 if b.y < Boss.FLOOR else 8 + int(m.t / 9) % 2
	return 10 if b.hurt_t > 8 else two

func _halo(b, a: float) -> void:                             # a fé dos outros em volta da cabeça de um homem comum
	var c := Vector2(round(b.x) + b.face, round(b.y) - 19); var col := Color("#d07a10") if b.phase == 0 else (Color("#ff9a4a") if b.phase == 1 else Color("#bfe8ff"))
	m.world.draw_arc(c, 9.5, 0, TAU, 24, Color(col, 0.75 * a), 1.0)
	for i in 8:
		var d := Vector2.from_angle(i * TAU / 8 + m.t * 0.02); m.world.draw_line(c + d * 11.5, c + d * (13.5 + (i % 2) * 2), Color(col, 0.7 * a), 1.0)

func _threads(b, a: float) -> void:                          # fios de fé que sobem da torre para ele
	for i in 7:
		var x0: float = 40 + i * 40
		for k in 5:
			var u := fmod(m.t * 0.011 + k * 0.2 + i * 0.07, 1.0); var q := Vector2(x0, 152).lerp(b.heart(), u * u)
			m._rect(m.world, round(q.x + sin(u * 9 + i) * 4 * (1 - u)), round(q.y), 1, 3, Color(1, 0.85, 0.45, a * u))

func back() -> void:                                         # atrás de Sem: portas e avisos
	var b = m.boss; var g = m.world; var t: int = m.t; var tel: int = Boss.TEL[b.phase]
	if b.mode not in ["intro", "dead"]: for i in 5: m._rect(g, 304, 112 + i * 8, 2, 8, Color(GOLD, (0.45 + 0.25 * sin(t / 9.0 + i)) * (1.0 - b.leave / float(Boss.LEAVE))))      # o véu da porta
	for d in b.doors:
		var y0: float = Boss.BAND[d.b][0]; var x0: float = 16 if d.s < 0 else 292; var k: int = d.at - d.t
		var up := minf(1.0, d.t / 10.0) * clampf((k + Boss.JET + 10) / 10.0, 0, 1); var kick := 1 if k in [40, 39, 18, 17, 8, 7] else 0
		if k > 0:                                          # por onde a água vai passar
			var a := 0.10 + 0.14 * (1.0 - k / float(d.at)); m._rect(g, 16, y0, 288, 26, Color(SEA_B, a)); for i in 9: m._rect(g, 24 + i * 32 + (-d.s * t * 2) % 32, y0 + 12, 8, 1, Color(SEA_B, a * 2.4))
		m._rect(g, x0 - d.s * kick, y0 - 2, 12, 28, Color(0.08, 0.05, 0.1, up)); m._rect(g, x0 + 1 - d.s * kick, y0 - 1, 10, 26, Color(Color("#96603a"), up))
		for i in 3: m._rect(g, x0 + 3 + i * 3 - d.s * kick, y0 - 1, 1, 26, Color(Color("#43241e"), up))
		m._rect(g, x0 + 1 - d.s * kick, y0 + 5, 10, 2, Color(Color("#43241e"), up)); m._rect(g, x0 + (2 if d.s > 0 else 8) - d.s * kick, y0 + 13, 2, 2, Color(GOLD, up))
		if k < 20 and k > 0: m._rect(g, x0 + (0 if d.s > 0 else 10), y0, 2, 24, Color(SEA_B, 0.5 + 0.5 * sin(t)))
	if b.t <= tel:
		var a := 0.35 + 0.35 * sin(t / (1.5 if b.t > tel - 8 else 4.0))
		if b.mode == "risco":
			for i in 18: m._rect(g, b.x + b.face * (14 + i * 16) - 3, b.y - 9, 8, 1, Color(RED, a)) if absf(b.x + b.face * (14 + i * 16) - 160) < 142 else null
			m._rect(g, 16, b.y - 15, 288, 12, Color(RED, a * 0.18))
		elif b.mode == "queda": m._rect(g, b.x - 6, b.y, 12, 152 - b.y, Color(RED, a * 0.25)); m._rect(g, b.x - 9, 150, 18, 2, Color(RED, a + 0.2))

func draw() -> void:
	var b = m.boss; var g = m.world; var t: int = m.t
	if b.mode in ["preces", "anel", "chuva", "portas", "raio", "change"] or b.mode == "ergue" and b.t > 30: _threads(b, 0.7)
	back()
	if b.sharp(): trail.append([b.x, b.y, b.face, _frame(b), 9.0])
	for q in trail: q[4] -= 0 if m.hitstop > 0 else 1; m.spr("sem_luta", q[3], 40, q[0] - 20, q[1] - 33, q[2] < 0, Color(1.0, 0.6, 0.25, q[4] / 14.0))
	trail = trail.filter(func(q): return q[4] > 0)
	var jx := randi_range(-1, 1) if b.hurt_t > 14 or b.mode == "change" and b.t < 30 else 0
	if b.mode not in ["intro", "dead", "aberto"] and not b.sharp(): _halo(b, b.vis * (clampf((b.t - 30) / 40.0, 0, 1) if b.mode == "ergue" else 1.0))
	var c := Color(1, 1, 1, b.vis)
	if b.hurt_t > 20 and m.flash_on: c = Color(3, 3, 3)
	elif b.is_open(): var k := 0.5 + 0.5 * sin(t / (2.0 if b.t > Boss.WIN[b.phase] - 20 else 5.0)); c = Color(1.25 + k * 0.4, 1.1 + k * 0.25, 0.7)
	m.spr("sem_luta", _frame(b), 40, b.x - 20 + jx, b.y - 33, b.face < 0, c)
	if b.is_open(): var h: Vector2 = b.heart(); m.world.draw_arc(h, 14 + fmod(t * 0.5, 8), 0, TAU, 24, Color(GOLD, 0.9 - fmod(t * 0.5, 8) / 10.0), 1.0)
	for q in b.bricks:
		if q.wait > 0:
			if q.wait < 38: m._rect(g, q.x - 5, 16, 11, 1, Color(RED, 0.5 + 0.4 * sin(t / 3.0))); m._rect(g, q.x - 4, 17, 9, 135, Color(RED, 0.07))
		else: m.spr("sem_tijolo", 0, 16, q.x - 8, q.y - 6)
	for q in b.waves: for i in 4: m._rect(g, round(q.x - signf(q.v) * i * 4) - 2, 152 - (11 - i * 3), 4, 11 - i * 3, [PALE, Color("#ffb84a"), Color("#d9703e"), Color("#8e3629")][i])
	for d in b.doors:
		if d.t < d.at or d.t >= d.at + Boss.JET: continue
		var w := minf((d.t - d.at + 1) * 34.0, 288); var x0 := 16.0 if d.s < 0 else 304 - w; var y0: float = Boss.BAND[d.b][0]
		m._rect(g, x0, y0 + 1, w, 24, SEA_A); m._rect(g, x0, y0 + 4, w, 18, Color("#4fa8cc")); m._rect(g, x0, y0 + 9, w, 8, Color("#e8fbff"))
		for i in 14: m._rect(g, x0 + fposmod(i * 47 - d.s * t * 9, maxf(w - 14, 1)), y0 + 2 + (i * 7) % 21, 14, 1, SEA_B)
	for q in b.orbs: m.spr("prece", int(t / 5) % 2, 14, q.x - 7, q.y - 7, false, Color(1, 1, 1, minf(1.0, q.life / 10.0)))
	if b.beam != null: _beam(b, tele())

func tele() -> int: return Boss.TEL[m.boss.phase]

func _beam(b, tel: int) -> void:
	var a: Vector2 = b.beam_from(); var e: Vector2 = b.beam_end(); var g = m.world; var k: int = b.beam.t
	if k < tel:
		var lock := k >= tel - 9
		g.draw_line(a, e, Color(RED, 0.9 if lock else 0.45), 2.0 if lock else 1.0); g.draw_circle(a, 2 + k * 0.12, Color(PALE, 0.8))
	elif k < tel + 9:
		var w := 12.0 - (k - tel) * 0.6
		g.draw_line(a, e, Color("#ff7a3a"), w + 4); g.draw_line(a, e, GOLD, w); g.draw_line(a, e, Color.WHITE, w * 0.5); g.draw_circle(a, w * 0.7, Color.WHITE)

# na frente de Dag: a água e as faixas de cinema
func front() -> void:
	_life()
	var b = m.boss; var g = m.world; var t: int = m.t
	if b.sea < 152:
		m._rect(g, 16, b.sea, 288, 152 - b.sea, Color(0.2, 0.5, 0.75, 0.34))
		for i in 36: m._rect(g, 16 + i * 8, b.sea + round(sin(t / 11.0 + i * 0.8) * 1.4), 8, 1, Color(SEA_B, 0.85))
		for i in 7: m._rect(g, 24 + (i * 43 + t / 3) % 272, b.sea + 5 + (i * 5) % 14, 7, 1, Color(SEA_B, 0.25))
	bars = move_toward(bars, 1.0 if b.mode in ["ergue", "change"] or b.mode == "dead" and b.t < 150 else 0.0, 0.06)
	if bars > 0: m._rect(g, -4, -4, m.W + 8, 4 + 14 * bars, Color.BLACK); m._rect(g, -4, m.H - 14 * bars, m.W + 8, 20, Color.BLACK)

func glows() -> void:
	var b = m.boss; var h: Vector2 = b.heart()
	for q in b.orbs: m._glow(q.x, q.y, 14, Color("#ffb040"), 0.5 * minf(1.0, q.life / 10.0))
	if b.is_open(): m._glow(h.x, h.y, 40 + sin(m.t / 4.0) * 5, Color("#ffc040"), 0.65)
	elif b.mode == "dead": m._glow(h.x, h.y, 60, Color("#ffe0a0"), minf(0.35, b.t / 200.0))
	elif b.mode == "ergue": m._glow(h.x, h.y, 20 + b.t * 0.6, Color("#ffd070"), 0.5)
	else: m._glow(h.x, h.y - 6, 30, Color("#ff8a4a") if b.phase == 1 else Color("#ffd890"), [0.12, 0.22, 0.36][b.phase] * b.vis)

func lights(a: Array) -> void:
	var b = m.boss; a.append(Vector4(b.x, b.y - 12, 56 * b.vis, 0))
	if b.sharp() or b.mode in ["risco", "queda"]: a.append(Vector4(b.x + b.face * 60, b.y - 9, 60, 0))
	if b.mode == "queda": a.append(Vector4(b.x, 146, 44, 0))
	for d in b.doors: a.append(Vector4(24 if d.s < 0 else 296, Boss.BAND[d.b][0] + 13, 50, 0)); if d.t >= d.at: for i in 4: a.append(Vector4(50 + i * 72, Boss.BAND[d.b][0] + 13, 56, 0))
	for q in b.bricks: if q.wait < 38 and a.size() < 28: a.append(Vector4(q.x, maxf(q.y, 14), 16, 0))
	for q in b.orbs: if a.size() < 30: a.append(Vector4(q.x, q.y, 18, 0))
