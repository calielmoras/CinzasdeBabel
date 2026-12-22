# SEM, o primeiro a crer — chefe do último andar. Estado em dados simples e RNG próprio: dá para clonar e simular (robô de QA).
class_name Boss
extends RefCounted

const FLOOR := 152.0
const L := 16.0
const R := 304.0
const HITS := [3, 3, 3]
const HAND_W := 44
const HAND_H := 34

var phase := 0            # 0..2
var hits := 3
var mode := "intro"       # intro, idle, slam, rain, sweep, beam, whisper, bow, change, dead
var t := 0
var fx := 160.0           # rosto (centro)
var fy := 52.0
var expr := 0
var turn := 0
var seed_ := 7
var hands: Array = []     # {side,x,y,m,t,gold,pose}
var bricks: Array = []    # {x,y,vy,wait}
var waves: Array = []     # {x,v,life}
var beam = null           # {t,ax,ay,bx,by}
var orbs: Array = []      # {x,y,vx,vy}  preces lançadas em anel, com uma brecha
var hurt_t := 0
var gold_heart := false
var active := 0           # mão em uso

func _init() -> void:
	hands = [_hand(-1), _hand(1)]

func _hand(s: int) -> Dictionary:
	return {"side": s, "x": 160.0 + s * 92, "y": 74.0, "m": "rest", "t": 0, "gold": false, "pose": 0, "dir": 0}

func clone() -> Boss:
	var b := Boss.new()
	for k in ["phase", "hits", "mode", "t", "fx", "fy", "expr", "turn", "seed_", "hurt_t", "gold_heart", "active"]: b.set(k, get(k))
	b.hands = hands.duplicate(true); b.bricks = bricks.duplicate(true); b.waves = waves.duplicate(true); b.orbs = orbs.duplicate(true)
	b.beam = beam.duplicate() if beam != null else null
	return b

func rnd() -> float:
	seed_ = (seed_ * 1103515245 + 12345) & 0x7fffffff
	return float(seed_ >> 8) / float(0x7fffff)

func restart_phase() -> void:
	hits = HITS[phase]; mode = "idle"; t = -50; bricks = []; waves = []; orbs = []; beam = null; hurt_t = 0; gold_heart = false; turn = 0
	hands = [_hand(-1), _hand(1)]; fy = 52.0; fx = 160.0; expr = 1 if phase > 0 else 0

func set_mode(m: String) -> void:
	mode = m; t = 0

const SCRIPT := [
	["slam", "rain", "slam", "sweep"],
	["slam", "ring", "slam", "beam", "sweep", "whisper", "slam", "ring", "rain"],
	["rain", "bow", "ring", "beam", "bow", "sweep", "ring", "bow"]]

func overlap(ax: float, ay: float, aw: float, ah: float, bx: float, by: float, bw: float, bh: float) -> bool:
	return ax < bx + bw and ax + aw > bx and ay < by + bh and ay + ah > by

