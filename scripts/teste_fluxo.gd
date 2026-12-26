# Prova do que não é sala: abertura, menus, controles, gravação, conversas, portas, segredos, chefe e final. Só com -- --autotest=DIR --flow --part=N
extends RefCounted

var m                        # teste.gd
var g                        # main.gd
var fails := 0

func _init(t) -> void: m = t; g = t.g

func ok(what: String, cond: bool) -> void:
	print("  ok     " if cond else "  FALHOU ", what)
	if not cond: fails += 1
func wait(n: int) -> void: await m.wait(n)
func shot(n: String) -> void: await m.shot(n)
func key(k: int, down: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.pressed = down; Input.parse_input_event(e)
func joy(b: int, down: bool) -> void: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = down; Input.parse_input_event(e)
func mot(a: int, v: float) -> void: var e := InputEventJoypadMotion.new(); e.axis = a; e.axis_value = v; Input.parse_input_event(e)
func tap(k: int) -> void: key(k, true); await wait(2); key(k, false); await wait(3)
func jtap(b: int) -> void: joy(b, true); await wait(2); joy(b, false); await wait(3)
func here() -> String: return g.ROOMS[g.idx].def.id if g.room != null else "-"
func go(id: String, door := 0) -> void: g.enter_room(g.room_index(id), door, false); g.fade = 0.0; g.fade_dir = 0; await wait(6); g.freeze = 0
# põe Dag em pé na coluna x, no chão da linha y
func put(x: float, y: float) -> void: g.p.x = x * 8.0 + 1.0; g.p.y = (y + 1) * 8.0 - 11.0; g.p.vx = 0.0; g.p.vy = 0.0; await wait(3)
func until(f: Callable, n: int) -> bool:
	var k := 0
	while not f.call() and k < n: k += 1; await m.get_tree().physics_frame
	return f.call()
# anda até a condição valer, pulando quando emperra
func walk(dx: int, f: Callable, n: int) -> bool:
	var k := 0; var still := 0; var lx: float = g.p.x
	while not f.call() and k < n and g.p != null:
		k += 1; still = still + 1 if absf(g.p.x - lx) < 0.5 else 0; lx = g.p.x
		m.press([dx, 0, 1 if still > 4 and k % 24 < 14 else 0, 0, 0, 0]); await m.get_tree().physics_frame
	m.free_keys(); return f.call()
# conversa inteira; devolve quantos passos levou
func talk(pick := 0) -> int:
	var k := 0
	while g.state == "dialog" and k < 160:
		k += 1
		if g.dlg.has("ch_i"): g.dlg.ch_i = pick % g.dlg.opts.size(); g.choice_draw()
		await wait(1)
		if g.dlg_txt.get_line_count() > 3: ok("texto cabe na caixa: %s: %s" % [g.dlg.id, g.dlg_txt.text], false)
		g.act("ok"); g.ok_hold = 0; await wait(1)
	await pula()
	return k
# encerra a cena que estiver passando
func pula() -> void:
	if g.state == "cine" and g.cine is Cenas and g.cine.kind != "fall": g.cine_skip(); await until(func(): return g.state == "play" and g.fade_dir == 0, 60)
func wipe() -> void: for f in [g.save_path(0), g.save_path(0) + ".bak", g.save_path(1), g.save_path(1) + ".bak", g.save_path(2), g.save_path(2) + ".bak", g.SETTINGS_PATH]: if FileAccess.file_exists(f): DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
func fresh() -> void: g.talked = {}; g.mem = {}; g.seen = {}; g.murals = {}; g.words = {}; g.picks = {}; g.top = 0; g.has_dash = false; g.done = false; g.deaths = 0

func run() -> void:
	g.no_talk = false; g.muted = true; wipe(); var part := int(m.args.get("part", "0"))
	var P := {1: abertura, 2: menus, 3: gravacao, 4: conversas, 5: portas, 6: segredos, 7: final, 8: cenas, 9: jornadas, 10: cidade, 11: juntas}
	for k in P: if part in [0, k]: await P[k].call()
	print("FLUXO parte ", part, " falhas=", fails)

# ---------- da queda ao portão ----------
func abertura() -> void:
	print("ABERTURA"); g.to_title(); await wait(10); ok("sem jornada salva, o menu começa em Nova jornada", g.menu_buttons("title")[0].get_meta("a") == "new"); await shot("a_titulo")
	await tap(KEY_ENTER); ok("Nova jornada mostra três jornadas vazias", g.state == "list" and g.lst.rows.size() == 4 and g.lst.rows.slice(0, 3).all(func(q): return q[2] == "vazia")); await shot("a_jornadas"); await tap(KEY_ENTER); ok("cena da queda começou", g.state == "cine" and g.cine.kind == "fall")
	var q0: int = g.t; await until(func(): return g.state != "cine", 3600); ok("a abertura dura 58 s (foram %.1f)" % ((g.t - q0) / 60.0), absi(g.t - q0 - 3480) < 12 and g.state == "wake"); await shot("a_impacto")
	await until(func(): return g.wake_t >= 180, 300); await shot("a_acorda"); await until(func(): return g.state == "dialog", 300); await wait(40); await shot("a_dialogo"); ok("acorda conversando", g.state == "dialog" and g.dlg.id == "acordar")
	# A passa a fala, B não faz nada; segurar A pula a conversa inteira
	var i0: int = g.dlg.i; await jtap(JOY_BUTTON_B); await jtap(JOY_BUTTON_B); ok("B não passa a fala", g.dlg.i == i0)
	await jtap(JOY_BUTTON_A); await jtap(JOY_BUTTON_A); ok("A passa a fala", g.dlg.i > i0); joy(JOY_BUTTON_A, true); await wait(20); await shot("a_segurando"); await wait(26); joy(JOY_BUTTON_A, false); await wait(3)
	ok("segurar A pula a conversa inteira", g.state == "wake" and g.talked.has("acordar")); await wait(60); await shot("a_noite"); await until(func(): return g.state == "dialog", 600); ok("a noite passa e a voz chama", g.state == "dialog" and g.dlg.id == "voz" and g._noite()); await wait(40); await shot("a_voz"); await talk()
	ok("a voz larga Dag na cidade de noite", g.state == "play" and g.talked.has("voz")); await wait(70); await shot("a_cartao"); await wait(160)
	ok("ninguém acompanha Dag na cidade", not g.abrao.on)
	print("CIDADE"); var boxes: int = g.S.DIALOGS.acordar.size() + g.S.DIALOGS.voz.size(); var auto := 0; var k := 0
	while g._floor_n(g.idx) == 0 and k < 60:
		k += 1; var i: int = g.idx; var done := await walk(1, func(): return g.idx != i or g.state == "dialog", 2400)
		if g.state == "dialog": auto += 1; await talk()
		elif not done: ok("atravessar " + here() + " andando (parou em %d,%d)" % [g.p.x, g.p.y], false); break
		await until(func(): return (g.state == "play" and g.fade_dir == 0) or g.state == "cine", 200)
		if g.state == "cine": ok("entrar na torre abre a cena da entrada", g.cine.kind == "torre"); await pula()
	ok("a cidade se atravessa sem nenhuma conversa abrir sozinha", auto == 0); ok("chegou ao andar 1", here() == "1-1"); ok("até a torre, só %d falas" % boxes, boxes <= 20); await wait(60); await shot("a_andar1")
	# conversar é com B
	fresh(); g.talked["acordar"] = true; g.talked["voz"] = true; await go("0-1"); var L: Array = g.people.filter(func(n): return n.id == "isca"); ok("Isca está no telhado", L.size() == 1)
	if L.size() == 1:
		g.p.x = L[0].x - 14; g.p.y = L[0].feet - 11.0; await wait(12); ok("aparece o convite para conversar", g.prompt.visible and g.near_who != null); g._set_pad(true); g.pad.forced = 0; await wait(3); await shot("a_convite")
		await jtap(JOY_BUTTON_A); ok("A só pula", g.state == "play"); await until(func(): return g.p.on_ground, 60); g.p.x = L[0].x - 14; await wait(4); await jtap(JOY_BUTTON_B); ok("B começa a conversa", g.state == "dialog" and g.dlg.id == "isca0"); await wait(50); await shot("a_isca"); await talk()
		ok("terminar a conversa não faz Dag pular nem agir", g.state == "play" and g.p.on_ground)
	g.pad.forced = -1

# ---------- as cenas do meio da jornada ----------
func cenas() -> void:
	print("CENAS"); var base := func(L: Array) -> void: fresh(); g.has_dash = true; for q in ["acordar"] + L: g.talked[q] = true
	# a chama: pegar de verdade a do 3-1
	base.call(["abrao2"]); g.has_dash = false; await go("3-1"); g.play_music("wood"); var f: Dictionary = g.room.gain[0]; g.p.x = f.x; g.p.y = f.y; await until(func(): return g.state == "cine", 240)
	ok("pegar a chama abre a cena", g.state == "cine" and g.cine.kind == "chama" and g.cur_music == "luz"); var n: int = g.ui.get_child_count(); var t0: int = g.t; await until(func(): return g.state != "cine", 900)
	ok("sozinha, a cena acaba e devolve o jogo (%.1f s)" % ((g.t - t0) / 60.0), g.state == "play" and g.has_dash and g.p.max_dashes == 1 and g.cur_music == "wood" and g.hud_l.visible and g.cine == null); await wait(3); ok("a legenda sai junto com a cena", g.ui.get_child_count() == n - 1)
	ok("a cena fica gravada como vista", g.load_save().talked.has("cena_chama")); g.has_dash = false; await go("3-1"); g.p.x = f.x; g.p.y = f.y; await wait(90); ok("e não passa de novo", g.state == "play")
	# segurar o botão pula
	base.call([]); await go("2-1"); g.play_scene("abrao"); await wait(20); joy(JOY_BUTTON_A, true); await wait(20); await shot("c_segurando"); await wait(24); joy(JOY_BUTTON_A, false); await wait(12); ok("segurar A pula a cena, sem Dag pular", g.state == "play" and g.p.on_ground and g.toast_t > 0); await shot("c_depois")
	# conversas que terminam em cena
	for q in [["2-1", "abrao2", "abrao"], ["10-13", "abrao10", "despedida"]]:
		base.call(["abrao2"] if q[1] != "abrao2" else []); await go(q[0]); g.start_dialog(q[1]); await wait(3); g.dlg_skip(); await wait(2); ok("%s termina na cena %s" % [q[1], q[2]], g.state == "cine" and g.cine.kind == q[2]); await pula(); ok("e o jogo segue", g.state == "play" and g.talked.has(q[1]))
	# o mural
	base.call(["abrao2", "fica", "ofir5", "abrao7", "sala8"]); await go("8-13"); Phys.solve(g.room); await until(func(): return g.state == "cine", 240); ok("a última figura abre a cena do mural", g.state == "cine" and g.cine.kind == "mural"); await pula()
	# sair para o título no meio e pular a abertura
	g.to_title(); g.new_game(); await wait(60); g.act("ok"); await wait(2); g.cine_skip(); await wait(3); ok("pular a abertura leva ao telhado", g.state == "wake" and g.cine == null)

# ---------- menus e botões ----------
func _radio() -> bool: return AudioServer.is_bus_effect_enabled(AudioServer.get_bus_index("Musica"), 0)
func _opcoes(txt: String) -> void: var f := FileAccess.open(g.SETTINGS_PATH, FileAccess.WRITE); f.store_string(txt); f.close()
func menus() -> void:
	print("MENUS"); fresh(); for i in g.ROOMS.size(): if g._floor_n(i) <= 4 and not g.ROOMS[i].def.get("sec", 0): g.seen[g.ROOMS[i].def.id] = true
	g.top = g.room_index("4-2"); g.murals = {1: true, 2: true, 3: true}; for q in ["acordar", "voz", "isca0", "adina0", "abrao2", "naor"]: g.talked[q] = true
	g.has_dash = true; g.mem = {"4-1": {"s": true, "pg": null}, "3-2": {"s": true, "pg": null}}; await go("3-3"); ok("jogando, a música sai limpa", g.radio == 0.0 and not _radio()); await tap(KEY_ESCAPE); ok("Esc pausa", g.state == "pause"); await wait(20); ok("na pausa, a música vira rádio", g.radio == 1.0 and _radio()); await shot("m_pausa")
	await tap(KEY_DOWN); await tap(KEY_ENTER); await wait(2); ok("mapa do andar", g.state == "diary" and g.diary_pg == 0); await shot("m_mapa"); await tap(KEY_RIGHT); await wait(2); await shot("m_mural"); await tap(KEY_RIGHT); await wait(2); await shot("m_gente"); await tap(KEY_ESCAPE); ok("mapa fecha na pausa, ainda com o rádio", g.state == "pause" and g.radio == 1.0)
	g.do_menu("floors"); await wait(2); ok("lista de andares", g.state == "list" and g.lst.rows.size() >= 6); await shot("m_andares"); await tap(KEY_DOWN); await tap(KEY_DOWN); await tap(KEY_ENTER); await until(func(): return here() == "2-1" and g.state == "play" and g.fade_dir == 0, 120); await wait(20); ok("viajou para o andar 2, e a música voltou limpa", here() == "2-1" and g.radio == 0.0 and not _radio())
	await tap(KEY_ESCAPE); g.do_menu("options"); await wait(2); await shot("m_opcoes"); g.mus_vol = 6; var v: int = g.mus_vol; await tap(KEY_RIGHT); ok("volume da música sobe", g.mus_vol == v + 1)
	g.lst.i = 3; g.list_draw(); await tap(KEY_RIGHT); ok("vibração sobe um nível", g.lst.rows[3][0] == "vib" and g.pad.vib == Pad.FORCA + 1); for q in 7: await tap(KEY_LEFT)
	ok("vibração desce até desligar", g.pad.vib == 0 and g.pad.force(1.0, 1.0) == Vector2.ZERO); await tap(KEY_LEFT); ok("e para no zero", g.pad.vib == 0); for q in 8: await tap(KEY_RIGHT)
	await wait(2); await shot("m_vibracao"); g._load_settings(); ok("o nível fica guardado", g.pad.vib == 8); g.pad.vib = 10; ok("no 10, treme o dobro sem passar do máximo", g.pad.force(0.25, 0.7).is_equal_approx(Vector2(0.5, 1.0)))
	for q in [["true", Pad.FORCA], ["false", 0], ["\"x\"", Pad.FORCA], ["99", 10]]: _opcoes('{"vibrate":%s}' % q[0]); g._load_settings(); ok("vibração gravada como %s vira %d" % q, g.pad.vib == q[1])
	g.pad.vib = Pad.FORCA; ok("de fábrica, a força é a de sempre", g.pad.force(0.3, 0.6).is_equal_approx(Vector2(0.3, 0.6))); g.mus_vol = 7; g.sfx_vol = 8; g._apply_volume(); g._save_settings(); g.lst.i = 0; g.list_fill()
	for q in [0.3, 0.7, 0.8, 0.95, 1.0]: mot(1, q)
	await wait(3); ok("um empurrão no analógico anda uma linha", g.lst.i == 1); mot(1, 0.0); await wait(3)
	joy(JOY_BUTTON_DPAD_DOWN, true); await wait(3); ok("direcional anda uma linha", g.lst.i == 2); joy(JOY_BUTTON_DPAD_DOWN, false); await wait(3); ok("reconheceu que está no controle", g.using_pad)
	for q in 4: g.pad.forced = q; g.refresh_prompts(); g.do_menu("ctrl"); await wait(3); await shot("m_ctrl_%d" % q); g.act("back")
	g.pad.forced = 2; await jtap(JOY_BUTTON_A); ok("Switch: o botão de baixo (B) volta", g.state == "pause"); g.pad.forced = 0
	ok("nomes dos controles", Pad.detect("PS4 Controller", 0) == 1 and Pad.detect("DualSense Wireless Controller", 0x054c) == 1 and Pad.detect("Nintendo Switch Pro Controller", 0) == 2 and Pad.detect("Xbox Series X Controller", 0x045e) == 0 and Pad.detect("USB Gamepad", 0x0079) == 3)
	ok("todo botão tem símbolo", range(4).all(func(st): g.pad.forced = st; return ["b0", "b1", "b2", "b3", "b4", "b5", "b6", "b7", "b8", "b9", "b10", "b11", "b12", "b13", "b14", "b15", "b20", "a0-", "a1+", "a2-", "a3+", "a4+", "a5+"].all(func(c): return not g.pad.glyph(c).begins_with("[")))); g.pad.forced = -1
	await tap(KEY_ESCAPE); ok("Esc fecha a pausa", g.state == "play")
	print("PADRÃO"); g._default_binds(); g._apply_binds(); ok("A pula, X impulso, B conversa e age", g.binds.jump.j == ["b0"] and g.binds.dash.j == ["b2"] and g.binds.use.j == ["b1"]); ok("no teclado, E conversa e age", g.binds.use.k[0] == KEY_E); ok("Chamar Abrão: Q no teclado, B no controle", g.binds.call.k[0] == KEY_Q and g.binds.call.j == ["b1"])
	print("TECLAS"); await tap(KEY_ESCAPE); g.do_menu("ctrl"); await wait(2); for q in 4: await tap(KEY_DOWN)
	await tap(KEY_ENTER); var cap: bool = g.capture != null; await tap(KEY_X); await wait(16); ok("Pular foi para X e Impulso ficou com a antiga", cap and g.binds.jump.k == [KEY_X] and not g.binds.dash.k.has(KEY_X) and not g.binds.dash.k.is_empty())
	await tap(KEY_RIGHT); await tap(KEY_ENTER); await jtap(JOY_BUTTON_Y); await wait(16); ok("controle: Pular foi para o botão de cima", g.binds.jump.j == ["b3"])
	for a in g.binds.keys(): g.rebind(a, "k", KEY_Q)
	ok("nenhum comando fica vazio", g.binds.values().all(func(q): return not q.k.is_empty()) and g.binds.values().filter(func(q): return q.k.has(KEY_Q)).size() == 1)
	var sv := JSON.stringify(g.binds); g._default_binds(); g._load_settings(); ok("teclas salvas e recarregadas", JSON.stringify(g.binds) == sv); g._default_binds(); g._apply_binds(); g._save_settings(); g.act("back"); g.act("back"); ok("de volta ao jogo", g.state == "play")

# ---------- jornada salva, lâmpadas, recomeçar ----------
func gravacao() -> void:
	print("JORNADA SALVA"); fresh(); g.has_dash = true; await go("3-1"); g.write_save(); await go("3-2"); var d = g.load_save(); ok("salvou a sala 3-2", d.room == "3-2" and g.SAVE_PATH.ends_with("save5.json"))
	var bad := func(txt: String): var f := FileAccess.open(g.SAVE_PATH, FileAccess.WRITE); f.store_string(txt); f.close()
	bad.call('{"room":"3-'); d = g.load_save(); ok("arquivo cortado ao meio: usa a reserva", d != null and d.room.begins_with("3-"))
	bad.call('{"room":"99-9","words":5}'); ok("sala inexistente: usa a reserva", g.load_save() != null)
	bad.call('{"room":"2-3","words":[1,null,"x"],"talked":{"a":1},"deaths":"muitas","picks":[],"mem":{"1-1":5,"1-2":{"s":true,"pg":{"b":"x"}},"zz":{}},"murals":["a",2.0]}'); d = g.load_save(); g._use_save(d); ok("campos estragados não derrubam o jogo", g.idx == g.room_index("2-3") and g.words.is_empty() and g.deaths == 0 and g.mem.has("1-2") and g.murals.has(2)); await go("1-2"); ok("sala com progresso estragado abre assim mesmo", g.state == "play" and g.room.solved)
	bad.call("["); var fb := FileAccess.open(g.SAVE_PATH + ".bak", FileAccess.WRITE); fb.store_string("lixo"); fb.close(); ok("tudo estragado: começa do zero", g.load_save() == null)
	var fs := FileAccess.open(g.SETTINGS_PATH, FileAccess.WRITE); fs.store_string('{"binds":{"jump":{"k":["a"],"j":["zz",3]}},"music":"alto","sfx":99}'); fs.close(); g._load_settings(); g._apply_binds(); ok("opções estragadas são ignoradas", g.mus_vol >= 0 and g.sfx_vol == 10 and g.binds.jump.j == ["b0"]); g._default_binds(); g._apply_binds(); g.mus_vol = 7; g.sfx_vol = 8; g._save_settings()
	print("LÂMPADAS"); fresh(); for q in ["acordar", "abrao2", "abrao7", "fica"]: g.talked[q] = true
	g.has_dash = true; var n := 0; var wrong := []
	for i in g.ROOMS.size():
		var def: Dictionary = g.ROOMS[i].def
		if not "L" in "".join(def.map): continue
		await go(def.id)
		for k in g.room.lamps.size():
			if g.room.lamps[k].has("torch"): continue
			var l = g.room.lamps[k]; g.p.x = l.x - 3; g.p.y = l.y + 4 - g.p.h; g.p.vx = 0.0; g.p.vy = 0.0; await wait(3); n += 1
			if g.check == null: wrong.append(def.id + " não marcou"); continue
			var c := Vector2(g.check.x, g.check.y); g.die(); await until(func(): return g.dead_t == 0, 80); await wait(2)
			if Vector2(g.p.x, g.p.y).distance_to(c) > 3 or g.p.dead: wrong.append("%s volta em %d,%d e não em %d,%d" % [def.id, g.p.x, g.p.y, c.x, c.y])
	ok("%d lâmpadas: quem cai volta a elas %s" % [n, wrong], wrong.is_empty() and n > 40)
	print("RECOMEÇAR"); g.mem = {}; await go("2-3"); var b0 = g.room.blocks.map(func(b): return Vector2(b.x, b.y)) if not g.room.blocks.is_empty() else []
	g.p.x += 24; g.act("back"); g.do_menu("retry"); await until(func(): return g.dead_t == 0 and g.state == "play", 90); ok("recomeçar devolve à porta de entrada", g.p.x < 60 or g.p.x > g.room.w * 8 - 60)

# ---------- conversas ----------
func conversas() -> void:
	print("CONVERSAS"); fresh(); g.has_dash = true; var n := 0; var total := 0
	for i in g.ROOMS.size():
		var def: Dictionary = g.ROOMS[i].def
		for w in def.get("who", []):
			var id: String = w[0]
			if not g.S.TALK.has(id) or g.S.PERTO.has(id): continue      # quem puxa conversa é testado à parte
			for lv in g.S.TALK[id]:
				fresh(); g.has_dash = true; g.top = maxi(i, g.ROOMS.find_custom(func(q): return int(q.floor.n) == int(lv[0]))) if int(lv[0]) > 0 else i; g.murals[8] = true
				var fn: int = g._floor_n(i); g.talked["acordar"] = true; g.talked["voz"] = true
				if fn >= 2 and id != "abrao2": g.talked["abrao2"] = true
				if fn >= 6: g.talked["fica"] = true; g.talked["ofir5"] = true
				if fn >= 7 and id != "abrao7": g.talked["abrao7"] = true
				await go(def.id); var who: Array = g.people.filter(func(q): return q.id == id)
				if who.is_empty(): ok(id + " está em " + def.id, false); continue
				for pick in 2:
					if g.people.filter(func(q): return q.id == id and q.go == 0).is_empty(): break     # Abrão já se juntou a Dag, ou já desceu
					var side := -14.0                                    # do lado que não tem espinho
					for q in [int(who[0].x - 14) >> 3, int(who[0].x - 9) >> 3]: if Phys.tile_at(g.room, q, (int(who[0].feet) >> 3) - 1) == "^": side = 8.0
					g.p.x = who[0].x + side; g.p.y = who[0].feet - 11.0; g.p.vx = 0.0; g.p.vy = 0.0; await wait(8)
					if g.state == "play" and g.near_who == null: g.p.x = who[0].x + 8; g.p.y = who[0].feet - 11.0; await wait(8)
					await tap(KEY_E); if g.state != "dialog": ok("E conversa com %s em %s (Dag em %d,%d, gente em %d,%d)" % [id, def.id, g.p.x, g.p.y, who[0].x, who[0].feet], false); break
					await wait(50); if pick == 0: await shot("f_%s_%s" % [def.id, g.dlg.id])
					var louca: bool = id == "mae"; if louca: ok("%s fala com a música da loucura" % id, g.cur_music == "loucura")
					var steps := await talk(pick); total += steps; if louca: ok("depois de %s volta a música do andar" % id, g.cur_music == g.ROOMS[g.idx].floor.pal)
					n += 1; if steps >= 160: ok("conversa sem fim em " + def.id, false)
	ok("%d conversas, cada uma aberta com E e com as duas respostas" % n, g.state == "play" and n >= 20)
	await fogueiras()
	# uma pessoa de cada vez: nunca mais de duas caras novas por andar
	var by := {}
	for i in g.ROOMS.size():
		for w in g.ROOMS[i].def.get("who", []): if g.S.TALK.has(w[0]): var f: int = g._floor_n(i); by[f] = by.get(f, []) + [w[0]]
	print("    quem fala em cada andar: ", by); ok("no máximo duas pessoas que falam por andar", by.values().all(func(q): return q.size() <= 2))
	print("ABRAO"); fresh(); g.has_dash = false; g.top = g.room_index("2-1"); await go("2-1"); ok("antes de conversar, sobe-se sem companhia", not g.abrao.on); var bz: Dictionary = g.people[0]; g.p.x = bz.x - 14; g.p.y = bz.feet - 11.0; await wait(8); await tap(KEY_E); await talk(); await wait(20); ok("Abrão se junta a Dag", g.abrao.on and g.with_abrao()); await shot("f_abrao_junto")
	await botao_abrao()
	await go("2-2"); ok("e segue para a sala seguinte", g.abrao.on); g.talked["fica"] = true; await go("6-2"); ok("no andar 6, Dag sobe sem companhia", not g.abrao.on); g.talked["abrao7"] = true; await go("7-4"); ok("no 7, Abrão volta", g.abrao.on or int(g.ROOMS[g.idx].def.get("solo", 0)) == 1)

# as conversas sentadas, com e sem as que vieram antes, e as que abrem sozinhas
func fogueiras() -> void:
	print("FOGUEIRAS")
	for id in g.S.FIRES.keys() + ["9-4"]:
		for before in [false, true]:
			fresh(); g.has_dash = true; g.top = g.room_index(id); var fl: int = g._floor_n(g.top)
			g.talked["acordar"] = true
			if fl >= 2: g.talked["abrao2"] = true
			if fl >= 6: g.talked["fica"] = true; g.talked["ofir5"] = true
			if fl >= 7: g.talked["abrao7"] = true
			if before: for q in g.S.DIALOGS: if q != "abrao7" or fl >= 7: if (q != "fica") and not g.S.FIRES.get(id, "abrao9") == q: g.talked[q] = true
			if before and fl == 6: g.talked.erase("abrao7")
			if before and fl == 1: g.talked.erase("abrao2")
			await go(id); var n: Dictionary = g.people.filter(func(q): return q.id == g.S.FIRES.get(id, "abrao9"))[0]; g.p.x = n.x + (8.0 if Phys.tile_at(g.room, int(n.x - 14) >> 3, int(n.feet) >> 3) == "." else -14.0); g.p.y = n.feet - 11.0; g.p.vx = 0.0; await wait(12)
			ok("%s convida a sentar" % id, g.prompt.visible and g.prompt_lbl.text.ends_with("sentar")); await tap(KEY_E); ok("%s abre" % id, g.state == "dialog" and g.dlg.id == n.id); await wait(60)
			if before: await shot("g_%s" % id)
			await talk(int(before)); ok("%s termina" % id, g.state == "play" and g.talked.has(n.id))
	fresh(); g.has_dash = true; for q in ["acordar", "abrao2"]: g.talked[q] = true
	await go("5-14"); var na: Dictionary = g.people.filter(func(q): return q.id == "ofir")[0]; g.p.x = na.x - 50; g.p.y = na.feet - 11.0; g.abrao.setup(true, g.room, g.p); await until(func(): return g.state == "dialog", 120)
	ok("perto de Ofir a conversa abre sozinha, e só uma vez", g.state == "dialog" and g.dlg.id == "ofir5" and g.talked.has("fica")); await wait(60); await shot("g_ofir"); await talk(); await wait(20); await shot("g_ofir_corre"); await wait(70); ok("depois dela Dag segue sem Abrão", g.state == "play" and not g.abrao.on)
	fresh(); g.has_dash = true; for q in ["acordar", "abrao2", "fica", "ofir5", "abrao7"]: g.talked[q] = true
	g.top = g.room_index("8-13"); await go("8-13"); var sa: Dictionary = g.people.filter(func(q): return q.id == "sala")[0]; g.p.x = sa.x - 40; g.p.y = sa.feet - 11.0; await wait(60); ok("com o mural apagado, Salá não abre a conversa", g.state == "play")
	g.murals[8] = true; g.p.x = sa.x - 40; await until(func(): return g.state == "dialog", 120); ok("com o mural aceso, Salá fala", g.state == "dialog" and g.dlg.id == "sala8"); await wait(60); await shot("g_sala"); await talk(); await wait(20); ok("e a conversa termina", g.state == "play")
	var big := []; g.deaths = 1234; g.dlg_panel.visible = true
	for id in g.S.DIALOGS: for l in g.S.DIALOGS[id]:
		for r in ([l] if l[0] != "?" else l[2].reduce(func(ac, o): return ac + o[1], [])): g.dlg_txt.text = g._pauses(g.tr_(r[1])).txt; await wait(1); if g.dlg_txt.get_line_count() > 3: big.append(id + ": " + r[1])
		if l[0] == "?": g.dlg_txt.text = "\n".join(l[2].map(func(o): return "   " + o[0])); await wait(1); if g.dlg_txt.get_line_count() > l[2].size(): big.append(id + ": escolha " + l[1])
	g.dlg_panel.visible = false; ok("toda fala, com qualquer condição, cabe em três linhas %s" % [big], big.is_empty())
	print("CONDIÇÕES"); fresh(); g.deaths = 0; ok("nunca caiu", g._cond("#0") and not g._cond("#1")); g.deaths = 7; ok("caiu 7 vezes", g._cond("#1") and g.tr_("{quedas}") == "7 vezes")
	g.talked["fogo3"] = true; g.picks = {"medo": 1}; ok("condições juntas", g._cond("@fogo3&medo=1") and not g._cond("@fogo3&medo=0") and g._cond("!@fogo2")); g.deaths = 0
	var q: Dictionary = g._pauses("Toc. || Toc, toc."); ok("as pausas saem do texto", q.txt == "Toc. Toc, toc." and q.at.values().max() >= 48)

# o botão Chamar Abrão, como quem joga pela primeira vez: só as teclas, seguindo o que a tela mostra
func botao_abrao() -> void:
	print("CHAMAR ABRAO"); var tip := func(txt: String) -> bool: return g.prompt.visible and g.prompt_lbl.text.ends_with(txt)
	ok("longe da pedra, nenhum aviso", not g.prompt.visible and g.hint_t == 0)
	await walk(1, func(): return g.p.x >= 16 * 8 + 2, 200); await wait(20); ok("em cima da pedra aparece o botão", tip.call("Abrão fica")); g._set_pad(true); g.pad.forced = 0; await wait(3); await shot("f_abrao_pedra")
	await tap(KEY_E); await wait(30); ok("E só conversa: não mexe com Abrão", g.room.abrao.m == 0)
	await tap(KEY_Q); await wait(40); ok("Q: Abrão fica na pedra", g.room.abrao.m == 2 and not g.prompt.visible); await shot("f_abrao_segura")
	ok("com Abrão na pedra, passa-se pela grade", await walk(1, func(): return g.p.x > 27 * 8, 200)); ok("e ela continua aberta", not g.room.gates[0].solid)
	await tap(KEY_Q); await wait(40); ok("Q de novo: Abrão volta, de onde estiver", g.room.abrao.m == 0 and g.abrao.follows() and absf(g.abrao.x - g.p.x) < 40)
	await tap(KEY_SPACE); ok("no ar", not g.p.on_ground); await until(func(): return g.p.vy > 1.0, 60); await tap(KEY_Q); var air: bool = not g.p.on_ground and g.room.abrao.m == 0; await until(func(): return g.p.on_ground, 90); await wait(30); ok("apertado perto do chão, vale ao pousar", air and g.room.abrao.m == 2)
	# a segunda sala com Abrão: uma pedra depois da outra
	await go("2-8"); await wait(10); var qs: Array = g.room.wplates.duplicate(); qs.sort_custom(func(a, b): return absf(a.x - g.p.x) < absf(b.x - g.p.x)); var dx := signi(int(qs[0].x - g.p.x))
	var over := func(i: int) -> bool: return absf(g.p.x + 3 - qs[i].x - qs[i].w / 2.0) < 4
	await walk(dx, over.bind(0), 200); await wait(12); await tap(KEY_Q); await wait(40); ok("2-8: Abrão na primeira pedra", g.room.abrao.m == 2)
	ok("2-8: chega à segunda", await walk(dx, over.bind(1), 300)); await wait(12); ok("2-8: a tela ensina a chamar de volta", tip.call("chamar Abrão")); await shot("f_abrao_chamar")
	await tap(KEY_Q); await wait(40); await tap(KEY_Q); await wait(40); ok("2-8: Abrão na segunda pedra", g.room.abrao.m == 2)
	ok("2-8: sai da sala", await walk(dx, func(): return here() != "2-8", 600)); await until(func(): return g.state == "play" and g.fade_dir == 0, 100)
	# depois de aprendido, o aviso só volta para quem fica parado na pedra
	g._learned("abrao_fica"); await go("2-8"); await walk(dx, over.bind(0), 200); await wait(60); ok("já aprendido: nenhum aviso", not g.prompt.visible); await wait(280); ok("parado na pedra, o aviso volta", tip.call("Abrão fica"))
	print("B NO CONTROLE"); g._default_binds(); g._apply_binds(); g.has_dash = true; await go("2-1"); await wait(10); g.p.dashes = 1; await jtap(JOY_BUTTON_B); await wait(40); ok("B põe Abrão no lugar, sem impulso", g.room.abrao.m == 2 and g.p.dash_t <= 0 and g.p.dashes == g.p.max_dashes)
	await jtap(JOY_BUTTON_B); await wait(40); ok("B de novo: Abrão volta", g.room.abrao.m == 0); await jtap(JOY_BUTTON_X); ok("X dá o impulso", g.p.dash_t > 0 or g.p.dashes == 0); await wait(40)
	# quem já jogava tem opções gravadas sem este botão, e nas da versão 4 o B dava o impulso
	_velhas({"dash": ["b2", "b1"]}); ok("opções da versão 4: o B deixa de dar o impulso", g.binds.dash.j == ["b2"] and g.binds.use.j == ["b1"] and g.binds.call.j == ["b1"] and g.binds.call.k == [KEY_Q, KEY_R])
	await go("2-1"); await wait(10); await jtap(JOY_BUTTON_B); var d0: float = g.p.dash_t; await wait(40); ok("e no jogo ele só chama Abrão", d0 <= 0 and g.room.abrao.m == 2)
	_velhas({"jump": ["b1"], "use": ["b3"]}); ok("opções trocadas: o botão novo não rouba o de pular", g.binds.jump.j == ["b1"] and g.binds.use.j == ["b3"] and g.binds.call.j == ["b3"])
	g._default_binds(); g.rebind("call", "j", "b3"); g.rebind("call", "j", "b1"); ok("conversar e chamar podem dividir o botão", g.binds.use.j == ["b1"] and g.binds.call.j == ["b1"])
	g._default_binds(); g._apply_binds(); g._save_settings(); g.has_dash = false; g.pad.forced = -1; g._set_pad(false)

# grava opções como as de uma versão anterior e as carrega
func _velhas(ch: Dictionary) -> void:
	g._default_binds()
	for a in ch: g.binds[a].j = ch[a]
	g.binds.erase("call"); g._save_settings(); g._default_binds(); g._load_settings(); g._apply_binds()

# ---------- portas: as salas estão ligadas ----------
func portas() -> void:
	print("PORTAS"); fresh(); for q in ["acordar", "abrao2", "fica", "abrao7", "boss"]: g.talked[q] = true
	g.has_dash = true; var bad := []; var n := 0; var slides := 0
	for i in g.ROOMS.size():
		var def: Dictionary = g.ROOMS[i].def
		for k in def.doors.size():
			var d: Dictionary = def.doors[k]
			if d.s == "" or d.to == "" or g.room_index(d.to) < 0: continue
			g.no_talk = true; g.mem = {}; g.enter_room(i, k, false); g.fade = 0.0; g.fade_dir = 0; Phys.solve(g.room); await wait(1); g.freeze = 0; n += 1
			var o: Dictionary = g.ROOMS[g.room_index(d.to)].def.doors[int(d.d)]
			if o.to != def.id or int(o.d) != k: bad.append("%s porta %d não casa com %s porta %d" % [def.id, k, d.to, int(d.d)])
			g.p.door = k; g.p.exited = true; g.cross(); if g.state == "slide": slides += 1
			await until(func(): return here() == d.to and g.state == "play" and g.fade_dir == 0, 120); g.freeze = 0; await wait(4)
			if here() != d.to: bad.append("%s porta %d não chegou a %s (está em %s)" % [def.id, k, d.to, here()]); continue
			if Phys.solid_rect(g.room, g.p.x, g.p.y, g.p.w, g.p.h): bad.append("%s porta %d põe Dag dentro da parede de %s" % [def.id, k, d.to])
			if g.p.dead: bad.append("%s porta %d mata em %s" % [def.id, k, d.to])
	g.no_talk = false; for q in bad: print("    ", q)
	ok("%d passagens, nos dois sentidos, %d com a câmera deslizando" % [n, slides], bad.is_empty() and n > 250)
	print("VINTE VEZES"); g.mem = {}; await go("1-1", 1); Phys.solve(g.room); g.mem["1-1"] = {"s": true, "pg": Phys.save_prog(g.room)}; var c := 0
	for q in 20:
		var dir := 1 if here() == "1-1" else -1; var from := here(); var dr: Dictionary = g.room.doors[1 if from == "1-1" else 0]
		var go_dir: int = {"L": -1, "R": 1}.get(dr.s, dir); if await walk(go_dir, func(): return here() != from, 200): c += 1
		await until(func(): return g.state == "play", 80)
	ok("a mesma porta atravessada %d vezes seguidas, a pé" % c, c == 20 and not g.p.dead)
	print("O QUE FICA"); g.mem = {}; await go("1-1"); g.p.door = 1; g.p.exited = true; g.cross(); await until(func(): return here() != "1-1" and g.state == "play", 100); ok("sala vencida fica vencida", g.room_done("1-1")); var second := here(); g.p.door = 0; g.p.exited = true; g.cross(); await until(func(): return here() == "1-1" and g.state == "play", 100); ok("voltar deixa a sala resolvida e Dag do lado da porta", g.room.solved and not g.room_done(second) and g.entry == 1)
	ok("o nome do andar só aparece na primeira vez", g.card_t == 0 or g.card_t < 210)

# ---------- salas escondidas e palavras que ficam para trás ----------
func segredos() -> void:
	print("SEGREDOS"); fresh(); g.has_dash = false; var S: Array = g.ROOMS.filter(func(q): return q.def.get("sec", 0) == 1); var hid := true
	ok("%d salas escondidas" % S.size(), S.size() >= 6)
	for q in S:
		var host: int = g.room_index(q.def.doors[0].to); g.seen[g.ROOMS[host].def.id] = true; await go(g.ROOMS[host].def.id); g.act("back"); g.do_menu("map"); await wait(1); hid = hid and not g.seen.has(q.def.id); g.act("back"); g.act("back")
	ok("o mapa não entrega a sala antes de ela ser achada", hid)
	var id: String = S[0].def.id; await go(id); ok("entrar nela não conta como avanço", g.top < g.room_index(id) or not g.ROOMS[g.top].def.get("sec", 0)); for w in g.room.words: g.words[w.id] = true; w.got = true
	g.p.door = 0; g.p.exited = true; g.cross(); await until(func(): return here() != id and g.state == "play", 100); ok("achada, aparece no mapa como vencida", g.seen.has(id) and g.room_done(id)); g.act("back"); g.do_menu("map"); await wait(2); await shot("s_mapa"); g.act("back"); g.act("back")
	print("IMPULSO"); fresh(); await go("3-1"); ok("antes da chama, sem impulso", g.p.max_dashes == 0); g.has_dash = true; await go("1-1"); ok("depois dela, o impulso vale também embaixo", g.p.max_dashes == 1)
	print("CRISTAL"); fresh(); g.no_talk = true; await go("1-15"); g._new_dag(); Phys.reset_room(g.room); var foi := []; var quedas: int = g.deaths
	ok("antes da chama, Dag entra na sala dos cristais sem impulso", g.p.max_dashes == 0 and g.p.dashes == 0)
	for f in m.unroll(m.routes()["1-15"].i):
		m.press(f); await m.get_tree().physics_frame
		if here() != "1-15" or g.fade_dir == 1 or g.state == "slide": break
		if g.p.dashes > 0 and foi.size() < 1: await shot("s_cristal"); foi.append(1)
	m.free_keys(); ok("de cristal em cristal, pega a palavra e volta sem cair e sem ter aprendido o impulso", g.words.size() == 1 and g.deaths == quedas and not g.has_dash)
	await until(func(): return here() == "1-5" and g.state == "play", 120); ok("e sai de volta na 1-5, sem levar o impulso emprestado", here() == "1-5" and g.p.max_dashes == 0 and g.p.dashes == 0); g.no_talk = false
	print("MURAL"); fresh(); g.has_dash = true; for q in ["abrao2", "fica", "abrao7"]: g.talked[q] = true
	for i in g.ROOMS.size():
		var def: Dictionary = g.ROOMS[i].def
		if not def.has("mural"): continue
		await go(def.id); var k := int(def.mural.n); var before: bool = g.murals.has(k); Phys.solve(g.room); await wait(70); ok("mural %d acende em %s só depois da sala resolvida" % [k, def.id], not before and g.murals.has(k) and g.mural_t == 60)

# ---------- chefe, cume, desabamento, créditos ----------
func final() -> void:
	print("CHEFE E FINAL"); fresh(); for q in ["acordar", "abrao2", "fica", "abrao7", "abrao10"]: g.talked[q] = true
	g.has_dash = true; await go("10-5"); await until(func(): return g.state == "dialog", 60); ok("Sem fala antes da luta", g.state == "dialog" and g.dlg.id == "luta" and g.cur_music == "sem"); await wait(40); await shot("z_intro"); await talk(); ok("a luta começa", g.state == "play" and g.boss.mode == "ergue" and g.cur_music == "boss")
	await wait(110); ok("depois da chegada, Sem ataca", g.boss.active()); await shot("z_luta")
	ok("a barra de vida começa cheia e nenhuma frase aparece", g.boss_box.visible and g.boss_bar[2].size.x == 198 and g.hint_t <= 0 and g.toast_t <= 0)
	g.muted = false; g.cur_music = ""; g.play_music("boss")      # com som, para provar que a troca não volta ao começo
	for k in 3:
		g.boss.start_phase(k); g.boss.t = -400; g.boss.hits = 1; if g.music.playing: g.music.seek(20.0)
		await wait(4); var at: float = g.music.get_playback_position(); var on: bool = g.music.playing; var ev := []; g.boss._hit(g.p, ev)
		for e in ev: g.handle_event(e)
		await wait(2); ok("acerto %d: a barra desce e ninguém fala por cima" % k, g.boss_bar[2].size.x == [149, 83, 0][k] and g.toast_t <= 0)
		ok("acerto %d: a música cresce junto, do mesmo compasso" % k, g.cur_music == ["boss2", "boss3", ""][k] and (k == 2 or on and at > 19.0 and absf(g.music.get_playback_position() - at) < 0.3)); g.boss.restart()
	g.muted = true; g.music.stop(); g.music_old.stop()
	for k in [1, 2]:
		g.boss.start_phase(k); g.boss.hits = 1; g.die(); await wait(45); ok("morrer na parte %d volta ao começo da luta" % (k + 1), g.boss.phase == 0 and g.boss.hits == Boss.HITS[0] and g.boss.sea > 184 and g.state == "play" and g.cur_music == "boss")
	# o véu da porta: um impulso não atravessa, empurrar atravessa
	g.boss.start_phase(0); g.boss.t = -400; g.p.x = 280; g.p.y = 141; await wait(2); m.press([1, 0, 0, 1, 0, 0]); await wait(12); m.free_keys(); await wait(4); ok("o impulso não sai da luta", here() == "10-5" and g.p.x <= 298)
	g.p.x = 280; m.press([1, 0, 0, 0, 0, 0]); await wait(110); m.free_keys(); await until(func(): return g.state == "play", 90); ok("quem empurra o véu sai pela porta", here() == "10-13")
	await go("10-5"); await wait(5); ok("ao voltar, a luta recomeça sem repetir a conversa", g.state == "play" and g.boss.active() and g.boss.phase == 0)
	g.p.x = 40; g.p.y = 141; g.boss.start_phase(2); g.boss.hits = 1; var ev := []; g.boss._hit(g.p, ev); for e in ev: g.handle_event(e)
	await wait(80); await shot("z_vitoria"); await until(func(): return g.state == "dialog", 400); ok("Sem se rende", g.state == "dialog" and g.dlg.id == "rende" and g.cur_music == "sem"); await wait(40); await shot("z_rendicao"); await talk(1)
	var k := 0
	while g.room != null and g.room.boss and k < 900: k += 1; m.press([signi(int(160 - g.p.x - 3)), 0, 0, 0, 0, 0]); await m.get_tree().physics_frame
	m.free_keys(); ok("sobe ao cume", here() == "10-6"); await wait(60); await shot("z_cume"); k = 0
	while g.state == "play" and k < 600: k += 1; m.press([1, 0, 0, 0, 0, 0]); await m.get_tree().physics_frame
	m.free_keys(); await wait(50); await shot("z_ninguem"); await talk(); ok("a torre desaba", g.state == "cine" and g.cine.kind == "collapse")
	for q in [150, 330, 520, 700, 900, 1060, 1150, 1204, 1260, 1420]: await until(func(): return g.cine == null or g.cine.t >= q, 1600); await shot("z_torre_%04d" % q)
	await until(func(): return g.state != "cine", 400); await wait(30); ok("final", g.state == "end"); await shot("z_final"); k = 0
	while g.state == "end" and k < 40:
		g.act("ok"); k += 1; await wait(3)
		if g.state == "end" and g.end_lines[g.end_i] == "STATS": await shot("z_numeros")
	ok("créditos", g.state == "credits"); await wait(260); await shot("z_creditos"); await until(func(): return g.state != "credits", 6000); ok("volta ao título", g.state == "title"); ok("a jornada fica guardada", g.load_save() != null and g.load_save().done == true)
	await tap(KEY_ENTER); await wait(40); ok("Continuar depois do final abre a cidade de antes", g.state == "play" and g._floor_n(g.idx) == 0); await shot("z_depois"); g.act("back"); g.do_menu("quit"); g.sel.title = 1; g.act("ok"); g.lst.i = g.slot; g.act("ok"); ok("Nova jornada por cima de outra pede confirmação", g.state == "list" and g.lst.kind == "confirm"); await wait(3); await shot("m_confirma"); g.act("back"); g.act("back"); ok("cancelar não apaga", g.state == "title" and g.load_save() != null)

# ---------- três jornadas ----------
func jornadas() -> void:
	print("JORNADAS"); wipe(); fresh(); g.slot = 0; g.assist = false
	# quem vem da 5.3 tem só o save5.json, gravado sem nada de jornadas
	await go("1-1"); g.words = {g.room.words[0].id: true}; g.deaths = 7; g.has_dash = true; await go("3-1"); g.assist = true; g.write_save(); var antes := FileAccess.get_file_as_string("user://save5.json")
	g.to_title(); await wait(3); ok("o progresso antigo aparece em Continuar", g.menu_buttons("title")[0].get_meta("a") == "cont"); g.do_menu("cont"); await wait(3); ok("com uma jornada só, Continuar entra direto", g.state == "play" and here() == "3-1" and g.deaths == 7 and g.slot == 0)
	g.do_menu("quit"); antes = FileAccess.get_file_as_string("user://save5.json"); g.do_menu("new"); await wait(3); ok("o progresso antigo é a jornada 1", g.lst.rows[0][1].begins_with("Jornada 1 · Andar 3") and g.lst.rows[0][3].begins_with("1 de ") and g.lst.rows[1][2] == "vazia"); ok("o cursor vem na primeira vazia", g.lst.i == 1); await shot("j_nova")
	g.act("ok"); ok("vazia começa sem perguntar", g.state == "cine" and g.slot == 1); ok("nada da outra jornada vem junto", g.deaths == 0 and not g.has_dash and not g.assist and g.words.is_empty())
	g.cine = null; g.talked["acordar"] = true; await go("1-2"); g.deaths = 1; g.write_save(); g.to_title(); ok("a jornada 1 não mudou", FileAccess.get_file_as_string("user://save5.json") == antes)
	g.do_menu("new"); ok("agora a primeira vazia é a 3", g.lst.i == 2); g.act("ok"); g.cine = null; await go("2-1"); g.to_title(); g.do_menu("cont"); await wait(3); ok("Continuar mostra as três, com o cursor na última jogada", g.lst.kind == "slots_cont" and g.lst.rows.size() == 4 and g.lst.rows[g.lst.i][0] == "slot2"); await shot("j_continuar")
	g.lst.i = 1; g.act("ok"); await wait(3); ok("continua a jornada 2", g.slot == 1 and here() == "1-2" and g.deaths == 1); g.do_menu("quit")
	g.do_menu("new"); await wait(2); await shot("j_cheias"); g.lst.i = 0; g.act("ok"); await wait(3); ok("ocupada pede confirmação, com Cancelar marcado", g.lst.kind == "confirm" and g.lst.i == 0 and g.lst.title == "Jornada 1"); await shot("j_confirma"); g.act("ok"); ok("cancelar volta às jornadas", g.lst.kind == "slots_new"); ok("cancelar não apaga", FileAccess.get_file_as_string("user://save5.json") == antes)
	var dois := FileAccess.get_file_as_string(g.save_path(1)); g.act("ok"); g.act("down"); g.act("ok"); ok("apagar recomeça só a escolhida", g.state == "cine" and g.slot == 0); g.cine = null; await go("0-1")
	ok("a jornada 1 recomeçou e a 2 ficou igual", g.load_save(0).room == "0-1" and int(g.load_save(0).deaths) == 0 and FileAccess.get_file_as_string(g.save_path(1)) == dois)
	g.to_title(); g.do_menu("new"); g.act("back"); ok("voltar fecha a lista", g.state == "title" and not g.scr.list.visible)

# ---------- a cidade que responde ----------
func _usa() -> void: g.p.pu = false; await wait(2); m.press([0, 0, 0, 0, 0, 0]); Input.action_press("use"); await wait(2); Input.action_release("use"); await wait(1)
func cidade() -> void:
	print("CIDADE INTERATIVA"); var C = g.cidade; fresh(); for q in ["acordar", "adina0"]: g.talked[q] = true
	# urubus e ratos
	for id in ["0-1", "0-2", "0-3", "0-4", "0-5"]:
		await go(id); var s: Dictionary = C.salas[id]; await wait(5)
		ok("%s: %d urubus e %d ratos quietos com Dag longe" % [id, s.aves.size(), s.ratos.size()], s.aves.filter(func(q): return q.m == "pousa").size() >= s.aves.size() - 1)
		if id == "0-5": break
		var fora: int = g.idx; var k := 0; var voou := false; var correu := false
		while g.idx == fora and k < 1500:
			await walk(1, func(): return g.idx != fora or k % 20 == 19 and false, 20); k += 20
			if not voou and s.aves.any(func(q): return q.m == "voa" and q.t > 12): voou = true; await shot("c_%s_urubus" % id)
			if not correu and s.ratos.any(func(q): return q.m == "corre"): correu = true; await shot("c_%s_ratos" % id)
		ok("%s: a passagem espanta os bichos" % id, voou and (correu or s.ratos.is_empty())); await until(func(): return g.state == "play" and g.fade_dir == 0, 200)
	# sino
	fresh(); g.talked["abrao2"] = true; g.talked["acordar"] = true; await go("0-4"); g.p.x = 141.0; g.p.y = 141.0; await wait(6); var b = C.salas["0-4"].sino; await shot("c_corda")
	ok("convite para tocar o sino", g.prompt.visible and g.prompt_lbl.text.contains("sino")); var chamou: int = g.room.abrao.m; await jtap(JOY_BUTTON_B); await wait(3); ok("B toca o sino e não mexe com Abrão", b.toques.size() == 1 and g.room.abrao.m == chamou and g.call_t == 0); await wait(12); await shot("c_sino")
	ok("todos os urubus da sala fogem do sino", await until(func(): return C.salas["0-4"].aves.all(func(q): return q.m != "pousa"), 60)); await wait(40)
	ok("tocar à toa não acende a cidade", not g.talked.has("luz0-2:0")); b.toques = []
	await _usa(); await wait(50); await _usa(); await wait(12); await _usa(); ok("uma, espera, duas: a cidade reconhece", C.salas["0-4"].acende >= 0)
	await until(func(): return g.toast_t > 0, 400); await wait(70); await shot("c_resposta"); ok("todos os lampiões acesos", g.lights.all(func(q): return q.on) and ["luz0-2:0", "luz0-3:1", "luz0-5:1"].all(func(q): return g.talked.has(q)))
	b.toques = []; b.v = 0.0; b.a = 0.0; g.p.x = 118.0; g.p.y = 69.0; g.p.vx = 0.0; await wait(4); await walk(1, func(): return b.toques.size() > 0, 60)
	if b.toques.is_empty(): g.p.x = 122.0; g.p.y = 76.0; g.p.vx = 1.5; await wait(6)
	ok("saltar contra o sino também o toca", b.toques.size() > 0); await wait(8); await shot("c_salto")
	await go("0-4"); g.p.x = 342.0; g.p.y = 125.0; await wait(6); await _usa(); await wait(20); ok("velas do templo acesas", g.talked.has("velas")); await shot("c_velas")
	# lampião, porta, poço
	fresh(); g.talked["acordar"] = true; await go("0-2"); g.p.x = g.lights[0].x - 3; g.p.y = 141.0; await wait(6); ok("lampião apagado na chegada", not g.lights[0].on); await _usa(); ok("Dag acende o lampião", g.lights[0].on); await wait(8); await shot("c_lampiao")
	await go("0-3"); await go("0-2"); ok("e ele continua aceso", g.lights[0].on and not g.lights[1].on)
	for q in [[0, "c_porta_chegada"], [4, "c_porta_andar4"], [8, "c_porta_andar8"]]:
		for i in g.ROOMS.size(): if g._floor_n(i) == q[0]: g.top = i; break
		await go("0-2"); g.p.x = 195.0; g.p.y = 141.0; await wait(6); await _usa(); var d = C.salas["0-2"].portas[1]; ok("bater na porta (andar %d)" % q[0], d.t >= 0); await wait(130); await shot(q[1]); await until(func(): return d.t < 0, 500)
	await go("0-3"); g.p.x = 218.0; g.p.y = 141.0; await wait(6); await shot("c_poco0"); await _usa(); await until(func(): return C.salas["0-3"].poco >= 130, 200); await shot("c_poco"); ok("o balde volta com um peixe", C.salas["0-3"].poco >= 130); await until(func(): return C.salas["0-3"].poco < 0, 100)
	await go("1-1"); ok("fora da cidade não há nada disso", C.salas.is_empty() and C.near().is_empty())

# ---------- as partes da 5.4 juntas ----------
# lampiões, velas e cenas vistas ficam na jornada em que aconteceram
func juntas() -> void:
	print("JUNTAS"); wipe(); fresh(); g.slot = 0; for q in ["acordar", "adina0", "abrao2"]: g.talked[q] = true
	await go("0-2"); g.p.x = g.lights[0].x - 3; g.p.y = 141.0; await wait(6); await _usa(); ok("lampião aceso na jornada 1", g.lights[0].on)
	await go("3-1"); var f: Dictionary = g.room.gain[0]; g.p.x = f.x; g.p.y = f.y; await until(func(): return g.state == "cine", 240); ok("a chama abre a cena na jornada 1", g.state == "cine" and g.cine.kind == "chama")
	g.to_title(); await wait(3); ok("sair no meio da cena não deixa nada dela no título", g.cine == null and g.state == "title" and g.cena.is_empty()); g.do_menu("cont"); await wait(3); ok("e a chama continua com Dag", g.has_dash and here() == "3-1" and g.state == "play")
	g.play_scene("chama"); await wait(3); await pula(); var um: Array = g.load_save(0).talked; ok("jornada 1 guarda o lampião e a cena", um.has("luz0-2:0") and um.has("cena_chama"))
	g.do_menu("quit"); g.do_menu("new"); g.lst.i = 1; g.act("ok"); ok("a jornada 2 começa pela abertura longa", g.state == "cine" and g.cine is Cenas and g.cine.kind == "fall" and g.slot == 1); g.cine_skip(); await until(func(): return g.state == "wake", 30); g.wake_t = -1; g.state = "play"; g.talked["acordar"] = true
	await go("0-2"); ok("na jornada 2 a cidade está apagada", not g.lights[0].on and not g.talked.has("cena_chama") and not g.has_dash)
	await go("3-1"); g.p.x = f.x; g.p.y = f.y; await until(func(): return g.state == "cine", 240); ok("e a cena da chama passa de novo", g.state == "cine"); await pula()
	g.do_menu("quit"); g.do_menu("cont"); g.lst.i = 0; g.act("ok"); await wait(3); await go("0-2"); ok("de volta à jornada 1, o lampião segue aceso", g.slot == 0 and g.lights[0].on and g.talked.has("cena_chama"))
	# quem vem da 5.3 já dentro da torre não vê a chegada de novo ao voltar da cidade
	g.talked.erase("cena_torre"); await go("0-5"); var t0: int = g.idx; await walk(1, func(): return g.idx != t0 or g.state == "cine", 2400); ok("quem já subiu não vê a chegada de novo", here() == "1-1" and g.state != "cine")
