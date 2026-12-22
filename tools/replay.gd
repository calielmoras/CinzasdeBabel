extends SceneTree
# Reexecuta as soluções do QA (tools/solutions.json) na física em GDScript.
func _init():
	var floors = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	var sols = JSON.parse_string(FileAccess.get_file_as_string("res://tools/solutions.json"))
	var ok := 0
	var total := 0
	for f in floors:
		for def in f.rooms:
			if not sols.has(def.id): continue
			total += 1
			var r = Phys.make_room(def)
			var p = Phys.make_player(r)
			Phys.reset_room(r)
			var words := 0
			var n := 0
			for i in sols[def.id]:
				var ev := []
				Phys.step(r, p, {"x": int(i[0]), "y": int(i[1]), "jump": i[2] == 1, "dash": i[3] == 1, "grab": i[4] == 1}, ev)
				if not p.dead: Phys.step_objects(r, p, ev, true)
				for e in ev: if e.begins_with("word:"): words += 1
				n += 1
				if p.dead or p.exited: break
			var res := "OK" if p.exited else ("MORREU" if p.dead else "PARADO")
			if p.exited: ok += 1
			print(def.id, " ", res, " frames=", n, " palavras=", words, " pos=", p.x, ",", p.y)
	print("RESULTADO ", ok, "/", total)
	quit()