# pr: Phys.Player, room: Phys.Room
func step(room, p, ev: Array) -> void:
	t += 1
	if hurt_t > 0: hurt_t -= 1
	if mode == "dead":
		room.enemies = []
		fy = minf(fy + 0.06, 62.0); return
	var px: float = p.x + 3
	var py: float = p.y + 5
	if mode != "bow": fy = lerpf(fy, 50.0 + sin(t / 34.0) * 3, 0.06)
	fx = lerpf(fx, 160.0 + (px - 160.0) * 0.12, 0.03)
	match mode:
		"intro": if t > 60: set_mode("idle")
		"idle":
			expr = 1 if phase > 0 else 0
			if t > [46, 34, 40][phase]:
				var s: Array = SCRIPT[phase]
				var m: String = s[turn % s.size()]; turn += 1
				set_mode(m); ev.append("boss:" + m)
				if m == "slam" or m == "sweep":
					active = 0 if px < 160 else 1
					hands[active].m = "aim" if m == "slam" else "side"; hands[active].t = 0
				elif m == "rain": _make_rain(px)
				elif m == "beam": beam = {"t": 0, "ax": px, "ay": py}
				elif m == "whisper": _whispers(room)
		"slam":
			if hands[active].m == "rest": set_mode("idle")
		"sweep":
			if hands[active].m == "rest": set_mode("idle")
		"rain":
			if bricks.is_empty() and t > 20: set_mode("idle")
		"beam":
			beam.t += 1
			if beam.t < 46: beam.ax = lerpf(beam.ax, px, 0.12); beam.ay = lerpf(beam.ay, py, 0.12)
			if beam.t == 66: ev.append("boss:fire")
			if beam.t >= 66 and beam.t < 92 and _beam_hits(p): _kill(p, ev)
			if beam.t > 100: beam = null; set_mode("idle")
		"whisper": if t > 30: set_mode("idle")
		"ring":                                            # preces: anel que se abre, sempre com uma brecha larga
			if t == 34 or (phase == 2 and t == 84): _ring(px, py); ev.append("boss:orbs")
			if t > (70 if phase < 2 else 120): set_mode("idle")
		"bow":                                             # curva-se e expõe o coração
			if t < 40: fy = lerpf(fy, 50.0, 0.1)
			elif t < 80: fy = lerpf(fy, 84.0, 0.09)
			gold_heart = t > 74 and t < 236
			expr = 2 if gold_heart else 1
			if t == 74: ev.append("boss:gold")
			if gold_heart:
				if p.dash_t > 0 and Vector2(px - fx, py - heart_y()).length() < 19: _hit(p, ev)
			if t > 236 and mode == "bow": gold_heart = false; set_mode("idle")
		"change":
			room.enemies = []
			if t > 110:
				phase += 1; restart_phase(); ev.append("boss:phase")
	for i in 2: _step_hand(i, p, ev)
	_step_bricks(p, ev); _step_waves(p, ev)
	var keep: Array = []
	for q in orbs:
		q.x += q.vx; q.y += q.vy
		if overlap(p.x, p.y, p.w, p.h, q.x - 3, q.y - 3, 6, 6): _kill(p, ev)
		if q.x > L - 4 and q.x < R + 4 and q.y < FLOOR - 2 and q.y > -8: keep.append(q)
	orbs = keep

func heart_y() -> float: return fy + 48

func _kill(p, ev: Array) -> void:
	if not p.dead:
		p.dead = true; ev.append("die")

func _step_hand(i: int, p, ev: Array) -> void:
	var h = hands[i]
	h.t += 1
	var px: float = p.x + 3
	var hx: float = h.x
	var top: float = h.y - HAND_H / 2.0
	match h.m:
		"rest":
			h.gold = false; h.pose = 0
			h.x = lerpf(h.x, fx + h.side * 92, 0.07); h.y = lerpf(h.y, 74.0 + sin(t / 26.0 + i * 2) * 4, 0.07)
		"aim":                                             # paira sobre Dag
			h.pose = 1
			var tx := clampf(px, L + 24, R - 24)
			h.x += clampf(tx - h.x, -3.2, 3.2); h.y = lerpf(h.y, 46.0, 0.12)
			if h.t > [56, 44, 40][phase]: h.m = "lock"; h.t = 0; ev.append("boss:lock")
		"lock": if h.t > [20, 17, 16][phase]: h.m = "drop"; h.t = 0
		"drop":
			h.y += 7.5
			if h.y + HAND_H / 2.0 >= FLOOR:
				h.y = FLOOR - HAND_H / 2.0; h.m = "stuck"; h.t = 0; ev.append("boss:slam")
				waves.append({"x": h.x - 22, "v": -2.3, "life": 70}); waves.append({"x": h.x + 22, "v": 2.3, "life": 70})
		"stuck":
			h.gold = h.t > 8 and phase < 2
			if h.gold and p.dash_t > 0 and overlap(p.x, p.y, p.w, p.h, hx - 24, top - 3, 48, HAND_H + 3): _hit(p, ev); return
			if h.t > ([120, 100, 40][phase]): h.m = "rest"; h.t = 0
		"side":                                            # encosta na parede rente ao chão
			h.pose = 0
			if h.t == 1: h.dir = -h.side
			var sx := L + 26 if h.side < 0 else R - 26
			h.x = lerpf(h.x, sx, 0.12); h.y = lerpf(h.y, FLOOR - HAND_H / 2.0 + 4, 0.12)
			if h.t > 52: h.m = "sweep"; h.t = 0; ev.append("boss:sweep")
		"sweep":
			h.x += h.dir * minf(3.6, 0.6 + h.t * 0.12)
			if (h.dir > 0 and h.x > R - 26) or (h.dir < 0 and h.x < L + 26):
				h.m = "stuck"; h.t = 0; ev.append("boss:slam")
	if h.m in ["drop", "sweep"] and p.dash_t <= 0 or h.m in ["drop", "sweep"]:
		if overlap(p.x, p.y, p.w, p.h, h.x - 18, h.y - 12, 36, 28): _kill(p, ev)

