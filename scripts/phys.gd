# BABEL — física de Dag e das peças das salas. Segue tools/phys.js quadro a quadro (tools/replay.gd confere).
class_name Phys
extends RefCounted

const T := 8
const RUN_MAX := 1.6
const ACC_G := 0.32
const DEC_G := 0.5
const ACC_A := 0.22
const DEC_A := 0.12
const GRAV := 0.22
const MAX_FALL := 3.2
const FAST_FALL := 4.0
const JUMP_V := -3.5
const SHORT_MULT := 2.4
const APEX := 0.6
const COYOTE := 6
const BUFFER := 6
const DASH_SPEED := 4.2
const DASH_TIME := 10
const DASH_END := 2.0
const DASH_UP_END := -1.8
const WALL_SLIDE := 1.1
const WJ_X := 2.1
const WJ_Y := -3.3
const WJ_FORCE := 9
const CLIMB_UP := -1.0
const CLIMB_DOWN := 1.6
const STAMINA := 110.0
const CLIMB_COST := 0.75
const HOLD_COST := 0.15
const CJ_COST := 27.0
const SPRING := -5.4
const PW := 6
const PH := 11
const UP_ACC := 0.75
const UP_MAX := -2.4
const CRUMBLE_SHAKE := 24
const CRUMBLE_GONE := 140
const CRYSTAL_RESPAWN := 150
const PUSH := 0.8
const PULL := 0.7
const BLOCK := 16
const BOAZ_T := 24
const BOAZ_TOP := 24
const REACH := 6
const LIGHT := 176
const PILGRIM := 0.75         # passo do peregrino
const GALE := 3.0              # vento deitado com essa força segura até o impulso
const PILGRIM_BACK := 300     # quadros até outro chegar ao lugar de um que se foi
const SQRT1_2 := 0.7071067811865476
const DX := {"R": 1, "L": -1, "U": 0, "D": 0}
const DY := {"R": 0, "L": 0, "U": -1, "D": 1}
const MIR0 := {"R": "U", "U": "R", "L": "D", "D": "L"}
const MIR1 := {"R": "D", "D": "R", "L": "U", "U": "L"}

class Room:
	var id: String
	var def: Dictionary
	var grid: Array = []          # linhas de letras
	var w := 40
	var h := 23
	var t := 0
	var doors: Array = []         # portas para as salas vizinhas: {s, a, b, p, to, d}
	var dark := false
	var final := false
	var boss := false
	var solved := false
	var spawn := Vector2i(16, 16)
	var crumbles := {}
	var springs: Array = []
	var crystals: Array = []
	var words: Array = []
	var enemies: Array = []
	var npcs: Array = []
	var lamps: Array = []
	var gain: Array = []
	var open := true
	var seals: Array = []
	var order = null
	var prog := 0
	var winds: Array = []
	var movers: Array = []
	var rotors: Array = []
	var tog := false
	var tp := false
	var tz := 0
	var tzmax := 180
	var keys := 0
	var bells: Array = []
	var keyo: Array = []
	var locks: Array = []         # portas de chave
	var lock_of := {}
	var plates: Array = []        # placas de tempo
	# peças
	var blocks: Array = []
	var wplates: Array = []       # placas de peso
	var gates: Array = []
	var gate_of := {}
	var emit: Array = []
	var mirrors: Array = []
	var eyes: Array = []
	var beams: Array = []
	var torches: Array = []
	var shade: Array = []
	var shade_of := {}
	var tall := PackedByteArray()  # blocos A/B em pé (parede): somem quando a sala está resolvida; os deitados (ponte) ficam
	var beat := 0
	var beatg := -1
	var bt := 0
	var has_boaz := false
	var boaz := {"m": 0, "x": 0.0, "y": 0.0, "t": 0}
	var echo := 0
	var hist: Array = []
	var em := 0
	var grp: Array = []

class Player:
	var x := 0.0
	var y := 0.0
	var rx := 0.0
	var ry := 0.0
	var vx := 0.0
	var vy := 0.0
	var facing := 1
	var dashes := 1
	var max_dashes := 1
	var dash_t := 0
	var dx := 0.0
	var dy := 0.0
	var refill_lock := 0
	var coyote := 0
	var jump_buf := 0
	var wj_force := 0
	var wj_dir := 0
	var stamina := STAMINA
	var climbing := false
	var on_ground := false
	var pj := false
	var pd := false
	var pu := false
	var push := 0
	var dead := false
	var exited := false
	var door := -1
	var w := PW
	var h := PH

static func jsround(v: float) -> int:
	return int(floor(v + 0.5))

static func jsign(v: float) -> int:
	return 1 if v > 0 else (-1 if v < 0 else 0)

