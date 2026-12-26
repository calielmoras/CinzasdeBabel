# SEM, o primeiro a crer — a luta do último andar. Um homem do tamanho de Dag adulto: o poder está na fé, não no corpo.
# Estado em dados simples e RNG próprio: dá para clonar e simular (robô de QA). Quem desenha é boss_draw.gd.
# Um golpe de cada vez: o próximo só começa quando não sobra nada do anterior na sala (left()).
# Regra da luta: Sem ataca em sequência e só fica sem fôlego no fim dela. É aí, dourado, que o impulso de Dag acerta. Morrer volta tudo à parte 1.
class_name Boss
extends RefCounted

const FLOOR := 152.0
const L := 16.0
const R := 304.0
const HITS := [3, 4, 5]
const TEL := [30, 25, 21]          # quadros de aviso antes do golpe
const GAP := [12, 8, 5]            # respiro entre um golpe e outro
const WIN := [84, 70, 62]          # quanto dura a falta de fôlego
const RUSH := [6.6, 7.4, 8.0]      # velocidade do risco
const SEA := 130.0                 # até onde a água sobe na parte 3
const BAND := [[88.0, 114.0], [126.0, 152.0]]      # alturas das portas: em cima (plataformas dos lados) e no chão
const JET := 16                    # quanto dura a água de cada porta
const LEAVE := 75                  # quadros empurrando o véu da porta até ele ceder
const COMBOS := [
	[["risco"], ["queda"], ["preces", "risco"], ["queda", "queda"], ["risco", "risco"], ["preces", "queda"]],
	[["portas", "risco"], ["risco", "risco", "queda"], ["chuva", "queda"], ["preces", "portas"], ["queda", "raio", "risco"], ["chuva", "risco", "risco"]],
	[["anel", "risco", "risco"], ["portas", "queda", "risco"], ["raio", "raio", "queda"], ["risco", "queda", "risco", "queda"], ["anel", "portas"], ["chuva", "raio", "risco"]]]

var phase := 0            # 0..2
var hits := 3
var mode := "intro"       # intro, ergue, some, respiro, aberto, change, dead, ou o nome de um golpe
var t := 0
var x := 236.0            # pés de Sem
var y := FLOOR
var face := -1
var shots := 0            # raios já lançados neste golpe
var combos := 0           # sequências já feitas nesta parte
var last := -1            # última sequência, para não repetir
var seed_ := 7
var queue: Array = []     # golpes que faltam nesta sequência
var next := ""            # golpe que vem depois de sumir
var tx := 0.0             # onde o golpe acaba
var vis := 1.0            # 0: sumiu
var bricks: Array = []    # {x,y,vy,wait}
var waves: Array = []     # {x,v,life}
var orbs: Array = []      # {x,y,vx,vy,g,life}  apaga no ar quando a vida acaba
var doors: Array = []     # {s,b,t,at}  lado, altura, idade, quando a água sai
var beam = null           # {t,ax,ay,x,y}
var hurt_t := 0
var guard_t := 0
var leave := 0            # há quantos quadros Dag empurra o véu da porta
var sea := 190.0          # superfície da água

func clone() -> Boss:
	var b := Boss.new()
	for k in ["phase", "hits", "mode", "t", "x", "y", "face", "shots", "combos", "last", "seed_", "next", "tx", "vis", "hurt_t", "guard_t", "leave", "sea"]: b.set(k, get(k))
	for k in ["queue", "bricks", "waves", "orbs", "doors"]: b.set(k, get(k).duplicate(true))
	b.beam = beam.duplicate() if beam != null else null
	return b

func rnd() -> float:
	seed_ = (seed_ * 1103515245 + 12345) & 0x7fffffff
	return float(seed_ >> 8) / float(0x7fffff)

func set_mode(m: String) -> void: mode = m; t = 0

func clear() -> void: bricks = []; waves = []; orbs = []; doors = []; beam = null

func start_phase(k: int) -> void:
	phase = k; hits = HITS[k]; clear(); hurt_t = 0; guard_t = 0; leave = 0; combos = 0; last = -1; queue = []; vis = 1.0; set_mode("respiro"); t = -26

# não há ponto de retorno no meio: quem morre recomeça a luta inteira
func restart() -> void: start_phase(0); x = 236.0; y = FLOOR; face = -1; sea = 190.0

func active() -> bool: return mode not in ["intro", "ergue", "change", "dead"]
func health() -> float:                                    # a barra de vida é uma só, sem marcar onde ele muda
	var n := 0; var all := 0
	for k in HITS.size(): all += HITS[k]; n += HITS[k] if k > phase else (hits if k == phase else 0)
	return n / float(all)
