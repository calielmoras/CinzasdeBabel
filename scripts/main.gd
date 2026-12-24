# BABEL — jogo principal (Godot 4): estados, entrada, desenho procedural, interface.
extends Node2D

const W := 320
const H := 184
const T := 8
const SAVE_PATH := "user://save5.json"      # jornada 1: o arquivo de quem já jogava antes das três jornadas
const SLOTS := 3
const SETTINGS_PATH := "user://settings.json"

var FLOORS: Array
var S: Dictionary
var ROOMS: Array = []
var TOTAL_WORDS = 0

# acc: destaque · hi: poeira · amb: partículas de ambiente · glow: cor da luz ambiente
const PALS := {
	"ruin": {"wall": "#312838", "acc": "#ffcf6b", "hi": "#c9b48c", "amb": "dust"},
	"sand": {"wall": "#4b2b3a", "acc": "#ffd27a", "hi": "#f3d483", "amb": "dust"}, "kiln": {"wall": "#3a1420", "acc": "#ff8a3d", "hi": "#b7a5a0", "amb": "ember"},
	"aqua": {"wall": "#16303f", "acc": "#9ff0e0", "hi": "#7fd39a", "amb": "drip"}, "wood": {"wall": "#352238", "acc": "#ffd38a", "hi": "#e6b97a", "amb": "leaf"},
	"city": {"wall": "#1c1e48", "acc": "#ffcf6b", "hi": "#ffdc7d", "amb": "fly"}, "split": {"wall": "#3b1440", "acc": "#ffd0e0", "hi": "#f0a0f0", "amb": "spark"},
	"market": {"wall": "#43222a", "acc": "#ffcf6b", "hi": "#ff8a6a", "amb": "cloth"}, "garden": {"wall": "#1c3440", "acc": "#ffb3d1", "hi": "#a4dd62", "amb": "petal"},
	"dark": {"wall": "#12121f", "acc": "#8fd8ff", "hi": "#7fe6d8", "amb": "mote"}, "summit": {"wall": "#7d6788", "acc": "#fff3a0", "hi": "#fff0a0", "amb": "wind"}
}
var P: Dictionary = {}   # paleta atual (Colors)
var pal_name = "sand"

# ---------- estado ----------
var state = "title"
var idx = 0
var room = null
var p = null
var words = {}
var deaths = 0
var picks = {}               # respostas dadas nos diálogos
var capture = null           # esperando tecla/botão no menu de controles
var ctrl_row = 0
var ctrl_col = 0
var top = 0                 # sala mais alta alcançada
var done = false            # já viu o final
var pad: Pad
var boaz := Boaz.new()
var boaz_along := false       # na troca de sala em curso, Boaz vem andando atrás de Dag
var entry = 0               # porta por onde Dag entrou: é para lá que volta quem cai
var mem = {}                # sala -> {"s": resolvida, "pg": peças como ficaram}
var seen = {}               # salas visitadas
var murals = {}             # pedaços da profecia já iluminados
var has_dash = false        # a chama do andar 3
var slide = {}              # travessia em curso entre duas salas
var pecas := Pecas.new(self)
var cidade := Cidade.new(self)
var cine: Cine = null
var wake_t = -1             # Dag acordando na cratera
var hint_raw = ""
var mus_vol = 7
var sfx_vol = 8
var shake_on = true
var flash_on = true
var testing = false
var frames = 0
var talked = {}
var assist = false
var slot = 0                # jornada em uso (0 a 2): é nela que o jogo grava
var slot_pick = 0           # jornada escolhida para apagar, à espera do sim
var dead_t = 0
var fade = 0.0
var fade_dir = 0
var on_fade: Callable
var freeze = 0
var shake = 0
var flash = 0.0
var t = 0
var parts: Array = []
var amb: Array = []
var trail: Array = []
var scarf: Array = []
var card_t = 0
var hint_t = 0
var toast_t = 0
var dlg = null
var end_t = 0
var muted = false
var title_room = true
var no_talk = false
var cam = Vector2.ZERO
var check = null          # ponto de retorno (lâmpada)
var pend_check = false
var boss = null
var gate_t = 0            # animação do portão
var hitstop = 0
var sq = Vector2.ONE      # esticar/achatar
var run_f = 0.0
var ghosts: Array = []
var rings: Array = []
var wipe_seed = 0
var tex = {}
var bg_tex: Array = []
var room_tex: Texture2D = null

# ---------- nós ----------
var vp: SubViewport
var world: Node2D
var view: ColorRect
var boss_box: Control
var boss_pips: Label
var glow_node: Node2D
var dark_rect: ColorRect
var top_node: Node2D
var glow_tex: GradientTexture2D
var music: AudioStreamPlayer
var sfx_players: Array = []
var sfx = {}
var cur_music = ""

# interface
var ui: Control
var font_px: FontVariation
var font_vt: Font
var hud_l: Label
var hud_r: Label
var toast_big: Label
var toast_small: Label
var hint_lbl: Label
var hint_panel: PanelContainer
var card: Control
var card_n: Label
var card_t_lbl: Label
var card_s: Label
var dlg_panel: PanelContainer
var dlg_face: TextureRect
var dlg_who: Label
var dlg_txt: Label
var dlg_tip: Label
var dlg_bar: ColorRect
var prompt: PanelContainer
var prompt_lbl: Label
var scr = {}
var menus = {}
var sel = {"title": 0, "pause": 0}
var end_box: VBoxContainer
var end_lines: Array = []
var end_i = 0
var ctrl_back = "title"

const GOLD := Color("#ffcf6b")
const INK := Color("#f6ead2")
const DIM := Color("#a8957a")

# =====================================================================
func _ready() -> void:
	FLOORS = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	S = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	var wn = 0
	for f in FLOORS:
		var i = 0
		for r in f.rooms:
			var info = []
			var c: int = "".join(r.map).count("*")
			for k in c:
				info.append(S.WORDS[wn % S.WORDS.size()]); wn += 1
			ROOMS.append({"floor": f, "def": r, "first": i == 0, "words": info})
			i += 1
	TOTAL_WORDS = wn
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pad = Pad.new()
	Input.joy_connection_changed.connect(_pad_changed)
	_setup_nodes()
	_setup_audio()
	_setup_ui()
	_default_binds(); _load_settings(); _apply_binds()
	_set_pal("ruin")
	for k in 40: amb.append(_new_amb(true))
	to_title()
	if "--autotest=" in " ".join(OS.get_cmdline_user_args()): add_child(load("res://scripts/teste.gd").new(self))

# ---------- entrada ----------
const ACTIONS := [["left", "Esquerda"], ["right", "Direita"], ["up", "Cima"], ["down", "Baixo"], ["jump", "Pular"], ["dash", "Impulso de luz"], ["grab", "Agarrar"], ["use", "Conversar / agir"], ["call", "Chamar Boaz"], ["pause", "Pausa"]]
var binds = {}   # acao -> {"k": [teclas físicas], "j": ["b0", "a5+"...]}  (b = botão, a = eixo e sentido)

func _default_binds() -> void:
	binds = {
		"left": {"k": [KEY_LEFT, KEY_A], "j": ["b13", "a0-"]}, "right": {"k": [KEY_RIGHT, KEY_D], "j": ["b14", "a0+"]},
		"up": {"k": [KEY_UP, KEY_W], "j": ["b11", "a1-"]}, "down": {"k": [KEY_DOWN, KEY_S], "j": ["b12", "a1+"]},
		"jump": {"k": [KEY_C, KEY_SPACE, KEY_K], "j": ["b0"]}, "dash": {"k": [KEY_X, KEY_J, KEY_SHIFT], "j": ["b2"]},
		"grab": {"k": [KEY_Z, KEY_L, KEY_V], "j": ["b10", "b9", "a5+"]}, "use": {"k": [KEY_E, KEY_F], "j": ["b1"]}, "call": {"k": [KEY_Q, KEY_R], "j": ["b1"]}, "pause": {"k": [KEY_ESCAPE, KEY_P], "j": ["b6"]}}

func _joy_event(c: String) -> InputEvent:
	if c[0] == "b":
		var b = InputEventJoypadButton.new(); b.button_index = int(c.substr(1)); b.device = -1; return b
	var m = InputEventJoypadMotion.new(); m.axis = int(c.substr(1, c.length() - 2)); m.axis_value = 1.0 if c.ends_with("+") else -1.0; m.device = -1; return m

func _apply_binds() -> void:
	for a in binds:
		if not InputMap.has_action(a): InputMap.add_action(a, 0.45)
		InputMap.action_erase_events(a)
		Input.action_release(a)                            # senão a ação ficaria presa ao soltar uma tecla que já não é dela
		for k in binds[a].k:
			var e = InputEventKey.new(); e.physical_keycode = int(k); InputMap.action_add_event(a, e)
		for c in binds[a].j: InputMap.action_add_event(a, _joy_event(c))

# conversar e chamar Boaz podem dividir o mesmo botão
func _share(a: String, b: String) -> bool: return a in ["use", "call"] and b in ["use", "call"]

# opções gravadas antes do botão de Boaz: até a versão 4 o B também dava o impulso, e isso ficava guardado
func _old_binds() -> void:
	if binds.dash.j.size() > 1: binds.dash.j.erase("b1")
	for q in [["k", [KEY_E, KEY_Q, KEY_F, KEY_R, KEY_T, KEY_G, KEY_H]], ["j", ["b1", "b3", "a4+", "b7", "b8"]]]:
		var free = func(a, c): return not binds.keys().any(func(o): return o != a and not _share(o, a) and binds[o][q[0]].has(c))
		for a in ["use", "call"]:
			var mine = binds[a][q[0]].filter(func(c): return free.call(a, c))
			if mine.is_empty(): mine = q[1].filter(func(c): return free.call(a, c) and (q[0] == "j" or not (binds.use.k + binds.call.k).has(c))).slice(0, 1)
			if not mine.is_empty(): binds[a][q[0]] = mine

# troca a tecla/botão de uma ação. Se já era de outra, as duas trocam de lugar: nenhuma ação fica sem comando.
func rebind(a: String, dev: String, code) -> void:
	var old = binds[a][dev]
	for o in binds:
		if o != a and not _share(o, a) and binds[o][dev].has(code):
			binds[o][dev].erase(code)
			if binds[o][dev].is_empty(): binds[o][dev] = [old[0]]
	binds[a][dev] = [code]
	_apply_binds(); _save_settings()

func code_name(dev: String, c) -> String:
	if dev == "k":
		var k = int(c)
		var pt = {KEY_LEFT: "←", KEY_RIGHT: "→", KEY_UP: "↑", KEY_DOWN: "↓", KEY_SPACE: "Espaço", KEY_ESCAPE: "Esc", KEY_ENTER: "Enter"}
		if pt.has(k): return pt[k]
		var l = DisplayServer.keyboard_get_keycode_from_physical(k) if DisplayServer.get_name() != "headless" else k
		return OS.get_keycode_string(l if l != 0 else k)
	return pad.glyph(c)

var using_pad = false
# textos com {k:acao}
func tr_(txt: String) -> String:
	for a in binds:
		if txt.contains("{k:" + a + "}"):
			var dev = "j" if using_pad else "k"
			txt = txt.replace("{k:" + a + "}", code_name(dev, binds[a][dev][0]))
	if txt.contains("{quedas}"): txt = txt.replace("{quedas}", "uma vez" if deaths == 1 else "%d vezes" % deaths)
	return txt

func _set_pad(on: bool, d := -1) -> void:
	if on and d >= 0 and pad.dev != d: pad.dev = d; using_pad = false
	if using_pad == on: return
	using_pad = on; refresh_prompts()

# textos na tela que citam botões
func refresh_prompts() -> void:
	if hint_t > 0 and hint_raw != "": _place_hint()
	if tip_lbl == null: return
	var ok = pad.glyph("b%d" % pad.ok_button()) if using_pad else "Enter"; var bk = pad.glyph("b%d" % pad.back_button()) if using_pad else "Esc"
	tip_lbl.text = "%s confirmar" % ok + ("" if using_pad else " · F11 tela cheia"); ctrl_tip.text = "%s trocar   %s voltar" % [ok, bk]; list_tip.text = "%s confirmar   %s voltar" % [ok, bk]; diary_tip.text = "%s voltar" % bk; dlg_tip.text = tr_("{k:jump} seguir   segure: pular tudo")
	if state == "ctrl": ctrl_draw()

func _pad_changed(_d: int, on: bool) -> void:
	if on: return
	pad.dev = -1
	if using_pad: _set_pad(false); auto_pause()

func auto_pause() -> void:
	if state == "play" and not no_talk and fade_dir == 0 and dead_t == 0: act("back")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not testing: auto_pause()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST and room != null: write_save()

func read_input() -> Dictionary:
	var x = (1 if Input.is_action_pressed("right") else 0) - (1 if Input.is_action_pressed("left") else 0)
	var y = (1 if Input.is_action_pressed("down") else 0) - (1 if Input.is_action_pressed("up") else 0)
	return {"x": x, "y": y, "jump": Input.is_action_pressed("jump"), "dash": Input.is_action_pressed("dash"), "grab": Input.is_action_pressed("grab"), "use": Input.is_action_pressed("use"), "call": Input.is_action_pressed("call")}

# chamar Boaz: vale o aperto. Quem aperta no ar é atendido ao pousar.
# No controle, B serve para conversar e para chamar Boaz: perto de alguém ou de uma peça, vale a conversa ou a peça.
var call_was = false
var call_t = 0
func _call_now(inp: Dictionary) -> bool:
	if call_t > 0: call_t -= 1
	if inp.call and not call_was and room.has_boaz and not (inp.use and (near_who != null or _near_piece())): call_t = 1 if no_talk else 24
	call_was = inp.call
	return call_t > 0

func _near_piece() -> bool:
	return room.mirrors.any(func(q): return not q.fix and Phys.near_piece(p, q)) or room.torches.any(func(q): return Phys.near_piece(p, q)) or not cidade.near().is_empty()

var axis_on = {}            # eixos empurrados: um empurrão conta uma vez só
func _input(e: InputEvent) -> void:
	if e is InputEventKey: _set_pad(false)
	elif e is InputEventJoypadButton: _set_pad(true, e.device)
	elif e is InputEventJoypadMotion and absf(e.axis_value) > 0.5: _set_pad(true, e.device)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_F11 or (e.physical_keycode == KEY_ENTER and e.alt_pressed):
			toggle_fullscreen(); get_viewport().set_input_as_handled(); return
	if e.is_echo(): return
	if capture != null: _capture_input(e); return
	if e is InputEventJoypadMotion:
		var k = "%d/%d" % [e.device, e.axis]; var v = signf(e.axis_value) if absf(e.axis_value) > (0.35 if axis_on.get(k, 0.0) != 0.0 else 0.55) else 0.0
		if v == axis_on.get(k, 0.0): return
		axis_on[k] = v
		if v == 0.0: return
	if state == "play":
		if e.is_action_pressed("pause") or (e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE) or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START): act("back")
		return
	if state in ["dialog", "cine", "credits", "end"]:           # A (o botão de pular) passa a fala; B não faz nada aqui
		if e.is_action_pressed("jump") or (e is InputEventKey and e.pressed and e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]) or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_A and not binds.use.j.has("b0")): act("ok"); return
		if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_UP, KEY_DOWN]: act("up" if e.physical_keycode == KEY_UP else "down"); return
		for a in ["up", "down"]: if e.is_action_pressed(a): act(a); return
		if state in ["credits", "end"] and (e.is_action_pressed("pause") or (e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE)): act("back")
		return
	# menus: setas, Enter, Esc e os botões padrão sempre funcionam, mesmo com tudo reconfigurado
	if e is InputEventKey and e.pressed:
		var fx = {KEY_UP: "up", KEY_DOWN: "down", KEY_LEFT: "left", KEY_RIGHT: "right", KEY_ENTER: "ok", KEY_KP_ENTER: "ok", KEY_ESCAPE: "back", KEY_BACKSPACE: "back"}
		if fx.has(e.physical_keycode): act(fx[e.physical_keycode]); return
	if e is InputEventJoypadButton and e.pressed:
		var fx = {JOY_BUTTON_DPAD_UP: "up", JOY_BUTTON_DPAD_DOWN: "down", JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right", JOY_BUTTON_START: "start", pad.ok_button(): "ok", pad.back_button(): "back"}
		if fx.has(e.button_index): act(fx[e.button_index]); return
	if e is InputEventJoypadMotion and e.axis < 2: act((["left", "right"] if e.axis == 0 else ["up", "down"])[1 if e.axis_value > 0 else 0]); return
	for a in [["up", "up"], ["down", "down"], ["left", "left"], ["right", "right"], ["pause", "back"], ["jump", "ok"]]:
		if e.is_action_pressed(a[0]): act(a[1]); return

# direção mantida nos menus repete, devagar no começo
var nav_dir = ""
var nav_t = 0
func _nav_repeat() -> void:
	var d = ""
	if capture == null and state in ["title", "pause", "list", "ctrl"]:
		for q in [["up", KEY_UP, JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1], ["down", KEY_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1], ["left", KEY_LEFT, JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1], ["right", KEY_RIGHT, JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1]]:
			var on = Input.is_physical_key_pressed(q[1])
			for j in Input.get_connected_joypads(): on = on or Input.is_joy_button_pressed(j, q[2]) or Input.get_joy_axis(j, q[3]) * q[4] > 0.55
			if on: d = q[0]; break
	if d != nav_dir: nav_dir = d; nav_t = 0; return
	if d == "": return
	nav_t += 1
	if nav_t > 24 and nav_t % 6 == 0: act(d)

# está segurando o botão que passa a fala?
func _ok_down() -> bool:
	if Input.is_action_pressed("jump") or Input.is_physical_key_pressed(KEY_ENTER) or Input.is_physical_key_pressed(KEY_KP_ENTER): return true
	return not binds.use.j.has("b0") and Input.get_connected_joypads().any(func(j): return Input.is_joy_button_pressed(j, JOY_BUTTON_A))

func _capture_input(e: InputEvent) -> void:
	var dev: String = capture.dev; var code = null
	if e is InputEventKey and e.pressed:
		if e.physical_keycode == KEY_ESCAPE and capture.a != "pause": capture = null; ctrl_draw(); return
		if dev == "k" and e.physical_keycode not in [KEY_F11, KEY_NONE]: code = int(e.physical_keycode)
	elif dev == "j" and e is InputEventJoypadButton and e.pressed: code = "b%d" % e.button_index
	elif dev == "j" and e is InputEventJoypadMotion and absf(e.axis_value) > 0.6: code = "a%d%s" % [e.axis, "+" if e.axis_value > 0 else "-"]
	if code == null: return
	rebind(capture.a, dev, code); capture = null; ctrl_wait = 14; play_sfx("select"); ctrl_draw(); get_viewport().set_input_as_handled()

# ---------- tela de controles ----------
var ctrl_wait = 0
var ctrl_cells: Array = []
func _setup_ctrl(ct: Control) -> void:
	for i in ACTIONS.size() + 2:
		var y = 40 + i * 10.6
		if i >= ACTIONS.size(): y += 3
		var bar = Panel.new(); bar.add_theme_stylebox_override("panel", _box(GOLD, GOLD, 0, 2)); bar.size = Vector2(80, 11); bar.position = Vector2(0, y); bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; ct.add_child(bar)
		var row = [bar]
		for c in 3:
			var l = _lbl("", font_vt, 11, INK, HORIZONTAL_ALIGNMENT_LEFT if c == 0 else HORIZONTAL_ALIGNMENT_CENTER)
			l.position = Vector2([22, 118, 214][c], y - 1); l.size = Vector2([94, 92, 92][c], 12); l.clip_text = c > 0; ct.add_child(l); row.append(l)
			if c > 0 or i >= ACTIONS.size():
				l.mouse_filter = Control.MOUSE_FILTER_STOP
				l.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed and capture == null: ctrl_row = i; ctrl_col = maxi(0, c - 1); act("ok"))
		ctrl_cells.append(row)

