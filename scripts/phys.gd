# BABEL — física da Dag. Porte fiel de physics.js (validado pelo solver de QA).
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
const SQRT1_2 := 0.7071067811865476

class Room:
	var id: String
	var grid: Array = []   # Array de Arrays de String (1 caractere)
	var exit: String
	var dark := false
	var final := false
	var back := false        # dá para sair pela esquerda e voltar à sala anterior
	var spawn := Vector2i(16, 16)
	var crumbles := {}
	var springs: Array = []
	var crystals: Array = []
	var words: Array = []
	var enemies: Array = []
	var npcs: Array = []
	var lamps: Array = []
	var w := 40
	var h := 23
	var t := 0
	var open := true
	var seals: Array = []
	var winds: Array = []
	var movers: Array = []
	var boss := false
	var order = null
	var prog := 0
	var tog := false
	var tp := false
	var tz := 0
	var tzmax := 180
	var keys := 0
	var bells: Array = []
	var keyo: Array = []
	var doors: Array = []
	var door_of := {}
	var plates: Array = []
	var rotors: Array = []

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
	var dead := false
	var exited := false
	var went_back := false
	var w := PW
	var h := PH

static func jsround(v: float) -> int:
	return int(floor(v + 0.5))

static func jsign(v: float) -> int:
	return 1 if v > 0 else (-1 if v < 0 else 0)

static func make_room(def: Dictionary) -> Room:
	var r := Room.new()
	r.id = def.id
	r.exit = def.exit
	r.dark = def.get("dark", false)
	r.final = def.get("final", false)
	r.back = def.get("back", false)
	for line in def.map:
		var row := []
		for c in line: row.append(c)
		r.grid.append(row)
	r.w = r.grid[0].size(); r.h = r.grid.size()
	r.boss = def.get("boss", false)
	r.order = def.get("order"); r.tzmax = int(def.get("tz", 180)); r.rotors = def.get("rotors", [])
	r.winds = def.get("winds", [])
	for m in def.get("movers", []):
		r.movers.append({"x": m.x, "y": m.y, "w": int(m.w), "dx": m.get("dx", 0), "dy": m.get("dy", 0), "p": int(m.p), "o": int(m.get("o", 0)), "px": int(m.x) * T, "py": int(m.y) * T})
	for ty in r.h:
		for tx in r.w:
			var c: String = r.grid[ty][tx]
			var px := tx * T
			var py := ty * T
			match c:
				"P":
					r.spawn = Vector2i(px + 1, py + T - PH); r.grid[ty][tx] = "."
				"C":
					r.crumbles[str(tx) + "," + str(ty)] = {"tx": tx, "ty": ty, "state": 0, "t": 0}
				"S":
					r.springs.append({"x": px, "y": py + 4, "w": 8, "h": 4, "t": 0}); r.grid[ty][tx] = "."
				"D":
					r.crystals.append({"x": px + 1, "y": py + 1, "w": 6, "h": 6, "t": 0}); r.grid[ty][tx] = "."
				"*":
					r.words.append({"x": px + 1, "y": py + 1, "w": 6, "h": 6, "id": r.id + ":" + str(tx) + "," + str(ty), "got": false, "info": []}); r.grid[ty][tx] = "."
				"E":
					r.enemies.append({"kind": "walker", "x0": px + 1.0, "y0": py + 1.0, "x": px + 1.0, "y": py + 1.0, "w": 6, "h": 7, "dir": -1, "alive": true, "t": 0}); r.grid[ty][tx] = "."
				"F":
					r.enemies.append({"kind": "floater", "x0": px + 1.0, "y0": py + 1.0, "x": px + 1.0, "y": py + 1.0, "w": 6, "h": 6, "dir": 1, "alive": true, "t": 0}); r.grid[ty][tx] = "."
				"N":
					r.npcs.append({"x": px, "y": py}); r.grid[ty][tx] = "."
				"K":
					r.seals.append({"x": px - 2, "y": py - 2, "w": 12, "h": 12, "lit": false}); r.open = false; r.grid[ty][tx] = "."
				"T":
					r.bells.append({"x": px - 1, "y": py - 1, "w": 10, "h": 10, "cd": 0}); r.grid[ty][tx] = "."
				"k":
					r.keyo.append({"x": px, "y": py, "w": 8, "h": 8, "got": false}); r.grid[ty][tx] = "."
				"Q":
					r.plates.append({"x": px - 2, "y": py + 5, "w": 12, "h": 3, "t": 0}); r.grid[ty][tx] = "."
				"H":
					if not r.door_of.has(Vector2i(tx, ty)):
						var d := {"open": false, "x": tx, "y": ty, "x2": tx, "y2": ty}
						var st: Array = [Vector2i(tx, ty)]
						r.door_of[Vector2i(tx, ty)] = r.doors.size()
						while not st.is_empty():
							var q: Vector2i = st.pop_back()
							d.x = mini(d.x, q.x); d.y = mini(d.y, q.y); d.x2 = maxi(d.x2, q.x); d.y2 = maxi(d.y2, q.y)
							for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
								var k: Vector2i = q + o
								if k.x >= 0 and k.y >= 0 and k.x < r.w and k.y < r.h and r.grid[k.y][k.x] == "H" and not r.door_of.has(k):
									r.door_of[k] = r.doors.size(); st.append(k)
						r.doors.append(d)
				"o":
					r.lamps.append({"x": px + 4, "y": py + 4, "lit": false, "torch": true}); r.grid[ty][tx] = "."
				"L":
					r.lamps.append({"x": px + 4, "y": py + 4, "lit": false}); r.grid[ty][tx] = "."
	return r