func is_open() -> bool: return mode == "aberto" and t > 4
func sharp() -> bool: return (mode == "risco" or mode == "queda") and t > TEL[phase]      # encostar nele agora mata
func heart() -> Vector2: return Vector2(x, y - 11)

func overlap(ax: float, ay: float, aw: float, ah: float, bx: float, by: float, bw: float, bh: float) -> bool:
	return ax < bx + bw and ax + aw > bx and ay < by + bh and ay + ah > by

# pr: Phys.Player, room: Phys.Room
func step(_room, p, ev: Array) -> void:
	t += 1
	if hurt_t > 0: hurt_t -= 1
	if guard_t > 0: guard_t -= 1
	var px: float = p.x + 3
	var py: float = p.y + 5
	_sea(p); _wall(p)
	match mode:
		"intro": face = -1 if px < x else 1
		"ergue":                                           # a fé da torre inteira sobe para um homem só
			y = lerpf(y, 104.0, 0.035)
			if t > 96: set_mode("respiro"); t = -10; ev.append("boss:go")
		"change":
			y = lerpf(y, 92.0, 0.06); x = lerpf(x, 160.0, 0.06)
			if t > 84: start_phase(phase + 1); ev.append("boss:phase")
		"dead": y = minf(y + minf(2.4, t * 0.05), FLOOR); vis = 1.0
		"respiro":
			if y < FLOOR: y += sin(t / 9.0) * 0.3
			if t > GAP[phase] and left() <= 14:            # 14: o tempo que ele leva para sumir e reaparecer
				if queue.is_empty(): _pick()
				next = queue.pop_front(); set_mode("some")
		"some":                                            # desfaz-se em brasa e reaparece onde o golpe começa
			vis = 1.0 - t / 7.0 if t <= 7 else (t - 7) / 7.0
			if t == 7: _place(px, py); ev.append("boss:blink")
			if t >= 14: vis = 1.0; set_mode(next); ev.append("boss:" + next); _begin(px, py)
		"risco": _risco(px, ev)
		"queda": _queda(px, ev)
		"preces":
			face = 1 if px > x else -1
			for k in (2 if phase == 0 else 3): if t == TEL[phase] + k * 18: _fan(px, py, 5, k % 2 * 0.5); ev.append("boss:orbs")
			if t > TEL[phase] + (20 if phase == 0 else 38): _done()
		"anel":
			for k in 2: if t == TEL[phase] + k * 26: _ring(px, py); ev.append("boss:orbs")
			if t > TEL[phase] + 28: _done()
		"chuva": if left() <= 14: _done()
		"portas": if left() <= 0: _done()
		"raio":
			beam.t += 1; face = 1 if beam.ax > x else -1
			if beam.t < TEL[phase] - 9: beam.ax = lerpf(beam.ax, px, 0.3); beam.ay = lerpf(beam.ay, py, 0.3)
			if beam.t == TEL[phase]: ev.append("boss:fire")
			if beam.t >= TEL[phase] and beam.t < TEL[phase] + 9 and _beam_hits(p): _kill(p, ev)
			if beam.t > TEL[phase] + 14:
				shots += 1
				if shots < 3: beam = {"t": 6, "ax": px, "ay": py}
				else: beam = null; _done()
		"aberto":
			if y < FLOOR: y = minf(y + 2.2, FLOOR)
			if t == 5: ev.append("boss:gold")
			if t > WIN[phase]: set_mode("respiro")
	if sharp() and overlap(p.x, p.y, p.w, p.h, x - 6, y - (15 if mode == "risco" else 22), 12, 12 if mode == "risco" else 22): _kill(p, ev)
	if not p.dead and p.dash_t > 0 and vis > 0.7 and active() and overlap(p.x, p.y, p.w, p.h, x - 9, y - 25, 18, 28):
		if is_open(): _hit(p, ev)
		elif not sharp() and guard_t == 0:                 # a fé o protege: Dag é devolvido, sem se ferir e com a luz de volta
			guard_t = 20; p.dash_t = 0; p.vx = -2.4 if px < x else 2.4; p.vy = -1.8; p.dashes = p.max_dashes; ev.append("boss:guard")
	_step_doors(p, ev); _step_bricks(p, ev); _step_waves(p, ev); _step_orbs(p, ev)

func _pick() -> void:
	var c: Array = COMBOS[phase]; var k := mini(combos, c.size() - 1)      # cada parte abre mostrando os golpes novos, um de cada vez
	if combos >= (2 if phase == 0 else 1):
		k = int(rnd() * c.size()) % c.size()
		if k == last: k = (k + 1) % c.size()
	last = k; combos += 1; queue = c[k].duplicate()