func ctrl_draw() -> void:
	for i in ctrl_cells.size():
		var r = ctrl_cells[i]; var on = i == ctrl_row
		if i < ACTIONS.size():
			var a = ACTIONS[i][0]
			r[1].text = ACTIONS[i][1]
			for c in 2:
				var dev = ["k", "j"][c]
				r[2 + c].text = " / ".join(binds[a][dev].map(func(q): return code_name(dev, q)))
				if on and c == ctrl_col and capture != null: r[2 + c].text = "aperte..."
				r[2 + c].add_theme_color_override("font_color", Color("#1a0f0a") if on and c == ctrl_col else INK)
				r[2 + c].add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0 if on and c == ctrl_col else 0.6))
			r[1].add_theme_color_override("font_color", GOLD if on else INK)
			r[0].position.x = [118, 214][ctrl_col]; r[0].size.x = 92
		else:
			r[1].text = ["Restaurar padrão", "Voltar"][i - ACTIONS.size()]; r[0].position.x = 20; r[0].size.x = 94
			r[1].add_theme_color_override("font_color", Color("#1a0f0a") if on else INK); r[1].add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0 if on else 0.6))
		r[0].visible = on
		for c in range(1, 4):                              # a fonte das setas é mais alta: compensa
			var y0 = r[0].position.y - 1; var arrow = false
			for q in "←→↑↓": if r[c].text.contains(q): arrow = true
			r[c].position.y = y0 - (2 if arrow else 0)

func _ctrl_close() -> void:
	state = ctrl_back; show_scr("ctrl", false); play_sfx("blip")

func ctrl_act(a: String) -> void:
	if ctrl_wait > 0: return
	var n = ctrl_cells.size()
	match a:
		"up": ctrl_row = (ctrl_row + n - 1) % n; play_sfx("blip")
		"down": ctrl_row = (ctrl_row + 1) % n; play_sfx("blip")
		"left", "right": ctrl_col = 1 - ctrl_col; play_sfx("blip")
		"back": _ctrl_close(); return
		"ok", "start":
			play_sfx("select")
			if ctrl_row < ACTIONS.size(): capture = {"a": ACTIONS[ctrl_row][0], "dev": ["k", "j"][ctrl_col]}
			elif ctrl_row == ACTIONS.size(): _default_binds(); _apply_binds(); _save_settings()
			else: _ctrl_close(); return
	ctrl_draw()

# ---------- diário ----------
var diary_box: Control
var diary_h: Label
var diary_pg = 0
# mapa do andar, mural da profecia e quem Dag já conheceu
func diary_draw() -> void:
	for c in diary_box.get_children(): c.queue_free()
	diary_pg = posmod(diary_pg, 3); diary_h.text = ["%s" % ROOMS[idx].floor.name, "O mural", "Quem eu conheci"][diary_pg]
	var put = func(txt: String, x: float, y: float, w: float, size: int, col: Color, al: int) -> Label:
		var q = _lbl(txt, font_vt, size, col, al); q.position = Vector2(x, y); q.size = Vector2(w, 12); q.mouse_filter = Control.MOUSE_FILTER_IGNORE; diary_box.add_child(q); return q
	match diary_pg:
		0:
			var c = Control.new(); c.size = Vector2(W, 140); c.position = Vector2(0, 22); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.draw.connect(_map_paint.bind(c)); diary_box.add_child(c)
		1:
			for k in 8:
				var x = 9 + (k % 4) * 76; var y = 30 + int(k / 4) * 54; var on = murals.has(k + 1)
				var c = ColorRect.new(); c.color = Color("#c98a3a") if on else Color("#3a2a30"); c.position = Vector2(x - 1, y - 1); c.size = Vector2(74, 44); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; diary_box.add_child(c)
				var f = TextureRect.new(); var a = AtlasTexture.new(); a.atlas = tex.mural; a.region = Rect2(k * Pecas.MW, 0, Pecas.MW, Pecas.MH); f.texture = a; f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.position = Vector2(x, y); f.size = Vector2(72, 42); f.modulate = Color.WHITE if on else Color(0.06, 0.05, 0.08)
				f.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; diary_box.add_child(f)
			if murals.is_empty(): put.call("Ainda não vi nenhum pedaço inteiro.", 0, 142, W, 11, DIM, HORIZONTAL_ALIGNMENT_CENTER)
			elif talked.has("icabode8"): put.call("Não é ordem. É pedido.", 0, 142, W, 11, INK, HORIZONTAL_ALIGNMENT_CENTER)
		2:
			var L = []
			for q in S.PEOPLE:
				var last = ""
				for st in q.steps: if talked.has(st[0]): last = st[1]
				if last != "": L.append([q, last])
			for k in L.size():
				var q = L[k][0]; var x = 8 + (k % 2) * 154; var y = 30 + int(k / 2) * 42
				var f = TextureRect.new(); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.texture = tex["face_" + q.face]; f.position = Vector2(x, y); f.size = Vector2(34, 34); f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; diary_box.add_child(f)
				put.call(q.name, x + 38, y - 3, 112, 11, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
				var b = put.call(L[k][1], x + 38, y + 8, 112, 9, INK, HORIZONTAL_ALIGNMENT_LEFT); b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.add_theme_constant_override("line_spacing", -2); b.size = Vector2(112, 28)
			if L.is_empty(): put.call("Ainda não conversei com ninguém.", 0, 80, W, 11, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	put.call("← %d de 3 →" % (diary_pg + 1), 0, 159, W, 11, GOLD, HORIZONTAL_ALIGNMENT_CENTER)

# mapa: salas visitadas cheias; a próxima, só o contorno; ponto dourado = palavra que ficou para trás
func _map_paint(c: Control) -> void:
	var L = []; var box = null; var fl = ROOMS[idx].floor
	for i in ROOMS.size():
		var d: Dictionary = ROOMS[i].def
		if ROOMS[i].floor != fl or (d.get("sec", 0) and not seen.has(d.id)): continue
		var q = Rect2(d.at[0], d.at[1], d.map[0].length(), d.map.size()); L.append([i, q]); box = q if box == null else box.merge(q)
	var z = minf(1.4, minf((W - 24) / box.size.x, 132.0 / box.size.y)); var o = Vector2(W, 136) / 2 - (box.position + box.size / 2) * z
	for e in L:
		var d: Dictionary = ROOMS[e[0]].def; var q = Rect2((e[1].position * z + o).round(), (e[1].size * z).round()).grow(-1); var here = e[0] == idx
		if not seen.has(d.id):
			if d.doors.any(func(n): return seen.has(n.get("to", ""))): c.draw_rect(q, Color("#5a4a50"), false, 1)
			continue
		c.draw_rect(q, Color("#c98a3a") if here else Color("#5a4048")); c.draw_rect(q.grow(-1), Color("#8a5a34") if here else Color("#33242c"))
		if room_done(d.id): c.draw_rect(Rect2(q.position + Vector2(2, 2), Vector2(q.size.x - 4, 1)), Color("#ffe08a"))
		var n = 0
		for w in ROOMS[e[0]].words.size() - _words_in(d): c.draw_rect(Rect2(q.position + Vector2(3 + n * 5, q.size.y - 6), Vector2(3, 3)), GOLD); n += 1
		for k in d.doors.size():                              # passagens
			var h: Dictionary = d.doors[k]; var mid = (h.a + h.b + 1) / 2.0
			if h.s == "" or (h.to != "" and ROOMS[room_index(h.to)].def.get("sec", 0) and not seen.has(h.to)): continue
			var v = e[1].position + {"L": Vector2(0, mid), "R": Vector2(e[1].size.x, mid), "U": Vector2(mid, 0), "D": Vector2(mid, e[1].size.y)}[h.s]; v = (v * z + o).round()
			var out: bool = room_index(h.to) >= 0 and ROOMS[room_index(h.to)].floor != fl
			c.draw_rect(Rect2(v - Vector2(2, 2), Vector2(4, 4)), Color("#ffe08a") if out else Color("#c98a3a"))
	if p != null: c.draw_rect(Rect2(((Vector2(ROOMS[idx].def.at[0], ROOMS[idx].def.at[1]) + Vector2(p.x + 3, p.y + 5) / T) * z + o).round() - Vector2(1, 2), Vector2(3, 4)), Color.WHITE)

func room_done(id: String) -> bool: return mem.has(id) and mem[id].s

# ---------- lista genérica: opções, andares, confirmação ----------
var list_box: Control
var list_title: Label
var list_note: Label
var list_tip: Label
var tip_lbl: Label
var ctrl_tip: Label
var diary_tip: Label
var lst = {}
var list_back: Array = []    # telas por baixo desta
func list_open(kind: String) -> void:
	list_back.append({"state": state, "lst": lst.duplicate(true) if state == "list" else {}})
	lst = {"kind": kind, "i": 0}; state = "list"; list_fill(); show_scr("list", true); refresh_prompts()

func list_fill() -> void:
	var L = []
	match lst.kind:
		"options":
			lst.title = "Opções"
			L = [["mus", "Música", "%d" % mus_vol], ["sfx", "Efeitos", "%d" % sfx_vol], ["fs", "Tela", "cheia" if is_full() else "janela"], ["vib", "Vibração", _on(pad.vibrate)], ["shake", "Tremor da tela", _on(shake_on)], ["flash", "Clarões", _on(flash_on)],
				["pads", "Símbolos dos botões", pad.style_name()], ["ctrl", "Teclas e botões", ""], ["back", "Voltar", ""]]
		"floors":
			lst.title = "Andares"
			for i in ROOMS.size():
				if not ROOMS[i].first or not seen.has(ROOMS[i].def.id): continue
				var f = ROOMS[i].floor; var a = 0; var b = 0
				for q in ROOMS: if q.floor == f: b += q.words.size(); a += _words_in(q.def)
				L.append(["go%d" % i, ("%d · " % int(f.n) if f.n > 0 else "") + f.name, "%d de %d palavras" % [a, b]])
			if top != idx: L.append(["go%d" % top, "De onde parei", ROOMS[top].floor.name])
			L.append(["back", "Voltar", ""])
		"confirm":
			lst.title = "Jornada %d" % (slot_pick + 1); L = [["back", "Cancelar", ""], ["new!", "Apagar e recomeçar", ""]]
		"slots_new", "slots_cont":                            # as três para começar; só as já começadas para continuar
			lst.title = "Nova jornada" if lst.kind == "slots_new" else "Continuar"
			for i in SLOTS:
				var row = _slot_row(i)
				if row.size() > 0: L.append(row)
			L.append(["back", "Voltar", ""])
	lst.rows = L; lst.i = clampi(lst.i, 0, L.size() - 1); list_draw()

# linha de uma jornada na lista: onde parou e tempo; embaixo, palavras e quedas
func _slot_row(i: int) -> Array:
	var d = load_save(i); var nm = "Jornada %d" % (i + 1)
	if d == null: return ["slot%d" % i, nm, "vazia", "Começar aqui"] if lst.kind == "slots_new" else []
	var f = ROOMS[room_index(d.room)].floor
	return ["slot%d" % i, "%s · %s" % [nm, "Torre vencida" if d.get("done") == true else ("Andar %d, " % int(f.n) if f.n > 0 else "") + f.name], fmt_time(int(d.frames)), "%d de %d palavras · %s" % [d.words.size(), TOTAL_WORDS, "1 queda" if int(d.deaths) == 1 else "%d quedas" % int(d.deaths)]]

func _on(b: bool) -> String: return "ligado" if b else "desligado"
func is_full() -> bool: return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
func _words_in(def: Dictionary) -> int:
	var n = 0
	for w in words: if w.begins_with(def.id + ":"): n += 1
	return n

func list_draw() -> void:
	for c in list_box.get_children(): c.queue_free()
	list_title.text = lst.title; list_note.text = "A jornada salva será apagada: palavras, conversas e salas." if lst.kind == "confirm" else ""
	var n = lst.rows.size(); var y0 = 78 if n < 4 else 36; var tall = lst.kind.begins_with("slots"); var y1 = 44.0
	for k in n:
		var q = lst.rows[k]; var on = k == lst.i; var y = y1 if tall else y0 + k * 10.6
		var h = 24 if q.size() > 3 else 11; y1 += h + 6
		var pn = Panel.new(); pn.add_theme_stylebox_override("panel", _box(GOLD if on else Color(0, 0, 0, 0), GOLD, 0, 2)); pn.position = Vector2(40, y); pn.size = Vector2(240, h); list_box.add_child(pn)
		var col = Color("#1a0f0a") if on else INK
		var a = _lbl(q[1], font_vt, 11, col, HORIZONTAL_ALIGNMENT_LEFT if q[2] != "" else HORIZONTAL_ALIGNMENT_CENTER); a.position = Vector2(48, y - 1); a.size = Vector2(224, 12); list_box.add_child(a)
		var b = _lbl(q[2], font_vt, 11, col, HORIZONTAL_ALIGNMENT_RIGHT); b.position = Vector2(48, y - 1); b.size = Vector2(224, 12); list_box.add_child(b)
		if q.size() > 3:
			var s = _lbl(q[3], font_vt, 11, col if on else DIM, HORIZONTAL_ALIGNMENT_LEFT); s.position = Vector2(48, y + 10); s.size = Vector2(224, 12); s.mouse_filter = Control.MOUSE_FILTER_IGNORE; list_box.add_child(s)
			if on: s.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		if q[0] in ["mus", "sfx"]:                            # volume em dez degraus
			for z in 10: var c = ColorRect.new(); c.color = Color(col, 1.0 if z < int(q[2]) else 0.25); c.position = Vector2(190 + z * 6, y + 3); c.size = Vector2(4, 5); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; list_box.add_child(c)
		if on: for z in [a, b]: z.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		for z in [a, b]: z.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pn.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and state == "list":
				if ev.button_index == MOUSE_BUTTON_LEFT: lst.i = k; act("right" if q[0] in ["mus", "sfx"] and ev.position.x > 120 else ("left" if q[0] in ["mus", "sfx"] else "ok"))
			elif ev is InputEventMouseMotion and state == "list" and lst.i != k: lst.i = k; list_draw.call_deferred())

func list_close() -> void:
	var b = list_back.pop_back(); state = b.state; play_sfx("blip")
	if state == "list": lst = b.lst; list_fill()
	else: show_scr("list", false); refresh_labels()

func list_act(a: String) -> void:
	var n = lst.rows.size(); var id: String = lst.rows[lst.i][0]
	match a:
		"up": lst.i = (lst.i + n - 1) % n; play_sfx("blip"); list_draw(); return
		"down": lst.i = (lst.i + 1) % n; play_sfx("blip"); list_draw(); return
		"back": list_close(); return
		"alt", "start": return
	var d = -1 if a == "left" else 1; var press = a == "ok"
	match id:
		"mus": mus_vol = posmod(mus_vol + 1, 11) if press else clampi(mus_vol + d, 0, 10); _apply_volume()
		"sfx": sfx_vol = posmod(sfx_vol + 1, 11) if press else clampi(sfx_vol + d, 0, 10); _apply_volume()
		"fs": toggle_fullscreen()
		"vib": pad.vibrate = not pad.vibrate; pad.buzz(0.5, 0.5, 0.2)
		"shake": shake_on = not shake_on
		"flash": flash_on = not flash_on
		"pads": pad.forced = posmod(pad.forced + 1 + d, 5) - 1; refresh_prompts()
		_:
			if not press: return
			play_sfx("select")
			if id == "back": list_close()
			elif id == "ctrl": do_menu("ctrl")
			elif id == "new!": list_back = []; show_scr("list", false); slot = slot_pick; new_game()
			elif id.begins_with("slot"): _slot_ok(int(id.substr(4)))
			elif id.begins_with("go"): list_back = []; show_scr("list", false); show_scr("pause", false); travel(int(id.substr(2)))
			return
	play_sfx("blip"); _save_settings(); list_fill()

func _slot_ok(i: int) -> void:
	if lst.kind == "slots_new" and load_save(i) != null: slot_pick = i; list_open("confirm"); return
	var fresh = lst.kind == "slots_new"; list_back = []; show_scr("list", false); slot = i
	if fresh: new_game()
	else: continue_game()

func travel(i: int) -> void:
	_leave(0); state = "play"; freeze = 0; fade_dir = 1; wipe_seed = randi() % 999; on_fade = func(): enter_room(i, 0)

func toggle_fullscreen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if is_full() else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if state == "list": list_fill()
	refresh_labels(); _save_settings()

# ---------- nós de desenho ----------
func _setup_nodes() -> void:
	vp = SubViewport.new(); vp.size = Vector2i(W, H); vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(vp)
	world = Node2D.new(); world.draw.connect(_draw_world); vp.add_child(world)
	glow_node = Node2D.new(); var m = CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; glow_node.material = m
	glow_node.draw.connect(_draw_glows); vp.add_child(glow_node)
	dark_rect = ColorRect.new(); dark_rect.size = Vector2(W, H); dark_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm = ShaderMaterial.new(); sm.shader = load("res://scripts/dark.gdshader"); dark_rect.material = sm; dark_rect.visible = false
	vp.add_child(dark_rect)
	top_node = Node2D.new(); top_node.draw.connect(_draw_top); vp.add_child(top_node)
	view = ColorRect.new(); view.size = Vector2(W, H); view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vm = ShaderMaterial.new(); vm.shader = load("res://scripts/view.gdshader"); vm.set_shader_parameter("world", vp.get_texture()); view.material = vm
	add_child(view)
	glow_tex = GradientTexture2D.new(); glow_tex.width = 64; glow_tex.height = 64; glow_tex.fill = GradientTexture2D.FILL_RADIAL
	glow_tex.fill_from = Vector2(0.5, 0.5); glow_tex.fill_to = Vector2(1.0, 0.5)
	var gr = Gradient.new(); gr.set_color(0, Color(1, 1, 1, 1)); gr.set_color(1, Color(1, 1, 1, 0)); gr.add_point(0.45, Color(1, 1, 1, 0.38)); glow_tex.gradient = gr
	for n in ["dag", "dag_chao", "dag_queda", "dag_olhos", "dag_mini", "boaz", "noa", "icabode", "sem", "nata", "passaro", "fogueira", "tirza", "ofer", "judite", "abner", "jubal", "lia", "zimri", "hadassa",
		"tijolo", "espelho", "olho", "farol", "facho", "ferro", "sombra", "chama", "vulto", "peregrino", "boaz_segura", "simbolos", "mural", "sino", "chave", "porta", "cadeado", "placa", "trocas", "grade", "brasa", "tocha", "glifos", "prece", "calado", "sussurro", "cristal", "cristal_off", "mola", "palavra", "lampada", "selo", "portao", "andaime", "balsa", "sem_corpo", "sem_mao", "sem_tijolo", "coracao"]:
		tex[n] = load("res://art/spr/" + n + ".png")
	for who in S.MOODS: for q in S.MOODS[who]: var f = "face_%s_%s" % [S.FACE[who], q]; tex[f] = load("res://art/spr/" + f + ".png")
	for k in S.FACE:
		var n = "face_" + S.FACE[k]
		tex[n] = load("res://art/spr/" + n + ".png")

# ---------- áudio ----------
func _setup_audio() -> void:
	for n in ["Musica", "Efeitos"]:
		AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	music = AudioStreamPlayer.new(); music.bus = "Musica"; add_child(music)
	music_old = AudioStreamPlayer.new(); music_old.bus = "Musica"; add_child(music_old)
	for k in 8:
		var a = AudioStreamPlayer.new(); a.volume_db = -4; a.bus = "Efeitos"; add_child(a); sfx_players.append(a)
	for n in ["jump", "walljump", "dash", "land", "die", "respawn", "spring", "crystal", "refill", "crumble", "word", "free", "talk", "blip", "select", "lamp", "hop", "tired", "seal", "gate", "slam", "roar", "aim", "beam", "gold", "hit", "brick", "bell", "key", "door", "plate", "tick", "wrong", "push", "thud", "press", "bars", "mirror", "eye", "torch", "gain", "hold", "mural", "knock"]:
		sfx[n] = load("res://audio/sfx_" + n + ".wav")

func play_sfx(n: String, pitch := 1.0) -> void:
	if muted or not sfx.has(n) or sfx_vol == 0: return
	var a = sfx_players[0]
	for q in sfx_players: if not q.playing: a = q; break
	a.stream = sfx[n]; a.pitch_scale = pitch * (randf_range(0.93, 1.07) if n == "talk" else 1.0); a.play()

var music_old: AudioStreamPlayer
var mus_tw: Tween
func play_music(n: String, xf := 0.9) -> void:
	if cur_music == n: return
	cur_music = n
	if mus_tw: mus_tw.kill()
	music_old.stop(); var q = music_old; music_old = music; music = q      # a que tocava some aos poucos enquanto a nova entra
	mus_tw = create_tween(); mus_tw.tween_property(music_old, "volume_db", -50.0, xf); mus_tw.tween_callback(music_old.stop)
	var st: AudioStreamOggVorbis = load("res://audio/music_" + n + ".ogg"); st.loop = n not in ["collapse"] and n not in Cenas.MUSICA.values()
	music.stream = st; music.volume_db = 0.0
	if not muted: music.play()

func stop_music(secs := 0.4) -> void:
	if mus_tw: mus_tw.kill()
	cur_music = ""; mus_tw = create_tween(); mus_tw.tween_property(music, "volume_db", -50.0, secs); mus_tw.tween_callback(music.stop)

func _apply_volume() -> void:
	for q in [["Musica", mus_vol], ["Efeitos", sfx_vol]]:
		var i = AudioServer.get_bus_index(q[0]); AudioServer.set_bus_mute(i, q[1] == 0); AudioServer.set_bus_volume_db(i, linear_to_db(pow(maxi(1, q[1]) / 10.0, 1.6)))

# ---------- interface ----------
func _lbl(txt: String, f: Font, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l = Label.new(); l.text = txt; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col); l.horizontal_alignment = align
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6)); l.add_theme_constant_override("shadow_offset_y", 1); l.add_theme_constant_override("shadow_offset_x", 0)
	return l