func _make_rain(px: float) -> void:
	var gap := clampf(px + (rnd() - 0.5) * 150, 48, 272)
	var n := 2 if phase == 0 else 3
	for w in n:
		var g := clampf(gap + (rnd() - 0.5) * 90 * w, 40, 280)
		var x := L + 8
		while x < R - 4:
			if absf(x - g) > 21: bricks.append({"x": x, "y": -8.0, "vy": 0.0, "wait": 48 + w * 62 + int(rnd() * 8)})
			x += 16

func _ring(px: float, py: float) -> void:
	var n := 14
	var to := atan2(py - heart_y(), px - fx) + (rnd() - 0.5) * 0.5      # a brecha fica perto de Dag
	for i in n:
		var a := to + (i + 2.0) / (n + 3.0) * TAU
		orbs.append({"x": fx + cos(a) * 14, "y": heart_y() - 20 + sin(a) * 14, "vx": cos(a) * 1.25, "vy": sin(a) * 1.25})

func _step_bricks(p, ev: Array) -> void:
	var keep: Array = []
	for b in bricks:
		if b.wait > 0: b.wait -= 1
		else:
			b.vy = minf(b.vy + 0.16, 3.4); b.y += b.vy
			if overlap(p.x, p.y, p.w, p.h, b.x - 4, b.y - 2, 9, 6): _kill(p, ev)
			if b.y > FLOOR - 3:
				ev.append("boss:brick:" + str(b.x)); continue
		keep.append(b)
	bricks = keep

func _step_waves(p, ev: Array) -> void:
	var keep: Array = []
	for w in waves:
		w.x += w.v; w.life -= 1
		if overlap(p.x, p.y, p.w, p.h, w.x - 4, FLOOR - 9, 8, 9): _kill(p, ev)
		if w.life > 0 and w.x > L and w.x < R: keep.append(w)
	waves = keep

func beam_end() -> Vector2:
	var a := Vector2(fx, fy + 4)
	var d: Vector2 = (Vector2(beam.ax, beam.ay) - a).normalized()
	return a + d * 420

func _beam_hits(p) -> bool:
	var a := Vector2(fx, fy + 4)
	var c := Vector2(p.x + 3, p.y + 5.5)
	return Geometry2D.get_closest_point_to_segment(c, a, beam_end()).distance_to(c) < 8.5

func _whispers(room) -> void:
	for s in [-1, 1]:
		var x: float = 160.0 + s * 120
		room.enemies.append({"kind": "floater", "x0": x, "y0": 40.0, "x": x, "y": 40.0, "w": 6, "h": 6, "dir": 1, "alive": true, "t": 0})

func _hit(p, ev: Array) -> void:
	hits -= 1; hurt_t = 40; expr = 2; gold_heart = false
	p.dash_t = 0; p.dashes = p.max_dashes; p.stamina = Phys.STAMINA; p.vy = -3.2; p.vx = -p.facing * 1.6; p.refill_lock = 0
	for h in hands: h.m = "rest"; h.t = 0; h.gold = false
	waves = []; bricks = []; orbs = []; beam = null
	ev.append("boss:hit")
	if hits <= 0:
		if phase >= 2:
			set_mode("dead"); expr = 3; ev.append("boss:dead")
		else: set_mode("change")
	else: set_mode("idle")