# quadros até a sala ficar limpa do que Sem já lançou
func left() -> int:
	var k := 0
	for b in bricks: k = maxi(k, b.wait + 54 if b.wait > 0 else ceili((FLOOR - b.y) / maxf(b.vy, 2.0)))
	for w in waves: k = maxi(k, w.life)
	for q in orbs: k = maxi(k, q.life)
	for d in doors: k = maxi(k, d.at + JET - d.t)
	return k

# só a queda o deixa sem fôlego com as ondas ainda correndo: elas são o próprio golpe
func _done() -> void:
	if queue.is_empty() and mode != "queda" and left() > 0: return
	if queue.is_empty(): set_mode("aberto")
	else: set_mode("respiro")

# ---------- golpes ----------
func _level(py: float) -> float: return FLOOR if py > 122 else 114.0

func _place(px: float, py: float) -> void:
	match next:
		"risco":
			var s := -1.0 if px > 160 else 1.0
			if rnd() < 0.3 and absf(px - 160) < 90: s = -s
			x = L + 12 if s < 0 else R - 12; y = _level(py); face = int(-s)
		"queda": x = clampf(px, L + 12, R - 12); y = 56.0
		"raio": x = 70.0 if px > 160 else 250.0; y = 74.0
		"anel", "portas", "chuva": x = 160.0; y = 78.0
		_: x = clampf(px + (100.0 if px < 160 else -100.0), 40, 280); y = 78.0
	if next != "risco": face = 1 if px > x else -1

func _begin(px: float, py: float) -> void:
	match next:
		"raio": beam = {"t": 0, "ax": px, "ay": py}; shots = 0
		"chuva": _make_rain(px)
		"portas":                                          # uma, espera, duas: a batida que Sem ouve há quinhentos anos
			var b := 1 if py > 122 else 0; var s := 1 if px < 160 else -1
			for i in (2 if phase == 1 else 3): doors.append({"s": s if i % 2 == 0 else -s, "b": b if i % 2 == 0 else 1 - b, "t": 0, "at": 50 + i * (34 if phase == 1 else 29)})

func _risco(px: float, ev: Array) -> void:
	if t == TEL[phase]: tx = clampf(px + face * 84, L + 10, R - 10); if (tx - x) * face < 60: tx = clampf(x + face * 60, L + 10, R - 10)
	if t == TEL[phase] + 1: ev.append("boss:rush")
	if t > TEL[phase]:
		x += face * RUSH[phase]
		if (x - tx) * face >= 0: x = tx; _done()

func _queda(px: float, ev: Array) -> void:
	if t < TEL[phase] - 8: x += clampf(clampf(px, L + 12, R - 12) - x, -3.4, 3.4)
	if t == TEL[phase] + 1: ev.append("boss:rush")
	if t > TEL[phase]:
		y += 9.0
		if y >= FLOOR:
			y = FLOOR; ev.append("boss:slam")
			if phase < 2:
				for s in [-1, 1]: waves.append({"x": x + s * 8, "v": s * (2.5 + phase * 0.4), "life": 44})
			else:                                          # na água não corre onda pelo chão: ela espirra
				for k in 6: orbs.append({"x": x, "y": sea, "vx": (k - 2.5) * 0.75, "vy": -3.2 + absf(k - 2.5) * 0.25, "g": 0.1, "life": 66})
			_done()

func _orb(a: float, v: float) -> void: orbs.append({"x": x + cos(a) * 10, "y": y - 14 + sin(a) * 10, "vx": cos(a) * v, "vy": sin(a) * v, "g": 0.0, "life": 72})

func _fan(px: float, py: float, n: int, off: float) -> void:
	var a := atan2(py - y + 14, px - x)
	for i in n: _orb(a + (i - (n - 1) / 2.0 + off) * 0.36, 2.2 + phase * 0.2)

func _ring(px: float, py: float) -> void:
	var n := 15; var a := atan2(py - y + 14, px - x) + (rnd() - 0.5) * 0.9      # a brecha fica perto de Dag
	for i in n: _orb(a + (i + 2.0) / (n + 3.0) * TAU, 2.1)

func _make_rain(px: float) -> void:
	var g := clampf(px + (rnd() - 0.5) * 120, 44, 276)
	for w in 1 + phase:
		if w > 0: g = clampf(g + (50.0 if rnd() < 0.5 else -50.0), 44, 276)
		var bx := L + 8
		while bx < R - 4:
			if absf(bx - g) > 21: bricks.append({"x": bx, "y": -8.0, "vy": 0.0, "wait": 38 + w * 34 + int(rnd() * 6)})
			bx += 16