# ---------- sala ----------
static func make_room(def: Dictionary) -> Room:
	var r := Room.new()
	r.id = def.id; r.def = def
	r.dark = def.get("dark", false); r.final = def.get("final", false); r.boss = def.get("boss", false)
	for line in def.map:
		var row := []
		for c in line: row.append(c)
		r.grid.append(row)
	r.w = r.grid[0].size(); r.h = r.grid.size()
	for d in def.get("doors", []): r.doors.append({"s": d.s, "a": int(d.a), "b": int(d.b), "p": Vector2i(int(d.p[0]), int(d.p[1])), "to": d.get("to", ""), "d": int(d.get("d", 0))})
	r.order = def.get("order"); r.tzmax = int(def.get("tz", 180)); r.rotors = def.get("rotors", []); r.winds = def.get("winds", [])
	for m in def.get("movers", []):
		r.movers.append({"x": m.x, "y": m.y, "w": int(m.w), "dx": m.get("dx", 0), "dy": m.get("dy", 0), "p": int(m.p), "o": int(m.get("o", 0)), "g": int(m.get("g", -1)), "t": 0, "px": int(m.x) * T, "py": int(m.y) * T})
	for b in def.get("blocks", []): r.blocks.append({"x0": int(b[0]) * T, "y0": int(b[1]) * T, "x": int(b[0]) * T, "y": int(b[1]) * T, "w": BLOCK, "h": BLOCK, "vy": 0.0, "ry": 0.0})
	for q in def.get("plates", []): r.wplates.append({"x": int(q[0]) * T, "y": int(q[1]) * T + 6, "w": int(q[2]) * T, "h": 2, "g": int(q[3]), "on": false})
	for q in def.get("gates", []):
		var inv := int(q.get("inv", 0)) == 1
		r.gates.append({"x": int(q.x), "y": int(q.y), "w": int(q.w), "h": int(q.h), "g": int(q.get("g", 0)), "inv": inv, "s": int(q.get("s", 1 if inv else 0)) == 1, "solid": not inv})
	for q in def.get("emit", []): r.emit.append({"x": int(q[0]), "y": int(q[1]), "d": q[2], "g": int(q[3]) if q.size() > 3 else -1})
	for q in def.get("mirrors", []): r.mirrors.append({"x": int(q[0]), "y": int(q[1]), "r0": int(q[2]), "r": int(q[2]), "fix": int(q[3]) == 1})
	for q in def.get("eyes", []): r.eyes.append({"x": int(q[0]), "y": int(q[1]), "g": int(q[2]), "on": false, "lit": false})
	for q in def.get("torches", []): r.torches.append({"x": int(q[0]), "y": int(q[1]), "on0": int(q[2]) == 1, "on": int(q[2]) == 1, "r": int(q[3])})
	r.beat = int(def.get("beat", 0)); r.beatg = int(def.get("beatg", -1)); r.has_boaz = int(def.get("boaz", 0)) == 1; r.echo = int(def.get("echo", 0))
	var ng := 1
	for q in r.wplates + r.eyes: ng = maxi(ng, q.g + 1)
	for i in ng: r.grp.append(false)
	for i in r.gates.size():
		var q = r.gates[i]
		for y in range(q.y, q.y + q.h): for x in range(q.x, q.x + q.w): r.grid[y][x] = "g"; r.gate_of[y * r.w + x] = i
	for ty in r.h:
		for tx in r.w:
			var c: String = r.grid[ty][tx]
			if c == "." or c == "#" or c == "b": continue
			var px := tx * T
			var py := ty * T
			var clear := true
			match c:
				"P": r.spawn = Vector2i(px + 1, py + T - PH)
				"C": r.crumbles[Vector2i(tx, ty)] = {"tx": tx, "ty": ty, "state": 0, "t": 0}; clear = false
				"S": r.springs.append({"x": px, "y": py + 4, "w": 8, "h": 4, "t": 0})
				"D": r.crystals.append({"x": px + 1, "y": py + 1, "w": 6, "h": 6, "t": 0})
				"*": r.words.append({"x": px + 1, "y": py + 1, "w": 6, "h": 6, "id": r.id + ":" + str(tx) + "," + str(ty), "got": false, "info": []})
				"E", "R": r.enemies.append({"kind": "walker" if c == "E" else "pilgrim", "x0": px + 1.0, "y0": py + 1.0, "x": px + 1.0, "y": py + 1.0, "w": 6, "h": 7, "dir": -1, "alive": true, "t": 0, "vy": 0.0})
				"F": r.enemies.append({"kind": "floater", "x0": px + 1.0, "y0": py + 1.0, "x": px + 1.0, "y": py + 1.0, "w": 6, "h": 6, "dir": 1, "alive": true, "t": 0, "vy": 0.0})
				"N": r.npcs.append({"x": px, "y": py})
				"K": r.seals.append({"x": px - 2, "y": py - 2, "w": 12, "h": 12, "lit": false}); r.open = false
				"T": r.bells.append({"x": px - 1, "y": py - 1, "w": 10, "h": 10, "cd": 0})
				"k": r.keyo.append({"x": px, "y": py, "w": 8, "h": 8, "got": false})
				"j": r.gain.append({"x": px - 2, "y": py - 2, "w": 12, "h": 12, "got": false})
				"Q": r.plates.append({"x": px - 2, "y": py + 5, "w": 12, "h": 3, "t": 0})
				"o": r.lamps.append({"x": px + 4, "y": py + 4, "lit": false, "torch": true})
				"L": r.lamps.append({"x": px + 4, "y": py + 4, "lit": false})
				"1", "2": r.shade_of[ty * r.w + tx] = r.shade.size(); r.shade.append({"x": tx, "y": ty, "lit": c == "2", "solid": c == "1"}); clear = false
				"H":
					clear = false
					if not r.lock_of.has(Vector2i(tx, ty)):
						var d := {"open": false, "x": tx, "y": ty, "x2": tx, "y2": ty}
						var st: Array = [Vector2i(tx, ty)]
						r.lock_of[Vector2i(tx, ty)] = r.locks.size()
						while not st.is_empty():
							var q: Vector2i = st.pop_back()
							d.x = mini(d.x, q.x); d.y = mini(d.y, q.y); d.x2 = maxi(d.x2, q.x); d.y2 = maxi(d.y2, q.y)
							for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
								var k: Vector2i = q + o
								if k.x >= 0 and k.y >= 0 and k.x < r.w and k.y < r.h and r.grid[k.y][k.x] == "H" and not r.lock_of.has(k): r.lock_of[k] = r.locks.size(); st.append(k)
						r.locks.append(d)
				_: clear = false
			if clear: r.grid[ty][tx] = "."
	r.tall.resize(r.w * r.h); r.tall.fill(0)
	for tx in r.w:
		var ty := 0
		while ty < r.h:
			var c: String = r.grid[ty][tx]
			var k := ty + 1
			while k < r.h and r.grid[k][tx] == c: k += 1
			if (c == "A" or c == "B") and k - ty >= 3:
				for y in range(ty, k): r.tall[y * r.w + tx] = 1
			ty = k
	return r

static func mover_pos(m: Dictionary, t: int) -> Vector2i:
	var ph: float = float((t + int(m.o)) % int(m.p)) / float(m.p)
	var k: float = 0.5 - 0.5 * cos(ph * 2 * PI)
	return Vector2i(jsround((m.x + m.dx * k) * T), jsround((m.y + m.dy * k) * T))

static func mover_t(r: Room, m: Dictionary) -> int: return r.t if m.g < 0 else m.t

static func set_movers(r: Room) -> void:
	for m in r.movers:
		var q := mover_pos(m, mover_t(r, m))
		m.px = q.x; m.py = q.y

static func rotor_pos(q: Dictionary, i: int, t: int) -> Vector2i:
	var a: float = ((t * q.get("d", 1) / float(q.p)) + i / float(q.n)) * 2 * PI
	return Vector2i(jsround(q.x * T + 4 + cos(a) * q.r * T), jsround(q.y * T + 4 + sin(a) * q.r * T))

# progresso guardado pelas lâmpadas e pela memória da sala
static func save_prog(r: Room) -> Dictionary:
	return {"s": r.seals.map(func(q): return q.lit), "g": r.prog, "o": r.open, "k": r.keyo.map(func(q): return q.got), "n": r.keys, "d": r.locks.map(func(q): return q.open), "tog": r.tog,
		"b": r.blocks.map(func(q): return [q.x, q.y]), "m": r.mirrors.map(func(q): return q.r), "to": r.torches.map(func(q): return q.on), "ga": r.gates.map(func(q): return q.solid), "bz": [2 if r.boaz.m == 2 and not r.solved else 0, r.boaz.x, r.boaz.y],
		"bt": r.bt, "mt": r.movers.map(func(q): return q.t), "sh": r.shade.map(func(q): return q.solid), "pi": r.enemies.filter(func(e): return e.kind == "pilgrim").map(func(e): return [e.x, e.y, e.alive]), "v": r.solved}

