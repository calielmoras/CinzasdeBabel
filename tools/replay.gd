extends SceneTree
# Refaz na física do jogo o que tools/paridade.js gravou e compara: quadro a quadro nas salas de prova, no fim nas salas da torre.
func _init():
	var a := OS.get_cmdline_user_args()
	var cases = JSON.parse_string(FileAccess.get_file_as_string(a[0] if a.size() > 0 else "res://tools/paridade.json"))
	var defs := {}
	for f in JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json")): for d in f.rooms: defs[d.id] = d
	var ok := 0
	var frames := 0
	for c in cases:
		var def: Dictionary = c.def if c.has("def") else defs[c.room]
		var r = Phys.make_room(def)
		Phys.reset_room(r)
		var p = Phys.make_player(r, int(c.door))
		p.max_dashes = int(c.dash); p.dashes = p.max_dashes
		if c.get("pg") != null: Phys.load_prog(r, c.pg)
		var h := 7
		var n := 0
		var bad := -1
		for q in c.i:
			for k in int(q[6]):
				if p.dead or p.exited: break
				var ev := []
				Phys.step(r, p, {"x": int(q[0]), "y": int(q[1]), "jump": q[2] == 1, "dash": q[3] == 1, "grab": q[4] == 1, "use": q[5] == 1}, ev)
				if not p.dead: Phys.step_objects(r, p, ev, true)
				for v in Phys.sig(r, p): h = posmod(h * 31 + int(v), 2147483648)
				if c.has("h") and bad < 0 and (n >= c.h.size() or int(c.h[n]) != h):
					bad = n
					print("  DIFERE ", c.id, " no quadro ", n, " entrada ", q, " estado ", Phys.sig(r, p), " ", ev)
				n += 1
		frames += n
		var good: bool = bad < 0 and (not c.has("hf") or int(c.hf) == h) and (not c.has("ok") or (p.exited and c.ok))
		if good: ok += 1
		else: print("FALHOU ", c.id, " quadros=", n, " pos=", p.x, ",", p.y, " saiu=", p.exited, " morreu=", p.dead)
	print("RESULTADO ", ok, "/", cases.size(), " em ", frames, " quadros")
	quit(0 if ok == cases.size() else 1)