# ---------- o que fica solto na sala ----------
func _kill(p, ev: Array) -> void:
	if not p.dead and active(): p.dead = true; ev.append("die")

# na parte 3 a água da tempestade volta, a da noite em que Dag caiu. Dag quer dizer peixe: dentro dela a luz volta e dá para nadar
func _sea(p) -> void:
	var to := SEA if phase == 2 and mode != "dead" or mode == "change" and phase == 1 else 190.0
	sea = move_toward(sea, to, 0.9)
	if p.dead or p.y + 7 < sea: return
	if p.dash_t <= 0:
		if p.refill_lock <= 0: p.dashes = p.max_dashes
		p.coyote = maxi(p.coyote, 2); p.vy = minf(p.vy, 1.3)

# um véu de luz fecha a porta para ninguém sair da luta sem querer, num impulso; quem insiste, empurrando o véu, passa
func _wall(p) -> void:
	if mode == "dead" or p.x + p.w < R or leave >= LEAVE:
		if p.x < R - 24 or leave < LEAVE and p.vx <= 0: leave = 0
		return
	leave = leave + 1 if p.vx > 0 and p.dash_t <= 0 else 0
	p.x = R - p.w; p.rx = 0; p.vx = 0

func _step_doors(p, ev: Array) -> void:
	var keep := []
	for d in doors:
		d.t += 1; var k: int = d.at - d.t                  # uma ... duas
		if k in [40, 18, 8]: ev.append("boss:knock:%d,%d" % [d.s, d.b])
		if k == 0: ev.append("boss:flood")
		if k <= 0 and k > -JET and in_jet(d, p): _kill(p, ev)
		if k > -JET - 10: keep.append(d)
	doors = keep

func in_jet(d: Dictionary, p) -> bool:
	var reach := minf((d.t - d.at + 1) * 34.0, R - L)      # a água atravessa a sala em nove quadros
	return overlap(p.x, p.y, p.w, p.h, L if d.s < 0 else R - reach, BAND[d.b][0] + 2, reach, BAND[d.b][1] - BAND[d.b][0] - 3)

func _step_orbs(p, ev: Array) -> void:
	var keep := []
	for q in orbs:
		q.vy += q.g; q.x += q.vx; q.y += q.vy; q.life -= 1
		if q.life > 6 and overlap(p.x, p.y, p.w, p.h, q.x - 3, q.y - 3, 6, 6): _kill(p, ev)
		if q.life > 0 and q.x > L - 4 and q.x < R + 4 and q.y < FLOOR - 2 and q.y > -8: keep.append(q)
	orbs = keep

func _step_bricks(p, ev: Array) -> void:
	var keep := []
	for b in bricks:
		if b.wait > 0: b.wait -= 1
		else:
			b.vy = minf(b.vy + 0.2, 3.8); b.y += b.vy
			if overlap(p.x, p.y, p.w, p.h, b.x - 4, b.y - 2, 9, 6): _kill(p, ev)
			if b.y > FLOOR - 3: ev.append("boss:brick:" + str(b.x)); continue
		keep.append(b)
	bricks = keep

func _step_waves(p, ev: Array) -> void:
	var keep := []
	for w in waves:
		w.x += w.v; w.life -= 1
		if overlap(p.x, p.y, p.w, p.h, w.x - 4, FLOOR - 9, 8, 9): _kill(p, ev)
		if w.life > 0 and w.x > L and w.x < R: keep.append(w)
	waves = keep

func beam_from() -> Vector2: return Vector2(x + face * 9, y - 12)
func beam_end() -> Vector2:
	var a := beam_from()
	return a + (Vector2(beam.ax, beam.ay) - a).normalized() * 420
func _beam_hits(p) -> bool:
	var c := Vector2(p.x + 3, p.y + 5.5)
	return Geometry2D.get_closest_point_to_segment(c, beam_from(), beam_end()).distance_to(c) < 8.0

func _hit(p, ev: Array) -> void:
	hits -= 1; hurt_t = 26; clear(); queue = []
	p.dash_t = 0; p.dashes = p.max_dashes; p.stamina = Phys.STAMINA; p.vy = -3.2; p.vx = -p.facing * 1.6; p.refill_lock = 0
	if hits > 0: set_mode("respiro"); t = -8
	elif phase >= 2: set_mode("dead")
	else: set_mode("change")
	ev.append("boss:hit")
	if mode == "dead": ev.append("boss:dead")