static func mover_pos(m: Dictionary, t: int) -> Vector2i:
	var ph: float = float((t + int(m.o)) % int(m.p)) / float(m.p)
	var k: float = 0.5 - 0.5 * cos(ph * 2 * PI)
	return Vector2i(jsround((m.x + m.dx * k) * T), jsround((m.y + m.dy * k) * T))

static func set_movers(r: Room) -> void:
	for m in r.movers:
		var q := mover_pos(m, r.t)
		m.px = q.x; m.py = q.y

static func rotor_pos(q: Dictionary, i: int, t: int) -> Vector2i:
	var a: float = ((t * q.get("d", 1) / float(q.p)) + i / float(q.n)) * 2 * PI
	return Vector2i(jsround(q.x * T + 4 + cos(a) * q.r * T), jsround(q.y * T + 4 + sin(a) * q.r * T))

static func save_prog(r: Room) -> Dictionary:
	return {"s": r.seals.map(func(q): return q.lit), "g": r.prog, "o": r.open, "k": r.keyo.map(func(q): return q.got), "n": r.keys, "d": r.doors.map(func(q): return q.open), "tog": r.tog}

static func load_prog(r: Room, v: Dictionary) -> void:
	for i in r.seals.size(): r.seals[i].lit = v.s[i]
	for i in r.keyo.size(): r.keyo[i].got = v.k[i]
	for i in r.doors.size(): r.doors[i].open = v.d[i]
	r.prog = v.g; r.open = v.o; r.keys = v.n; r.tog = v.tog

static func in_tiles(r: Room, p: Player, ch: String) -> bool:
	for ty in range(floori(p.y / T), floori((p.y + p.h - 1) / T) + 1):
		for tx in range(floori(p.x / T), floori((p.x + p.w - 1) / T) + 1):
			if tile_at(r, tx, ty) == ch: return true
	return false

static func reset_room(r: Room) -> void:
	r.prog = 0; r.tog = false; r.tp = false; r.tz = 0; r.keys = 0
	for b in r.bells: b.cd = 0
	for k in r.keyo: k.got = false
	for d in r.doors: d.open = false
	for q in r.plates: q.t = 0
	for q in r.seals: q["in"] = false
	r.t = 0; set_movers(r); r.open = r.seals.is_empty() and not r.boss
	for s in r.seals: s.lit = false
	for k in r.crumbles: r.crumbles[k].state = 0; r.crumbles[k].t = 0
	for c in r.crystals: c.t = 0
	for s in r.springs: s.t = 0
	for e in r.enemies:
		e.x = e.x0; e.y = e.y0; e.alive = true; e.dir = -1; e.t = 0

static func tile_at(r: Room, tx: int, ty: int) -> String:
	if ty < 0:
		if r.exit != "up": return "#"
		ty = 0
	if ty >= r.h: return "."
	if tx < 0:
		if r.exit != "left" and not r.back: return "#"
		tx = 0
	if tx >= r.w:
		if r.exit != "right": return "#"
		tx = r.w - 1
	return r.grid[ty][tx]

static func is_solid_tile(r: Room, tx: int, ty: int) -> bool:
	var c := tile_at(r, tx, ty)
	if c == "#": return true
	if c == "G": return not r.open
	if c == "A": return not r.tog
	if c == "B": return r.tog
	if c == "Z": return r.tz <= 0
	if c == "H": return not r.doors[r.door_of[Vector2i(clampi(tx, 0, r.w - 1), clampi(ty, 0, r.h - 1))]].open
	if c == "C":
		var k := str(clampi(tx, 0, r.w - 1)) + "," + str(clampi(ty, 0, r.h - 1))
		return not r.crumbles.has(k) or r.crumbles[k].state != 2
	return false