func _box(col: Color, border: Color, bw := 1, radius := 2) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new(); sb.bg_color = col; sb.border_color = border
	sb.set_border_width_all(bw); sb.set_corner_radius_all(radius); sb.set_content_margin_all(4)
	return sb

func _screen(name: String, bg: Color) -> Control:
	var c = ColorRect.new(); c.color = bg; c.set_anchors_preset(Control.PRESET_FULL_RECT); c.visible = false
	ui.add_child(c); scr[name] = c
	return c

func _setup_ui() -> void:
	var cl = CanvasLayer.new(); cl.layer = 10; add_child(cl)
	ui = Control.new(); ui.size = Vector2(W, H); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(ui)
	font_px = FontVariation.new(); font_px.base_font = load("res://fonts/PixelifySans.ttf"); font_px.variation_opentype = {"wght": 500}
	font_vt = load("res://fonts/VT323.ttf")
	font_vt.fallbacks = [pad.font]; font_px.fallbacks = [pad.font]
	var thm = Theme.new(); thm.default_font = font_px; ui.theme = thm
	# HUD
	hud_l = _lbl("", font_vt, 11, INK, HORIZONTAL_ALIGNMENT_LEFT); hud_l.position = Vector2(5, 0); ui.add_child(hud_l)
	hud_r = _lbl("", font_vt, 11, INK, HORIZONTAL_ALIGNMENT_RIGHT); hud_r.position = Vector2(W - 205, 0); hud_r.size = Vector2(200, 10); ui.add_child(hud_r)
	# aviso de palavra
	toast_big = _lbl("", font_vt, 20, GOLD); toast_big.position = Vector2(0, 22); toast_big.size = Vector2(W, 18); ui.add_child(toast_big)
	toast_small = _lbl("", font_vt, 11, INK); toast_small.position = Vector2(0, 39); toast_small.size = Vector2(W, 12); ui.add_child(toast_small)
	# dica
	hint_panel = PanelContainer.new(); hint_panel.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0.6), Color(0, 0, 0, 0), 0, 2))
	hint_lbl = _lbl("", font_vt, 10, INK); hint_panel.add_child(hint_lbl); ui.add_child(hint_panel)
	# cartão do andar
	card = Control.new(); card.set_anchors_preset(Control.PRESET_FULL_RECT); card.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(card)
	var cbg = ColorRect.new(); cbg.color = Color(0, 0, 0, 0.72); cbg.position = Vector2(0, 40); cbg.size = Vector2(W, 72); card.add_child(cbg)
	card_n = _lbl("", font_vt, 11, DIM); card_n.position = Vector2(0, 46); card_n.size = Vector2(W, 12); card.add_child(card_n)      # números só na fonte do placar: na outra, 5 parece S
	card_t_lbl = _lbl("", font_px, 28, GOLD); card_t_lbl.position = Vector2(0, 58); card_t_lbl.size = Vector2(W, 32); card.add_child(card_t_lbl)
	card_t_lbl.add_theme_color_override("font_shadow_color", Color("#3a1a10")); card_t_lbl.add_theme_constant_override("shadow_offset_y", 2)
	card_s = _lbl("", font_px, 9, INK); card_s.position = Vector2(0, 92); card_s.size = Vector2(W, 12); card.add_child(card_s)
	card.modulate.a = 0
	# vida do chefe
	boss_box = Control.new(); boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(boss_box)
	var bn = _lbl("SEM, O PRIMEIRO A CRER", font_px, 8, GOLD); bn.position = Vector2(0, 160); bn.size = Vector2(W, 10); boss_box.add_child(bn)
	boss_pips = _lbl("", font_px, 8, INK); boss_pips.position = Vector2(0, 170); boss_pips.size = Vector2(W, 10); boss_box.add_child(boss_pips); boss_box.visible = false
	# diálogo
	dlg_panel = PanelContainer.new(); dlg_panel.add_theme_stylebox_override("panel", _box(Color("#140c10ee"), Color("#6b4a3a"), 2, 3))
	dlg_panel.position = Vector2(8, 128); dlg_panel.size = Vector2(W - 16, 50); dlg_panel.custom_minimum_size = Vector2(W - 16, 50)
	var hb = HBoxContainer.new(); hb.add_theme_constant_override("separation", 6); dlg_panel.add_child(hb)
	dlg_face = TextureRect.new(); dlg_face.custom_minimum_size = Vector2(40, 40); dlg_face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dlg_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; dlg_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; dlg_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hb.add_child(dlg_face)
	var vb = VBoxContainer.new(); vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; vb.add_theme_constant_override("separation", -2); hb.add_child(vb)
	dlg_who = _lbl("", font_vt, 11, GOLD, HORIZONTAL_ALIGNMENT_LEFT); vb.add_child(dlg_who)
	dlg_txt = _lbl("", font_vt, 11, INK, HORIZONTAL_ALIGNMENT_LEFT); dlg_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dlg_txt.custom_minimum_size = Vector2(W - 70, 30); vb.add_child(dlg_txt)
	dlg_panel.visible = false; ui.add_child(dlg_panel)
	dlg_tip = _lbl("", font_vt, 9, DIM, HORIZONTAL_ALIGNMENT_RIGHT); dlg_tip.size = Vector2(150, 10); dlg_tip.visible = false; ui.add_child(dlg_tip)
	dlg_bar = ColorRect.new(); dlg_bar.color = GOLD; dlg_bar.size = Vector2(0, 1); dlg_bar.visible = false; ui.add_child(dlg_bar)
	# o que B faz aqui
	prompt = PanelContainer.new(); var pb = _box(Color("#140c10d8"), Color("#8a5a34"), 1, 2); pb.set_content_margin_all(1); pb.content_margin_left = 3; pb.content_margin_right = 3; prompt.add_theme_stylebox_override("panel", pb)
	prompt_lbl = _lbl("", font_vt, 10, INK); prompt.add_child(prompt_lbl); prompt.visible = false; ui.add_child(prompt)
	# título
	var ti = _screen("title", Color(0, 0, 0, 0)); ti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h1 = TextureRect.new(); h1.texture = load("res://art/spr/logo.png"); h1.position = Vector2((W - h1.texture.get_width()) / 2, 6); h1.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; ti.add_child(h1)
	var mb = Panel.new(); mb.add_theme_stylebox_override("panel", _box(Color("#1a0f1ed8"), Color("#c98a3a"), 1, 3)); mb.position = Vector2(98, 78); mb.size = Vector2(124, 86); ti.add_child(mb)
	var sub = _lbl("Aquele que Traz a Luz", font_px, 9, INK); sub.position = Vector2(0, 62); sub.size = Vector2(W, 12); ti.add_child(sub)
	menus.title = _menu(ti, [["cont", "Continuar"], ["new", "Nova jornada"], ["options", "Opções"], ["credits", "Créditos"], ["quit_game", "Sair do jogo"]], 87, "title")
	tip_lbl = _lbl("", font_vt, 11, INK); tip_lbl.position = Vector2(0, 168); tip_lbl.size = Vector2(W, 12); ti.add_child(tip_lbl)
	# pausa
	var pa = _screen("pause", Color("#0b0709d0"))
	var ph = _lbl("Pausa", font_px, 22, GOLD); ph.position = Vector2(0, 14); ph.size = Vector2(W, 26); pa.add_child(ph)
	menus.pause = _menu(pa, [["resume", "Continuar"], ["map", "Mapa do andar"], ["floors", "Andares"], ["diary", "Diário"], ["retry", "Recomeçar sala"], ["assist", "Assistência: desligada"], ["options", "Opções"], ["quit", "Voltar ao título"]], 44, "pause")
	# controles
	var ct = _screen("ctrl", Color("#0b0709"))
	var chh = _lbl("Controles", font_px, 20, GOLD); chh.position = Vector2(0, 6); chh.size = Vector2(W, 24); ct.add_child(chh)
	for c in 2:
		var h = _lbl(["Teclado", "Controle"][c], font_px, 7, DIM); h.position = Vector2([118, 214][c], 32); h.size = Vector2(92, 10); ct.add_child(h)
	_setup_ctrl(ct)
	ctrl_tip = _lbl("", font_vt, 11, DIM); ctrl_tip.position = Vector2(0, 169); ctrl_tip.size = Vector2(W, 12); ct.add_child(ctrl_tip)
	# diário
	var di = _screen("diary", Color("#0b0709"))
	diary_h = _lbl("", font_px, 14, GOLD); diary_h.position = Vector2(0, 6); diary_h.size = Vector2(W, 18); di.add_child(diary_h)
	diary_box = Control.new(); diary_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; di.add_child(diary_box)
	di.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: act("back"))
	diary_tip = _lbl("", font_vt, 11, DIM); diary_tip.position = Vector2(0, 170); diary_tip.size = Vector2(W, 12); di.add_child(diary_tip)
	# lista
	var li = _screen("list", Color("#0b0709"))
	list_title = _lbl("", font_px, 18, GOLD); list_title.position = Vector2(0, 8); list_title.size = Vector2(W, 22); li.add_child(list_title)
	list_note = _lbl("", font_vt, 11, INK); list_note.position = Vector2(0, 52); list_note.size = Vector2(W, 12); li.add_child(list_note)
	list_box = Control.new(); list_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; li.add_child(list_box)
	list_tip = _lbl("", font_vt, 11, DIM); list_tip.position = Vector2(0, 170); list_tip.size = Vector2(W, 12); li.add_child(list_tip)
	# créditos
	var cs = _screen("credits", Color("#0b0709")); cs.clip_contents = true
	credits_box = VBoxContainer.new(); credits_box.size = Vector2(W - 40, 10); credits_box.add_theme_constant_override("separation", 2); credits_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; cs.add_child(credits_box)
	cs.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: act("ok"))
	# final
	var en = _screen("end", Color(0.1, 0.05, 0.1, 0.42))
	end_box = VBoxContainer.new(); end_box.position = Vector2(30, 0); end_box.size = Vector2(W - 60, H); end_box.alignment = BoxContainer.ALIGNMENT_CENTER; en.add_child(end_box)
	en.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: end_next())

func _menu(parent: Control, items: Array, y: int, mname: String) -> VBoxContainer:
	var v = VBoxContainer.new(); v.position = Vector2(0, y); v.size = Vector2(W, 100); v.add_theme_constant_override("separation", 0)
	parent.add_child(v)
	for it in items:
		var b = Button.new(); b.text = it[1]; b.set_meta("a", it[0]); b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", font_px); b.add_theme_font_size_override("font_size", 9)
		b.add_theme_color_override("font_color", INK); b.add_theme_color_override("font_hover_color", Color("#1a0f0a"))
		b.add_theme_color_override("font_pressed_color", Color("#1a0f0a")); b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.3))
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.custom_minimum_size = Vector2(110, 13)
		var on = _box(GOLD, GOLD, 0, 2); on.set_content_margin_all(1)
		var off = StyleBoxEmpty.new()
		b.add_theme_stylebox_override("normal", off); b.add_theme_stylebox_override("hover", on); b.add_theme_stylebox_override("pressed", on)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new()); b.add_theme_stylebox_override("disabled", off)
		b.set_meta("on", on)
		b.pressed.connect(func(): sel[mname] = menu_buttons(mname).find(b); menu_draw(mname); do_menu(b.get_meta("a")))
		b.mouse_entered.connect(func(): if not b.disabled: sel[mname] = menu_buttons(mname).find(b); menu_draw(mname))
		v.add_child(b)
	return v

func menu_buttons(m: String) -> Array:
	return menus[m].get_children().filter(func(b): return not b.disabled)

func menu_move(m: String, d: int) -> void:
	var bs = menu_buttons(m)
	sel[m] = (sel[m] + d + bs.size()) % bs.size(); menu_draw(m); play_sfx("blip")

func menu_draw(m: String) -> void:
	var bs = menu_buttons(m)
	for b in menus[m].get_children():
		var on = bs.size() > sel[m] and bs[sel[m]] == b
		b.add_theme_stylebox_override("normal", b.get_meta("on") if on else StyleBoxEmpty.new())
		b.add_theme_color_override("font_color", Color("#1a0f0a") if on else INK)

func refresh_labels() -> void:
	for m in menus:
		for b in menus[m].get_children():
			var a = b.get_meta("a")
			if a == "assist": b.text = "Assistência: " + ("impulso infinito" if assist else "desligada")
			elif a == "cont": b.visible = last_slot() >= 0; b.disabled = not b.visible

func show_scr(n: String, on: bool) -> void:
	scr[n].visible = on
	if on: ui.move_child(scr[n], -1)                       # a tela aberta por último fica por cima

func do_menu(a: String) -> void:
	play_sfx("select")
	match a:
		"new":
			list_open("slots_new")                            # o cursor já vem na primeira vazia
			for i in SLOTS: if load_save(i) == null: lst.i = i; list_draw(); break
		"cont":
			var last = last_slot()
			if last < 0: refresh_labels(); return
			if range(SLOTS).filter(func(i): return load_save(i) != null).size() == 1: slot = last; continue_game(); return
			list_open("slots_cont")                           # o cursor já vem na jogada por último
			for k in lst.rows.size(): if lst.rows[k][0] == "slot%d" % last: lst.i = k
			list_draw()
		"options", "floors": list_open(a)
		"credits": show_credits("title")
		"ctrl":
			ctrl_back = state; state = "ctrl"; ctrl_row = 0; ctrl_col = 1 if using_pad else 0; ctrl_draw(); show_scr("ctrl", true); refresh_prompts()
		"diary", "map":
			state = "diary"; diary_pg = 1 if a == "diary" else 0; diary_draw(); show_scr("diary", true)
		"resume":
			state = "play"; show_scr("pause", false)
		"retry":
			state = "play"; show_scr("pause", false)
			if room.solved: Phys.reset_room(room); Phys.solve(room); mem[room.id] = {"s": true, "pg": Phys.save_prog(room)}
			else: mem.erase(room.id); entry = 0
			die(true)
		"assist":
			assist = not assist; refresh_labels(); write_save()
		"quit":
			write_save(); show_scr("pause", false); to_title()
		"quit_game":
			get_tree().quit()

func continue_game() -> void:
	var d = load_save()
	if d == null: to_title(); return
	_use_save(d); show_scr("title", false)
	if done: enter_room(room_index("0-3"), 0, false); toast("Antes da queda", "todos os andares estão abertos em Pausa, Andares")
	else: enter_room(idx, entry, true)

func new_game() -> void:
	assist = false; words = {}; deaths = 0; frames = 0; talked = {}; picks = {}; mem = {}; seen = {}; murals = {}; has_dash = false; idx = 0; entry = 0; top = 0; done = false
	show_scr("title", false); start_fall()

func to_title() -> void:
	boss = null; boss_box.visible = false; state = "title"; show_scr("title", true); hud_l.visible = false; hud_r.visible = false; dlg_panel.visible = false
	refresh_labels(); sel.title = 0; menu_draw("title"); play_music("title"); cine = null; list_back = []; wake_t = -1; shake = 0; boaz.on = false; slide = {}; prompt.visible = false
	cena = {}; cena_em = 0; room = null; p = null; _set_pal("sand"); title_room = true; card_t = 0; card.modulate.a = 0; hint_t = 0; toast_t = 0
	dark_rect.visible = false; _load_bg("sand"); refresh_prompts()

# ---------- salvamento ----------
# A sala é guardada pelo nome. Grava-se num arquivo à parte, que só então toma o lugar do anterior; o anterior fica como reserva.
func room_index(id) -> int:
	for i in ROOMS.size(): if ROOMS[i].def.id == str(id): return i
	return -1

func _read_json(path: String):
	if not FileAccess.file_exists(path): return null
	var j = JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK: return null
	return j.data if j.data is Dictionary else null

func save_path(i: int) -> String: return SAVE_PATH if i == 0 else "user://save5_%d.json" % (i + 1)

