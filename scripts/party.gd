# Companheiros: andam pelo mesmo caminho de Dag, com atraso, e se acomodam ao lado nas conversas e nas fogueiras.
class_name Party
extends RefCounted

const MAXT := 900
var who: Array = []          # [{id, delay, k, x, y, f, fr, mode, a}]
var trail: Array = []        # [{x, y(pés), f, fr, g}]
var last := Vector2(-999, -999)

# quem já entrou na história e está presente agora
static func present(P: Array, talked: Dictionary) -> Array:
	return P.filter(func(q): return talked.has(q.in) and not (q.has("out") and talked.has(q.out) and not talked.has(q.back)))

func setup(P: Array, talked: Dictionary, room, p) -> void:
	who = []; trail = []; last = Vector2(-999, -999)
	for q in present(P, talked): who.append({"id": q.id, "delay": int(q.delay), "k": 0, "x": p.x + 3.0, "y": p.y + 11.0, "f": 1, "fr": 0, "mode": "slot", "a": 0.0, "sx": p.x + 3.0, "run": 0.0})
	gather(room, p, true)

func _floor(room, x: float, y: float) -> bool:              # chão firme (nada que caia ou se mexa) com espaço livre em cima
	var tx := int(floorf(x / 8.0)); var ty := int(floorf(y / 8.0))
	if fposmod(y, 8.0) > 0.6: return false
	return Phys.tile_at(room, tx, ty) in ["#", "="] and Phys.tile_at(room, tx, ty - 1) not in ["#", "^", "v", "<", ">"] and Phys.tile_at(room, tx, ty - 2) != "#"

# lugares ao lado de Dag, no mesmo chão
func gather(room, p, now := false) -> void:
	var y := roundf(p.y + 11.0); var cx: float = p.x + 3.0
	if not _floor(room, cx, y): return
	# trecho de chão contínuo em volta de Dag; cada um fica no ponto mais folgado, perto do grupo
	var x0 := cx; var x1 := cx
	while cx - x0 < 80 and _floor(room, x0 - 5, y): x0 -= 1
	while x1 - cx < 80 and _floor(room, x1 + 5, y): x1 += 1
	var busy := [cx]; var free := []
	for n in room.npcs: if absf(n.y + 8 - y) < 9: busy.append(n.x + 4.0)
	for i in who.size():
		var best := cx; var bv := -999.0; var x := x0
		while x <= x1:
			var d := 999.0
			for q in busy: d = minf(d, absf(q - x))
			var v := minf(d, 15.0) - absf(x - cx) * 0.03 + (0.6 if signf(x - cx) == -p.facing else 0.0)
			if v > bv: bv = v; best = x
			x += 1.0
		free.append(best); busy.append(best)
	for i in who.size():
		var m = who[i]; m.sx = free[i]
		if now or absf(m.y - y) > 1 or absf(m.x - cx) > 120: m.x = m.sx; m.a = 0.0 if now or m.mode != "slot" else m.a
		m.y = y; m.mode = "slot"
	trail = []; last = Vector2(p.x, p.y)

func record(room, p, fr: int) -> void:
	var v := Vector2(p.x, p.y)
	if v.distance_to(last) < 0.05: return
	last = v
	var f := fr
	if fr <= 2 or fr == 14: f = 0
	elif fr == 13: f = 8
	else: f = fr - 1
	trail.append({"x": p.x + 3.0, "y": p.y + 11.0, "f": p.facing, "fr": f, "g": p.on_ground and not p.climbing and _floor(room, p.x + 3.0, roundf(p.y + 11.0))})
	if trail.size() > MAXT:
		var cut := 200; trail = trail.slice(cut)
		for m in who: m.k = maxi(0, m.k - cut)

func update(t: int, sit_x := -9999.0) -> void:
	var n := trail.size()
	for m in who:
		m.a = minf(1.0, m.a + 0.08)
		if m.mode == "slot":
			if n > m.delay:                                  # Dag foi embora: caminha até onde ele começou a andar
				var tx: float = trail[0].x; var d: float = tx - m.x
				if absf(d) <= 2.0: m.mode = "trail"; m.k = 0
				else: _walk(m, signf(d) * minf(absf(d), 1.9)); continue
			else:
				var d: float = m.sx - m.x
				if absf(d) > 1.2: _walk(m, signf(d) * 1.4)
				else: _rest(m, t, sit_x)
				continue
		var goal: int = maxi(0, n - 1 - m.delay); var step := 0
		if m.k < goal: step = 1 + (1 if goal - m.k > 24 else 0) + (2 if goal - m.k > 90 else 0)
		elif m.k < n - 1 and not trail[m.k].g: step = 1
		if step > 0:
			m.k = mini(n - 1, m.k + step); var q = trail[m.k]; m.x = q.x; m.y = q.y; m.f = q.f; m.fr = q.fr
		else: _rest(m, t, sit_x)

func _walk(m: Dictionary, v: float) -> void:
	m.x += v; m.f = 1 if v > 0 else -1; m.run += absf(v) * 0.16; m.fr = 2 + int(m.run) % 6

func _rest(m: Dictionary, t: int, sit_x: float) -> void:
	if absf(m.x - sit_x) < 90: m.fr = 12 + (1 if (t + m.delay * 3) % 90 > 45 else 0); m.f = 1 if sit_x > m.x else -1
	else: m.fr = 1 if (t + m.delay * 2) % 70 > 38 else 0