static func solid_rect(r: Room, x: float, y: float, w: float, h: float) -> bool:
	var x0 := floori(x / T)
	var x1 := floori((x + w - 1) / T)
	var y0 := floori(y / T)
	var y1 := floori((y + h - 1) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if is_solid_tile(r, tx, ty): return true
	return false

static func one_way_below(r: Room, x: float, y: float, w: float, h: float) -> bool:
	var by := y + h
	for m in r.movers:
		if by == m.py and x < m.px + m.w * T and x + w > m.px: return true
	if fmod(by, T) != 0: return false
	var ty := int(by / T)
	var x0 := floori(x / T)
	var x1 := floori((x + w - 1) / T)
	for tx in range(x0, x1 + 1):
		if tile_at(r, tx, ty) == "=": return true
	return false

static func make_player(r: Room) -> Player:
	var p := Player.new()
	p.x = r.spawn.x; p.y = r.spawn.y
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
	var s := jsign(m)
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
	var s := jsign(m)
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

# inp: {x:int, y:int, jump:bool, dash:bool, grab:bool}
static func step(r: Room, p: Player, inp: Dictionary, ev: Array) -> void:
	if p.dead or p.exited: return
	r.t += 1
	for m in r.movers:
		var ox: int = m.px
		var oy: int = m.py
		var n := mover_pos(m, r.t)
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
	var jump_pressed: bool = inp.jump and not p.pj
	var dash_pressed: bool = inp.dash and not p.pd
	p.pj = inp.jump; p.pd = inp.dash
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

	var wall_r1 := solid_rect(r, p.x + 1, p.y, p.w, p.h)
	var wall_l1 := solid_rect(r, p.x - 1, p.y, p.w, p.h)
	var wall_r2 := solid_rect(r, p.x + 2, p.y, p.w, p.h)
	var wall_l2 := solid_rect(r, p.x - 2, p.y, p.w, p.h)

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
			if ix != 0: p.facing = ix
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
	if p.dash_t <= 0 and not p.climbing:
		for q in r.winds:
			if p.x + 3 < q.x * T or p.x + 3 >= (q.x + q.w) * T or p.y + 6 < q.y * T or p.y + 6 >= (q.y + q.h) * T: continue
			if q.get("up", 0):
				if p.vy > UP_MAX: p.vy = maxf(UP_MAX, p.vy - UP_ACC)
			else: push += q.fx
	move_x(r, p, p.vx + push)
	move_y(r, p, p.vy, hold_down, ev)

	hazards(r, p, ev)
	if p.y > r.h * T + 4:
		p.dead = true; ev.append("die")
	if r.exit == "right" and p.x > r.w * T - 2: p.exited = true
	if r.exit == "left" and p.x + p.w < 2: p.exited = true
	if r.back and p.x + p.w < 2: p.exited = true; p.went_back = true
	if r.exit == "up" and p.y + p.h < 2: p.exited = true

static func overlap(ax, ay, aw, ah, bx, by, bw, bh) -> bool:
	return ax < bx + bw and ax + aw > bx and ay < by + bh and ay + ah > by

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
		for d in r.doors:
			if not d.open and overlap(p.x - 2, p.y - 2, p.w + 4, p.h + 4, d.x * T, d.y * T, (d.x2 - d.x + 1) * T, (d.y2 - d.y + 1) * T):
				d.open = true; r.keys -= 1; ev.append("door")
				if r.keys <= 0: break
	for b in r.bells:
		if b.cd > 0:
			b.cd -= 1; continue
		if p.dash_t > 0 and overlap(p.x, p.y, p.w, p.h, b.x, b.y, b.w, b.h):
			b.cd = 24; r.tp = not r.tp; p.dashes = p.max_dashes; p.stamina = STAMINA; ev.append("bell")
	if r.tp and not in_tiles(r, p, "A" if r.tog else "B"):
		r.tp = false; r.tog = not r.tog; ev.append("swap")
	if r.tz > 0:
		r.tz -= 1
		if r.tz == 0:
			if in_tiles(r, p, "Z"): r.tz = 1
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

static func step_enemies(r: Room, p: Player, ev: Array) -> void:
	for e in r.enemies:
		if not e.alive: continue
		e.t += 1
		if e.kind == "walker":
			var nx: float = e.x + e.dir * 0.5
			var ahead: float = nx + e.w if e.dir > 0 else nx - 1
			var wall := is_solid_tile(r, floori(ahead / T), floori((e.y + 3) / T))
			var flr := is_solid_tile(r, floori(ahead / T), floori((e.y + e.h + 2) / T))
			if wall or not flr: e.dir *= -1
			else: e.x = nx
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
				e.alive = false; p.dashes = p.max_dashes; p.dash_t = 0; p.vy = -2.6; p.stamina = STAMINA; ev.append("free:" + str(e.x) + "," + str(e.y))
			elif not p.dead:
				p.dead = true; ev.append("die")