# jornada gravada por último; -1 se não há nenhuma
func last_slot() -> int:
	var best = -1; var when = -1
	for i in SLOTS:
		if load_save(i) == null: continue
		var t = maxi(FileAccess.get_modified_time(save_path(i)), FileAccess.get_modified_time(save_path(i) + ".bak"))
		if t > when or (t == when and i == slot): best = i; when = t
	return best

func load_save(i: int = slot):
	for path in [save_path(i), save_path(i) + ".bak"]:
		var d = _read_json(path)
		if d == null or room_index(d.get("room", "")) < 0: continue
		for q in ["words", "talked", "seen", "murals"]: if not d.get(q) is Array: d[q] = []
		for q in ["picks", "mem"]: if not d.get(q) is Dictionary: d[q] = {}
		for q in ["deaths", "frames", "door"]: if not (d.get(q) is float or d.get(q) is int): d[q] = 0
		return d
	return null

func _use_save(d: Dictionary) -> void:
	idx = room_index(d.room); top = maxi(0, room_index(d.get("top", d.room))); words = {}; talked = {}; picks = {}; mem = {}; seen = {}; murals = {}
	entry = clampi(int(d.door), 0, maxi(0, ROOMS[idx].def.doors.size() - 1))
	var ok = {}
	for q in ROOMS: var rm = Phys.make_room(q.def); for w in rm.words: ok[w.id] = true
	for w in d.words: if ok.has(w): words[w] = true
	for k in d.talked: if k is String: talked[k] = true
	for k in d.seen: if room_index(k) >= 0: seen[k] = true
	for k in d.murals: if k is float: murals[int(k)] = true
	for k in d.picks: if d.picks[k] is float: picks[k] = clampi(int(d.picks[k]), 0, 1)
	for k in d.mem:                                       # sala guardada: só vale se combinar com a sala de agora
		if room_index(k) < 0 or not d.mem[k] is Dictionary: continue
		var good = _prog_ok(Phys.make_room(ROOMS[room_index(k)].def), d.mem[k].get("pg")); var sv: bool = d.mem[k].get("s") == true
		if good or sv: mem[k] = {"s": sv, "pg": d.mem[k].pg if good else null}
	deaths = maxi(0, int(d.deaths)); frames = maxi(0, int(d.frames)); assist = d.get("assist") == true; done = d.get("done") == true; has_dash = d.get("dash") == true

func _prog_ok(r, v) -> bool:
	if not v is Dictionary: return false
	var num = func(q): return q is float or q is int
	var yes = func(q): return q is bool
	for q in [["s", r.seals, yes], ["k", r.keyo, yes], ["d", r.locks, yes], ["to", r.torches, yes], ["ga", r.gates, yes], ["sh", r.shade, yes], ["m", r.mirrors, num], ["mt", r.movers, num], ["bz", [0, 0, 0], num],
		["b", r.blocks, func(z): return z is Array and z.size() == 2 and z.all(num)], ["pi", r.enemies.filter(func(e): return e.kind == "pilgrim"), func(z): return z is Array and z.size() == 3 and num.call(z[0]) and num.call(z[1]) and z[2] is bool]]:
		if not v.get(q[0]) is Array or v[q[0]].size() != q[1].size() or not v[q[0]].all(q[2]): return false
	return ["g", "n", "bt"].all(func(k): return num.call(v.get(k))) and ["o", "tog", "v"].all(func(k): return v.get(k) is bool)

func write_save() -> void:
	if no_talk and testing: return
	var path = save_path(slot); var f = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null: push_warning("não foi possível salvar"); return
	f.store_string(JSON.stringify({"v": 5, "room": ROOMS[idx].def.id, "door": entry, "top": ROOMS[top].def.id, "words": words.keys(), "deaths": deaths, "frames": frames, "talked": talked.keys(), "picks": picks, "mem": mem, "seen": seen.keys(), "murals": murals.keys(), "dash": has_dash, "assist": assist, "done": done}))
	f.close()
	var d = DirAccess.open("user://")
	if d.file_exists(path) and _read_json(path) != null: d.rename(path, path + ".bak")
	d.rename(path + ".tmp", path)

func _save_settings() -> void:
	var f = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"binds": binds, "music": mus_vol, "sfx": sfx_vol, "vibrate": pad.vibrate, "shake": shake_on, "flash": flash_on, "pads": pad.forced, "fullscreen": is_full()}))

func _load_settings() -> void:
	var s = _read_json(SETTINGS_PATH)
	if s == null: _apply_volume(); return
	var num = func(k, d, a, b): return clampi(int(s[k]), a, b) if s.get(k) is float else d
	mus_vol = num.call("music", 7, 0, 10); sfx_vol = num.call("sfx", 8, 0, 10); pad.forced = num.call("pads", -1, -1, 3)
	pad.vibrate = s.get("vibrate") != false; shake_on = s.get("shake") != false; flash_on = s.get("flash") != false; _apply_volume()
	var sb = s.get("binds", {})
	for a in binds:                                       # só aceita o que estiver completo e válido
		if sb is Dictionary and sb.has(a) and sb[a] is Dictionary:
			for dev in ["k", "j"]:
				var v = sb[a].get(dev, [])
				if not v is Array: continue
				var good = v.filter(func(q): return (q is float and q > 0) if dev == "k" else (q is String and _good_code(q)))
				if not good.is_empty(): binds[a][dev] = good.map(func(q): return int(q) if dev == "k" else q)
	if sb is Dictionary and not sb.has("call"): _old_binds()
	if s.get("fullscreen") == true: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _good_code(c: String) -> bool:
	if c.length() < 2: return false
	if c[0] == "b": return c.substr(1).is_valid_int() and int(c.substr(1)) in range(0, 128)
	return c[0] == "a" and c.right(1) in ["+", "-"] and c.substr(1, c.length() - 2).is_valid_int() and int(c.substr(1, c.length() - 2)) in range(0, 10)

# ---------- cenas ----------
func start_fall() -> void:
	idx = 0; room = null; p = null; cine = Cenas.new(self, "fall"); state = "cine"; hud_l.visible = false; hud_r.visible = false; fade = 1.0; fade_dir = -1
	play_music("abertura", 0.05)

func fall_end() -> void:
	cine = null; enter_room(0, 0, false); fade = 0; fade_dir = 0; hud_l.visible = false; hud_r.visible = false; hint_t = 0
	state = "wake"; wake_t = 0; flash = 1.0 if flash_on else 0.35; shake = 30; pad.buzz(0.8, 1.0, 0.7)

func start_collapse() -> void:
	cine = Cine.new(self, "collapse"); state = "cine"; hud_l.visible = false; hud_r.visible = false; dark_rect.visible = false; shake = 0; play_music("collapse", 0.3)

func cine_skip() -> void:
	if cine == null: return
	if cine.kind == "fall" and music.playing: music.seek(cine.end / 60.0 - 0.03)      # quem pula a abertura ainda ouve o impacto
	cine.t = cine.end - 1

# As cenas do meio da jornada (cenas.gd) passam uma vez só. Terminada ou pulada a cena, o jogo segue de onde estava, ou em `then`.
var cena := {}
var cena_em := 0            # quadros que faltam para abrir a cena marcada
var cena_qual := ""
func play_scene(k: String, then := Callable()) -> void:
	cena_em = 0
	if no_talk or talked.has("cena_" + k):
		if then.is_valid(): then.call()
		return
	cena = {"k": k, "then": then, "music": cur_music, "hint": hint_t}
	cine = Cenas.new(self, k); state = "cine"; ok_hold = 0; hud_l.visible = false; hud_r.visible = false; dark_rect.visible = false; prompt.visible = false; hint_t = 0; card_t = 0; toast_t = 0; shake = 0; fade = 0.0; fade_dir = 0; pad.stop()
	play_music(Cenas.MUSICA[k], 0.6)

func scene_end() -> void:
	var c = cena; cena = {}; cine = null; talked["cena_" + str(c.k)] = true; shake = 0; ok_hold = 0; state = "play"
	if c.then.is_valid(): c.then.call(); return
	hud_l.visible = true; hud_r.visible = true; hint_t = c.hint; fade = 1.0; fade_dir = -1; wipe_seed = randi() % 999; play_music(c.music, 1.2)
	p.pj = true; p.pd = true; p.pu = true; call_was = true; write_save()
	if c.k == "boaz": toast("Boaz agora sobe com você", tr_("{k:call} chama Boaz, ou pede que ele fique"))

# marca a cena para daqui a n quadros, assim que Dag estiver em pé
func scene_soon(k: String, n: int) -> void: if not no_talk and not talked.has("cena_" + k): cena_qual = k; cena_em = n

var credits_box: VBoxContainer
var credits_y = 0.0
var credits_to = ""
func show_credits(back: String) -> void:
	for c in credits_box.get_children(): c.queue_free()
	for q in S.CREDITS:
		if q[0] != "": var sp = Control.new(); sp.custom_minimum_size = Vector2(0, 10); credits_box.add_child(sp)
		for k in 2:
			if q[k] == "": continue
			var big = k == 0 and q[1] == ""; var l = _lbl(q[k], font_vt, (20 if big else 11) if k == 0 else 12, GOLD if k == 0 else INK); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(W - 40, 0); credits_box.add_child(l)
	credits_to = back; credits_y = 130.0; credits_box.position = Vector2(20, credits_y); state = "credits"; show_scr("credits", true); play_music("title")

func credits_close() -> void:
	show_scr("credits", false); show_scr("end", false); to_title()

func act(a: String) -> void:
	match state:
		"title":
			if a == "up": menu_move("title", -1)
			elif a == "down": menu_move("title", 1)
			elif a == "ok" or a == "start":
				var bs = menu_buttons("title"); if bs.size() > sel.title: do_menu(bs[sel.title].get_meta("a"))
		"pause":
			if a == "up": menu_move("pause", -1)
			elif a == "down": menu_move("pause", 1)
			elif a == "start": do_menu("resume")
			elif a == "ok":
				var bs = menu_buttons("pause"); if bs.size() > sel.pause: do_menu(bs[sel.pause].get_meta("a"))
			elif a == "back": do_menu("resume")
		"ctrl":
			ctrl_act(a)
		"diary":
			if a in ["back", "ok", "start"]: state = "pause"; show_scr("diary", false); play_sfx("blip")
			elif a in ["left", "right"]: diary_pg += 1 if a == "right" else -1; diary_draw(); play_sfx("blip")
		"list": list_act(a)
		"cine":
			if a == "ok":
				ok_hold = 1
				if cine is Cenas: cine.aviso()
				else: toast("", "Segure para pular")
		"credits": if a in ["ok", "back"]: credits_close()
		"play":
			if a == "start" or a == "back":
				if fade_dir == 1: return
				state = "pause"; sel.pause = 0; refresh_labels(); menu_draw("pause"); show_scr("pause", true); pad.stop()
		"dialog":
			if dlg.has("ch_i") and a in ["up", "down"]:
				dlg.ch_i = posmod(dlg.ch_i + (1 if a == "down" else -1), dlg.opts.size()); play_sfx("blip"); choice_draw()
			elif a == "ok": ok_hold = 1; dlg_next()
		"end":
			if a == "ok": end_next()

# ---------- salas ----------
func _set_pal(n: String) -> void:
	pal_name = n; P = {}
	for k in PALS[n]:
		P[k] = PALS[n][k] if k == "amb" else Color(PALS[n][k])

func _load_bg(n: String) -> void:
	bg_tex = []
	for i in 4: bg_tex.append(load("res://art/bg/%s_%d.png" % [n, i]))

func cam_goal() -> Vector2:
	var c = Vector2(p.x + 3 + p.facing * 14 - W / 2.0, p.y + 5 - H / 2.0)
	return Vector2(clampf(c.x, 0, room.w * T - W), clampf(c.y, 0, room.h * T - H))

func _at(i: int) -> Vector2:
	var q = ROOMS[i].def.at; return Vector2(q[0], q[1]) * T

func _new_dag() -> void:
	p = Phys.make_player(room, entry); p.max_dashes = 1 if has_dash else 0; p.dashes = p.max_dashes

# põe na sala o que já tinha sido feito nela
func _remember() -> void:
	room.has_boaz = with_boaz()
	var m = mem.get(room.id)
	if m == null: return
	if m.pg != null: Phys.load_prog(room, m.pg)
	if m.s: Phys.solve(room); Phys.cast_light(room)

# Boaz entra no andar 2, fica com o irmão no 5 e volta no 7
func with_boaz() -> bool:
	return talked.has("boaz2") and (not talked.has("fica") or talked.has("boaz7")) and int(ROOMS[idx].def.get("solo", 0)) == 0 and not room.boss and not room.final

# Dag chega à sala i pela porta dada. show_card: nome do andar (null = só na primeira visita)
func enter_room(i: int, door := 0, show_card = null, sliding := false) -> void:
	var R: Dictionary = ROOMS[i]; var news: bool = R.first and not seen.has(R.def.id)
	cena_em = 0; idx = i; entry = clampi(door, 0, maxi(0, R.def.doors.size() - 1)); seen[R.def.id] = true; cine = null; wake_t = -1; slide = {}
	if not R.def.get("sec", 0): top = maxi(top, i)
	room = Phys.make_room(R.def)
	for k in room.words.size():
		var w = room.words[k]; w.info = R.words[k] if k < R.words.size() else ["?", "?"]
		if words.has(w.id): w.got = true
	Phys.reset_room(room); _remember()
	if entry == 1 and not room.solved and not room.boss: Phys.solve(room)      # quem chega pela saída já passou por aqui: a grade não fecha em cima de Dag
	_new_dag()
	_set_people(R.def); cidade.enter()
	boaz_along = sliding and boaz.follows() and room.has_boaz      # vem andando; senão (segurava um lugar, ou a tela fechou) já aparece ao lado de Dag
	if not boaz_along:
		boaz.setup(room.has_boaz, room, p)
		if not sliding: boaz.a = 1.0
	_set_pal(R.floor.pal); title_room = false
	_load_bg("heart" if room.final else R.floor.pal); room_tex = load("res://art/rooms/" + R.def.id + ".png")
	check = null; gate_t = 40 if room.open else 0; near_who = null; call_t = 0; plate_t = 0; mural_t = 60 if R.def.has("mural") and murals.has(int(R.def.mural.n)) else 0
	boss = null; boss_box.visible = false
	if room.boss:
		if talked.has("boss"): _open_summit()
		else: boss = Boss.new(); boss.seed_ = bot_seed if no_talk else randi() % 100000
	hud_l.visible = true; hud_r.visible = true; show_scr("title", false); dlg_panel.visible = false; dlg = null; dead_t = 0
	if not sliding:
		cam = cam_goal(); ghosts = []; rings = []; parts = []; trail = []; scarf = []; amb = []; sq = Vector2.ONE; hitstop = 0
		for k in 40: amb.append(_new_amb(true))
		state = "play"; fade = 1.0; fade_dir = -1; dark_rect.visible = room.dark
		play_music("heart" if room.final else ("sinar" if R.floor.pal == "ruin" else R.floor.pal))
	if (news and show_card != false) or show_card == true:
		show_card_for(R.floor); freeze = 100
	hint_t = 0
	if S.HINTS.has(R.def.id) and not room.solved: say_hint(S.HINTS[R.def.id])
	write_save(); hud()

func say_hint(txt: String, secs := 7.0) -> void:
	hint_raw = txt; hint_t = int(secs * 60); _place_hint()

# ao sair: sala vencida fica como está; pela metade, recomeça (menos quando se entra numa porta lateral)
func _leave(door: int) -> void:
	if room == null or room.boss or room.final: return
	var lone: bool = room.doors.size() == 1 and room.words.all(func(w): return w.got)
	if door == 1 or lone: Phys.solve(room)
	if room.solved or door >= 2: mem[room.id] = {"s": room.solved, "pg": Phys.save_prog(room)}
	else: mem.erase(room.id)

const SLIDE := 24
# atravessa a porta: a câmera desliza e Dag segue com a mesma velocidade
func cross() -> void:
	var d = room.doors[p.door]; var to = room_index(d.to); var dag = p
	if to < 0: p.exited = false; p.door = -1; return
	_leave(p.door)
	if ROOMS[to].floor != ROOMS[idx].floor or d.s == "":
		fade_dir = 1; wipe_seed = randi() % 999; on_fade = func(): enter_room(to, d.d)
		if ROOMS[to].def.id == "1-1" and p.door == 1: on_fade = func(): play_scene("torre", func(): enter_room(to, d.d))
		return
	var from = {"room": room, "tex": room_tex, "idx": idx, "people": people, "lights": lights, "gate": gate_t, "cam": cam, "mural": mural_t}; var sh = _at(idx) - _at(to)
	enter_room(to, d.d, false, true)
	var spot = Vector2(p.x, p.y); var w = Vector2(dag.x, dag.y) + sh
	for q in parts + ghosts + rings: q.x += sh.x; q.y += sh.y
	for i in scarf.size(): scarf[i] += sh
	if boaz_along: boaz.shift(sh, SLIDE, d.s)
	dag.exited = false; dag.door = -1; dag.push = 0; dag.coyote = 0; p = dag
	slide = {"k": 0, "from": from, "sh": sh, "c0": from.cam + sh, "hop": []}
	if d.s in ["L", "R"]:
		p.x = clampf(w.x, 1, room.w * T - p.w - 1); p.y = w.y
		for q in 90:
			if not Phys.solid_rect(room, p.x, w.y + q, p.w, p.h): p.y = w.y + q; break
			if not Phys.solid_rect(room, p.x, w.y - q, p.w, p.h): p.y = w.y - q; break
		slide.c1 = cam_goal()
	else:                                                      # pelo vão: Dag salta (ou cai) até o chão firme ao lado dele
		p.vx = 0; p.vy = 0; p.dash_t = 0; p.climbing = false; p.wj_force = 0; slide.hop = [w, spot]; p.x = spot.x; p.y = spot.y; slide.c1 = cam_goal(); p.x = w.x; p.y = w.y
	cam = slide.c0; state = "slide"

func _step_slide() -> void:
	slide.k += 1; var u = slide.k / float(SLIDE); cam = slide.c0.lerp(slide.c1, smoothstep(0, 1, u))
	if not slide.hop.is_empty():
		var a: Vector2 = slide.hop[0]; var b: Vector2 = slide.hop[1]; p.x = lerpf(a.x, b.x, smoothstep(0.35, 1.0, u)); p.facing = 1 if b.x > a.x else (-1 if b.x < a.x else p.facing); p.on_ground = false
		if b.y < a.y: p.y = lerpf(a.y, b.y, minf(1.0, u * 1.5)) - sin(clampf(u * 1.5 - 0.5, 0, 1) * PI) * 9.0; p.vy = -1.0 if u < 0.6 else 1.0
		else: p.y = lerpf(a.y, b.y, u * u); p.vy = 2.0
	boaz.record(room, p, _dag_frame(p))
	if slide.k < SLIDE: return
	if not slide.hop.is_empty(): p.x = slide.hop[1].x; p.y = slide.hop[1].y; p.vx = 0; p.vy = 0; p.on_ground = true; play_sfx("land"); dust(p.x + 3, p.y + p.h, 6); sq = Vector2(1.25, 0.75)
	p.dashes = p.max_dashes; slide = {}; state = "play"

func _place_hint() -> void:
	hint_lbl.text = tr_(hint_raw); hint_panel.reset_size(); hint_panel.position = Vector2((W - hint_panel.size.x) / 2, 20 if room != null and room.boss else H - hint_panel.size.y - 6)

