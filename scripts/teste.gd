# Provas automáticas, só com: -- --autotest=DIR. Não entram no jogo de quem joga.
#   (nada)            atravessa a torre pelas portas com as rotas do robô · --rooms=1-1..3-4 trecho · --volta desce em vez de subir · --denovo sobe com tudo já resolvido · --abrao mede o atraso e a pressa de Abrão
#   --ver=1-1,2-3     fotografa cada sala inteira · --flow --part=N menus, conversas, cenas · --fuzz=N comandos ao acaso
extends Node

var g
var dir := ""
var args := {}
const ACTS := ["left", "right", "up", "down", "jump", "dash", "grab", "use", "call"]

func _init(game) -> void:
	g = game
	for a in OS.get_cmdline_user_args(): var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else ""
	dir = args.autotest

func _ready() -> void:
	g.testing = true; await wait(20); seed(5)
	if args.has("ver"): await ver()
	elif args.has("flow"): await load("res://scripts/teste_fluxo.gd").new(self).run()
	elif args.has("fuzz"): await fuzz()
	elif args.has("cena"): await cena()
	elif args.has("cine"): await cine()
	else: await torre()
	get_tree().quit()

# mede Abrão a cada quadro enquanto se atravessa a torre: distância ao fim de cada troca de sala, velocidade perto da de Dag e salas em que ficou longe
var bz := {"n": 0, "portas": 0, "longe_porta": 0, "pior_porta": 0.0, "correu": 0, "pior_px": 0.0, "atraso": 0, "pior_atraso": 0, "onde": {}}
var _bz_last := Vector2.INF; var _bz_dag: Array = []; var _bz_state := ""
func medir_abrao() -> void:
	var b = g.abrao; var on: bool = g.room != null and g.p != null and b.on and b.follows() and g.state in ["play", "slide"] and not g.p.dead and g.dead_t == 0
	if not on: _bz_last = Vector2.INF; _bz_dag = []; _bz_state = g.state; return
	var dag := Vector2(g.p.x + 3, g.p.y + 11); var at := Vector2(b.x, b.y); var id: String = g.ROOMS[g.idx].def.id
	if _bz_state != "slide" and g.state == "slide": _bz_last = Vector2.INF; _bz_dag = []
	if _bz_state == "slide" and g.state == "play":
		bz.portas += 1; var d := at.distance_to(dag); bz.pior_porta = maxf(bz.pior_porta, d)
		if d > 24: bz.longe_porta += 1; bz.onde[id] = "porta %d px" % d
	_bz_dag.append(dag); if _bz_dag.size() > 80: _bz_dag.pop_front()
	if _bz_last != Vector2.INF and g.state == "play":
		bz.n += 1; var v := at.distance_to(_bz_last); var top := 1.6      # o mais rápido que Dag andou há pouco (em pontos inteiros: 1,6 vira 2 num quadro sim, noutro não)
		for i in range(1, _bz_dag.size()): top = maxf(top, _bz_dag[i].distance_to(_bz_dag[i - 1]))
		if v > top * 1.45 and v > 3.2: bz.correu += 1; bz.onde[id] = "correu %.1f px (Dag %.1f)" % [v, top]
		bz.pior_px = maxf(bz.pior_px, v / top)
		var k := _bz_dag.size() - 1; var late := 0                             # há quantos quadros Dag esteve onde Abrão está
		while k > 0 and _bz_dag[k].distance_to(at) > 6 : k -= 1; late += 1
		if _bz_dag.size() == 80: bz.pior_atraso = maxi(bz.pior_atraso, late); if late > 30 and at.distance_to(dag) > 30: bz.atraso += 1
	_bz_last = at; _bz_state = g.state

func _physics_process(_d: float) -> void: if args.has("abrao"): medir_abrao()

func wait(n: int) -> void: for i in n: await get_tree().physics_frame

func shot(name: String) -> void:
	g.hold = true; RenderingServer.render_loop_enabled = true    # nos testes só se desenha na hora da foto
	for k in 2: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")
	RenderingServer.render_loop_enabled = false
	await get_tree().physics_frame
	g.hold = false

# o robô tem um botão só para peças e Abrão; no jogo são dois
var use_as := ""
func _use_as() -> String:
	if g.room == null or g.p == null: return "use"
	return "use" if g._near_piece() else "call"

