extends SceneTree
# Robô de QA: joga contra Sem simulando futuros possíveis e prova que o chefe é vencível.
# godot --headless -s tools/boss_bot.gd -- [semente]
const GOLPES := ["risco", "queda", "preces", "anel", "chuva", "portas", "raio"]
const ACT := [[0,0,0,0],[1,0,0,0],[-1,0,0,0],[0,0,1,0],[1,0,1,0],[-1,0,1,0],[1,0,0,1],[-1,0,0,1],[0,-1,0,1],[1,-1,0,1],[-1,-1,0,1],[1,1,0,1],[-1,1,0,1],[0,1,0,0]]
func inp(a: Array, f: int) -> Dictionary:
	return {"x": a[0], "y": a[1], "jump": a[2] == 1, "dash": a[3] == 1 and f < 3, "grab": false}
func copy_p(p):
	var q = Phys.Player.new()
	for k in ["x","y","rx","ry","vx","vy","facing","dashes","max_dashes","dash_t","dx","dy","refill_lock","coyote","jump_buf","wj_force","wj_dir","stamina","climbing","on_ground","pj","pd","dead","exited"]: q.set(k, p.get(k))
	return q
func goal(b, p) -> float:
	var d: float = (Vector2(p.x + 3, p.y + 5) - b.heart()).length()
	if b.mode == "aberto": return d
	return absf(d - 80.0) * 0.3 + absf(p.x - 157) * 0.08      # nem em cima dele, nem encurralado
func _init():
	var seed_ := 7
	for a in OS.get_cmdline_user_args(): seed_ = int(a)
	var def = null
	for f in JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json")): for r in f.rooms: if r.get("boss", false): def = r
	var room = Phys.make_room(def); Phys.reset_room(room)
	var p = Phys.make_player(room); var b = Boss.new(); b.seed_ = seed_; b.restart()
	var rng := RandomNumberGenerator.new(); rng.seed = seed_
	var over := 0; var deaths := 0; var n := 0; var log: Array = []; var phase_log := []
	while b.mode != "dead" and n < 6500 and deaths < 12:
		var best := -1e9; var ba: Array = ACT[0]; var bh := 12
		for a in ACT:
			if a[3] == 1 and (p.dashes == 0 or p.pd): continue
			for hold in ([8, 24] if n % 8 == 0 else [12]):
				var q = copy_p(p); var c = b.clone(); var en = room.enemies; room.enemies = en.duplicate(true)
				var t0 = room.t; var s := 0.0; var h0: int = c.hits; var m0: int = c.phase
				for f in 36:
					var ev := []
					Phys.step(room, q, inp(a if f < hold else ACT[0], f), ev); Phys.step_objects(room, q, ev, true); c.step(room, q, ev)
					if q.dead: s -= 1000 - f * 8; break
					if c.mode == "dead" or "boss:hit" in ev: s += 500 - f; break
				room.enemies = en; room.t = t0
				s -= goal(c, q) * 0.5 + (0.0 if q.dashes > 0 else 6.0)
				s += rng.randf() * 14.0
				if s > best: best = s; ba = a; bh = hold
				if a[3] == 1: break
		if n % 600 == 0: print(seed_, " n=", n, " fase=", b.phase, " vida=", b.hits, " mortes=", deaths, " ms=", Time.get_ticks_msec())
		for f in 4:
			var ev := []; n += 1
			var i = inp(ba, f); log.append([i.x, i.y, int(i.jump), int(i.dash), 0])
			Phys.step(room, p, i, ev); Phys.step_objects(room, p, ev, true); var before: int = b.left(); b.step(room, p, ev)
			if ev.any(func(e): return e.begins_with("boss:") and e.substr(5) in GOLPES) and before > 0: over += 1; print("SOBREPOSTO: ", ev, " com ", before, " quadros do golpe anterior")
			for e in ev: if e in ["boss:hit", "boss:phase", "boss:dead"]: phase_log.append(e + "@" + str(n))
			if p.dead:
				deaths += 1; phase_log.append("MORTE f%d %s@%d" % [b.phase, b.mode, n])
				room.enemies = []; p = Phys.make_player(room); b.restart(); break
	print("golpes sobrepostos=", over)
	print("CHEFE semente=", seed_, " vencido=", b.mode == "dead", " mortes=", deaths, " quadros=", n, " ", phase_log)
	if b.mode == "dead" and deaths == 0:
		var f = FileAccess.open("res://tools/boss_solution.json", FileAccess.WRITE); f.store_string(JSON.stringify({"seed": seed_, "inputs": log}))
	quit()