# ---------- gente ----------
var people: Array = []       # quem está na sala: {id, x, feet, a}
var near_who = null
var mural_t = 0              # luz subindo no mural
var lights: Array = []       # lampiões da cidade
func city_stage() -> int:
	var f = int(ROOMS[top].floor.n); return 2 if f >= 8 or done else (1 if f >= 4 else 0)

func _floor_n(i: int) -> int: return int(ROOMS[i].floor.n)

# quem está aqui agora
func _here(id: String) -> bool:
	match id:
		"boaz0": return not talked.has("boaz2") and _floor_n(top) < 2
		"boaz2": return not talked.has("boaz2")
		"boaz5": return talked.has("fica") and not talked.has("boaz7")
		"boaz7": return not talked.has("boaz7")
		"sem4": return _floor_n(top) <= 4
		"sem8": return _floor_n(top) <= 8
		"boaz10": return not talked.has("boaz10")
		"vulto": return not talked.has("vulto" + ROOMS[idx].def.id)
	return true

func _set_people(def: Dictionary) -> void:
	people = []; lights = []
	for q in def.get("who", []):                              # [quem, coluna (ou três: chegada, andar 4, andar 8), linha, lado para onde olha]
		var id: String = q[0]
		if not _here(id): continue
		var tx = int(q[1][city_stage()] if q[1] is Array else q[1]); var ty = int(q[2]) if q.size() > 2 else room.h - 1
		if tx < 0: continue
		while ty > 0 and room.grid[ty][tx] == "#": ty -= 1
		people.append({"id": id, "x": tx * T + 4.0, "feet": (ty + 1) * T, "a": 1.0, "go": 0, "f": int(q[3][city_stage()] if q[3] is Array else q[3]) if q.size() > 3 else 0})
	if S.FIRES.has(def.id): for n in room.npcs: people.append({"id": S.FIRES[def.id], "x": n.x + 4.0, "feet": n.y + 8, "a": 1.0, "go": 0, "f": 0})
	for q in def.get("deco", []):
		if q[0] == "lamp": lights.append({"x": q[1] * T + 4.0, "y": (q[2] + 1 - q[4]) * T + 6.0, "on": city_stage() >= (1 if lights.size() % 2 == 0 else 2)})

# conversa que vale agora para quem está na sala
func _say(id: String) -> String:
	if id == "boaz9" or id.begins_with("fogo"):              # na fogueira conversa-se com Boaz do lado; a do andar 6 é a de Dag sem ele
		if (id == "fogo6") == boaz.follows(): return ""
	if id == "icabode" and not murals.has(8): return ""      # só conversa quando há o que olhar
	var d = ""
	for q in S.TALK.get(id, []): if _floor_n(top) >= int(q[0]): d = q[1]
	return d


func show_card_for(f: Dictionary) -> void:
	card_n.text = "Andar %d de 10" % int(f.n) if f.n > 0 else "Ao pé da torre"; card_t_lbl.text = f.name; card_s.text = f.sub
	card_t = 210



func _open_summit() -> void:
	# o sopro de Sem ergue Dag até o cume
	room.open = true; gate_t = 40
	room.winds = [{"x": 16, "y": -2, "w": 8, "h": 21, "up": 1}]

func die(silent := false) -> void:
	if dead_t > 0: return
	if silent: check = null
	else:
		deaths += 1; play_sfx("die"); shake = 12; hitstop = 5; pad.buzz(0.4, 0.7, 0.18)
		rings.append({"x": p.x + 3, "y": p.y + 5, "r": 3.0, "v": 3.4, "life": 16.0, "c": Color.WHITE})
		for i in 12:
			var a = i / 12.0 * TAU
			parts.append({"x": p.x + 3, "y": p.y + 5, "vx": cos(a) * 2.2, "vy": sin(a) * 2.2, "life": 30.0, "c": Color("#ffcf6b") if i % 2 else Color.WHITE, "s": 3, "ring": true})
		for i in 14: parts.append({"x": p.x + 3, "y": p.y + 5, "vx": randf_range(-2, 2), "vy": randf_range(-3, 0.5), "life": 40.0, "c": [Color("#2f68b8"), Color("#ffc850"), Color("#4a2a35")][i % 3], "s": 1})
	p.dead = true; dead_t = 12 if silent else 36

func respawn() -> void:
	call_t = 0; plate_t = 0; Phys.reset_room(room); _remember(); _new_dag(); scarf = []; trail = []; ghosts = []
	if check != null: p.x = check.x; p.y = check.y; Phys.load_prog(room, check.pg)
	cam = cam_goal(); gate_t = 40 if room.open else 0
	if boss != null: room.enemies = []; boss.restart_phase(); _boss_hud()
	boaz.setup(room.has_boaz, room, p)
	play_sfx("respawn"); sq = Vector2(0.5, 1.6)
	rings.append({"x": p.x + 3, "y": p.y + 5, "r": 16.0, "v": -1.3, "life": 11.0, "c": Color("#ffcf6b")})
	for i in 10: parts.append({"x": p.x + 3, "y": p.y + 5, "vx": randf_range(-1, 1), "vy": randf_range(-1, 1), "life": 20.0, "c": P.acc, "s": 1})
	hud()

func _boss_hud() -> void:
	boss_box.visible = boss != null and boss.mode != "dead"
	if boss == null: return
	boss_pips.text = "● ".repeat(boss.hits) + "○ ".repeat(3 - boss.hits) + "  parte %d de 3" % (boss.phase + 1)

# ---------- diálogos ----------
var ok_hold = 0             # quadros com o botão apertado, contados só a partir de um aperto novo
func start_dialog(id: String) -> void:
	var lines = S.DIALOGS.get(id)
	if lines == null: return
	state = "dialog"; dlg = {"id": id, "lines": _dlg_filter(lines, id), "i": 0, "ch": 0.0}; card_t = mini(card_t, 30)
	dlg_panel.position.y = 6 if p.y - cam_goal().y > H * 0.5 and not room.boss else 124
	dlg_tip.position = Vector2(W - 164, dlg_panel.position.y + 3); dlg_bar.position = Vector2(10, dlg_panel.position.y + 48)      # a dica fica na linha do nome; a barra de pular, na base
	dlg_panel.visible = true; ok_hold = 0; dlg_line(); boaz.gather(room, p, near_who.x if near_who != null else 0.0); refresh_prompts()

# tira as falas que dependem de outra resposta; numa conversa repetida, a escolha já feita só é relembrada
func _dlg_filter(lines: Array, id: String) -> Array:
	var out = []
	for l in lines:
		if l[0] == "?":
			if talked.has(id) and picks.has(l[1]): out.append_array(l[2][int(picks[l[1]])][1])
			else: out.append(l)
		elif l.size() < 3 or _cond(l[2]): out.append(l)
	return out

# "@conversa" já ouvida, "!@conversa" não ouvida, "#0" nunca caiu, "#1" já caiu, "escolha=1" resposta dada; "&" junta
func _cond(txt: String) -> bool:
	for c in txt.split("&"):
		var yes: bool
		if c.begins_with("!@"): yes = not talked.has(c.substr(2))
		elif c.begins_with("@"): yes = talked.has(c.substr(1))
		elif c.begins_with("#"): yes = (deaths > 0) == (c == "#1")
		else: var q = c.split("="); yes = int(picks.get(q[0], 0)) == int(q[1])
		if not yes: return false
	return true

# separa o texto das pausas: cada | segura a fala por um instante, e a pontuação, por menos
func _pauses(txt: String) -> Dictionary:
	var out = ""; var at = {}
	for i in txt.length():
		var c = txt[i]
		if c == "|": at[out.length()] = int(at.get(out.length(), 0)) + 24; continue
		if c == " " and out.ends_with(" "): continue           # o espaço dos dois lados da barra conta uma vez só
		if c == " " and out != "" and out[-1] in [".", "!", "?", ","]: at[out.length()] = int(at.get(out.length(), 0)) + (5 if out[-1] == "," else 11)
		out += c
	return {"txt": out, "at": at}

func dlg_line() -> void:
	var l = dlg.lines[dlg.i]
	if l[0] == "?":
		dlg.opts = l[2]; dlg.ch_i = 0; dlg.txt = ""; dlg.ch = 0.0; dlg_who.text = "DAG"; dlg_face.visible = true; dlg_txt.add_theme_color_override("font_color", INK); dlg_face.texture = make_face("DAG"); choice_draw(); return
	var q = _pauses(tr_(l[1])); var who: String = l[0].split(":")[0]; var nobody: bool = who in ["", "*"]       # narração e batida não têm rosto
	dlg.erase("ch_i"); dlg.txt = q.txt; dlg.at = q.at; dlg.wait = 0; dlg.knock = who == "*"
	if wake_t >= 0 and who == "DAG": wake_t = maxi(wake_t, 1000)       # senta para falar
	dlg_who.text = "" if nobody else who; dlg_face.visible = not nobody; dlg_txt.add_theme_color_override("font_color", GOLD if dlg.knock else (Color("#cbb89a") if nobody else INK))
	dlg.pitch = 0.0 if nobody else float(S.VOICE.get(who, 1.0)); dlg_txt.text = dlg.txt; dlg_txt.visible_characters = 0; dlg.ch = 0.0
	dlg_face.texture = make_face(l[0])

func choice_draw() -> void:
	var o = []
	for i in dlg.opts.size(): o.append(("▶ " if i == dlg.ch_i else "   ") + tr_(dlg.opts[i][0]))
	dlg_txt.text = "\n".join(o); dlg_txt.visible_characters = -1

func dlg_next() -> void:
	if dlg.has("ch_i"):
		var l = dlg.lines[dlg.i]; var op = l[2][dlg.ch_i]
		picks[l[1]] = dlg.ch_i; play_sfx("select")
		var rest = dlg.lines.slice(dlg.i + 1); dlg.lines = dlg.lines.slice(0, dlg.i) + op[1] + rest; dlg.erase("ch_i")
		if dlg.i < dlg.lines.size(): dlg_line(); return
		dlg.i -= 1
	var full: String = dlg.txt
	if dlg.ch < full.length():
		dlg.ch = float(full.length()); dlg_txt.visible_characters = -1; return
	play_sfx("blip")
	dlg.i += 1
	if dlg.i >= dlg.lines.size(): _dlg_end(); return
	dlg_line()

# segurar o botão pula a conversa inteira; escolha não feita fica com a primeira opção
func dlg_skip() -> void:
	for i in range(dlg.i, dlg.lines.size()): if dlg.lines[i][0] == "?": picks[dlg.lines[i][1]] = 0
	_dlg_end()

func _dlg_end() -> void:
	var id: String = dlg.id; dlg_panel.visible = false; dlg_tip.visible = false; dlg_bar.visible = false; talked[id] = true; ok_hold = 0; state = "play"; p.pj = true; p.pd = true; p.pu = true; call_was = true
	match id:
		"acordar": wake_t = -1; hud_l.visible = true; hud_r.visible = true; show_card_for(ROOMS[0].floor); say_hint(S.HINTS["0-1"]); sq = Vector2(0.8, 1.25)
		"boaz2", "boaz7":
			_boaz_joins(id)
			if id == "boaz2": play_scene("boaz")
		"nata5": play_scene("nata")
		"boaz10":
			for n in people: if n.id == id: n.go = 1       # desce para tirar todo mundo de perto da base
			play_scene("despedida")
		"luta": play_music("boss"); play_sfx("roar"); shake = 24; boss.mode = "idle"; boss.t = 0; _boss_hud()
		"rende": talked["boss"] = true; _open_summit(); play_sfx("gate"); play_music("heart")
		"cume": write_save(); start_collapse(); return
	write_save()

func _boaz_joins(id: String) -> void:
	for n in people: if n.id == id: boaz.setup(true, room, p); boaz.x = n.x; boaz.sx = n.x; boaz.y = n.feet; boaz.a = 1.0
	people = people.filter(func(n): return n.id != id); room.has_boaz = true

func step_dialog() -> void:
	var full: String = dlg.txt
	if dlg.get("wait", 0) > 0: dlg.wait -= 1; return
	if dlg.ch < full.length():
		var n0 = int(dlg.ch); dlg.ch += 0.75
		var n = int(dlg.ch)
		if n > n0:
			dlg.wait = int(dlg.at.get(n, 0))
			if dlg.knock and full[n - 1].to_lower() == "t": play_sfx("knock"); pad.buzz(0.15, 0.0, 0.05)
		dlg_txt.visible_characters = n
		if n % 3 == 0 and n < full.length() and full[n] != " " and dlg.pitch > 0: play_sfx("talk", dlg.pitch)

# ---------- final ----------


func show_ending() -> void:
	state = "end"; cine = Cine.new(self, "dawn"); room = null; play_music("ending", 2.5); hud_l.visible = false; hud_r.visible = false; show_scr("end", true); dark_rect.visible = false
	end_lines = []
	for l in S.ENDING: if l.size() < 2 or _cond(l[1]): end_lines.append(tr_(l[0]))
	end_lines.append(S.ENDING_ALL if words.size() >= TOTAL_WORDS else S.ENDING_SOME)
	end_lines.append("STATS")
	end_i = 0; end_draw()
	done = true; write_save()

func end_draw() -> void:
	for c in end_box.get_children(): c.queue_free()
	var l: String = end_lines[end_i]
	var ink = Color("#fff4dc")
	if l == "STATS":
		var h = _lbl("Fim", font_px, 30, GOLD); end_box.add_child(h)
		for s in ["Palavras recuperadas: %d de %d" % [words.size(), TOTAL_WORDS], "Quedas: %d" % deaths, "Tempo: " + fmt_time(frames)]:
			var x = _lbl(s, font_vt, 12, ink); end_box.add_child(x)
	else:
		var x = _lbl(l, font_vt, 15, ink); x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		x.custom_minimum_size = Vector2(W - 60, 0); end_box.add_child(x)

func end_next() -> void:
	play_sfx("blip"); end_i += 1
	if end_i >= end_lines.size():
		show_scr("end", false); show_credits("title"); return
	end_draw()

# ---------- HUD ----------
func fmt_time(f: int) -> String:
	var s = f / 60
	return "%02d:%02d" % [s / 60, s % 60]

func hud() -> void:
	if idx >= ROOMS.size(): return
	var R: Dictionary = ROOMS[idx]
	hud_l.text = "Andar %d · %s" % [int(R.floor.n), R.floor.name] if R.floor.n > 0 else R.floor.name
	hud_r.text = "✦ %d/%d   Quedas %d   %s" % [words.size(), TOTAL_WORDS, deaths, fmt_time(frames)]

func toast(big: String, small: String) -> void:
	toast_big.text = big; toast_small.text = small; toast_t = 150; toast_big.add_theme_font_size_override("font_size", 20 if big.length() < 34 else 12)
	var ty = 104 if room != null and room.boss else 142
	toast_big.position.y = ty; toast_small.position.y = ty + 17; hint_t = mini(hint_t, 1)

# ---------- atualização (60 Hz fixos) ----------
var bot_seed = 7
var hold = false
func _physics_process(_d: float) -> void:
	if not hold: _nav_repeat(); update()
	world.queue_redraw(); glow_node.queue_redraw(); top_node.queue_redraw()

func update() -> void:
	t += 1
	_update_amb(); _update_parts()
	if card_t > 0: card_t -= 1
	card.modulate.a = (1.0 if card_t > 30 else card_t / 30.0) if card_t > 0 else 0.0
	if hint_t > 0 and state != "dialog": hint_t -= 1
	hint_panel.modulate.a = minf(1.0, hint_t / 60.0) if hint_t > 0 and state != "dialog" else 0.0
	hud_l.modulate.a = 0.0 if state == "dialog" else 1.0; hud_r.modulate.a = hud_l.modulate.a
	if toast_t > 0: toast_t -= 1
	var ta = minf(1.0, toast_t / 25.0) if toast_t > 0 else 0.0
	toast_big.modulate.a = ta; toast_small.modulate.a = ta
	if fade_dir != 0:
		fade += fade_dir * 0.1
		if fade >= 1:
			fade = 1.0; fade_dir = 0; var f = on_fade; on_fade = Callable()
			if f.is_valid():
				f.call(); return
		elif fade <= 0:
			fade = 0.0; fade_dir = 0
	if ctrl_wait > 0: ctrl_wait -= 1
	if state in ["dialog", "cine"] and ok_hold > 0:           # segurar o botão pula tudo
		ok_hold = ok_hold + 1 if _ok_down() else 0
		if ok_hold >= 36:
			ok_hold = 0; play_sfx("select")
			if state == "dialog": dlg_skip()
			else: cine_skip()
	dlg_tip.visible = state == "dialog"; dlg_bar.visible = state == "dialog" and ok_hold > 8; dlg_bar.size.x = (W - 20) * (ok_hold - 8) / 28.0
	_update_prompt()
	if state == "credits":
		credits_y -= 0.32; credits_box.position.y = round(credits_y * 5) / 5.0
		if credits_y < -credits_box.size.y - 10: credits_close()
		return
	if state == "cine":
		if shake > 0: shake -= 1
		if cine.kind == "collapse" and cine.t > cine.end - 90: flash = (cine.t - cine.end + 90) / 90.0
		if cine.step():
			if cine.kind == "fall": fall_end()
			elif cine is Cenas: scene_end()
			else: flash = 0.0; show_ending()
		return
	if state == "end": cine.step(); return
	if state == "wake":
		wake_t += 1; flash = maxf(0.0, flash - 0.09)
		if shake > 0: shake -= 1
		if wake_t == 96: play_music("sinar", 3.0)
		if wake_t > 230: wake_t = 230; start_dialog("acordar")
		return
	if state in ["play", "dialog", "slide"] and room != null and p != null: boaz.update(t, room); cidade.update()
	if state == "dialog":
		if shake > 0: shake -= 1
		if _sitting() and boaz.on and boaz.mode == "slot" and absf(boaz.sx - boaz.x) <= 1.2: boaz.fr = 13 if t % 70 > 38 else 12; boaz.f = p.facing      # sentado, como Dag
		cam = cam.lerp(cam_goal(), 0.13)          # a câmera termina de chegar em quem conversa
		step_dialog(); return
	if state == "slide": frames += 1; _step_slide(); return
	if state != "play" or room == null: return
	frames += 1
	if t % 30 == 0: hud()
	if shake > 0: shake -= 1
	if hitstop > 0:
		hitstop -= 1; return
	var inp = read_input()
	if freeze > 0:
		freeze -= 1
		if inp.jump and freeze < 80: freeze = 0
		p.pj = inp.jump; p.pd = inp.dash; p.pu = inp.use; call_was = inp.call; return
	if dead_t > 0:
		dead_t -= 1
		if dead_t == 0: respawn()
		return
	if fade_dir == 1: return
	if boss != null and boss.mode == "intro":
		if no_talk or talked.has("luta"):
			play_music("boss")
			if boss.t == 0: _boss_hud()
		elif fade <= 0: start_dialog("luta"); return
	if room.final and not no_talk and not talked.has("cume") and p.on_ground and p.x > 11 * T: p.vx = 0; start_dialog("cume"); return
	_near()
	if inp.use and not p.pu and near_who != null and p.on_ground:   # conversar tem prioridade sobre as peças
		p.pu = true; p.vx = 0; p.facing = 1 if near_who.x > p.x + 3 else -1; start_dialog(_say(near_who.id)); return
	if inp.use and not p.pu and near_who == null and cidade.use(): p.pu = true; p.vx = 0; call_was = true
	if assist and p.dash_t <= 0: p.dashes = p.max_dashes
	inp.call = _call_now(inp); var held: bool = room.boaz.m == 2
	var ev = []
	Phys.step(room, p, inp, ev)
	if ev.any(func(e): return e.begins_with("boaz:")):
		call_t = 0
		if held: _learned("boaz_vem")
	Phys.step_objects(room, p, ev, true)
	if boss != null: boss.step(room, p, ev)
	for e in ev: handle_event(e)
	if boss != null and boss.mode == "dead" and boss.t > 150 and room.open == false:
		if no_talk: talked["boss"] = true; _open_summit()
		elif p.on_ground: p.vx = 0; start_dialog("rende"); return
	cam = cam.lerp(cam_goal(), 0.13)
	boaz.record(room, p, _dag_frame(p))
	sq = sq.lerp(Vector2.ONE, 0.16); run_f += absf(p.vx) * 0.16
	if room.open and gate_t < 40: gate_t += 1
	if p.dash_t > 0 and t % 3 == 0: ghosts.append({"x": p.x, "y": p.y, "f": p.facing, "life": 16.0})
	if p.dash_t > 0: parts.append({"x": p.x + randf() * 6, "y": p.y + randf() * 11, "vx": -p.dx * 0.4, "vy": -p.dy * 0.4, "life": 16.0, "c": Color("#ffe08a"), "s": 1, "ring": true})
	if not p.on_ground and p.vy > 0 and p.vy < 1.3 and not p.climbing and t % 4 == 0 and (Phys.grip_rect(room, p.x + 1, p.y, p.w, p.h) or Phys.grip_rect(room, p.x - 1, p.y, p.w, p.h)): dust(p.x + (6 if p.facing > 0 else 0), p.y + 9, 1)
	if p.on_ground and absf(p.vx) > 1 and t % 6 == 0: dust(p.x + 3, p.y + p.h, 1)
	if p.push != 0 and t % 14 == 0: play_sfx("push"); dust(p.x + 3 + p.facing * 12, p.y + p.h, 2)
	for l in room.lamps:
		if p.dead or Vector2(l.x - p.x - 3, l.y - p.y - 5).length() >= 15: continue
		if not l.lit:
			l.lit = true; rings.append({"x": l.x, "y": l.y - 4, "r": 2.0, "v": 1.6, "life": 14.0, "c": Color("#8ac0ff") if l.has("torch") else Color("#ffcf6b")}); play_sfx("lamp"); burst(l.x, l.y, P.acc, 10)
		if not l.has("torch"): check = {"x": l.x - 3.0, "y": l.y + 4.0 - p.h, "pg": Phys.save_prog(room)}   # volta-se para o chão ao lado da lâmpada, com o progresso do quebra-cabeça
	if room.tz > 0 and room.tz % (30 if room.tz > 90 else 12) == 0: play_sfx("tick")
	if room.slow > 0 and not room.solved: for q in room.wplates: if q.k > 0 and q.k < room.slow and q.k % (30 if q.k > 60 else 12) == 0: play_sfx("tick")
	_scenes()
	if state == "cine": return
	if p.dead: die()
	if p.exited: cross()