# f: [x, y, pular, impulso, agarrar, usar]
func press(f: Array) -> void:
	for a in ACTS: Input.action_release(a)
	if f[0] < 0: Input.action_press("left")
	if f[0] > 0: Input.action_press("right")
	if f[1] < 0: Input.action_press("up")
	if f[1] > 0: Input.action_press("down")
	for k in 3: if f.size() > k + 2 and f[k + 2] == 1: Input.action_press(ACTS[k + 4])
	if f.size() > 5 and f[5] == 1:
		if use_as == "": use_as = _use_as()
		Input.action_press(use_as)
	else: use_as = ""
func free_keys() -> void: press([0, 0, 0, 0, 0, 0])

func rooms_arg(key: String) -> Array:
	var v: String = args.get(key, ""); var all: Array = g.ROOMS.map(func(q): return q.def.id)
	if v == "": return all
	if v.contains(".."): return all.slice(all.find(v.split("..")[0]), all.find(v.split("..")[1]) + 1)
	return Array(v.split(","))

# tudo o que a história já teria dado a quem está nesta sala
func story_until(i: int) -> void:
	g.top = maxi(g.top, i); var n: int = g._floor_n(i)
	for k in [["abrao2", 2], ["ofir5", 6], ["voz", 1], ["acordar", 1], ["fica", 6], ["abrao7", 7]]: if n >= k[1]: g.talked[k[0]] = true
	g.has_dash = n > 3 or (n == 3 and not g.ROOMS[i].def.id == "3-1")

# fotografa a sala inteira, em pedaços de uma tela
func ver() -> void:
	g.no_talk = true; g.muted = true; g.music.stop()
	for id in rooms_arg("ver"):
		var i: int = g.room_index(id); if i < 0: print("sala desconhecida ", id); continue
		story_until(i); g.talked["abrao2"] = true; g.mem = {}; g.enter_room(i, 0, false); g.fade = 0; g.fade_dir = 0; await wait(int(args.get("quadros", "20")))
		if args.has("resolvida"): Phys.solve(g.room); g.mural_t = 60
		var nx := ceili(g.room.w / 40.0); var ny := ceili(g.room.h / 23.0)
		for y in ny: for x in nx:
			g.cam = Vector2(minf(x * 320.0, g.room.w * 8 - 320), minf(y * 184.0, g.room.h * 8 - 184)); g.hud_l.visible = false; g.hud_r.visible = false; g.hint_t = 0; g.hint_panel.modulate.a = 0
			await shot("ver_%s_%d_%d" % [id, x, y])
	print("VER OK")

# as rotas do robô: {sala: {i: ida, v: volta, r: retomada}}, cada passo [x, y, pular, impulso, agarrar, usar, quadros]
func routes() -> Dictionary:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args.get("sols", "res://tools") + "/solutions.json")); return d
func unroll(q) -> Array:
	var o := []
	if q != null: for s in q: for k in int(s[6]): o.append(s)
	return o

# o progresso de uma sala depois da ida (e da volta): é daí que partem as rotas de volta e as da segunda subida
func refeita(id: String, sols: Dictionary, volta: bool):
	var def: Dictionary = g.ROOMS[g.room_index(id)].def; var pg = null
	for k in (["i", "v"] if volta else ["i"]):
		if not sols.get(id, {}).has(k): break
		var r = Phys.make_room(def); Phys.reset_room(r); var q = Phys.make_player(r, 1 if k == "v" else 0)
		q.max_dashes = 0 if int(def.get("dash", 1)) == 0 and not (k == "v" and def.get("gain", 0)) else 1; q.dashes = q.max_dashes
		if pg != null: Phys.load_prog(r, pg)
		for f in unroll(sols[id][k]):
			if q.dead or q.exited: break
			var ev := []; Phys.step(r, q, {"x": int(f[0]), "y": int(f[1]), "jump": f[2] == 1, "dash": f[3] == 1, "grab": f[4] == 1, "use": f[5] == 1}, ev)
			if not q.dead: Phys.step_objects(r, q, ev, true)
		if not q.exited: print("rota ", k, " de ", id, " não sai"); return pg
		Phys.solve(r); pg = Phys.save_prog(r)                        # como o jogo guarda ao sair pela porta da frente
	return pg

func _refeitas(L: Array, sols: Dictionary, modo: String) -> void:
	if modo == "i": return
	for id in L: g.mem[id] = {"s": true, "pg": refeita(id, sols, modo == "n")}
	g.talked["boss"] = true