static func load_prog(r: Room, v: Dictionary) -> void:
	for i in r.seals.size(): r.seals[i].lit = v.s[i]
	for i in r.keyo.size(): r.keyo[i].got = v.k[i]
	for i in r.locks.size(): r.locks[i].open = v.d[i]
	for i in r.blocks.size(): r.blocks[i].x = int(v.b[i][0]); r.blocks[i].y = int(v.b[i][1]); r.blocks[i].vy = 0.0
	for i in r.mirrors.size(): r.mirrors[i].r = int(v.m[i])
	for i in r.torches.size(): r.torches[i].on = v.to[i]
	for i in r.gates.size(): r.gates[i].solid = v.ga[i]
	for i in r.movers.size(): r.movers[i].t = int(v.mt[i])
	for i in r.shade.size(): r.shade[i].solid = v.sh[i]
	var pi := r.enemies.filter(func(e): return e.kind == "pilgrim")
	for i in pi.size(): pi[i].x = float(v.pi[i][0]); pi[i].y = float(v.pi[i][1]); pi[i].alive = v.pi[i][2]; pi[i].t = 0 if pi[i].alive else -PILGRIM_BACK
	r.prog = int(v.g); r.open = v.o; r.keys = int(v.n); r.tog = v.tog; r.bt = int(v.bt)
	r.boaz = {"m": int(v.bz[0]), "x": float(v.bz[1]), "y": float(v.bz[2]), "t": 0}
	r.solved = v.v
	if r.solved: solve(r)
	set_movers(r); cast_light(r)

# sala resolvida: tudo o que barrava o caminho fica aberto para sempre
static func solve(r: Room) -> void:
	r.solved = true; r.open = true
	for d in r.locks: d.open = true
	for q in r.gates: q.solid = q.s

static func reset_room(r: Room) -> void:
	r.prog = 0; r.tog = false; r.tp = false; r.tz = 0; r.keys = 0; r.t = 0; r.solved = false; r.bt = 0; r.hist = []; r.em = 0
	for b in r.bells: b.cd = 0
	for k in r.keyo: k.got = false
	for d in r.locks: d.open = false
	for q in r.plates: q.t = 0
	for q in r.seals: q["in"] = false; q.lit = false
	for m in r.movers: m.t = 0
	set_movers(r); r.open = r.seals.is_empty() and not r.boss
	for k in r.crumbles: r.crumbles[k].state = 0; r.crumbles[k].t = 0
	for c in r.crystals: c.t = 0
	for s in r.springs: s.t = 0
	for e in r.enemies: e.x = e.x0; e.y = e.y0; e.alive = true; e.dir = -1; e.t = 0; e.vy = 0.0
	for b in r.blocks: b.x = b.x0; b.y = b.y0; b.vy = 0.0; b.ry = 0.0
	for q in r.wplates: q.on = false
	for q in r.eyes: q.on = false
	for q in r.gates: q.solid = not q.inv
	for q in r.mirrors: q.r = q.r0
	for q in r.torches: q.on = q.on0
	r.boaz = {"m": 0, "x": 0.0, "y": 0.0, "t": 0}
	for i in r.grp.size(): r.grp[i] = false
	for q in r.shade: q.solid = is_lit(r, q.x, q.y) == q.lit
	cast_light(r)

# ---------- chão e paredes ----------
static func tile_at(r: Room, tx: int, ty: int) -> String:
	if tx >= 0 and ty >= 0 and tx < r.w and ty < r.h: return r.grid[ty][tx]
	var s := "L" if tx < 0 else ("R" if tx >= r.w else ("U" if ty < 0 else "D"))      # fora do mapa só se passa diante de uma porta
	var k := ty if tx < 0 or tx >= r.w else tx
	for d in r.doors: if d.s == s and k >= d.a and k <= d.b: return "."
	if s == "D" and k >= 0 and k < r.w and r.grid[r.h - 1][k] == ".": return "."                   # poço sem fundo
	return "#"

static func is_solid_tile(r: Room, tx: int, ty: int) -> bool:
	var c := tile_at(r, tx, ty)
	match c:
		".", "b": return false
		"#", "p": return true
		"g": return r.gates[r.gate_of[ty * r.w + tx]].solid
		"G": return not r.open
		"A": return r.tall[ty * r.w + tx] == 0 if r.solved else not r.tog
		"B": return r.tall[ty * r.w + tx] == 0 if r.solved else r.tog
		"Z": return r.tz <= 0 and not r.solved
		"H": return not r.locks[r.lock_of[Vector2i(tx, ty)]].open
		"C": return r.crumbles[Vector2i(tx, ty)].state != 2
		"1", "2": return r.shade[r.shade_of[ty * r.w + tx]].solid
	return false

static func overlap(ax, ay, aw, ah, bx, by, bw, bh) -> bool:
	return ax < bx + bw and ax + aw > bx and ay < by + bh and ay + ah > by