# quem está ao alcance da conversa
func _near() -> void:
	near_who = null
	if no_talk or p.dead: return
	for n in people:
		var d = absf(p.x + 3 - n.x)
		if n.go == 0 and d < 20 and absf(p.y + 11 - n.feet) < 18 and _say(n.id) != "" and (near_who == null or d < absf(p.x + 3 - near_who.x)): near_who = n

# Ensina o botão de Boaz onde ele faz falta: em cima de uma pedra de peso. Some depois de dois usos e reaparece para quem fica parado ali.
var plate_t = 0
func _boaz_tip() -> String:
	if not room.has_boaz or not boaz.on or not p.on_ground: plate_t = 0; return ""
	var here = room.wplates.any(func(q): return Phys.overlap(p.x, p.y, p.w, p.h, q.x, q.y, q.w, q.h) and not Phys._hit_boaz(room, q.x, q.y, q.w, q.h))
	if not here or room.boaz.m == 1: plate_t = 0; return ""
	plate_t += 1
	if plate_t < (300 if talked.has("boaz_fica2" if room.boaz.m == 0 else "boaz_vem2") else 8): return ""
	return "Boaz fica" if room.boaz.m == 0 else "chamar Boaz"

func _learned(k: String) -> void:
	if no_talk: return
	talked[k + ("2" if talked.has(k + "1") else "1")] = true

# o que o botão faz aqui: aparece ao lado de quem fala, da peça ou de Dag
func _update_prompt() -> void:
	var at = null; var txt = ""; var key = "use"
	if state == "play" and room != null and p != null and not p.dead and not no_talk and freeze == 0:
		if near_who != null: at = Vector2(near_who.x, near_who.feet - 40); var sit: bool = near_who.id.begins_with("fogo") or near_who.id == "boaz9"; txt = ("sentar" if sit else "conversar") if not talked.has(_say(near_who.id)) else ("sentar de novo" if sit else "ouvir de novo")
		else:
			for q in room.mirrors: if at == null and not q.fix and Phys.near_piece(p, q): at = Vector2(q.x * T + 4, q.y * T - 16); txt = "girar"
			for q in room.torches: if at == null and Phys.near_piece(p, q): at = Vector2(q.x * T + 4, q.y * T - 18); txt = "apagar" if q.on else "acender"
			var ci: Dictionary = cidade.near()
			if at == null and not ci.is_empty(): at = ci.at; txt = ci.txt
			var tip = _boaz_tip()
			if at == null and tip != "": at = Vector2(p.x + 3, p.y - 30); txt = tip; key = "call"
	prompt.visible = at != null
	if at == null: return
	var s = tr_("{k:%s} " % key) + txt
	if prompt_lbl.text != s: prompt_lbl.text = s; prompt.reset_size()
	var c = at - cam.round(); prompt.position = Vector2(clampf(c.x - prompt.size.x / 2, 2, W - prompt.size.x - 2), clampf(c.y, 2, H - prompt.size.y - 2)).round()

var fica_t = 0
func _sitting() -> bool: return state == "dialog" and dlg != null and (dlg.id.begins_with("fogo") or dlg.id == "boaz9")
# pequenas cenas sem texto: o vulto que acende lâmpadas, Boaz que fica com o irmão, o mural que se ilumina
func _scenes() -> void:
	if cena_em > 0:
		if cena_em > 1: cena_em -= 1
		elif p.on_ground and not p.dead: play_scene(cena_qual); return
	var def: Dictionary = ROOMS[idx].def
	for n in people:
		if n.go > 0:
			n.go += 1; n.a = maxf(0.0, 1.0 - n.go / 50.0)
			if n.id == "boaz10": n.x += 0.9 * n.f
		elif n.id == "vulto" and absf(p.x + 3 - n.x) < 92 and absf(p.y + 11 - n.feet) < 60:
			n.go = 1; talked["vulto" + def.id] = true
			for l in room.lamps: if absf(l.x - n.x) < 60 and not l.lit: l.lit = true; play_sfx("lamp"); burst(l.x, l.y, P.acc, 12)
		elif n.id == "nata" and not talked.has("fica") and absf(p.x + 3 - n.x) < 60 and absf(p.y + 11 - n.feet) < 24 and boaz.on:
			talked["fica"] = true; people.append({"id": "boaz5", "x": n.x - 16.0, "feet": n.feet, "a": 1.0, "go": 0, "f": 1}); room.has_boaz = false; room.boaz.m = 0; boaz.on = false; play_sfx("hold"); fica_t = 40; break
	people = people.filter(func(n): return n.go < 50)
	if fica_t > 0 and p.on_ground and not p.dead and not no_talk:      # Boaz não some sem explicação: a conversa abre assim que Dag para em pé
		fica_t -= 1; p.vx = 0
		if talked.has("nata5") or not people.any(func(n): return n.id == "nata"): fica_t = 0
		elif fica_t == 0:
			for n in people: if n.id == "nata": p.facing = 1 if n.x > p.x + 3 else -1
			start_dialog("nata5"); return
	if def.has("mural"):
		var n = int(def.mural.n)
		if not murals.has(n) and _mural_ready(def.mural): murals[n] = true; mural_t = 1; play_sfx("mural"); shake = 6; write_save(); if n == 8: scene_soon("mural", 80)
		if mural_t > 0 and mural_t < 60: mural_t += 1

# o mural acende quando a sala é vencida: g = grupo de peças, senão o portão dos selos
func _mural_ready(m: Dictionary) -> bool:
	if room.solved: return true
	if m.has("g"): return room.grp[int(m.g)]
	return room.open and not room.seals.is_empty()


func handle_event(e: String) -> void:
	match e:
		"jump": play_sfx("jump"); dust(p.x + 3, p.y + p.h, 5); sq = Vector2(0.72, 1.3)
		"walljump": play_sfx("walljump"); sq = Vector2(0.75, 1.25); dust(p.x + (0 if p.facing > 0 else 6), p.y + 6, 4)
		"dash":
			play_sfx("dash"); shake = 5; pad.buzz(0.25, 0.0, 0.08); hitstop = 0 if no_talk else 2; sq = Vector2(1.35, 0.7) if absf(p.dx) >= absf(p.dy) else Vector2(0.7, 1.35)
			burst(p.x + 3, p.y + 5, Color("#ffe9a0"), 8); rings.append({"x": p.x + 3, "y": p.y + 5, "r": 3.0, "v": 1.9, "life": 10.0, "c": Color("#fff0b0")})
		"land": play_sfx("land"); dust(p.x + 3, p.y + p.h, 7); sq = Vector2(1.32, 0.68)
		"spring": play_sfx("spring"); sq = Vector2(0.6, 1.45); dust(p.x + 3, p.y + p.h, 6)
		"crystal": play_sfx("crystal"); burst(p.x + 3, p.y + 4, Color("#ffe08a"), 14); hitstop = 0 if no_talk else 3; rings.append({"x": p.x + 3, "y": p.y + 5, "r": 3.0, "v": 1.7, "life": 12.0, "c": Color("#ffe08a")})
		"seal":
			play_sfx("seal"); shake = 4; burst(p.x + 3, p.y + 4, Color("#ffcf6b"), 16); rings.append({"x": p.x + 3, "y": p.y + 5, "r": 3.0, "v": 2.2, "life": 14.0, "c": Color("#ffcf6b")})
		"gate": play_sfx("gate"); shake = 16; pad.buzz(0.3, 0.6, 0.3)
		"bell": play_sfx("bell"); shake = 5; rings.append({"x": p.x + 3, "y": p.y + 5, "r": 4.0, "v": 3.6, "life": 22.0, "c": Color("#ffe08a")}); hitstop = 0 if no_talk else 3
		"swap": swap_t = 10
		"key": play_sfx("key"); burst(p.x + 3, p.y + 4, Color("#ffd860"), 18)
		"door":
			play_sfx("door"); shake = 8
			for d in room.locks:
				if d.open and not d.has("fx"):
					d["fx"] = true
					for i in 26: parts.append({"x": d.x * T + randf() * (d.x2 - d.x + 1) * T, "y": d.y * T + randf() * (d.y2 - d.y + 1) * T, "vx": randf_range(-0.8, 0.8), "vy": randf_range(-1.2, 0.2), "life": 30.0, "c": Color("#c9804a") if i % 2 else Color("#ffc850"), "s": 1 + i % 2})
		"plate": play_sfx("plate"); shake = 3
		"press": play_sfx("press"); shake = 2
		"release": play_sfx("press", 0.75)
		"gopen": play_sfx("bars"); shake = 4; pad.buzz(0.2, 0.2, 0.1)
		"gshut": play_sfx("bars", 0.8); shake = 4
		"thud": play_sfx("thud"); shake = 5; for b in room.blocks: dust(b.x + 8, b.y + 16, 4)
		"blockback": play_sfx("wrong")
		"mirror": play_sfx("mirror")
		"eye": play_sfx("eye")
		"torch": play_sfx("torch"); burst(p.x + 3, p.y - 2, Color("#8ac0ff"), 8)
		"beat": play_sfx("tick", 0.7); swap_t = 6
		"boaz:come": play_sfx("hold", 1.15)
		"boaz:hold": play_sfx("hold"); shake = 3; dust(room.boaz.x, room.boaz.y, 6); _learned("boaz_fica")
		"boaz:back": play_sfx("hold", 1.3)
		"boaz:no": play_sfx("tired")
		"gain":
			has_dash = true; play_sfx("gain"); shake = 14; pad.buzz(0.5, 0.5, 0.4); hitstop = 0 if no_talk else 14; write_save()
			burst(p.x + 3, p.y + 4, Color("#ffe9a0"), 46); for i in 3: rings.append({"x": p.x + 3, "y": p.y + 5, "r": 3.0 + i * 5, "v": 2.6, "life": 26.0, "c": Color("#ffe08a")})
			toast("Impulso de luz", tr_("{k:dash} + direção. Recarrega no chão")); scene_soon("chama", 26)
		"shut": play_sfx("door"); shake = 6
		"wrong": play_sfx("wrong"); shake = 10; toast("Fora de ordem", "os selos se apagaram")
		"boss:hit":
			play_sfx("hit"); shake = 16; pad.buzz(0.6, 0.9, 0.25); hitstop = 0 if no_talk else 9; sq = Vector2(0.7, 1.3); _boss_hud()
			burst(p.x + 3, p.y + 5, Color("#ffe08a"), 34); rings.append({"x": p.x + 3, "y": p.y + 5, "r": 5.0, "v": 4.5, "life": 18.0, "c": Color("#fff6c0")})
			if boss.mode == "change": toast(S.BOSS[boss.phase], "Sem"); play_sfx("roar"); shake = 34
		"boss:phase": play_sfx("roar"); shake = 26; _boss_hud()
		"boss:dead":
			toast("...", ""); play_sfx("free"); play_sfx("gold"); shake = 44; stop_music(1.2); _boss_hud()
			for i in 90: parts.append({"x": boss.fx + randf_range(-40, 40), "y": boss.fy + randf_range(-40, 50), "vx": randf_range(-0.8, 0.8), "vy": -randf() * 2.2, "life": 60.0 + randf() * 80, "c": Color("#ffe08a") if i % 3 else Color.WHITE, "s": 1 + i % 2, "up": true})
		"boss:slam":
			play_sfx("slam"); shake = 14; pad.buzz(0.2, 0.6, 0.15)
			for i in 16: parts.append({"x": boss.hands[boss.active].x + randf_range(-24, 24), "y": 151.0, "vx": randf_range(-1.6, 1.6), "vy": -randf() * 1.8, "life": 26.0, "c": Color("#f0b86e") if i % 2 else Color("#93483a"), "s": 2})
		"boss:lock": play_sfx("aim")
		"boss:fire": play_sfx("beam"); shake = 18
		"boss:gold": play_sfx("gold")
		"boss:sweep": play_sfx("roar")
		"boss:orbs": play_sfx("bell"); shake = 6
		"refill": play_sfx("refill")
		"crumble": play_sfx("crumble"); dust(p.x + 3, p.y + p.h, 3)
		"hop": play_sfx("hop")
		"tired": play_sfx("tired")
		_:
			if e.begins_with("word:"):
				var id = e.substr(5); words[id] = true; play_sfx("word")
				for w in room.words:
					if w.id == id:
						burst(w.x + 3, w.y + 3, P.acc, 18)
						toast("“" + str(w.info[0]) + "”", "palavra recuperada: " + str(w.info[1]))
				write_save(); hud()
			elif e.begins_with("boss:brick:"):
				if randi() % 3 == 0: play_sfx("brick")
				for i in 4: parts.append({"x": float(e.substr(11)), "y": 150.0, "vx": randf_range(-1, 1), "vy": -randf() * 1.5, "life": 18.0, "c": Color("#d9703e"), "s": 1 + i % 2})
			elif e.begins_with("free:"):
				var xy = e.substr(5).split(",")
				var x = float(xy[0]); var y = float(xy[1])
				play_sfx("free"); shake = 6; hitstop = 0 if no_talk else 5; rings.append({"x": x + 3, "y": y + 3, "r": 4.0, "v": 2.4, "life": 16.0, "c": Color("#fff6c8")})
				for i in 20:
					parts.append({"x": x + 3, "y": y + 3, "vx": randf_range(-0.75, 0.75), "vy": -randf() * 2 - 0.3, "life": 50.0 + randf() * 30, "c": P.acc if i % 3 == 0 else Color("#fff6c8"), "s": 1, "up": true})

# ---------- partículas ----------
func dust(x: float, y: float, n: int) -> void:
	for i in n: parts.append({"x": x, "y": y, "vx": randf_range(-0.7, 0.7), "vy": -randf() * 0.6, "life": 14.0 + randf() * 8, "c": P.hi, "s": 1})

func burst(x: float, y: float, c: Color, n: int) -> void:
	for i in n:
		var a = randf() * TAU; var s = randf() * 1.6 + 0.4
		parts.append({"x": x, "y": y, "vx": cos(a) * s, "vy": sin(a) * s, "life": 20.0 + randf() * 14, "c": c, "s": 1})

func _update_parts() -> void:
	for q in parts:
		q.x += q.vx; q.y += q.vy
		if q.get("ring", false): q.vx *= 0.9; q.vy *= 0.9
		elif q.get("up", false): q.vy *= 0.97; q.vx *= 0.96
		else: q.vy += 0.04
		q.life -= 1
	parts = parts.filter(func(q): return q.life > 0)
	for q in ghosts: q.life -= 1
	ghosts = ghosts.filter(func(q): return q.life > 0)
	for q in rings:
		q.r += q.v; q.v *= 0.93; q.life -= 1
	rings = rings.filter(func(q): return q.life > 0 and q.r > 0)

func _new_amb(init: bool) -> Dictionary:
	var a: String = P.amb if P.has("amb") else "dust"
	var o = {"x": randf() * W, "y": randf() * H if init else (H + 4.0 if a in ["ember", "spark"] else -4.0), "t": randf() * 100, "k": a, "len": 0.0}
	match a:
		"ember": o.vx = randf_range(-0.15, 0.15); o.vy = -0.3 - randf() * 0.5
		"drip": o.vx = 0.0; o.vy = 1.2 + randf()
		"wind":
			if not init: o.x = -10.0
			o.vx = 2 + randf() * 2; o.vy = 0.0; o.len = 6 + randf() * 14
		"spark": o.vx = 0.4 + randf() * 0.4; o.vy = -0.2 - randf() * 0.3
		_: o.vx = (randf() - 0.3) * 0.3; o.vy = 0.1 + randf() * 0.3
	return o

func _update_amb() -> void:
	for i in amb.size():
		var o = amb[i]; o.t += 1
		o.x += o.vx + sin(o.t / 40.0) * 0.15; o.y += o.vy
		if o.y > H + 6 or o.y < -8 or o.x > W + 20 or o.x < -20: amb[i] = _new_amb(false)

# =====================================================================
# DESENHO — tudo em 320x184, com câmera; as folhas vêm de tools/art_*.py
static func hsh(x: int, y: int) -> float:
	return float((((x * 73856093) & 0xffffffff) ^ ((y * 19349663) & 0xffffffff)) % 1000) / 1000.0