func torre() -> void:
	var sols := routes(); var L := rooms_arg("rooms").filter(func(id): return g.room_index(id) >= 0 and not g.ROOMS[g.room_index(id)].def.get("sec", 0)); var back := args.has("volta"); var modo := "v" if back else ("n" if args.has("denovo") else "i"); if back: L.reverse()
	var bs = JSON.parse_string(FileAccess.get_file_as_string(args.get("sols", "res://tools") + "/boss_solution.json")); g.bot_seed = int(bs.seed)
	RenderingServer.render_loop_enabled = false             # desenhar cada quadro só atrasa a prova
	g.no_talk = true; g.muted = true; g.music.stop(); var shots: int = int(args.get("fotos", "1")); var slides := 0; var t0 := 0
	var i0: int = g.room_index(L[0]); story_until(i0); _refeitas(L, sols, modo)
	g.enter_room(i0, 1 if back and g.ROOMS[i0].def.doors.size() > 1 else 0, false)
	for n in L.size():
		var id: String = L[n]; var i: int = g.room_index(id); var guard := 0
		while guard < 400 and (g.idx != i or g.state != "play" or g.fade_dir == 1):
			guard += 1; await get_tree().physics_frame; if g.state == "slide": slides += 1
		if g.idx != i: print("TRAVOU antes de ", id, " em ", g.ROOMS[g.idx].def.id, " estado=", g.state, " p=", g.p.x, ",", g.p.y, " morto=", g.p.dead); return
		if g.room.final: break
		story_until(i); g.has_dash = g.has_dash or (modo != "i" and id == "3-1"); g.freeze = 0; g.room.has_abrao = g.with_abrao(); var bossy: bool = g.room.boss
		g._new_dag(); g.abrao.setup(g.room.has_abrao, g.room, g.p); _bz_last = Vector2.INF; _bz_dag = []      # a rota começa sempre do mesmo lugar
		if modo == "i": Phys.reset_room(g.room)
		var seq: Array = unroll(sols.get(id, {}).get(modo, sols.get(id, {}).get("i") if not back else null)) if not bossy else (bs.inputs if not back else []); var k := 0
		if bossy and back: g.cross_to(0) if g.has_method("cross_to") else null
		for f in seq:
			press(f if not bossy else [f[0], f[1], f[2], f[3], f[4], 0]); k += 1; await get_tree().physics_frame
			if shots and ((not bossy and k == seq.size() / 2) or (bossy and k % 130 == 0)): await shot("%s_%04d" % [id, k])
			if g.idx != i or g.fade_dir == 1 or g.state == "slide": break
		free_keys()
		if bossy and not back:
			print("chefe: modo=", g.boss.mode, " quedas=", g.deaths); await wait(170); guard = 0
			while g.idx == i and guard < 900: guard += 1; press([signi(int(160 - g.p.x - 3)), 0, 0, 0, 0, 0]); await get_tree().physics_frame
			free_keys()
		print("sala ", id, " quadros ", seq.size(), " quedas ", g.deaths, " palavras ", g.words.size())
	await wait(40); await shot("fim"); print("FINAL em ", g.ROOMS[g.idx].def.id, " quedas=", g.deaths, " palavras=", g.words.size(), " quadros deslizando=", slides)
	if args.has("abrao"): print("ABRAO trocas de sala=%d longe na troca=%d (pior %.0f px) · correu demais em %d de %d quadros (pior %.1fx) · atrasado em %d (pior %d quadros) " % [bz.portas, bz.longe_porta, bz.pior_porta, bz.correu, bz.n, bz.pior_px, bz.atraso, bz.pior_atraso], bz.onde)

# --cena=sala;porta;fala(0/1);[x,y,j,d,g,u,n],...;foto a cada n quadros
func cena() -> void:
	var a: PackedStringArray = args.cena.split(";"); var i: int = g.room_index(a[0]); story_until(i); g.muted = true; g.music.stop(); g.no_talk = a[2] == "0"
	g.enter_room(i, int(a[1]), false); await wait(12); g.freeze = 0; var k := 0; var every := int(a[4])
	for f in unroll(JSON.parse_string("[" + a[3] + "]")):
		press(f); await get_tree().physics_frame; k += 1
		if k % every == 0: await shot("cena_%s_%04d" % [a[0], k])
	free_keys(); print("CENA OK sala=", g.ROOMS[g.idx].def.id, " p=", g.p.x, ",", g.p.y, " estado=", g.state)