static func solid_tiles(r: Room, x: float, y: float, w: float, h: float, grip: bool) -> bool:
	var x0 := floori(x / T)
	var x1 := floori((x + w - 1) / T)
	var y0 := floori(y / T)
	var y1 := floori((y + h - 1) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if is_solid_tile(r, tx, ty) and not (grip and tile_at(r, tx, ty) == "p"): return true
	return false

static func solid_rect(r: Room, x: float, y: float, w: float, h: float, skip = null) -> bool:
	if solid_tiles(r, x, y, w, h, false): return true
	for b in r.blocks:
		if x < b.x + BLOCK and x + w > b.x and y < b.y + BLOCK and y + h > b.y and not is_same(b, skip): return true
	return false

# parede em que dá para se agarrar: tudo, menos o vidrado
static func grip_rect(r: Room, x: float, y: float, w: float, h: float) -> bool:
	if solid_tiles(r, x, y, w, h, true): return true
	for b in r.blocks:
		if x < b.x + BLOCK and x + w > b.x and y < b.y + BLOCK and y + h > b.y: return true
	return false

static func one_way_below(r: Room, x: float, y: float, w: float, h: float, block := false) -> bool:
	var by := y + h
	if not block:
		for m in r.movers: if by == m.py and x < m.px + m.w * T and x + w > m.px: return true
	if r.boaz.m == 2 and by == r.boaz.y - BOAZ_TOP and x < r.boaz.x + 8 and x + w > r.boaz.x - 8: return true
	if not block:
		for q in r.beams: if q.h and by == q.y0 * T + 2 and x < (q.x1 + 1) * T and x + w > q.x0 * T: return true
	if fmod(by, T) != 0: return false
	var ty := int(by / T)
	var x0 := floori(x / T)
	var x1 := floori((x + w - 1) / T)
	for tx in range(x0, x1 + 1):
		if tile_at(r, tx, ty) == "=": return true
	return false

# ---------- Dag ----------
static func make_player(r: Room, door := -1) -> Player:
	var p := Player.new()
	p.x = r.spawn.x; p.y = r.spawn.y
	if door >= 0 and door < r.doors.size():
		var d = r.doors[door]
		p.x = d.p.x * T + 1; p.y = (d.p.y + 1) * T - PH
		p.facing = 1 if d.s == "L" else (-1 if d.s == "R" else (1 if p.x + 3 >= (d.a + d.b + 1) * T / 2.0 else -1))
	return p

static func on_ground(r: Room, p: Player, hold_down: bool) -> bool:
	if p.vy < 0: return false
	if solid_rect(r, p.x, p.y + 1, p.w, p.h): return true
	if not hold_down and one_way_below(r, p.x, p.y, p.w, p.h): return true
	return false

static func move_x(r: Room, p: Player, amt: float) -> void:
	p.rx += amt
	var m := jsround(p.rx)
	p.rx -= m
	var s := signi(m)
	while m != 0:
		if not solid_rect(r, p.x + s, p.y, p.w, p.h):
			p.x += s; m -= s; continue
		var fixed := false
		if p.dash_t > 0 and p.dy == 0:
			for k in range(1, 4):
				if not solid_rect(r, p.x + s, p.y - k, p.w, p.h):
					p.y -= k; p.x += s; m -= s; fixed = true; break
		if fixed: continue
		p.vx = 0; p.rx = 0; break

static func move_y(r: Room, p: Player, amt: float, hold_down: bool, ev: Array) -> void:
	p.ry += amt
	var m := jsround(p.ry)
	p.ry -= m
	var s := signi(m)
	while m != 0:
		var blocked := solid_rect(r, p.x, p.y + s, p.w, p.h) or (s > 0 and not hold_down and one_way_below(r, p.x, p.y, p.w, p.h))
		if not blocked:
			p.y += s; m -= s; continue
		if s < 0:
			var fixed := false
			for k in range(1, 4):
				if fixed: break
				for d in [-1, 1]:
					if not solid_rect(r, p.x + d * k, p.y - 1, p.w, p.h) and not solid_rect(r, p.x + d * k, p.y, p.w, p.h):
						p.x += d * k; fixed = true; break
			if fixed: continue
			if p.dash_t > 0: p.dash_t = 0
		elif p.vy > 2.5 and p.dash_t <= 0:
			ev.append("land")
		p.vy = 0; p.ry = 0; break

# ---------- tijolo solto ----------
static func block_beside(r: Room, p: Player, dir: int):
	for b in r.blocks:
		if absf(b.y + BLOCK - p.y - p.h) <= 2 and (b.x == p.x + p.w if dir > 0 else b.x + BLOCK == p.x): return b
	return null

static func _hit_boaz(r: Room, x, y, w, h) -> bool:
	return r.boaz.m == 2 and overlap(x, y, w, h, r.boaz.x - 5, r.boaz.y - 18, 10, 18)

static func block_free(r: Room, b: Dictionary, dx: int, p: Player) -> bool:
	var nx: int = b.x + dx
	if nx < 2 * T or nx + BLOCK > (r.w - 2) * T or solid_rect(r, nx, b.y, BLOCK, BLOCK, b) or overlap(nx, b.y, BLOCK, BLOCK, p.x, p.y, p.w, p.h): return false
	if r.boaz.m == 2 and (_hit_boaz(r, nx, b.y, BLOCK, BLOCK) or (r.boaz.y == b.y and absf(r.boaz.x - b.x - 8) < 13)): return false
	for o in r.blocks: if o.y + BLOCK == b.y and o.x < b.x + BLOCK and o.x + BLOCK > b.x and not is_same(o, b): return false
	for e in r.enemies: if e.alive and e.kind != "floater" and overlap(nx, b.y, BLOCK, BLOCK, e.x, e.y, e.w, e.h): return false
	return true

# empurrar e puxar: Dag e o tijolo andam juntos, pixel a pixel
static func push_block(r: Room, p: Player, dir: int, hold) -> bool:
	var pull: bool = hold != null and dir == -p.facing
	var b = hold if pull else block_beside(r, p, dir)
	if b == null: return false
	p.vx = dir * (PULL if pull else PUSH); p.rx += p.vx
	var m := jsround(p.rx)
	p.rx -= m; p.push = -1 if pull else 1
	while m != 0:
		if pull:
			if solid_rect(r, p.x + dir, p.y, p.w, p.h, b): break
			p.x += dir
			if not block_free(r, b, dir, p): p.x -= dir; break
			b.x += dir
		else:
			if not block_free(r, b, dir, p): p.vx = 0; p.rx = 0; break
			b.x += dir
			if solid_rect(r, p.x + dir, p.y, p.w, p.h): break
			p.x += dir
		m -= dir
	return true

static func _held(r: Room, b: Dictionary, p: Player) -> bool:
	return solid_rect(r, b.x, b.y + 1, BLOCK, BLOCK, b) or one_way_below(r, b.x, b.y, BLOCK, BLOCK, true) or overlap(b.x, b.y + 1, BLOCK, BLOCK, p.x, p.y, p.w, p.h)

static func step_blocks(r: Room, p: Player, ev: Array) -> void:
	for b in r.blocks:
		if _held(r, b, p): b.vy = 0.0; continue
		b.vy = minf(MAX_FALL, b.vy + GRAV); b.ry += b.vy
		var m := jsround(b.ry)
		b.ry -= m
		while m > 0:
			b.y += 1
			if _held(r, b, p): ev.append("thud"); b.vy = 0.0; b.ry = 0.0; break
			m -= 1
		if b.y >= r.h * T:                                      # caiu para fora: volta ao lugar de origem
			b.y = r.h * T
			if not overlap(b.x0, b.y0, BLOCK, BLOCK, p.x, p.y, p.w, p.h): b.x = b.x0; b.y = b.y0; b.vy = 0.0; b.ry = 0.0; ev.append("blockback")

# ---------- interagir: espelho, tocha, Boaz ----------
static func near_piece(p: Player, q: Dictionary) -> bool:
	return overlap(p.x - REACH, p.y - REACH, p.w + 2 * REACH, p.h + 2 * REACH, q.x * T, q.y * T, T, T)

static func firm(r: Room, x: float, y: float) -> bool:
	return fmod(y, T) == 0 and tile_at(r, floori(x / T), int(y / T)) in ["#", "p", "="]

# alone: Boaz tem botão próprio (é assim no jogo). O robô usa um botão só para as duas coisas
static func do_use(r: Room, p: Player, ev: Array, alone := false) -> void:
	for q in r.mirrors: if not q.fix and near_piece(p, q): q.r = 1 - q.r; ev.append("mirror"); return
	for q in r.torches: if near_piece(p, q): q.on = not q.on; ev.append("torch"); return
	if not alone: do_boaz(r, p, ev)

static func do_boaz(r: Room, p: Player, ev: Array) -> void:
	if not r.has_boaz: return
	var z := r.boaz
	if z.m > 0: z.m = 0; ev.append("boaz:back"); return
	if not p.on_ground or p.dash_t > 0 or p.climbing: return
	if not firm(r, p.x + 3, p.y + p.h): ev.append("boaz:no"); return
	z.m = 1; z.t = BOAZ_T; z.x = p.x + 3; z.y = p.y + p.h; ev.append("boaz:come")

# ---------- luz ----------
static func _beam(r: Room, x0: int, y0: int, x1: int, y1: int, d: String) -> void:
	if x0 != x1 or y0 != y1: r.beams.append({"x0": mini(x0, x1), "x1": maxi(x0, x1), "y0": mini(y0, y1), "y1": maxi(y0, y1), "h": DX[d] != 0, "d": d})

static func cast_light(r: Room) -> void:
	if r.emit.is_empty(): return
	r.beams.clear()
	for q in r.eyes: q.lit = false
	for e in r.emit:
		if e.g >= 0 and not r.grp[e.g] and not r.solved: continue
		var x: int = e.x
		var y: int = e.y
		var d: String = e.d
		var sx := x
		var sy := y
		var ex := x
		var ey := y
		for n in 400:
			x += DX[d]; y += DY[d]
			if x < 0 or y < 0 or x >= r.w or y >= r.h or is_solid_tile(r, x, y): break
			var cx := x * T + 4
			var cy := y * T + 4
			var stop := _hit_boaz(r, cx, cy, 1, 1)
			for b in r.blocks: if cx >= b.x and cx < b.x + BLOCK and cy >= b.y and cy < b.y + BLOCK: stop = true
			if stop: break
			ex = x; ey = y
			var found := false
			for q in r.eyes: if q.x == x and q.y == y: q.lit = true; found = true; break
			if found: break
			for q in r.mirrors:
				if q.x == x and q.y == y: _beam(r, sx, sy, ex, ey, d); d = MIR1[d] if q.r == 1 else MIR0[d]; sx = x; sy = y; break
		_beam(r, sx, sy, ex, ey, d)

static func is_lit(r: Room, tx: int, ty: int) -> bool:
	for q in r.torches: if q.on and (q.x - tx) * (q.x - tx) + (q.y - ty) * (q.y - ty) <= q.r * q.r: return true
	return false

# ---------- um quadro de Dag ----------
# inp: {x:int, y:int, jump, dash, grab, use} e, no jogo, call (só no quadro do aperto)
static func step(r: Room, p: Player, inp: Dictionary, ev: Array) -> void:
	if p.dead or p.exited: return
	r.t += 1
	for m in r.movers:
		if m.g >= 0 and (r.grp[m.g] or r.solved): m.t += 1
		var ox: int = m.px
		var oy: int = m.py
		var n := mover_pos(m, mover_t(r, m))
		var mw: int = m.w * T
		var feet := p.y + p.h
		var riding: bool = p.x < ox + mw and p.x + p.w > ox and feet == oy and p.vy >= 0 and p.dash_t <= 0 and not p.climbing
		m.px = n.x; m.py = n.y
		if riding:
			var sx := signi(n.x - ox)
			for k in absi(n.x - ox):
				if not solid_rect(r, p.x + sx, p.y, p.w, p.h): p.x += sx
			var sy := signi(n.y - oy)
			for k in absi(n.y - oy):
				if not solid_rect(r, p.x, p.y + sy, p.w, p.h): p.y += sy
		elif p.vy >= 0 and n.y < oy and feet <= oy and feet > n.y and p.x < n.x + mw and p.x + p.w > n.x and not solid_rect(r, p.x, n.y - p.h, p.w, p.h):
			p.y = n.y - p.h
	var use_now: bool = inp.get("use", false)
	var jump_pressed: bool = inp.jump and not p.pj
	var dash_pressed: bool = inp.dash and not p.pd
	var use_pressed: bool = use_now and not p.pu
	p.pj = inp.jump; p.pd = inp.dash; p.pu = use_now; p.push = 0
	if jump_pressed: p.jump_buf = BUFFER
	elif p.jump_buf > 0: p.jump_buf -= 1
	var hold_down: bool = inp.y > 0
	var grounded := on_ground(r, p, hold_down)
	p.on_ground = grounded
	if p.refill_lock > 0: p.refill_lock -= 1
	if grounded:
		p.coyote = COYOTE; p.stamina = STAMINA
		if p.dash_t <= 0 and p.refill_lock <= 0 and p.dashes < p.max_dashes:
			p.dashes = p.max_dashes; ev.append("refill")
	elif p.coyote > 0: p.coyote -= 1
	if use_pressed: do_use(r, p, ev, inp.has("call"))
	if inp.get("call", false): do_boaz(r, p, ev)

	var wall_r1 := grip_rect(r, p.x + 1, p.y, p.w, p.h)
	var wall_l1 := grip_rect(r, p.x - 1, p.y, p.w, p.h)
	var wall_r2 := grip_rect(r, p.x + 2, p.y, p.w, p.h)
	var wall_l2 := grip_rect(r, p.x - 2, p.y, p.w, p.h)
	var hold = block_beside(r, p, p.facing) if not r.blocks.is_empty() and inp.grab and grounded and p.dash_t <= 0 else null

	if dash_pressed and p.dashes > 0:
		var dx: float = inp.x
		var dy: float = inp.y
		if dx == 0 and dy == 0: dx = p.facing
		if dx != 0 and dy != 0:
			dx *= SQRT1_2; dy *= SQRT1_2
		p.dashes -= 1; p.dash_t = DASH_TIME; p.dx = dx; p.dy = dy
		p.vx = dx * DASH_SPEED; p.vy = dy * DASH_SPEED
		p.climbing = false; p.wj_force = 0; p.refill_lock = 5
		if dx != 0: p.facing = jsign(dx)
		ev.append("dash")

	if p.dash_t > 0:
		p.dash_t -= 1
		p.vx = p.dx * DASH_SPEED; p.vy = p.dy * DASH_SPEED
		if p.jump_buf > 0 and p.coyote > 0 and p.dy >= 0:
			p.dash_t = 0; p.vy = JUMP_V; p.vx = (jsign(p.dx) if p.dx != 0 else 0) * 2.6; p.jump_buf = 0; p.coyote = 0; ev.append("jump")
		elif p.dash_t == 0:
			p.vx = p.dx * DASH_END
			if p.dy < 0: p.vy = DASH_UP_END * (0.8 if p.dx != 0 else 1.0)
			elif p.dy == 0: p.vy = 0
	else:
		var cdir := 0
		if inp.grab and p.stamina > 0 and p.vy >= -1.2:
			if wall_r1 and (p.facing == 1 or not wall_l1): cdir = 1
			elif wall_l1: cdir = -1
		if (cdir != 0 and not grounded) or (cdir != 0 and inp.y < 0):
			p.climbing = true; p.facing = cdir; p.vx = 0; p.wj_force = 0
			if inp.y < 0:
				if not solid_rect(r, p.x + cdir, p.y - 2, p.w, 3):
					p.vy = -2.4; p.climbing = false; p.wj_force = 7; p.wj_dir = cdir; ev.append("hop")
				else:
					p.vy = CLIMB_UP; p.stamina -= CLIMB_COST
			elif inp.y > 0: p.vy = CLIMB_DOWN
			else:
				p.vy = 0; p.stamina -= HOLD_COST
			if p.stamina <= 0:
				p.climbing = false; ev.append("tired")
		else:
			p.climbing = false

		if not p.climbing:
			var ix: int = inp.x
			if p.wj_force > 0:
				ix = p.wj_dir; p.wj_force -= 1
			var target := ix * RUN_MAX
			var acc := (ACC_G if ix != 0 else DEC_G) if grounded else (ACC_A if ix != 0 else DEC_A)
			if absf(p.vx) > RUN_MAX and jsign(p.vx) == ix: acc = 0.06
			if p.vx < target: p.vx = minf(target, p.vx + acc)
			elif p.vx > target: p.vx = maxf(target, p.vx - acc)
			if ix != 0 and hold == null: p.facing = ix
			var g := GRAV
			if not inp.jump and p.vy < 0: g *= SHORT_MULT
			elif inp.jump and absf(p.vy) < APEX: g *= 0.5
			var max_f := FAST_FALL if hold_down else MAX_FALL
			if not grounded and p.vy > 0 and ((inp.x > 0 and wall_r1) or (inp.x < 0 and wall_l1)): max_f = WALL_SLIDE
			p.vy += g
			if p.vy > max_f: p.vy = maxf(max_f, p.vy - 0.4)

	if p.jump_buf > 0 and p.dash_t <= 0:
		if p.coyote > 0:
			p.vy = JUMP_V; p.vx += inp.x * 0.3; p.jump_buf = 0; p.coyote = 0; p.climbing = false; ev.append("jump")
		elif wall_r2 or wall_l2:
			var away := -1 if (wall_r2 and (not wall_l2 or p.facing == 1)) else 1
			if p.climbing and inp.x != away and p.stamina > 0:
				p.vy = JUMP_V; p.stamina -= CJ_COST; p.climbing = false; ev.append("jump")
			else:
				p.vx = away * WJ_X; p.vy = WJ_Y; p.wj_force = WJ_FORCE; p.wj_dir = away; p.facing = away; p.climbing = false; ev.append("walljump")
			p.jump_buf = 0

	var push := 0.0
	if not p.climbing:
		var cx := p.x + 3
		var cy := p.y + 6
		var dashing := p.dash_t > 0
		for q in r.winds:
			if dashing and (q.get("up", 0) or absf(q.fx) < GALE): continue      # só o vendaval segura até o impulso
			if not wind_on(r, q) or cx < q.x * T or cx >= (q.x + q.w) * T or cy < q.y * T or cy >= (q.y + q.h) * T: continue
			if q.get("up", 0):
				if p.vy > UP_MAX: p.vy = maxf(UP_MAX, p.vy - UP_ACC)
			elif not sheltered(r, p, q): push += q.fx
		for q in r.beams:
			if not dashing and not q.h and cx >= q.x0 * T - 2 and cx < q.x0 * T + 10 and cy >= q.y0 * T and cy < (q.y1 + 1) * T and p.vy > UP_MAX: p.vy = maxf(UP_MAX, p.vy - UP_ACC)
	if not (not r.blocks.is_empty() and grounded and p.dash_t <= 0 and not p.climbing and inp.x != 0 and p.vy >= 0 and push_block(r, p, inp.x, hold)): move_x(r, p, p.vx + push)
	move_y(r, p, p.vy, hold_down, ev)

	hazards(r, p, ev)
	if p.dead: return
	var s := ""
	if p.x > r.w * T - 2: s = "R"
	elif p.x + p.w < 2: s = "L"
	elif p.y + p.h < 2: s = "U"
	elif p.y > r.h * T - 4: s = "D"
	if s != "":
		var k := floori((p.y + p.h / 2.0 if s == "L" or s == "R" else p.x + 3) / T)
		for i in r.doors.size():
			var d = r.doors[i]
			if d.s == s and k >= d.a - 1 and k <= d.b + 1 and p.door < 0: p.exited = true; p.door = i
		if not p.exited and s == "D" and p.y > r.h * T + 4: p.dead = true; ev.append("die")

# vento ligado a um grupo: sopra com peso (inv: sopra sem peso, e se cala quando a sala está resolvida)
static func wind_on(r: Room, q: Dictionary) -> bool:
	if not q.has("g"): return true
	var inv: bool = int(q.get("inv", 0)) == 1
	return not inv if r.solved else r.grp[int(q.g)] != inv

# abrigo: 6 blocos atrás de Boaz parado, ou de um tijolo da mesma altura, o vento deitado não empurra
static func sheltered(r: Room, p: Player, q: Dictionary) -> bool:
	var z := r.boaz
	var s := signf(q.fx)
	var c := p.x + 3
	if z.m == 2 and absf(p.y + p.h - z.y) <= 24 and (c - z.x) * s >= -4 and (c - z.x) * s < 6 * T: return true
	for b in r.blocks: if p.y + p.h > b.y + 2 and p.y < b.y + b.h and (c - b.x - 8) * s >= 4 and (c - b.x - 8) * s < 8 + 6 * T: return true
	return false

static func hazards(r: Room, p: Player, ev: Array) -> void:
	var x0 := floori(p.x / T)
	var x1 := floori((p.x + p.w - 1) / T)
	var y0 := floori(p.y / T)
	var y1 := floori((p.y + p.h - 1) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if ty < 0 or ty >= r.h or tx < 0 or tx >= r.w: continue
			var c: String = r.grid[ty][tx]
			var px := tx * T
			var py := ty * T
			var b := []
			var ok := false
			if c == "^": b = [px, py + 5, 8, 3]; ok = p.vy >= 0
			elif c == "v": b = [px, py, 8, 3]; ok = p.vy <= 0
			elif c == "<": b = [px + 5, py, 3, 8]; ok = p.vx >= 0
			elif c == ">": b = [px, py, 3, 8]; ok = p.vx <= 0
			if b.size() > 0 and ok and overlap(p.x, p.y, p.w, p.h, b[0], b[1], b[2], b[3]):
				p.dead = true; ev.append("die"); return

# ---------- um quadro das peças ----------
static func step_objects(r: Room, p: Player, ev: Array, with_enemies: bool) -> void:
	for s in r.springs:
		if s.t > 0: s.t -= 1
		if p.vy >= 0 and overlap(p.x, p.y, p.w, p.h, s.x, s.y, s.w, s.h):
			p.vy = SPRING; p.dash_t = 0; p.dashes = p.max_dashes; p.stamina = STAMINA; p.coyote = 0; p.climbing = false; p.wj_force = 0; p.ry = 0
			s.t = 10; ev.append("spring")
	for c in r.crystals:
		if c.t > 0:
			c.t -= 1; continue
		if p.dashes < p.max_dashes and overlap(p.x, p.y, p.w, p.h, c.x, c.y, c.w, c.h):
			p.dashes = p.max_dashes; p.stamina = STAMINA; c.t = CRYSTAL_RESPAWN; ev.append("crystal")
	for q in r.gain:
		if not q.got and overlap(p.x, p.y, p.w, p.h, q.x, q.y, q.w, q.h): q.got = true; p.max_dashes = 1; p.dashes = 1; ev.append("gain")
	for k in r.crumbles:
		var cr = r.crumbles[k]
		var bx: int = cr.tx * T
		var by: int = cr.ty * T
		if cr.state == 0:
			if overlap(p.x, p.y + p.h, p.w, 1, bx, by, T, T) or (p.climbing and overlap(p.x - 1, p.y, p.w + 2, p.h, bx, by, T, T)):
				cr.state = 1; cr.t = CRUMBLE_SHAKE; ev.append("crumble")
		elif cr.state == 1:
			cr.t -= 1
			if cr.t <= 0:
				cr.state = 2; cr.t = CRUMBLE_GONE
		elif cr.state == 2:
			cr.t -= 1
			if cr.t <= 0:
				if not overlap(p.x, p.y, p.w, p.h, bx, by, T, T): cr.state = 0
				else: cr.t = 1
	if not r.open:
		var all := true
		for i in r.seals.size():
			var q = r.seals[i]
			var o := overlap(p.x, p.y, p.w, p.h, q.x, q.y, q.w, q.h)
			if o and not q.lit and not q.get("in", false):
				if r.order == null or int(r.order[r.prog]) == i:
					q.lit = true; r.prog += 1; ev.append("seal")
				else:
					for z in r.seals: z.lit = false
					r.prog = 0; ev.append("wrong")
			q["in"] = o
		for q in r.seals: if not q.lit: all = false
		if all and not r.boss:
			r.open = true; ev.append("gate")
	for k in r.keyo:
		if not k.got and overlap(p.x, p.y, p.w, p.h, k.x, k.y, k.w, k.h):
			k.got = true; r.keys += 1; ev.append("key")
	if r.keys > 0:
		for d in r.locks:
			if not d.open and overlap(p.x - 2, p.y - 2, p.w + 4, p.h + 4, d.x * T, d.y * T, (d.x2 - d.x + 1) * T, (d.y2 - d.y + 1) * T):
				d.open = true; r.keys -= 1; ev.append("door")
				if r.keys <= 0: break
	for b in r.bells:
		if b.cd > 0:
			b.cd -= 1; continue
		if p.dash_t > 0 and overlap(p.x, p.y, p.w, p.h, b.x, b.y, b.w, b.h):
			b.cd = 24; r.tp = not r.tp; p.dashes = p.max_dashes; p.stamina = STAMINA; ev.append("bell")
	if r.beat > 0 and not r.solved and not (r.beatg >= 0 and r.grp[r.beatg]):
		r.bt += 1
		if r.bt >= r.beat: r.bt = 0; r.tp = true
	if r.tp and not body_in_tiles(r, p, "A" if r.tog else "B"):
		r.tp = false; r.tog = not r.tog; ev.append("beat" if r.beat > 0 else "swap")
	if r.tz > 0:
		r.tz -= 1
		if r.tz == 0:
			if in_tiles(r, p.x, p.y, p.w, p.h, "Z"): r.tz = 1
			else: ev.append("shut")
	for q in r.plates:
		if q.t > 0: q.t -= 1
		if p.vy >= 0 and overlap(p.x, p.y, p.w, p.h, q.x, q.y, q.w, q.h):
			if q.t == 0: ev.append("plate")
			q.t = 6; r.tz = r.tzmax
	for q in r.rotors:
		for i in int(q.n):
			var b := rotor_pos(q, i, r.t)
			if not p.dead and overlap(p.x, p.y, p.w, p.h, b.x - 3, b.y - 3, 7, 7):
				p.dead = true; ev.append("die")
	for w in r.words:
		if not w.got and overlap(p.x, p.y, p.w, p.h, w.x, w.y, w.w, w.h):
			w.got = true; ev.append("word:" + w.id)
	if with_enemies: step_enemies(r, p, ev)
	step_pieces(r, p, ev)

# tijolos, Boaz, pesos, luz, grades: o que muda o caminho
static func step_pieces(r: Room, p: Player, ev: Array) -> void:
	if not r.blocks.is_empty(): step_blocks(r, p, ev)
	var z := r.boaz
	if z.m == 1:
		z.t -= 1
		if z.t <= 0: z.m = 2; ev.append("boaz:hold")
	if z.m == 2 and not firm(r, z.x, z.y): z.m = 0; ev.append("boaz:back")
	if r.echo > 0:                                             # o eco repete, com atraso, os pesos de Dag
		var mask := 0
		for i in r.wplates.size():
			var q = r.wplates[i]
			if p.vy >= 0 and overlap(p.x, p.y, p.w, p.h, q.x, q.y, q.w, q.h): mask |= 1 << i
		if r.hist.is_empty() or r.hist[-1][1] != mask: r.hist.append([r.t, mask])
		while r.hist.size() > 1 and r.hist[1][0] <= r.t - r.echo: r.hist.pop_front()
		r.em = r.hist[0][1] if r.hist[0][0] <= r.t - r.echo else 0
	for i in r.wplates.size():
		var q = r.wplates[i]
		var on: bool = (p.vy >= 0 and not p.dead and overlap(p.x, p.y, p.w, p.h, q.x, q.y, q.w, q.h)) or _hit_boaz(r, q.x, q.y, q.w, q.h) or (r.em >> i) & 1 == 1
		if not on: for b in r.blocks: if overlap(b.x, b.y, BLOCK, BLOCK, q.x, q.y, q.w, q.h): on = true; break
		if not on: for e in r.enemies: if e.alive and e.kind != "floater" and overlap(e.x, e.y, e.w, e.h, q.x, q.y, q.w, q.h): on = true; break
		if on != q.on: q.on = on; ev.append("press" if on else "release")
	if not r.torches.is_empty():
		for q in r.shade:
			var want: bool = is_lit(r, q.x, q.y) == q.lit
			if want != q.solid and not (want and body_in(r, p, q.x * T, q.y * T, T, T)): q.solid = want
	cast_light(r)
	for q in r.eyes: if q.lit != q.on: q.on = q.lit; ev.append("eye" if q.on else "eyeoff")
	if r.wplates.is_empty() and r.eyes.is_empty(): return
	for g in r.grp.size():
		var n := 0
		var on := 0
		for q in r.wplates: if q.g == g: n += 1; on += 1 if q.on else 0
		for q in r.eyes: if q.g == g: n += 1; on += 1 if q.on else 0
		r.grp[g] = n > 0 and on == n
	for q in r.gates:
		var want: bool = q.s if r.solved else (r.grp[q.g] if q.inv else not r.grp[q.g])
		if want == q.solid or (want and body_in(r, p, q.x * T, q.y * T, q.w * T, q.h * T)): continue
		q.solid = want; ev.append("gshut" if want else "gopen")

static func body_in(r: Room, p: Player, x, y, w, h) -> bool:
	if overlap(p.x, p.y, p.w, p.h, x, y, w, h) or (r.boaz.m > 0 and overlap(x, y, w, h, r.boaz.x - 5, r.boaz.y - 18, 10, 18)): return true      # a grade já espera por Boaz enquanto ele vem
	for b in r.blocks: if overlap(b.x, b.y, BLOCK, BLOCK, x, y, w, h): return true
	for e in r.enemies: if e.alive and e.kind != "floater" and overlap(e.x, e.y, e.w, e.h, x, y, w, h): return true
	return false

static func in_tiles(r: Room, x: float, y: float, w: float, h: float, ch: String) -> bool:
	for ty in range(floori(y / T), floori((y + h - 1) / T) + 1):
		for tx in range(floori(x / T), floori((x + w - 1) / T) + 1):
			if tile_at(r, tx, ty) == ch: return true
	return false

static func body_in_tiles(r: Room, p: Player, ch: String) -> bool:
	if in_tiles(r, p.x, p.y, p.w, p.h, ch) or (r.boaz.m == 2 and in_tiles(r, r.boaz.x - 5, r.boaz.y - 18, 10, 18, ch)): return true
	for b in r.blocks: if in_tiles(r, b.x, b.y, BLOCK, BLOCK, ch): return true
	return false

static func _wall(r: Room, x: float, y: float, w: float, h: float) -> bool:
	return solid_rect(r, x, y, w, h) or _hit_boaz(r, x, y, w, h)

static func step_enemies(r: Room, p: Player, ev: Array) -> void:
	for e in r.enemies:
		if not e.alive:                                        # outro peregrino chega ao mesmo lugar, tempos depois
			if e.kind == "pilgrim":
				e.t += 1
				if e.t >= 0 and not (absf(p.x - e.x0) < 24 and absf(p.y - e.y0) < 24): e.x = e.x0; e.y = e.y0; e.vy = 0.0; e.t = 0; e.alive = true; ev.append("pilgrim")
			continue
		e.t += 1
		if e.kind == "walker":
			var nx: float = e.x + e.dir * 0.5
			var ahead: float = nx + e.w if e.dir > 0 else nx - 1
			var flr := is_solid_tile(r, floori(ahead / T), floori((e.y + e.h + 2) / T))
			if _wall(r, ahead, e.y + 3, 1, 1) or not flr: e.dir *= -1
			else: e.x = nx
		elif e.kind == "pilgrim":                              # anda para a luz da lanterna; para na beirada; cai se o chão some
			var feet: float = e.y + e.h
			if not solid_rect(r, e.x, e.y + 1, e.w, e.h) and not one_way_below(r, e.x, e.y, e.w, e.h, true):
				e.vy = minf(MAX_FALL, e.vy + GRAV)
				var m := int(floor(e.vy + (0.5 if e.t % 2 == 1 else 0.0)))
				while m > 0:
					e.y += 1
					if solid_rect(r, e.x, e.y + 1, e.w, e.h) or one_way_below(r, e.x, e.y, e.w, e.h, true): e.vy = 0.0; break
					m -= 1
				if e.y > r.h * T: e.alive = false; e.t = -PILGRIM_BACK
			else:
				e.vy = 0.0
				var dx: float = p.x - e.x
				if absf(dx) > 1 and absf(dx) < LIGHT and absf(p.y + p.h - feet) < 40:
					e.dir = jsign(dx)
					var nx: float = e.x + e.dir * PILGRIM
					var ahead: float = nx + e.w - 0.5 if e.dir > 0 else nx
					var tx := floori(ahead / T)
					var flr: bool = is_solid_tile(r, tx, floori(feet / T)) or (fmod(feet, T) == 0 and tile_at(r, tx, int(feet / T)) == "=")
					if not flr: for b in r.blocks: if b.y == feet and ahead >= b.x and ahead < b.x + BLOCK: flr = true
					if flr and not _wall(r, floor(nx), e.y, e.w + (1 if fmod(nx, 1.0) != 0 else 0), e.h): e.x = nx
		else:
			var ddx: float = (p.x + 3) - (e.x + 3)
			var ddy: float = (p.y + 4) - (e.y + 3)
			var d := sqrt(ddx * ddx + ddy * ddy)
			if d == 0: d = 1
			var sp := 0.42 if d < 120 else 0.15
			e.x += ddx / d * sp
			e.y += ddy / d * sp + sin(e.t / 15.0) * 0.2
		if overlap(p.x, p.y, p.w, p.h, e.x, e.y, e.w, e.h):
			if p.dash_t > 0:
				e.alive = false; e.t = -PILGRIM_BACK; p.dashes = p.max_dashes; p.dash_t = 0; p.vy = -2.6; p.stamina = STAMINA; ev.append("free:" + str(e.x) + "," + str(e.y))
			elif not p.dead:
				p.dead = true; ev.append("die")

# retrato do quadro em números inteiros, para comparar com tools/phys.js
static func sig(r: Room, p: Player) -> Array:
	var a := [int(p.x), int(p.y), jsround(p.vx * 100), jsround(p.vy * 100), p.dashes, 1 if r.tog else 0, r.boaz.m, int(r.boaz.x), int(r.boaz.y), r.em, r.beams.size()]
	for b in r.blocks: a.append_array([int(b.x), int(b.y)])
	for q in r.gates: a.append(1 if q.solid else 0)
	for q in r.grp: a.append(1 if q else 0)
	for q in r.shade: a.append(1 if q.solid else 0)
	for e in r.enemies: if e.kind != "floater": a.append_array([int(e.x * 4), int(e.y * 2), 1 if e.alive else 0])
	for m in r.movers: a.append_array([m.px, m.py])
	return a