func _rect(g: CanvasItem, x, y, w, h, c: Color) -> void:
	g.draw_rect(Rect2(x, y, w, h), c)

# quadro f (largura fw) da folha n; pés/centro conforme o chamador
func spr(n: String, f: int, fw: int, x: float, y: float, flip := false, mod := Color.WHITE, scl := Vector2.ONE) -> void:
	var tx: Texture2D = tex[n]
	var h = tx.get_height()
	var w2 = roundf(fw * scl.x); var h2 = roundf(h * scl.y)
	var r = Rect2(round(x + (fw - w2) / 2.0), round(y + h - h2), -w2 if flip else w2, h2)
	world.draw_texture_rect_region(tx, r, Rect2(f * fw, 0, fw, h), mod)

func _shake_off() -> Vector2:
	if shake <= 0 or not shake_on: return Vector2.ZERO
	var a = minf(4.0, shake * 0.28)
	return Vector2(round(randf_range(-a, a)), round(randf_range(-a, a)))

var _off = Vector2.ZERO
var swap_t = 0
var _lamp_pos = Vector2.ZERO
var _lamp_lit = true

# altura do fundo: acompanha a câmera nas salas altas
func _bg_v() -> float: return clampf(cam.y / (room.h * T - H), 0, 1) if room != null and room.h > 23 else 0.72

func _draw_bg(wx: float, v: float) -> void:
	world.draw_texture(bg_tex[0], Vector2.ZERO)
	for i in range(1, 4):
		var f = [0.0, 0.1, 0.22, 0.42][i]
		var x = -fposmod(wx * f + (t * 0.03 * i if pal_name == "summit" else 0.0), 480.0); var y = -48.0 * v * (0.5 + i / 6.0)
		for k in 2: if x + k * 480 < W: world.draw_texture(bg_tex[i], Vector2(round(x + k * 480), round(y)))

# faz f() como se a sala fosse a outra, de onde Dag está saindo
func _with_other(f: Callable) -> void:
	var o = slide.from; var keep = [room, room_tex, idx, people, lights, gate_t, mural_t, cam]
	room = o.room; room_tex = o.tex; idx = o.idx; people = o.people; lights = o.lights; gate_t = o.gate; mural_t = o.mural; cam = cam - slide.sh
	f.call()
	room = keep[0]; room_tex = keep[1]; idx = keep[2]; people = keep[3]; lights = keep[4]; gate_t = keep[5]; mural_t = keep[6]; cam = keep[7]

# o que sobra de a sem b
static func _cut(L: Array, b: Rect2) -> Array:
	var o = []
	for q in L:
		var i: Rect2 = q.intersection(b)
		if i.size.x <= 0 or i.size.y <= 0: o.append(q); continue
		if i.position.y > q.position.y: o.append(Rect2(q.position.x, q.position.y, q.size.x, i.position.y - q.position.y))
		if i.end.y < q.end.y: o.append(Rect2(q.position.x, i.end.y, q.size.x, q.end.y - i.end.y))
		if i.position.x > q.position.x: o.append(Rect2(q.position.x, i.position.y, i.position.x - q.position.x, i.size.y))
		if i.end.x < q.end.x: o.append(Rect2(i.end.x, i.position.y, q.end.x - i.end.x, i.size.y))
	return o

func _draw_world() -> void:
	_off = _shake_off()
	if cine != null: world.draw_set_transform(_off); cine.draw(); return
	if room == null:
		world.draw_set_transform(Vector2.ZERO); _draw_bg(t * 0.25, 0.5); _draw_amb(); _draw_title_scene(); return
	var c = cam.round(); var two = state == "slide"
	world.draw_set_transform(_off * 0.5)
	var v = [_bg_v()]; if two: _with_other(func(): v[0] = lerpf(_bg_v(), v[0], slide.k / float(SLIDE)))
	_draw_bg(_at(idx).x + c.x, v[0])
	if boss != null: _boss_sky()
	_draw_amb()
	if two:
		world.draw_set_transform(_off - c + slide.sh); _with_other(_draw_room)
		world.draw_set_transform(_off - c)
		if pal_name != "ruin":
			for q in _cut(_cut([Rect2(c - Vector2(8, 8), Vector2(W + 16, H + 16))], Rect2(0, 0, room.w * T, room.h * T)), Rect2(slide.sh, Vector2(slide.from.room.w * T, slide.from.room.h * T))): world.draw_rect(q, P.wall)
	world.draw_set_transform(_off - c)
	_draw_room()
	if boss == null and boaz.on: _draw_boaz()
	if boss != null: _draw_boss(); for e in room.enemies: _draw_enemy(e)
	for g in ghosts:
		spr("dag", 13, 20, g.x + 3 - 10, g.y + 11 - 19, g.f < 0, Color(1.0, 0.72, 0.3, g.life / 26.0))
	if wake_t >= 0: spr("dag_chao", 1 if wake_t >= 1000 or (state == "dialog" and dlg.i > 3) else 0, 24, p.x + 3 - 12, p.y + 11 - 19)
	elif _sitting(): spr("dag_chao", 1, 24, p.x + 3 - 12, p.y + 11 - 19, p.facing < 0)
	elif p != null and not p.dead: draw_dag(p)
	for q in rings: world.draw_arc(Vector2(q.x, q.y), q.r, 0, TAU, 28, Color(q.c, minf(1.0, q.life / 8.0)), 2.0 if q.life > 6 else 1.0)
	for q in parts:
		var z = q.s if q.life > 9 else maxi(1, q.s - 1)
		_rect(world, round(q.x - z / 2), round(q.y - z / 2), z, z, Color(q.c, minf(1.0, q.life / 10.0)))
	dark_rect.visible = room.dark or (two and slide.from.room.dark) or (boss != null and boss.phase == 2 and boss.mode != "dead")
	if dark_rect.visible: _update_dark()

# tudo o que é da sala
func _draw_room() -> void:
	for q in room.winds: if Phys.wind_on(room, q): _draw_wind(q)
	world.draw_texture(room_tex, Vector2.ZERO)
	pecas.back(); _draw_gates(); _draw_puzzle(); pecas.draw()
	for k in room.crumbles:
		var b = room.crumbles[k]
		if b.state == 2:
			if b.t < 20: spr("andaime", 0, 8, b.tx * T, b.ty * T, false, Color(1, 1, 1, 0.35 - b.t / 60.0))
			continue
		var jx = randi_range(-1, 1) if b.state == 1 else 0
		spr("andaime", b.state, 8, b.tx * T + jx, b.ty * T)
	for m in room.movers:
		for i in m.w: spr("balsa", 0 if i == 0 else (2 if i == m.w - 1 else 1), 8, m.px + i * 8, m.py)
	for q in room.springs: spr("mola", 2 if q.t > 5 else (1 if q.t > 0 else 0), 16, q.x - 4, q.y + 4 - 19)
	for q in room.crystals:
		var y: float = q.y + 3 - 10 + sin(t / 15.0 + q.x) * 1.6
		if q.t > 0: spr("cristal_off", 0, 16, q.x - 5, q.y - 7)
		else: spr("cristal", int(t / 7 + q.x) % 6, 16, q.x - 5, y)
	for q in room.words:
		if not q.got: spr("palavra", int(t / 12) % 8, 20, q.x + 3 - 10, q.y + 3 - 10 + sin(t / 18.0) * 2)
	for i in room.seals.size():
		var q = room.seals[i]; var y = q.y + 6 - 12 + sin(t / 22.0 + q.x) * 1.4; var on: bool = q.lit or room.solved
		spr("selo", 1 if on else 0, 24, q.x + 6 - 12, y)
		if room.order != null:                              # cada selo tem o seu desenho
			world.draw_circle(Vector2(q.x + 6, round(y) + 12), 7, Color("#5a3010") if on else Color("#241c38"))
			spr("glifos", i, 12, q.x, y + 6, false, Color("#fff0a0") if on else Color("#b8b0dc"))
	for q in room.bells: spr("sino", 1 if room.tog != room.tp else 0, 20, q.x + 5 - 10 + (sin(t * 0.9) * 2 if q.cd > 0 else 0.0), q.y + 5 - 10)
	for q in room.keyo: if not q.got and not room.solved: spr("chave", int(t / 9) % 4, 16, q.x - 4, q.y - 4 + sin(t / 16.0) * 1.6)
	for i in room.keys: spr("chave", 0, 16, p.x - 5 - p.facing * (9 + i * 7), p.y - 8 + sin(t / 12.0 + i) * 1.5)
	for q in room.rotors:
		var cc = Vector2(q.x * T + 4, q.y * T + 4)
		world.draw_arc(cc, q.r * T, 0, TAU, 48, Color(1, 0.6, 0.35, 0.16), 1.0); _rect(world, cc.x - 2, cc.y - 2, 4, 4, Color("#3a0a18")); _rect(world, cc.x - 1, cc.y - 1, 2, 2, Color("#ff9a3a"))
		for i in int(q.n):
			for k in range(3, 0, -1):
				var g = Phys.rotor_pos(q, i, room.t - k * 5); world.draw_circle(Vector2(g), 3.6 - k * 0.8, Color(1, 0.45, 0.2, 0.42 - k * 0.1))
			var b = Phys.rotor_pos(q, i, room.t); spr("brasa", int(t / 4 + i) % 4, 16, b.x - 8, b.y - 8)
	for l in room.lamps:
		if not Phys.tile_at(room, l.x >> 3, (l.y >> 3) + 1) in ["#", "p", "=", "C"]: _rect(world, l.x, l.y - 30, 1, 34, Color("#3a2a40"))
		spr("tocha" if l.has("torch") else "lampada", 1 + int(t / 7 + l.x) % 3 if l.lit else 0, 16, l.x - 8, l.y + 4 - 19)
	for n in room.npcs: spr("fogueira", int(t / 6) % 4, 24, n.x + 4 - 12, n.y + 8 - 25)
	cidade.draw(); _draw_people()
	if boss == null: for e in room.enemies: _draw_enemy(e)

func _draw_boaz() -> void:
	if boaz.mode == "hold": spr("boaz_segura", 1 if t % 70 > 38 else 0, 36, boaz.x - 18, boaz.y - 39, boaz.f < 0, Color(1, 1, 1, boaz.a))
	else: spr("boaz", boaz.fr, 36, boaz.x - 18, boaz.y - 33, boaz.f < 0, Color(1, 1, 1, boaz.a))

func _draw_wind(q: Dictionary) -> void:
	var x0: float = q.x * T; var y0: float = q.y * T; var w: float = q.w * T; var h: float = q.h * T
	if q.get("up", 0):
		var c = Color("#ffb060") if pal_name == "kiln" else Color("#fff4d0")
		_rect(world, x0, y0, w, h, Color(c, 0.05)); _rect(world, x0 + 3, y0, w - 6, h, Color(c, 0.05))
		for i in int(w * h / 190):
			var sp = 1.3 + hsh(i, 3) * 1.6; var y = y0 + h - fmod(t * sp + hsh(i, 9) * h, h)
			var a = minf(1.0, (y - y0) / 24.0) * 0.6
			_rect(world, x0 + floor(hsh(i, 5) * w) + round(sin(t / 14.0 + i)), y, 1, 3 + int(hsh(i, 7) * 6), Color(c, a))
	else:
		var d = signf(q.fx); var gale: bool = absf(q.fx) >= Phys.GALE
		if gale: _rect(world, x0, y0, w, h, Color(1, 1, 1, 0.045))
		for i in int(w * h / (320 if gale else 900)):
			var sp = (2.4 + hsh(i, 3) * 2.4) * (2.2 if gale else absf(q.fx) * 1.8); var k = fmod(t * sp + hsh(i, 9) * w, w); var L = 8 + int(hsh(i, 7) * 18)
			var x = x0 + (k if d > 0 else w - k)
			_rect(world, x, y0 + floor(hsh(i, 5) * h) + round(sin(t / 20.0 + i) * 2), minf(L, x0 + w - x), 1, Color(1, 1, 1, 0.16 + 0.24 * sin(k / w * PI)))

func _draw_gates() -> void:
	if gate_t >= 40: return
	for ty in room.h: for tx in room.w:
		if room.grid[ty][tx] == "G":
			var o = gate_t / 40.0
			if o > 0: world.draw_texture(tex["portao"], Vector2(tx * T + randi_range(-1, 1), ty * T + o * 20), Color(1, 1, 1, 1 - o))
			else: world.draw_texture(tex["portao"], Vector2(tx * T, ty * T))

func _draw_puzzle() -> void:
	if swap_t > 0: swap_t -= 1
	var c0 = Vector2i(maxi(0, int(cam.x) / T - 1), maxi(0, int(cam.y) / T - 1))
	for ty in range(c0.y, mini(room.h, c0.y + 26)): for tx in range(c0.x, mini(room.w, c0.x + 43)):
		var g = room.grid[ty][tx]; var v = Vector2(tx * T, ty * T)
		match g:
			"A", "B":
				var on = Phys.is_solid_tile(room, tx, ty)
				var soon = room.beat > 0 and not room.solved and room.bt > room.beat - 24 and (room.bt / 4) % 2 == 0      # pisca antes de trocar
				spr("trocas", (0 if g == "A" else 2) + (0 if on else 1), 8, v.x, v.y, false, Color(1.7, 1.7, 1.7) if swap_t > 5 or soon else (Color(0.75, 0.9, 1.3) if room.beatg >= 0 and room.grp[room.beatg] else Color.WHITE))
			"Z": spr("grade", 0 if room.tz <= 0 and not room.solved else 1, 8, v.x, v.y, false, Color(1.6, 1.6, 1.6) if room.tz > 0 and room.tz < 60 and (t / 5) % 2 else Color.WHITE)
			"H": if not room.locks[room.lock_of[Vector2i(tx, ty)]].open: spr("porta", 0, 8, v.x, v.y)
	for d in room.locks: if not d.open: spr("cadeado", 0, 16, (d.x + d.x2 + 1) * 4 - 8, (d.y + d.y2 + 1) * 4 - 8)
	for q in room.plates: spr("placa", 1 if q.t > 0 or room.tz > 0 else 0, 16, q.x - 2, q.y - 5)
	var cl = ROOMS[idx].def.get("clue")
	if cl != null and room.order != null:                  # mural com a ordem dos selos
		var n = room.order.size(); var x = cl[0] * T; var y = cl[1] * T; var rev = int(ROOMS[idx].def.get("rev", 0)) == 1      # cartaz de Noa: de trás para a frente
		_rect(world, x - 5, y - 5, n * 17 + 8, 24, Color("#1a0f1e")); _rect(world, x - 4, y - 4, n * 17 + 6, 22, Color("#8a5434")); _rect(world, x - 4, y - 4, n * 17 + 6, 1, Color("#e0a868")); _rect(world, x - 2, y - 2, n * 17 + 2, 18, Color("#4a2a30"))
		for i in n:
			var k = n - 1 - i if rev else i; var on = room.prog > k or room.open
			spr("glifos", int(room.order[k]), 12, x + 1 + i * 17, y + 1, false, Color("#ffe08a") if on else Color("#d8b898"))
			if i < n - 1: _rect(world, x + 14 + i * 17, y + 7, 2, 1, Color("#e0a868"))
	if room.tz > 0:                                        # tempo que falta para a grade fechar
		var k = room.tz / float(room.tzmax); _rect(world, p.x - 6, p.y - 9, 18, 3, Color("#1a0f1e")); _rect(world, p.x - 5, p.y - 8, 16 * k, 1, Color("#ffd860") if k > 0.3 else Color("#ff6a4a"))

const SPR := {"boaz0": "boaz", "boaz2": "boaz", "boaz5": "boaz", "boaz7": "boaz", "sem4": "sem", "sem8": "sem", "boaz9": "fogueira", "boaz10": "boaz"}
func _draw_people() -> void:
	for q in lights: if q.on: _rect(world, q.x - 3, q.y - 3, 6, 6, Color("#ffcf6b")); _rect(world, q.x - 1, q.y - 2, 3, 4, Color("#fff6d0"))
	for n in people:
		var sn: String = SPR.get(n.id, n.id)
		if sn.begins_with("fogo"): continue                   # a fogueira já é desenhada com a sala
		if sn == "fogueira": spr("fogueira", int(t / 6) % 4, 24, n.x - 12, n.feet - 25); continue
		var left: bool = n.f < 0 if n.f != 0 else (p != null and p.x + 3 < n.x)
		spr(sn, 2 + int(t / 5) % 6 if n.go > 0 and sn == "boaz" else (1 if (t + int(n.x)) % 74 > 40 else 0), 36, n.x - 18, n.feet - 33, left, Color(1, 1, 1, n.a))

func _draw_enemy(e: Dictionary) -> void:
	if not e.alive: return
	if e.kind == "walker": spr("calado", int(e.t / 9) % 4, 20, e.x + 3 - 10, e.y + e.h - 19, e.dir < 0)
	elif e.kind == "pilgrim": spr("peregrino", int(e.x / 4) % 4, 20, floor(e.x) + 3 - 10, e.y + e.h - 21, e.dir < 0)
	else:
		var left: bool = p != null and p.x < e.x
		spr("sussurro", int(e.t / 7) % 6, 28, e.x + 3 - (8 if left else 19), e.y + 3 - 11, left)

# ---------- Dag ----------
func _dag_frame(pl) -> int:
	if pl.dash_t > 0: return 13
	if pl.climbing: return 11 + (int(t / 7) % 2 if absf(pl.vy) > 0.2 else 0)
	if not pl.on_ground: return 9 if pl.vy < 0.4 else 10
	if absf(pl.vx) > 0.35: return 3 + int(run_f) % 6
	if state == "play" and Input.is_action_pressed("up"): return 14
	return 2 if t % 190 < 7 else (1 if t % 64 > 36 else 0)

func draw_dag(pl) -> void:
	var fl: bool = pl.facing < 0; var dir = -1 if fl else 1
	var fr = _dag_frame(pl); var cx: float = pl.x + 3; var feet: float = pl.y + 11
	var lit: bool = pl.dashes > 0
	# cachecol: corda com contorno, dourado com luz, violeta sem
	var nk = Vector2(cx - dir * 2, feet - 6 - (1 if fr == 1 else 0) * -1)
	if scarf.is_empty(): for i in 7: scarf.append(nk)
	var prev = nk
	for i in scarf.size():
		var w = Vector2(-dir * (0.9 + absf(pl.vx) * 0.5) - pl.vx * 0.25, 0.75 - pl.vy * 0.35 + sin(t / 7.0 - i * 0.9) * (0.35 + absf(pl.vx) * 0.25))
		var tg: Vector2 = scarf[i].lerp(prev + w * 1.7, 0.5); var d = tg - prev
		if d.length() > 2.1: tg = prev + d.normalized() * 2.1
		scarf[i] = tg; prev = tg
	var c1 = Color("#ff8a2a") if lit else Color("#5a5a92"); var c2 = Color("#ffd860") if lit else Color("#8f8fc4")
	if pl.max_dashes > 0 and lit and pl.dash_t > 0: c1 = Color.WHITE; c2 = Color("#fff0b0")
	for i in scarf.size(): var r = 4 if i < 5 else 3; _rect(world, round(scarf[i].x) - 2, round(scarf[i].y) - 2, r, r, Color("#1a0f1e"))
	for i in scarf.size(): var r = 2 if i < 5 else 1; _rect(world, round(scarf[i].x) - 1, round(scarf[i].y) - 1, r, r, c1.lerp(c2, i / 6.0))
	var tint = Color.WHITE
	if pl.stamina < 28 and not pl.on_ground and (t / 4) % 2 == 0: tint = Color(1.0, 0.5, 0.45)
	spr("dag", fr, 20, cx - 10, feet - 19, fl, tint, sq)
	_rect(world, round(cx) - 3, round(feet) - 7, 6, 2, c1)
	_rect(world, round(cx) - 3 + (4 if fl else 0), round(feet) - 7, 2, 1, c2)
	# lanterna balançando na mão
	var l = Vector2(round(cx + dir * 6 - pl.vx * 0.7), round(feet - 5 - (3 if pl.climbing else 0) - clampf(pl.vy * 0.5, -1, 2)))
	_rect(world, l.x - 2, l.y - 3, 5, 7, Color("#1a0f1e")); _rect(world, l.x - 1, l.y - 2, 3, 1, Color("#c98a3a"))
	_rect(world, l.x - 1, l.y - 1, 3, 3, Color("#ffd860") if lit else Color("#4a5a8a")); _rect(world, l.x, l.y, 1, 1, Color.WHITE if lit else Color("#7a8ac0")); _rect(world, l.x - 1, l.y + 2, 3, 1, Color("#8a5a20"))
	_lamp_pos = l; _lamp_lit = lit