# --cine=fall|collapse|torre|abrao|chama|mural|despedida --de=0 --ate=480 --cada=20: fotografa uma cena sem controle
func cine() -> void:
	g.muted = not args.has("som"); g.music.stop(); g.show_scr("title", false); var k: String = args.cine
	if k == "fall": g.start_fall()
	elif k == "collapse": g.start_collapse()
	else: for i in 8: g.murals[i + 1] = true
	if g.cine == null: g.enter_room(g.room_index("2-1"), 0, false); g.play_scene(k)
	g.fade = 0; g.fade_dir = 0; var a := int(args.get("de", "0")); var b := int(args.get("ate", "480")); var n := int(args.get("cada", "20"))
	if args.has("som"): await until_cena_acabar(k); return              # com --write-movie=cena.avi grava a cena inteira, com som
	while g.cine != null and g.state == "cine" and g.cine.t < b:
		if g.cine.t >= a and (g.cine.t - a) % n == 0: await shot("cine_%s_%04d" % [k, g.cine.t])
		await get_tree().physics_frame
	print("CINE OK")

func until_cena_acabar(k: String) -> void:
	while g.cine != null: await get_tree().physics_frame
	if k == "fall": await wait(230)

# aperta comandos ao acaso em cada sala, com Abrão junto, e confere que nada sai do lugar nem trava
func fuzz() -> void:
	var R := RandomNumberGenerator.new(); R.seed = int(args.fuzz); var bad := 0; var modes := {}; var worst := 0; g.no_talk = false; g.muted = true; g.music.stop()
	RenderingServer.render_loop_enabled = args.has("desenha")         # sem pôr na tela anda cinco vezes mais depressa; as contas de desenho rodam do mesmo jeito
	for id in rooms_arg("rooms"):
		var i: int = g.room_index(id); story_until(i); g.enter_room(i, R.randi() % g.ROOMS[i].def.doors.size(), false); var f := [0, 0, 0, 0, 0, 0]
		for n in 560:
			if n % 9 == 0: f = [[-1, 0, 1, 1][R.randi() % 4], R.randi_range(-1, 1), int(R.randf() < 0.5), int(R.randf() < 0.3), int(R.randf() < 0.35), int(R.randf() < 0.12)]
			press(f); await get_tree().physics_frame; modes[g.state] = true
			if R.randf() < 0.012: g.act(["back", "start", "ok", "up", "down", "left", "right"][R.randi() % 7])
			if g.state in ["dialog", "pause", "list", "ctrl", "diary"] and R.randf() < 0.2:
				var a: String = ["ok", "back", "up", "down", "left", "right"][R.randi() % 6]
				if g.state == "pause" and a == "ok" and g.menu_buttons("pause")[g.sel.pause].get_meta("a") == "quit": a = "down"
				if g.state == "list" and g.lst.rows[g.lst.i][0] == "fs": a = "down"
				if g.capture != null: g.capture = null; g.ctrl_draw()
				g.act(a)
			worst = maxi(worst, g.parts.size())
			if g.state == "title" or g.room == null: break
			if g.state == "cine": g.cine.t = g.cine.end - 1
			if g.p.x < -14 or g.p.x > g.room.w * 8 + 14 or g.p.y < -40 or g.p.y > g.room.h * 8 + 60 or is_nan(g.p.x): bad += 1; print("FORA em ", g.ROOMS[g.idx].def.id, " ", g.p.x, ",", g.p.y, " ", g.state)
			if g.state == "play" and not g.p.dead and Phys.solid_rect(g.room, g.p.x, g.p.y, g.p.w, g.p.h): bad += 1; print("DENTRO DA PAREDE em ", g.ROOMS[g.idx].def.id, " ", g.p.x, ",", g.p.y)
			if g.abrao.on and (is_nan(g.abrao.x) or absf(g.abrao.x - g.p.x) > 1200): bad += 1; print("ABRAO PERDIDO em ", id, " ", g.abrao.x, ",", g.abrao.y)
			if bad > 5: break
		free_keys(); var w := 0                               # solta tudo: o jogo precisa voltar sozinho a responder
		while g.state != "play" and g.state != "title" and w < 400:
			w += 1; if g.state == "cine": g.cine.t = g.cine.end - 1     # a cena final dura mais do que esta espera
			g.act("ok" if g.state in ["dialog", "cine", "end", "credits"] else "back"); await wait(2)
		if w >= 400: bad += 1; print("PRESO em ", id, " estado=", g.state)
		for q in ["pause", "list", "ctrl", "diary", "title", "end", "credits"]: g.show_scr(q, false)
		g.list_back = []; g._default_binds(); g._apply_binds()
	print("ACASO problemas=", bad, " estados=", modes.keys(), " partículas máx=", worst)