# ---------- Sem ----------
func _boss_sky() -> void:
	var k = boss.phase
	if boss.mode == "change": k += clampf(boss.t / 110.0, 0, 1)
	if boss.mode == "dead": k = maxf(0, 2 - boss.t / 60.0)
	_rect(world, -4, -4, W + 8, H + 8, Color(0.75, 0.22, 0.2, 0.42 * clampf(k, 0, 1) * (1 - clampf(k - 1, 0, 1))))
	if k > 1: _rect(world, -4, -4, W + 8, H + 8, Color(0.07, 0.03, 0.2, 0.75 * clampf(k - 1, 0, 1)))

func _draw_boss() -> void:
	var b = boss; var jit = Vector2(randi_range(-1, 1), randi_range(-1, 1)) if b.mode == "change" or b.hurt_t > 20 or (b.mode == "dead" and b.t < 140) else Vector2.ZERO
	var fr = {"calm": 0}.get("x", b.expr); var m = Color.WHITE
	if b.hurt_t > 30 and flash_on: m = Color(3, 3, 3)
	if b.mode == "dead" and b.t > 170: m.a = 1.0
	for i in 9:                                             # fios de fé que sobem de Sem para a torre
		if b.mode == "dead": break
		var x0 = b.fx - 44 + i * 11; for k in 7: var y = b.fy + 40 - fmod(t * (0.8 + (i % 3) * 0.3) + k * 17 + i * 23, 120.0); _rect(world, round(x0 + sin(y / 13.0 + i) * 3), round(y), 1, 5, Color(1, 0.85, 0.45, 0.5))
	spr("sem_corpo", fr, 112, b.fx - 56 + jit.x, b.fy - 50 + jit.y, false, m)
	if b.gold_heart: spr("coracao", int(t / 5) % 4, 32, b.fx - 16, b.heart_y() - 16)
	elif b.mode == "bow" and b.t > 40: world.draw_arc(Vector2(b.fx, b.heart_y()), 6 + (b.t % 20) * 0.6, 0, TAU, 20, Color("#ffcf6b", 0.6), 1)
	for h in b.hands:
		var j = randi_range(-1, 1) if h.m == "lock" else 0
		if h.m in ["aim", "lock"]:                       # sombra: onde a mão vai cair
			var a = 0.35 + 0.3 * sin(t / (2.0 if h.m == "lock" else 5.0))
			_rect(world, h.x - 20, 150, 40, 2, Color("#ff5a3a", a)); _rect(world, h.x - 20, h.y + 17, 1, 150 - h.y - 17, Color("#ff5a3a", a * 0.35)); _rect(world, h.x + 19, h.y + 17, 1, 150 - h.y - 17, Color("#ff5a3a", a * 0.35))
		if h.m == "side" and h.t > 20: for i in 6: _rect(world, h.x + h.dir * (30 + i * 16 + (t * 2) % 16), 147 - (i % 2) * 3, 5, 1, Color("#ff7a4a", 0.7))
		var gf = 2 if h.gold and (h.t < 90 or (t / 4) % 2 == 0) else 0
		spr("sem_mao", h.pose + gf, 52, h.x - 25 + j, h.y - 20, h.side > 0)
	for q in b.bricks:
		if q.wait > 0:
			if q.wait < 46: _rect(world, q.x - 5, 16, 11, 1, Color("#ff5a3a", 0.4 + 0.4 * sin(t / 3.0))); if t % 5 == 0: parts.append({"x": q.x + randf_range(-4, 4), "y": 17.0, "vx": 0.0, "vy": 0.4, "life": 22.0, "c": Color("#d9c0b3"), "s": 1})
		else: spr("sem_tijolo", 0, 16, q.x - 8, q.y - 6)
	for q in b.waves:
		for i in 4: _rect(world, round(q.x - signf(q.v) * i * 4) - 2, 152 - (11 - i * 3), 4, 11 - i * 3, [Color("#fff6c0"), Color("#ffb84a"), Color("#d9703e"), Color("#8e3629")][i])
	for q in b.orbs: spr("prece", int(t / 5) % 2, 14, q.x - 7, q.y - 7)
	if b.beam != null:
		var a = Vector2(b.fx, b.fy + 8); var e: Vector2 = b.beam_end()
		if b.beam.t < 66:
			var lock: bool = b.beam.t >= 46
			world.draw_line(a, e, Color("#ff5a3a", 0.8 if lock else 0.4), 2.0 if lock and t % 4 < 2 else 1.0)
			world.draw_circle(a, 3 + b.beam.t * 0.1, Color("#ffe9a0", 0.8))
		elif b.beam.t < 92:
			var w = 13.0 + sin(t * 1.3) * 2
			world.draw_line(a, e, Color("#ff7a3a"), w + 5); world.draw_line(a, e, Color("#ffd860"), w); world.draw_line(a, e, Color.WHITE, w * 0.5); world.draw_circle(a, w, Color.WHITE)

# ---------- partículas de ambiente ----------
func _draw_amb() -> void:
	for i in amb.size():
		var o = amb[i]; var z = 0.3 + (i % 5) * 0.2
		var x = fposmod(o.x - cam.x * z, W + 40) - 20; var y = fposmod(o.y - cam.y * z, H + 12) - 6; x = round(x); y = round(y)
		match o.k:
			"ember": _rect(world, x, y, 1 + i % 2, 1 + i % 2, Color("#ffc060") if int(o.t) % 20 < 10 else Color("#ff6a20"))
			"drip": _rect(world, x, y, 1, 4, Color(0.75, 1, 0.95, 0.4))
			"wind": _rect(world, x, y, int(o.len), 1, Color(1, 1, 1, 0.5))
			"petal": _rect(world, x, y, 2, 1 + (int(o.t) / 12) % 2, Color("#ffb3d1") if i % 2 else Color("#fff0f6"))
			"leaf": _rect(world, x, y, 2, 1 + (int(o.t) / 14) % 2, Color("#e0a050") if i % 2 else Color("#9aa84a"))
			"fly": _rect(world, x, y, 1, 1, Color(1, 0.86, 0.47, 0.45 + sin(o.t / 10.0) * 0.45))
			"spark": _rect(world, x, y, 1, 1 + i % 2, Color("#ffd0e0", 0.8))
			"cloth": _rect(world, x, y, 2, 1, [Color("#ff6a5d"), Color("#ffcf6b"), Color("#5dc7ff")][i % 3])
			_: _rect(world, x, y, 1, 1, Color(1, 0.94, 0.82, 0.3 + (i % 3) * 0.15))

# ---------- luz ----------
func _glow(x: float, y: float, r: float, c: Color, a: float) -> void:
	glow_node.draw_texture_rect(glow_tex, Rect2(x - r, y - r, r * 2, r * 2), false, Color(c, a))

func _draw_glows() -> void:
	if cine != null:
		glow_node.draw_set_transform(Vector2.ZERO)
		for q in cine.glows(): _glow(q[0], q[1], q[2], q[3], q[4])
		return
	if state == "slide" and room != null: glow_node.draw_set_transform(_off - cam.round() + slide.sh); _with_other(_room_glows)
	if room == null:
		glow_node.draw_set_transform(Vector2.ZERO); _glow(_lamp_pos.x, _lamp_pos.y, 30, Color("#ffb84a"), 0.55); _glow(160, 20, 70, Color("#ffcf6b"), 0.14 + sin(t / 40.0) * 0.04); return
	glow_node.draw_set_transform(_off - cam.round())
	_room_glows()
	if boss != null:
		for h in boss.hands: if h.gold: _glow(h.x, h.y, 44 + sin(t / 4.0) * 5, Color("#ffc040"), 0.55)
		for q in boss.orbs: _glow(q.x, q.y, 14, Color("#ffb040"), 0.5)
		if boss.gold_heart: _glow(boss.fx, boss.heart_y(), 56 + sin(t / 4.0) * 6, Color("#ffc040"), 0.6)
		if boss.mode == "dead": _glow(boss.fx, boss.fy, 110, Color("#ffe0a0"), minf(0.5, boss.t / 200.0))
		elif boss.expr == 1: for s in [-14, 14]: _glow(boss.fx + s, boss.fy + 8, 14, Color("#ff5a3a"), 0.5)
	if p != null and not p.dead: _glow(_lamp_pos.x, _lamp_pos.y, 34 if _lamp_lit else 16, Color("#ffb84a") if _lamp_lit else Color("#6a7aa8"), (0.2 if pal_name in ["ruin", "sand"] else 0.3) if _lamp_lit else 0.25)

func _room_glows() -> void:
	for c in room.crystals: if c.t == 0: _glow(c.x + 3, c.y + 3, 18 + sin(t / 15.0) * 2, Color("#ffc850"), 0.42)
	for w in room.words: if not w.got: _glow(w.x + 3, w.y + 3, 22 + sin(t / 18.0) * 3, Color("#ffd86b"), 0.45)
	for q in room.seals: _glow(q.x + 6, q.y + 6, 24 if q.lit else 14, Color("#ffcf6b") if q.lit else Color("#8f8fd0"), 0.45 if q.lit else 0.25)
	for l in room.lamps: if l.lit: _glow(l.x, l.y - 4, 40 + sin(t / 6.0 + l.x) * 2, Color("#5a9aff") if l.has("torch") else Color("#ffa040"), 0.36 if l.has("torch") else 0.42)
	for q in room.bells: _glow(q.x + 5, q.y + 5, 20, Color("#ff7a5a") if not room.tog else Color("#5ab0ff"), 0.35)
	for q in room.keyo: if not q.got and not room.solved: _glow(q.x + 4, q.y + 4, 20, Color("#ffd860"), 0.4)
	for q in room.rotors:
		for i in int(q.n): var b = Phys.rotor_pos(q, i, room.t); _glow(b.x, b.y, 17, Color("#ff7a3a"), 0.5)
	for q in lights: if q.on: _glow(q.x, q.y, 38 + sin(t / 9.0 + q.x) * 2, Color("#ffb050"), 0.4)
	for n in room.npcs: _glow(n.x + 4, n.y, 46 + sin(t / 5.0) * 3, Color("#ff9a3a"), 0.3)
	for n in people:
		if n.id.begins_with("sem") or n.id == "vulto": _glow(n.x + (-10 if p != null and p.x < n.x else 10), n.feet - 16, 28, Color("#ffc860"), 0.4 * n.a)
		elif SPR.get(n.id, "") == "fogueira": _glow(n.x, n.feet - 8, 46 + sin(t / 5.0) * 3, Color("#ff9a3a"), 0.3)
	for e in room.enemies: if e.alive: _glow(e.x + 3, e.y + 1, 13, Color("#d060ff") if e.kind == "floater" else Color("#ffd070"), 0.25)
	pecas.glows(); cidade.glows()

func _update_dark() -> void:
	var L = []; var o = _off - cam.round()
	if p != null: L.append(Vector4(p.x + 3, p.y + 4, (92 if p.dashes > 0 else 70) + sin(t / 10.0) * 2, 0))
	if boss != null:
		L.append(Vector4(boss.fx, boss.fy + 8, 66, 0))
		for h in boss.hands: L.append(Vector4(h.x, h.y, 40, 0))
		for q in boss.bricks: if q.wait < 40 and L.size() < 28: L.append(Vector4(q.x, maxf(q.y, 14), 13, 0))
		for q in boss.waves: L.append(Vector4(q.x, 146, 22, 0))
		for q in boss.orbs: if L.size() < 28: L.append(Vector4(q.x, q.y, 16, 0))
	for l in room.lamps: L.append(Vector4(l.x, l.y - 4, 74 if l.lit else 12, 0))
	for c in room.crystals: if c.t == 0: L.append(Vector4(c.x + 3, c.y + 3, 26, 0))
	for q in room.rotors: for i in int(q.n): var b = Phys.rotor_pos(q, i, room.t); L.append(Vector4(b.x, b.y, 20, 0))
	for q in room.keyo: if not q.got: L.append(Vector4(q.x + 4, q.y + 4, 26, 0))
	for d in room.locks: if not d.open: L.append(Vector4((d.x + d.x2 + 1) * 4, (d.y + d.y2 + 1) * 4, 26, 0))
	var cl = ROOMS[idx].def.get("clue")
	if cl != null and room.order != null: L.append(Vector4(cl[0] * T + 25, cl[1] * T + 7, 44, 0))
	for w in room.words: if not w.got: L.append(Vector4(w.x + 3, w.y + 3, 24, 0))
	for q in room.seals: L.append(Vector4(q.x + 6, q.y + 6, 44 if q.lit else 20, 0))
	for n in room.npcs: L.append(Vector4(n.x + 4, n.y + 2, 60, 0))
	for n in people: L.append(Vector4(n.x, n.feet - 12, 60 if SPR.get(n.id, "") == "fogueira" else 34, 0))
	pecas.lights(L)
	for e in room.enemies: if e.alive: L.append(Vector4(e.x + 3, e.y + 3, 14, 0))
	L = L.filter(func(q): return q.x + o.x > -80 and q.x + o.x < W + 80 and q.y + o.y > -80 and q.y + o.y < H + 80)
	if L.size() > 32:                                       # o que está mais perto de Dag vem primeiro
		var me = L.pop_front(); L.sort_custom(func(a, b): return absf(a.x - me.x) + absf(a.y - me.y) - a.z < absf(b.x - me.x) + absf(b.y - me.y) - b.z); L.push_front(me)
	while L.size() < 32: L.append(Vector4(-999, -999, 1, 0))
	var arr = PackedVector4Array(); for l in L.slice(0, 32): arr.append(Vector4(l.x + o.x, l.y + o.y, l.z, 0))
	dark_rect.material.set_shader_parameter("lights", arr)
	var k = 0.8 if room.dark else (0.5 if boss != null else 0.0)
	if state == "slide": k = lerpf(0.8 if slide.from.room.dark else 0.0, k, slide.k / float(SLIDE))
	dark_rect.material.set_shader_parameter("amount", k)

# transição: a tela se fecha em tijolos, fileira por fileira
func _draw_top() -> void:
	if fade > 0:
		for r in 12: for k in 11:
			var a = clampf(fade * 2.2 - (11 - r) / 11.0 * 0.9 - hsh(r + wipe_seed, k) * 0.3, 0, 1)
			if a <= 0: continue
			var x = k * 32 - (16 if r % 2 else 0); var y = r * 16; var w = 32 * minf(1, a * 1.4); var h = 16 * minf(1, a * 1.4)
			_rect(top_node, x + (32 - w) / 2, y + (16 - h) / 2, w, h, Color("#120a18"))
			if a < 1 and w > 6: _rect(top_node, x + (32 - w) / 2 + 1, y + (16 - h) / 2, w - 2, 1, Color("#5a3a4a"))
	if state == "wake":                                     # escuro; as pálpebras abrem, fecham e abrem de vez
		var o = 0.0
		if wake_t > 90: o = 0.32 * sin(clampf((wake_t - 90) / 50.0, 0, 1) * PI)
		if wake_t > 145: o = smoothstep(145, 215, wake_t)
		var hh = 92 * (1.0 - o)
		for k in range(0, 32): var x = k * 10; var cv = pow((x + 5 - 160) / 160.0, 2) * 26 * (1.0 - o) * o * 4; _rect(top_node, x, -4, 10, hh + 4 + cv, Color.BLACK); _rect(top_node, x, H - hh - cv, 10, hh + 4 + cv, Color.BLACK)
	if flash > 0: _rect(top_node, -4, -4, W + 8, H + 8, Color(1, 0.98, 0.92, flash if flash_on else flash * 0.4))

func _draw_title_scene() -> void:
	# a torre crescendo ao longe, em degraus
	var cx = 160; var base = 184
	for i in 11:
		var w = 150 - i * 12; var hh = 15; var y = base - (i + 1) * hh
		var c = Color("#4b2b3a").lerp(Color("#a8506a"), i / 13.0)
		_rect(world, cx - w / 2, y, w, hh, c); _rect(world, cx - w / 2, y, w, 1, c.lightened(0.35)); _rect(world, cx - w / 2 + w - 7, y + 1, 7, hh - 1, c.darkened(0.25)); _rect(world, cx - w / 2, y + hh - 2, w, 2, c.darkened(0.35))
		for k in w / 11 - 1:
			var on = hsh(i, k) < 0.42
			_rect(world, cx - w / 2 + 6 + k * 11, y + 5, 3, 6, Color("#ffcf6b", 0.65 + sin(t / 30.0 + i * 3 + k) * 0.35) if on else c.darkened(0.45))
	var tip = base - 11 * 15; var gr = fmod(t / 5.0, 15)
	_rect(world, cx - 9, tip - gr, 18, gr, Color("#a8506a"))
	for i in 3: _rect(world, cx - 8 + ((t / 9 + i * 7) % 5) * 4, tip - gr - 3 - (t + i * 5) % 9, 4, 2, Color("#ffd27a"))
	_rect(world, 0, 172, W, 12, Color("#2b1a2e")); _rect(world, 0, 172, W, 1, Color("#c79a4b"))
	for i in 30:
		var x = i * 11; var hh = 6 + int(hsh(i, 3) * 13)
		if absi(x - cx + 6) < 84: continue
		_rect(world, x, 172 - hh, 10, hh, Color("#2b1a2e")); _rect(world, x, 172 - hh, 10, 1, Color("#7a4440"))
		if hsh(i, 5) < 0.6: _rect(world, x + 3, 172 - hh + 3, 2, 2, Color("#ffcf6b"))
	var fake = Phys.Player.new(); fake.x = 46; fake.y = 172 - 11; fake.on_ground = true; sq = Vector2.ONE
	draw_dag(fake)

func make_face(who: String) -> Texture2D:                   # "QUEM" ou "QUEM:humor"
	var q = who.split(":"); var n: String = "face_" + S.FACE.get(q[0], "dag"); return tex[n + "_" + q[1]] if q.size() > 1 and tex.has(n + "_" + q[1]) else tex[n]

