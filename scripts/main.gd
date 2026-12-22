# BABEL — jogo principal (Godot 4): estados, entrada, desenho procedural, interface.
extends Node2D

const W := 320
const H := 184
const T := 8
const SAVE_PATH := "user://save4.json"
const SETTINGS_PATH := "user://settings.json"

var FLOORS: Array
var S: Dictionary
var ROOMS: Array = []
var TOTAL_WORDS = 0

# acc: destaque · hi: poeira · amb: partículas de ambiente · glow: cor da luz ambiente
const PALS := {
	"ruin": {"acc": "#ffcf6b", "hi": "#c9b48c", "amb": "dust"},
	"sand": {"acc": "#ffd27a", "hi": "#f3d483", "amb": "dust"}, "kiln": {"acc": "#ff8a3d", "hi": "#b7a5a0", "amb": "ember"},
	"aqua": {"acc": "#9ff0e0", "hi": "#7fd39a", "amb": "drip"}, "wood": {"acc": "#ffd38a", "hi": "#e6b97a", "amb": "leaf"},
	"city": {"acc": "#ffcf6b", "hi": "#ffdc7d", "amb": "fly"}, "split": {"acc": "#ffd0e0", "hi": "#f0a0f0", "amb": "spark"},
	"market": {"acc": "#ffcf6b", "hi": "#ff8a6a", "amb": "cloth"}, "garden": {"acc": "#ffb3d1", "hi": "#a4dd62", "amb": "petal"},
	"dark": {"acc": "#8fd8ff", "hi": "#7fe6d8", "amb": "mote"}, "summit": {"acc": "#fff3a0", "hi": "#fff0a0", "amb": "wind"}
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
var bonds = {}               # quem -> afeto
var capture = null           # esperando tecla/botão no menu de controles
var ctrl_row = 0
var ctrl_col = 0
var top = 0                 # sala mais alta alcançada
var done = false            # já viu o final
var pad: Pad
var party := Party.new()
var show_party = true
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
var near_npc = null
var p_up = false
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
var card_p: Label
var dlg_panel: PanelContainer
var dlg_face: TextureRect
var dlg_who: Label
var dlg_txt: Label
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
	var ad = _autotest_dir()
	if ad != "": _autotest(ad)

# ---------- entrada ----------
const ACTIONS := [["left", "Esquerda"], ["right", "Direita"], ["up", "Cima / conversar"], ["down", "Baixo"], ["jump", "Pular"], ["dash", "Impulso de luz"], ["grab", "Agarrar"], ["pause", "Pausa"]]
var binds = {}   # acao -> {"k": [teclas físicas], "j": ["b0", "a5+"...]}  (b = botão, a = eixo e sentido)

func _default_binds() -> void:
	binds = {
		"left": {"k": [KEY_LEFT, KEY_A], "j": ["b13", "a0-"]}, "right": {"k": [KEY_RIGHT, KEY_D], "j": ["b14", "a0+"]},
		"up": {"k": [KEY_UP, KEY_W], "j": ["b11", "a1-"]}, "down": {"k": [KEY_DOWN, KEY_S], "j": ["b12", "a1+"]},
		"jump": {"k": [KEY_C, KEY_SPACE, KEY_K], "j": ["b0"]}, "dash": {"k": [KEY_X, KEY_J, KEY_SHIFT], "j": ["b2", "b1"]},
		"grab": {"k": [KEY_Z, KEY_L, KEY_V], "j": ["b10", "b9", "a5+"]}, "pause": {"k": [KEY_ESCAPE, KEY_P], "j": ["b6"]}}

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

# troca a tecla/botão de uma ação. Se já era de outra, as duas trocam de lugar: nenhuma ação fica sem comando.
func rebind(a: String, dev: String, code) -> void:
	var old = binds[a][dev]
	for o in binds:
		if o != a and binds[o][dev].has(code):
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
	tip_lbl.text = "%s confirmar" % ok + ("" if using_pad else " · F11 tela cheia"); ctrl_tip.text = "%s trocar   %s voltar" % [ok, bk]; list_tip.text = "%s confirmar   %s voltar" % [ok, bk]; diary_tip.text = "%s voltar" % bk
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
	return {"x": x, "y": y, "jump": Input.is_action_pressed("jump"), "dash": Input.is_action_pressed("dash"), "grab": Input.is_action_pressed("grab")}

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
	# menus e diálogos: setas, Enter, Esc e os botões padrão sempre funcionam, mesmo com tudo reconfigurado
	if e is InputEventKey and e.pressed:
		var fx = {KEY_UP: "up", KEY_DOWN: "down", KEY_LEFT: "left", KEY_RIGHT: "right", KEY_ENTER: "ok", KEY_KP_ENTER: "ok", KEY_ESCAPE: "back", KEY_BACKSPACE: "back"}
		if fx.has(e.physical_keycode): act(fx[e.physical_keycode]); return
	if e is InputEventJoypadButton and e.pressed:
		var fx = {JOY_BUTTON_DPAD_UP: "up", JOY_BUTTON_DPAD_DOWN: "down", JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right", JOY_BUTTON_START: "start", pad.ok_button(): "ok", pad.back_button(): "alt" if state in ["dialog", "cine"] else "back"}
		if fx.has(e.button_index): act(fx[e.button_index]); return
	if e is InputEventJoypadMotion and e.axis < 2: act((["left", "right"] if e.axis == 0 else ["up", "down"])[1 if e.axis_value > 0 else 0]); return
	for a in [["up", "up"], ["down", "down"], ["left", "left"], ["right", "right"], ["pause", "back"], ["jump", "ok"], ["dash", "alt"]]:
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
		var y = 43 + i * 11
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
var diary_pg = 0
func diary_draw() -> void:
	for c in diary_box.get_children(): c.queue_free()
	var L = []
	for q in S.PEOPLE:
		var line = ""
		for st in q.steps: if talked.has(st[0]): line = st[1]
		if line != "": L.append([q, line])
	var pages = maxi(1, ceili(L.size() / 8.0)); diary_pg = posmod(diary_pg, pages)
	for k in mini(8, L.size() - diary_pg * 8):
		var q = L[diary_pg * 8 + k][0]; var x = 8 + (k % 2) * 154; var y = 26 + int(k / 2) * 34
		var f = TextureRect.new(); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.texture = tex["face_" + q.face]; f.position = Vector2(x, y); f.size = Vector2(30, 30); f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; diary_box.add_child(f)
		var a = _lbl(q.name, font_vt, 11, GOLD, HORIZONTAL_ALIGNMENT_LEFT); a.position = Vector2(x + 34, y - 4); diary_box.add_child(a)
		var b = _lbl(L[diary_pg * 8 + k][1], font_vt, 9, INK, HORIZONTAL_ALIGNMENT_LEFT); b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.add_theme_constant_override("line_spacing", -2); b.position = Vector2(x + 34, y + 7); b.size = Vector2(116, 24); diary_box.add_child(b)
	if L.is_empty():
		var b = _lbl("Você ainda não conversou com ninguém.", font_vt, 11, DIM); b.position = Vector2(0, 80); b.size = Vector2(W, 12); diary_box.add_child(b)
	if pages > 1:
		var b = _lbl("← %d de %d →" % [diary_pg + 1, pages], font_vt, 11, GOLD); b.position = Vector2(0, 160); b.size = Vector2(W, 12); diary_box.add_child(b)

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
				["pads", "Símbolos dos botões", pad.style_name()], ["party", "Companheiros à vista", _on(show_party)], ["ctrl", "Teclas e botões", ""], ["back", "Voltar", ""]]
		"floors":
			lst.title = "Andares"
			for i in ROOMS.size():
				if not ROOMS[i].first or i > maxi(top, 0): continue
				var f = ROOMS[i].floor; var a = 0; var b = 0
				for q in ROOMS: if q.floor == f: b += q.words.size(); a += _words_in(q.def)
				L.append(["go%d" % i, ("%d · " % int(f.n) if f.n > 0 else "") + f.name, "%d de %d palavras" % [a, b]])
			if top != idx: L.append(["go%d" % top, "De onde parei", ROOMS[top].floor.name])
			L.append(["back", "Voltar", ""])
		"confirm":
			lst.title = "Nova jornada"; L = [["back", "Cancelar", ""], ["new!", "Apagar e recomeçar", ""]]
	lst.rows = L; lst.i = clampi(lst.i, 0, L.size() - 1); list_draw()

func _on(b: bool) -> String: return "ligado" if b else "desligado"
func is_full() -> bool: return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
func _words_in(def: Dictionary) -> int:
	var n = 0
	for w in words: if w.begins_with(def.id + ":"): n += 1
	return n

func list_draw() -> void:
	for c in list_box.get_children(): c.queue_free()
	list_title.text = lst.title; list_note.text = "A jornada salva será apagada: palavras, conversas e andares." if lst.kind == "confirm" else ""
	var n = lst.rows.size(); var y0 = 78 if n < 4 else 36
	for k in n:
		var q = lst.rows[k]; var on = k == lst.i; var y = y0 + k * 10.6
		var pn = Panel.new(); pn.add_theme_stylebox_override("panel", _box(GOLD if on else Color(0, 0, 0, 0), GOLD, 0, 2)); pn.position = Vector2(40, y); pn.size = Vector2(240, 11); list_box.add_child(pn)
		var col = Color("#1a0f0a") if on else INK
		var a = _lbl(q[1], font_vt, 11, col, HORIZONTAL_ALIGNMENT_LEFT if q[2] != "" else HORIZONTAL_ALIGNMENT_CENTER); a.position = Vector2(48, y - 1); a.size = Vector2(224, 12); list_box.add_child(a)
		var b = _lbl(q[2], font_vt, 11, col, HORIZONTAL_ALIGNMENT_RIGHT); b.position = Vector2(48, y - 1); b.size = Vector2(224, 12); list_box.add_child(b)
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
		"party": show_party = not show_party
		_:
			if not press: return
			play_sfx("select")
			if id == "back": list_close()
			elif id == "ctrl": do_menu("ctrl")
			elif id == "new!": list_back = []; show_scr("list", false); new_game()
			elif id.begins_with("go"): list_back = []; show_scr("list", false); show_scr("pause", false); travel(int(id.substr(2)))
			return
	play_sfx("blip"); _save_settings(); list_fill()

func travel(i: int) -> void:
	state = "play"; freeze = 0; fade_dir = 1; wipe_seed = randi() % 999; on_fade = func(): enter_room(i, null)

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
	for n in ["dag", "dag_chao", "dag_queda", "boaz", "boaz2", "noa", "noa2", "icabode", "icabode2", "sem", "nata", "fogueira", "tabua", "sandalias", "passaro", "boaz_porta", "tirza", "ofer", "judite", "abner", "jubal", "lia", "zimri", "hadassa",
		"sino", "chave", "porta", "cadeado", "placa", "trocas", "grade", "brasa", "tocha", "glifos", "prece", "calado", "sussurro", "cristal", "cristal_off", "mola", "palavra", "lampada", "selo", "portao", "andaime", "balsa", "sem_corpo", "sem_mao", "sem_tijolo", "coracao"]:
		tex[n] = load("res://art/spr/" + n + ".png")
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
	for n in ["jump", "walljump", "dash", "land", "die", "respawn", "spring", "crystal", "refill", "crumble", "word", "free", "talk", "blip", "select", "lamp", "hop", "tired", "seal", "gate", "slam", "roar", "aim", "beam", "gold", "hit", "brick", "bell", "key", "door", "plate", "tick", "wrong"]:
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
	var st: AudioStreamOggVorbis = load("res://audio/music_" + n + ".ogg"); st.loop = n not in ["fall", "collapse"]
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
	var cbg = ColorRect.new(); cbg.color = Color(0, 0, 0, 0.72); cbg.position = Vector2(0, 40); cbg.size = Vector2(W, 96); card.add_child(cbg)
	card_n = _lbl("", font_px, 7, DIM); card_n.position = Vector2(0, 48); card_n.size = Vector2(W, 10); card.add_child(card_n)
	card_t_lbl = _lbl("", font_px, 28, GOLD); card_t_lbl.position = Vector2(0, 58); card_t_lbl.size = Vector2(W, 32); card.add_child(card_t_lbl)
	card_t_lbl.add_theme_color_override("font_shadow_color", Color("#3a1a10")); card_t_lbl.add_theme_constant_override("shadow_offset_y", 2)
	card_s = _lbl("", font_px, 9, INK); card_s.position = Vector2(0, 92); card_s.size = Vector2(W, 12); card.add_child(card_s)
	card_p = _lbl("", font_vt, 10, Color("#e8d8bf")); card_p.position = Vector2(30, 106); card_p.size = Vector2(W - 60, 24)
	card_p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; card.add_child(card_p)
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
	menus.pause = _menu(pa, [["resume", "Continuar"], ["floors", "Andares"], ["diary", "Quem anda comigo"], ["retry", "Recomeçar sala"], ["assist", "Assistência: desligada"], ["options", "Opções"], ["quit", "Voltar ao título"]], 48, "pause")
	# controles
	var ct = _screen("ctrl", Color("#0b0709"))
	var chh = _lbl("Controles", font_px, 20, GOLD); chh.position = Vector2(0, 6); chh.size = Vector2(W, 24); ct.add_child(chh)
	for c in 2:
		var h = _lbl(["Teclado", "Controle"][c], font_px, 7, DIM); h.position = Vector2([118, 214][c], 32); h.size = Vector2(92, 10); ct.add_child(h)
	_setup_ctrl(ct)
	ctrl_tip = _lbl("", font_vt, 11, DIM); ctrl_tip.position = Vector2(0, 169); ctrl_tip.size = Vector2(W, 12); ct.add_child(ctrl_tip)
	# diário
	var di = _screen("diary", Color("#0b0709"))
	var dh = _lbl("Quem anda comigo", font_px, 14, GOLD); dh.position = Vector2(0, 6); dh.size = Vector2(W, 18); di.add_child(dh)
	diary_box = Control.new(); diary_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; di.add_child(diary_box)
	di.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: act("back"))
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
			elif a == "cont": b.visible = load_save() != null; b.disabled = not b.visible

func show_scr(n: String, on: bool) -> void:
	scr[n].visible = on
	if on: ui.move_child(scr[n], -1)                       # a tela aberta por último fica por cima

func do_menu(a: String) -> void:
	play_sfx("select")
	match a:
		"new":
			if load_save() != null: list_open("confirm")
			else: new_game()
		"cont":
			var d = load_save()
			if d == null: refresh_labels(); return
			_use_save(d); show_scr("title", false)
			if done: enter_room(2, false); toast("Antes da queda", "todos os andares estão abertos em Pausa, Andares")
			else: enter_room(idx, true)
		"options", "floors": list_open(a)
		"credits": show_credits("title")
		"ctrl":
			ctrl_back = state; state = "ctrl"; ctrl_row = 0; ctrl_col = 1 if using_pad else 0; ctrl_draw(); show_scr("ctrl", true); refresh_prompts()
		"diary":
			state = "diary"; diary_pg = 0; diary_draw(); show_scr("diary", true)
		"resume":
			state = "play"; show_scr("pause", false)
		"retry":
			state = "play"; show_scr("pause", false); die(true)
		"assist":
			assist = not assist; refresh_labels(); write_save()
		"quit":
			write_save(); show_scr("pause", false); to_title()
		"quit_game":
			get_tree().quit()

func new_game() -> void:
	words = {}; deaths = 0; frames = 0; talked = {}; picks = {}; bonds = {}; idx = 0; top = 0; done = false
	show_scr("title", false); start_fall()

func to_title() -> void:
	boss = null; boss_box.visible = false; state = "title"; show_scr("title", true); hud_l.visible = false; hud_r.visible = false; dlg_panel.visible = false
	refresh_labels(); sel.title = 0; menu_draw("title"); play_music("title"); cine = null; list_back = []; wake_t = -1; shake = 0; party.who = []
	room = null; p = null; _set_pal("sand"); title_room = true; card_t = 0; card.modulate.a = 0; hint_t = 0; toast_t = 0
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

func load_save():
	for path in [SAVE_PATH, SAVE_PATH + ".bak"]:
		var d = _read_json(path)
		if d == null or room_index(d.get("room", "")) < 0: continue
		for q in [["words", []], ["talked", []]]: if not d.get(q[0]) is Array: d[q[0]] = q[1]
		for q in ["picks", "bonds"]: if not d.get(q) is Dictionary: d[q] = {}
		for q in ["deaths", "frames"]: if not (d.get(q) is float or d.get(q) is int): d[q] = 0
		return d
	return null

func _use_save(d: Dictionary) -> void:
	idx = room_index(d.room); top = maxi(idx, room_index(d.get("top", d.room))); words = {}; talked = {}; picks = {}; bonds = {}
	var ok = {}
	for q in ROOMS: var rm = Phys.make_room(q.def); for w in rm.words: ok[w.id] = true
	for w in d.words: if ok.has(w): words[w] = true
	for k in d.talked: if k is String: talked[k] = true
	for k in d.picks: if d.picks[k] is float: picks[k] = clampi(int(d.picks[k]), 0, 1)
	for k in d.bonds: if d.bonds[k] is float: bonds[k] = int(d.bonds[k])
	deaths = maxi(0, int(d.deaths)); frames = maxi(0, int(d.frames)); assist = d.get("assist") == true; done = d.get("done") == true

func write_save() -> void:
	if no_talk and testing: return
	var f = FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
	if f == null: push_warning("não foi possível salvar"); return
	f.store_string(JSON.stringify({"v": 4, "room": ROOMS[idx].def.id, "top": ROOMS[top].def.id, "words": words.keys(), "deaths": deaths, "frames": frames, "talked": talked.keys(), "picks": picks, "bonds": bonds, "assist": assist, "done": done}))
	f.close()
	var d = DirAccess.open("user://")
	if d.file_exists(SAVE_PATH) and _read_json(SAVE_PATH) != null: d.rename(SAVE_PATH, SAVE_PATH + ".bak")
	d.rename(SAVE_PATH + ".tmp", SAVE_PATH)

func _save_settings() -> void:
	var f = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"binds": binds, "music": mus_vol, "sfx": sfx_vol, "vibrate": pad.vibrate, "shake": shake_on, "flash": flash_on, "pads": pad.forced, "party": show_party, "fullscreen": is_full()}))

func _load_settings() -> void:
	var s = _read_json(SETTINGS_PATH)
	if s == null: _apply_volume(); return
	var num = func(k, d, a, b): return clampi(int(s[k]), a, b) if s.get(k) is float else d
	mus_vol = num.call("music", 7, 0, 10); sfx_vol = num.call("sfx", 8, 0, 10); pad.forced = num.call("pads", -1, -1, 3)
	pad.vibrate = s.get("vibrate") != false; shake_on = s.get("shake") != false; flash_on = s.get("flash") != false; show_party = s.get("party") != false; _apply_volume()
	var sb = s.get("binds", {})
	for a in binds:                                       # só aceita o que estiver completo e válido
		if sb is Dictionary and sb.has(a) and sb[a] is Dictionary:
			for dev in ["k", "j"]:
				var v = sb[a].get(dev, [])
				if not v is Array: continue
				var good = v.filter(func(q): return (q is float and q > 0) if dev == "k" else (q is String and _good_code(q)))
				if not good.is_empty(): binds[a][dev] = good.map(func(q): return int(q) if dev == "k" else q)
	if s.get("fullscreen") == true: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _good_code(c: String) -> bool:
	if c.length() < 2: return false
	if c[0] == "b": return c.substr(1).is_valid_int() and int(c.substr(1)) in range(0, 128)
	return c[0] == "a" and c.right(1) in ["+", "-"] and c.substr(1, c.length() - 2).is_valid_int() and int(c.substr(1, c.length() - 2)) in range(0, 10)

# ---------- cenas ----------
func start_fall() -> void:
	idx = 0; room = null; p = null; cine = Cine.new(self, "fall"); state = "cine"; hud_l.visible = false; hud_r.visible = false; fade = 1.0; fade_dir = -1
	play_music("fall", 0.05)

func fall_end() -> void:
	cine = null; enter_room(0, false); fade = 0; fade_dir = 0; hud_l.visible = false; hud_r.visible = false; hint_t = 0
	state = "wake"; wake_t = 0; flash = 1.0 if flash_on else 0.35; shake = 30; pad.buzz(0.8, 1.0, 0.7)

func start_collapse() -> void:
	cine = Cine.new(self, "collapse"); state = "cine"; hud_l.visible = false; hud_r.visible = false; dark_rect.visible = false; shake = 0; play_music("collapse", 0.3)

func cine_skip() -> void:
	if cine == null or cine.t < 20: return
	if cine.warned > 0: cine.t = cine.end - 1; return
	cine.warned = 150; toast("", "Aperte de novo para pular")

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
			if a in ["back", "ok", "start", "alt"]: state = "pause"; show_scr("diary", false); play_sfx("blip")
			elif a in ["left", "right"]: diary_pg += 1 if a == "right" else -1; diary_draw(); play_sfx("blip")
		"list": list_act(a)
		"cine": if a in ["ok", "start", "alt", "back"]: cine_skip()
		"credits": if a in ["ok", "start", "alt", "back"]: credits_close()
		"play":
			if a == "start" or a == "back":
				if fade_dir == 1: return
				state = "pause"; sel.pause = 0; refresh_labels(); menu_draw("pause"); show_scr("pause", true); pad.stop()
		"dialog":
			if dlg.has("ch_i") and a in ["up", "down"]:
				dlg.ch_i = posmod(dlg.ch_i + (1 if a == "down" else -1), dlg.opts.size()); play_sfx("blip"); choice_draw()
			elif a in ["ok", "alt", "start"]: dlg_next()
		"end":
			if a in ["ok", "start", "alt"]: end_next()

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

func enter_room(i: int, show_card, from_right := false) -> void:
	idx = i; top = maxi(top, i); cine = null; wake_t = -1
	var R: Dictionary = ROOMS[i]
	room = Phys.make_room(R.def)
	for k in room.words.size():
		var w = room.words[k]; w.info = R.words[k] if k < R.words.size() else ["?", "?"]
		if words.has(w.id): w.got = true
	Phys.reset_room(room)
	p = Phys.make_player(room)
	if from_right: p.x = room.w * T - 16; p.facing = -1; while p.y > 8 and Phys.solid_rect(room, p.x, p.y, p.w, p.h): p.y -= 1
	_set_people(R.def); party.setup(S.PARTY, talked, room, p)
	if room.boss or room.final: party.who = []
	_set_pal(R.floor.pal); title_room = false
	_load_bg("heart" if room.final else R.floor.pal); room_tex = load("res://art/rooms/" + R.def.id + ".png")
	check = null; pend_check = false; gate_t = 0; cam = cam_goal(); ghosts = []; rings = []; sq = Vector2.ONE; hitstop = 0
	boss = null; boss_box.visible = false
	if room.boss:
		if talked.has("boss"): _open_summit()
		else: boss = Boss.new(); boss.seed_ = bot_seed if no_talk else randi() % 100000
	parts = []; trail = []; scarf = []; amb = []
	for k in 40: amb.append(_new_amb(true))
	state = "play"; dead_t = 0; fade = 1.0; fade_dir = -1; dlg_panel.visible = false; dlg = null
	hud_l.visible = true; hud_r.visible = true; show_scr("title", false)
	dark_rect.visible = room.dark
	play_music("heart" if room.final else ("sinar" if R.floor.pal == "ruin" else R.floor.pal))
	if (R.first and show_card != false) or show_card == true:
		show_card_for(R.floor); freeze = 100
	var hint = S.HINTS.get(R.def.id); hint_t = 0
	if hint:
		hint_raw = hint; hint_t = 420; _place_hint()
	write_save(); hud()

func _place_hint() -> void:
	hint_lbl.text = tr_(hint_raw); hint_panel.reset_size(); hint_panel.position = Vector2((W - hint_panel.size.x) / 2, 20 if room != null and room.boss else H - hint_panel.size.y - 6)

# ---------- gente ----------
var people: Array = []       # moradores e encontros da sala: {id, key, spr, x, feet, auto}
var lights: Array = []       # lampiões da cidade
func city_stage() -> int:
	var f = int(ROOMS[top].floor.n); return 2 if f >= 8 or done else (1 if f >= 4 else 0)

func _set_people(def: Dictionary) -> void:
	people = []; lights = []
	for q in def.get("who", []):
		var id: String = q[0]; var auto = S.DIALOGS.has(id); var tx = int(q[1])
		if auto and talked.has(id): continue
		var ty: int = room.h - 1
		while ty > 0 and room.grid[ty][tx] == "#": ty -= 1
		var sn = {"boaz1": "boaz", "noa1": "noa", "ica1": "icabode", "portao": ""}.get(id, id)
		people.append({"id": id, "key": id if auto else id + str(city_stage()), "spr": sn, "x": tx * T + 4.0, "feet": (ty + 1) * T, "auto": auto})
	for q in def.get("deco", []):
		if q[0] == "lamp": lights.append({"x": q[1] * T + 4.0, "y": (q[2] + 1 - q[4]) * T + 6.0, "on": city_stage() >= (1 if lights.size() % 2 == 0 else 2)})

func party_spr(id: String) -> String:
	if id == "boaz" and talked.has("5-6"): return "boaz2"
	if id == "noa" and talked.has("8-6"): return "noa2"
	if id == "icabode" and talked.has("9-6"): return "icabode2"
	return id

func show_card_for(f: Dictionary) -> void:
	card_n.text = "Andar %d de 10" % int(f.n) if f.n > 0 else "Ao pé da torre"; card_t_lbl.text = f.name; card_s.text = f.sub; card_p.text = S.EPIGRAPH[str(int(f.n))]
	card_t = 210

func next_room() -> void:
	var to = idx + 1; var back: bool = p.went_back
	if back: to = idx - 1
	elif ROOMS[idx].def.id == "0-5" and top > to and not no_talk: to = top if not done else to     # da cidade volta-se para onde a subida parou
	if to < 0 or to >= ROOMS.size(): return
	fade_dir = 1; wipe_seed = randi() % 999; on_fade = func(): enter_room(to, null, back)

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
	Phys.reset_room(room); p = Phys.make_player(room); scarf = []; trail = []; ghosts = []
	if check != null: p.x = check.x; p.y = check.y; Phys.load_prog(room, check.pg); cam = cam_goal()
	gate_t = 40 if room.open else 0
	if boss != null: room.enemies = []; boss.restart_phase(); _boss_hud()
	if boss != null and not no_talk:                      # quem você ajudou no caminho torce por você
		var c = S.CHEER.filter(func(q): return talked.has(q[0]))
		if not c.is_empty(): var q = c[deaths % c.size()]; toast(tr_(q[2]), tr_(q[1]))
	party.setup(S.PARTY if boss == null and not room.final else [], talked, room, p)
	play_sfx("respawn"); sq = Vector2(0.5, 1.6)
	rings.append({"x": p.x + 3, "y": p.y + 5, "r": 16.0, "v": -1.3, "life": 11.0, "c": Color("#ffcf6b")})
	for i in 10: parts.append({"x": p.x + 3, "y": p.y + 5, "vx": randf_range(-1, 1), "vy": randf_range(-1, 1), "life": 20.0, "c": P.acc, "s": 1})
	hud()

func _boss_hud() -> void:
	boss_box.visible = boss != null and boss.mode != "dead"
	if boss == null: return
	boss_pips.text = "● ".repeat(boss.hits) + "○ ".repeat(3 - boss.hits) + "  parte %d de 3" % (boss.phase + 1)

# ---------- diálogos ----------
func start_dialog(id: String) -> void:
	var lines = S.DIALOGS.get(id)
	if lines == null: return
	state = "dialog"; dlg = {"id": id, "lines": _dlg_filter(lines, id), "i": 0, "ch": 0.0}; card_t = mini(card_t, 30)
	dlg_panel.position.y = 6 if p.y - cam.y > H * 0.5 and not room.boss else 124
	dlg_panel.visible = true; dlg_line(); party.gather(room, p)

# tira as falas que dependem de outra resposta; numa conversa repetida, a escolha já feita só é relembrada
func _dlg_filter(lines: Array, id: String) -> Array:
	var out = []
	for l in lines:
		if l[0] == "?":
			if talked.has(id) and picks.has(l[1]): out.append_array(l[2][int(picks[l[1]])][1])
			else: out.append(l)
		elif l.size() > 2:
			var c = l[2].split("="); if int(picks.get(c[0], 0)) == int(c[1]): out.append(l)
		else: out.append(l)
	return out

func dlg_line() -> void:
	var l = dlg.lines[dlg.i]
	if l[0] == "?":
		dlg.opts = l[2]; dlg.ch_i = 0; dlg.txt = ""; dlg.ch = 0.0; dlg_who.text = "DAG"; dlg_face.texture = make_face("DAG"); choice_draw(); return
	dlg.erase("ch_i"); dlg.txt = tr_(l[1])
	if wake_t >= 0 and l[0] == "DAG": wake_t = maxi(wake_t, 1000)       # senta para falar
	dlg_who.text = l[0]; dlg.pitch = float(S.VOICE.get(l[0], 1.0)); dlg_txt.text = dlg.txt; dlg_txt.visible_characters = 0; dlg.ch = 0.0
	dlg_face.texture = make_face(l[0])

func choice_draw() -> void:
	var o = []
	for i in dlg.opts.size(): o.append(("▶ " if i == dlg.ch_i else "   ") + tr_(dlg.opts[i][0]))
	dlg_txt.text = "\n".join(o); dlg_txt.visible_characters = -1

func dlg_next() -> void:
	if dlg.has("ch_i"):
		var l = dlg.lines[dlg.i]; var op = l[2][dlg.ch_i]
		picks[l[1]] = dlg.ch_i; bonds[dlg.id] = int(op[2]); play_sfx("select")
		var rest = dlg.lines.slice(dlg.i + 1); dlg.lines = dlg.lines.slice(0, dlg.i) + op[1] + rest; dlg.erase("ch_i")
		if dlg.i < dlg.lines.size(): dlg_line(); return
		dlg.i -= 1
	var full: String = dlg.txt
	if dlg.ch < full.length():
		dlg.ch = float(full.length()); dlg_txt.visible_characters = -1; return
	play_sfx("blip")
	dlg.i += 1
	if dlg.i >= dlg.lines.size():
		dlg_panel.visible = false; talked[dlg.id] = true; write_save()
		if ROOMS[idx].def.get("final", false):
			start_collapse(); return
		if dlg.id == "acordar": wake_t = -1; hud_l.visible = true; hud_r.visible = true; show_card_for(ROOMS[0].floor); hint_raw = S.HINTS["0-1"]; hint_t = 420; _place_hint(); sq = Vector2(0.8, 1.25)
		for q in S.PARTY: if q.in == dlg.id or q.get("back", "") == dlg.id: _join(q)
		if dlg.id == "6-6": party.who = party.who.filter(func(q): return q.id != "noa")
		if dlg.id == "10-5": play_music("boss"); play_sfx("roar"); shake = 24; boss.mode = "idle"; boss.t = 0; _boss_hud()
		if dlg.id == "10-5b": talked["boss"] = true; write_save(); _open_summit(); play_sfx("gate"); play_music("heart")
		state = "play"; p.pj = true; p.pd = true; return
	dlg_line()

func step_dialog() -> void:
	var full: String = dlg.txt
	if dlg.ch < full.length():
		dlg.ch += 0.75
		var n = int(dlg.ch)
		dlg_txt.visible_characters = n
		if n % 3 == 0 and n < full.length() and full[n] != " " and dlg.pitch > 0: play_sfx("talk", dlg.pitch)

# ---------- final ----------
func _join(q: Dictionary) -> void:
	for n in people: if n.key == q.in: party.who.append({"id": q.id, "delay": int(q.delay), "k": 0, "x": n.x, "y": n.feet, "f": 1, "fr": 0, "mode": "slot", "a": 1.0, "sx": n.x, "run": 0.0})
	if q.get("back", "") == dlg.id: party.who.append({"id": q.id, "delay": int(q.delay), "k": 0, "x": room.npcs[0].x + 4.0, "y": room.npcs[0].y + 8.0, "f": -1, "fr": 0, "mode": "slot", "a": 1.0, "sx": room.npcs[0].x + 4.0, "run": 0.0})
	people = people.filter(func(n): return n.key != q.in); party.trail = []; party.last = Vector2(p.x, p.y)

func show_ending() -> void:
	state = "end"; cine = Cine.new(self, "dawn"); room = null; play_music("ending", 2.5); hud_l.visible = false; hud_r.visible = false; show_scr("end", true); dark_rect.visible = false
	end_lines = []
	for l in S.ENDING:
		if l.size() > 1 and l[1][0] == "@" and not talked.has(l[1].substr(1)): continue
		end_lines.append(tr_(l[0]))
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
		pass
		for s in ["Palavras recuperadas: %d de %d" % [words.size(), TOTAL_WORDS], "Quedas: %d" % deaths, "Tempo: " + fmt_time(frames)]:
			var x = _lbl(s, font_px, 9, ink); end_box.add_child(x)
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
	hint_panel.modulate.a = ((420 - hint_t) / 60.0 if hint_t > 360 else minf(1.0, hint_t / 60.0)) if hint_t > 0 and state != "dialog" else 0.0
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
	if state == "credits":
		credits_y -= 0.32; credits_box.position.y = round(credits_y * 5) / 5.0
		if credits_y < -credits_box.size.y - 10: credits_close()
		return
	if state == "cine":
		if shake > 0: shake -= 1
		if cine.kind == "collapse" and cine.t > cine.end - 90: flash = (cine.t - cine.end + 90) / 90.0
		if cine.step():
			if cine.kind == "fall": fall_end()
			else: flash = 0.0; show_ending()
		return
	if state == "end": cine.step(); return
	if state == "wake":
		wake_t += 1; flash = maxf(0.0, flash - 0.09)
		if shake > 0: shake -= 1
		if wake_t == 96: play_music("sinar", 3.0)
		if wake_t > 230: wake_t = 230; start_dialog("acordar")
		return
	if state in ["play", "dialog"] and room != null and p != null: party.update(t, _fire_x())
	if state == "dialog":
		if shake > 0: shake -= 1
		step_dialog(); return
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
		p.pj = inp.jump; p.pd = inp.dash; return
	if dead_t > 0:
		dead_t -= 1
		if dead_t == 0: respawn()
		return
	if fade_dir == 1: return
	if boss != null and boss.mode == "intro":
		if no_talk or talked.has("10-5"):
			play_music("boss")
			if boss.t == 0: _boss_hud()
		elif fade <= 0: start_dialog("10-5"); return
	if assist and p.dash_t <= 0: p.dashes = p.max_dashes
	var ev = []
	Phys.step(room, p, inp, ev)
	Phys.step_objects(room, p, ev, true)
	if boss != null: boss.step(room, p, ev)
	for e in ev: handle_event(e)
	if boss != null and boss.mode == "dead" and boss.t > 150 and room.open == false:
		if no_talk: talked["boss"] = true; _open_summit()
		elif p.on_ground: p.vx = 0; start_dialog("10-5b"); return
	cam = cam.lerp(cam_goal(), 0.13)
	party.record(room, p, _dag_frame(p))
	sq = sq.lerp(Vector2.ONE, 0.16); run_f += absf(p.vx) * 0.16
	if room.open and gate_t < 40: gate_t += 1
	if p.dash_t > 0 and t % 3 == 0: ghosts.append({"x": p.x, "y": p.y, "f": p.facing, "life": 16.0})
	if p.dash_t > 0: parts.append({"x": p.x + randf() * 6, "y": p.y + randf() * 11, "vx": -p.dx * 0.4, "vy": -p.dy * 0.4, "life": 16.0, "c": Color("#ffe08a"), "s": 1, "ring": true})
	if not p.on_ground and p.vy > 0 and p.vy < 1.3 and not p.climbing and t % 4 == 0 and (Phys.solid_rect(room, p.x + 1, p.y, p.w, p.h) or Phys.solid_rect(room, p.x - 1, p.y, p.w, p.h)): dust(p.x + (6 if p.facing > 0 else 0), p.y + 9, 1)
	if p.on_ground and absf(p.vx) > 1 and t % 6 == 0: dust(p.x + 3, p.y + p.h, 1)
	for l in room.lamps:
		if p.dead or Vector2(l.x - p.x - 3, l.y - p.y - 5).length() >= 15: continue
		if not l.lit:
			l.lit = true; rings.append({"x": l.x, "y": l.y - 4, "r": 2.0, "v": 1.6, "life": 14.0, "c": Color("#8ac0ff") if l.has("torch") else Color("#ffcf6b")}); play_sfx("lamp"); burst(l.x, l.y, P.acc, 10)
		if not l.has("torch"): check = {"x": l.x - 3.0, "y": l.y + 4.0 - p.h, "pg": Phys.save_prog(room)}   # volta-se para o chão ao lado da lâmpada, com o progresso do quebra-cabeça
	if room.tz > 0 and room.tz % (30 if room.tz > 90 else 12) == 0: play_sfx("tick")
	near_npc = null
	var R: Dictionary = ROOMS[idx]
	for n in room.npcs:
		if absf(n.x + 4 - p.x - 3) < 22 and absf(n.y + 4 - p.y - 4) < 18: near_npc = n
	var up_now: bool = inp.y < 0
	var up_edge = up_now and not p_up
	p_up = up_now
	if near_npc != null and not no_talk and S.DIALOGS.has(R.def.id) and p.on_ground and not p.dead:
		if not talked.has(R.def.id) or up_edge:
			p.vx = 0; start_dialog(R.def.id); return
	near_who = null
	if not no_talk and not p.dead:
		for n in people:
			var d = p.x + 3 - n.x
			if n.auto:
				if not talked.has(n.key) and ((d > -22 and p.on_ground) or d > 22): p.vx = 0; start_dialog(n.key); return
			elif absf(d) < 18 and absf(p.y + 11 - n.feet) < 14 and (near_who == null or absf(d) < absf(p.x + 3 - near_who.x)): near_who = n
		if near_who != null and up_edge and p.on_ground: p.vx = 0; p.facing = 1 if near_who.x > p.x + 3 else -1; start_dialog(near_who.key); return
	if p.dead: die()
	if p.exited: next_room()

var near_who = null
func _look() -> String: return S.LOOK.get(ROOMS[idx].def.id, "") if room != null else ""
func _fire_x() -> float: return room.npcs[0].x + 4.0 if _look() == "fogueira" and not room.npcs.is_empty() else -9999.0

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
			for d in room.doors:
				if d.open and not d.has("fx"):
					d["fx"] = true
					for i in 26: parts.append({"x": d.x * T + randf() * (d.x2 - d.x + 1) * T, "y": d.y * T + randf() * (d.y2 - d.y + 1) * T, "vx": randf_range(-0.8, 0.8), "vy": randf_range(-1.2, 0.2), "life": 30.0, "c": Color("#c9804a") if i % 2 else Color("#ffc850"), "s": 1 + i % 2})
		"plate": play_sfx("plate"); shake = 3
		"shut": play_sfx("door"); shake = 6
		"wrong": play_sfx("wrong"); shake = 10; toast("Fora de ordem", "os selos se apagaram")
		"boss:hit":
			play_sfx("hit"); shake = 16; pad.buzz(0.6, 0.9, 0.25); hitstop = 0 if no_talk else 9; sq = Vector2(0.7, 1.3); _boss_hud()
			burst(p.x + 3, p.y + 5, Color("#ffe08a"), 34); rings.append({"x": p.x + 3, "y": p.y + 5, "r": 5.0, "v": 4.5, "life": 18.0, "c": Color("#fff6c0")})
			if boss.mode == "change": toast(["Eu guardei a fé de todos!", "Só mais um andar!"][boss.phase], "Sem"); play_sfx("roar"); shake = 34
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

func _draw_bg(c: Vector2, prog: float) -> void:
	world.draw_texture(bg_tex[0], Vector2.ZERO)
	for i in range(1, 4):
		var f = [0.0, 0.1, 0.22, 0.42][i]
		var x = -fposmod(c.x * f + idx * 57 * i + (t * 0.03 * i if pal_name == "summit" else 0.0), 480.0)
		var y = -48.0 * clampf(prog, 0, 1) * (0.5 + i / 6.0) if room != null and room.h > 23 else -24.0 - i * 4
		for k in 2: if x + k * 480 < W: world.draw_texture(bg_tex[i], Vector2(round(x + k * 480), round(y)))

func _draw_world() -> void:
	_off = _shake_off()
	if cine != null: world.draw_set_transform(_off); cine.draw(); return
	if room == null:
		world.draw_set_transform(Vector2.ZERO); _draw_bg(Vector2(t * 0.25, 0), 0.5); _draw_amb(); _draw_title_scene(); return
	var c = cam.round()
	world.draw_set_transform(_off * 0.5)
	_draw_bg(c, c.y / maxf(1, room.h * T - H))
	if boss != null: _boss_sky()
	_draw_amb()
	world.draw_set_transform(_off - c)
	for q in room.winds: _draw_wind(q)
	world.draw_texture(room_tex, Vector2.ZERO)
	_draw_gates(); _draw_puzzle()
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
		var q = room.seals[i]; var y = q.y + 6 - 12 + sin(t / 22.0 + q.x) * 1.4
		spr("selo", 1 if q.lit else 0, 24, q.x + 6 - 12, y)
		if room.order != null:                              # cada selo tem o seu desenho
			world.draw_circle(Vector2(q.x + 6, round(y) + 12), 7, Color("#5a3010") if q.lit else Color("#241c38"))
			spr("glifos", i, 12, q.x, y + 6, false, Color("#fff0a0") if q.lit else Color("#b8b0dc"))
	for q in room.bells: spr("sino", 1 if room.tog != room.tp else 0, 20, q.x + 5 - 10 + (sin(t * 0.9) * 2 if q.cd > 0 else 0.0), q.y + 5 - 10)
	for q in room.keyo: if not q.got: spr("chave", int(t / 9) % 4, 16, q.x - 4, q.y - 4 + sin(t / 16.0) * 1.6)
	for i in room.keys: spr("chave", 0, 16, p.x - 5 - p.facing * (9 + i * 7), p.y - 8 + sin(t / 12.0 + i) * 1.5)
	for q in room.rotors:
		var cc = Vector2(q.x * T + 4, q.y * T + 4)
		world.draw_arc(cc, q.r * T, 0, TAU, 48, Color(1, 0.6, 0.35, 0.16), 1.0); _rect(world, cc.x - 2, cc.y - 2, 4, 4, Color("#3a0a18")); _rect(world, cc.x - 1, cc.y - 1, 2, 2, Color("#ff9a3a"))
		for i in int(q.n):
			for k in range(3, 0, -1):
				var g = Phys.rotor_pos(q, i, room.t - k * 5); world.draw_circle(Vector2(g), 3.6 - k * 0.8, Color(1, 0.45, 0.2, 0.42 - k * 0.1))
			var b = Phys.rotor_pos(q, i, room.t); spr("brasa", int(t / 4 + i) % 4, 16, b.x - 8, b.y - 8)
	for l in room.lamps:
		if not Phys.tile_at(room, l.x >> 3, (l.y >> 3) + 1) in ["#", "=", "C"]: _rect(world, l.x, l.y - 30, 1, 34, Color("#3a2a40"))
		spr("tocha" if l.has("torch") else "lampada", 1 + int(t / 7 + l.x) % 3 if l.lit else 0, 16, l.x - 8, l.y + 4 - 19)
	var R: Dictionary = ROOMS[idx]
	_draw_city()
	var fire: bool = _look() == "fogueira"
	if not fire: for n in room.npcs: _draw_npc(n, _look())
	if show_party and boss == null: for i in range(party.who.size() - 1, -1, -1): var m = party.who[i]; spr(party_spr(m.id), m.fr, 36, m.x - 18, m.y - 33, m.f < 0, Color(1, 1, 1, m.a))
	if fire: for n in room.npcs: _draw_npc(n, "fogueira")
	if boss != null: _draw_boss()
	for e in room.enemies: _draw_enemy(e)
	for g in ghosts:
		spr("dag", 13, 20, g.x + 3 - 10, g.y + 11 - 19, g.f < 0, Color(1.0, 0.72, 0.3, g.life / 26.0))
	if wake_t >= 0: spr("dag_chao", 1 if wake_t >= 1000 or (state == "dialog" and dlg.i > 4) else 0, 24, p.x + 3 - 12, p.y + 11 - 19)
	elif p != null and not p.dead: draw_dag(p)
	for q in rings: world.draw_arc(Vector2(q.x, q.y), q.r, 0, TAU, 28, Color(q.c, minf(1.0, q.life / 8.0)), 2.0 if q.life > 6 else 1.0)
	for q in parts:
		var z = q.s if q.life > 9 else maxi(1, q.s - 1)
		_rect(world, round(q.x - z / 2), round(q.y - z / 2), z, z, Color(q.c, minf(1.0, q.life / 10.0)))
	if near_npc != null and state == "play" and talked.has(R.def.id):
		var b = 1 if sin(t / 8.0) > 0 else 0; var n = near_npc
		for k in 4: _rect(world, n.x + 3 - k, n.y - 20 - b + k, 2 + k * 2, 1, Color("#fff0b0"))
	if near_who != null and state == "play": _bubble(near_who.x, near_who.feet - 32, true)
	if room.dark or (boss != null and boss.phase == 2 and boss.mode != "dead"): _update_dark()
	dark_rect.visible = room.dark or (boss != null and boss.phase == 2 and boss.mode != "dead")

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
		var d = signf(q.fx)
		for i in int(w * h / 900):
			var sp = (2.4 + hsh(i, 3) * 2.4) * absf(q.fx) * 1.8; var k = fmod(t * sp + hsh(i, 9) * w, w); var L = 8 + int(hsh(i, 7) * 18)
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
				var on = room.tog == (g == "B")
				spr("trocas", (0 if g == "A" else 2) + (0 if on else 1), 8, v.x, v.y, false, Color(2, 2, 2) if swap_t > 5 else Color.WHITE)
			"Z": spr("grade", 0 if room.tz <= 0 else 1, 8, v.x, v.y, false, Color(1.6, 1.6, 1.6) if room.tz > 0 and room.tz < 60 and (t / 5) % 2 else Color.WHITE)
			"H": if not room.doors[room.door_of[Vector2i(tx, ty)]].open: spr("porta", 0, 8, v.x, v.y)
	for d in room.doors: if not d.open: spr("cadeado", 0, 16, (d.x + d.x2 + 1) * 4 - 8, (d.y + d.y2 + 1) * 4 - 8)
	for q in room.plates: spr("placa", 1 if q.t > 0 or room.tz > 0 else 0, 16, q.x - 2, q.y - 5)
	var cl = ROOMS[idx].def.get("clue")
	if cl != null and room.order != null:                  # mural com a ordem dos selos
		var n = room.order.size(); var x = cl[0] * T; var y = cl[1] * T
		_rect(world, x - 5, y - 5, n * 17 + 8, 24, Color("#1a0f1e")); _rect(world, x - 4, y - 4, n * 17 + 6, 22, Color("#8a5434")); _rect(world, x - 4, y - 4, n * 17 + 6, 1, Color("#e0a868")); _rect(world, x - 2, y - 2, n * 17 + 2, 18, Color("#4a2a30"))
		for i in n:
			var on = room.prog > i or room.open
			spr("glifos", int(room.order[i]), 12, x + 1 + i * 17, y + 1, false, Color("#ffe08a") if on else Color("#d8b898"))
			if i < n - 1: _rect(world, x + 14 + i * 17, y + 7, 2, 1, Color("#e0a868"))
	if room.tz > 0:                                        # tempo que falta para a grade fechar
		var k = room.tz / float(room.tzmax); _rect(world, p.x - 6, p.y - 9, 18, 3, Color("#1a0f1e")); _rect(world, p.x - 5, p.y - 8, 16 * k, 1, Color("#ffd860") if k > 0.3 else Color("#ff6a4a"))

func _bubble(x: float, y: float, arrow: bool) -> void:
	var b = 1 if sin(t / 8.0) > 0 else 0; y -= b
	_rect(world, x - 6, y - 4, 12, 9, Color("#1a0f1e")); _rect(world, x - 5, y - 3, 10, 7, Color("#fff0b0")); _rect(world, x - 1, y + 5, 2, 2, Color("#1a0f1e"))
	if arrow: for k in 3: _rect(world, x - 1 - k, y - 2 + k, 2 + k * 2, 1, Color("#8a4a1a"))
	if arrow: _rect(world, x - 1, y + 1, 2, 2, Color("#8a4a1a"))
	else: for k in 3: _rect(world, x - 4 + k * 3, y, 2, 2, Color("#8a4a1a") if (t / 12) % 4 > k else Color("#d8c080"))

func _draw_city() -> void:
	for q in lights: if q.on: _rect(world, q.x - 3, q.y - 3, 6, 6, Color("#ffcf6b")); _rect(world, q.x - 1, q.y - 2, 3, 4, Color("#fff6d0"))
	for n in people:
		if n.spr == "": continue
		var comp = n.auto; var f = (1 if (t + int(n.x)) % 74 > 40 else 0)
		spr(n.spr, f, 36, n.x - 18, n.feet - 33, p != null and p.x + 3 < n.x and n.spr != "zimri")
		if not comp and not talked.has(n.key) and near_who != n and state == "play": _bubble(n.x, n.feet - 32, false)

func _draw_npc(n: Dictionary, look: String) -> void:
	var x: float = n.x + 4; var feet: float = n.y + 8; var lf: bool = p != null and p.x + 3 < x; var id: String = ROOMS[idx].def.id
	match look:
		"fogueira": spr("fogueira", int(t / 6) % 4, 24, x - 12, feet - 25)
		"tabua": spr("tabua", 0, 24, x - 12, feet - 31)
		"sandalias": spr("sandalias", 0, 36, x - 18, feet - 12)
		"sem": spr("sem", int(t / 40) % 2, 36, x - 18, feet - 33, lf)
		"nata": spr("nata", int(t / 44) % 2, 36, x - 18, feet - 33, lf); if talked.has(id): spr("boaz_porta", 0, 14, x + 10, feet - 19)
		"noa": if not talked.has(id): spr("noa2", int(t / 40) % 2, 36, x - 18, feet - 33, lf)

func _draw_enemy(e: Dictionary) -> void:
	if not e.alive: return
	if e.kind == "walker": spr("calado", int(e.t / 9) % 4, 20, e.x + 3 - 10, e.y + e.h - 19, e.dir < 0)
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
		if cine.kind == "fall": var q = cine.pos(); _glow(q.x + 20, q.y - 24, 34, Color("#ffc050"), 0.35)
		elif cine.kind == "collapse" and cine.t > 830: _glow(_lamp_pos.x, _lamp_pos.y, 34, Color("#ffc050"), 0.28)
		return
	if room == null:
		glow_node.draw_set_transform(Vector2.ZERO); _glow(_lamp_pos.x, _lamp_pos.y, 30, Color("#ffb84a"), 0.55); _glow(160, 20, 70, Color("#ffcf6b"), 0.14 + sin(t / 40.0) * 0.04); return
	glow_node.draw_set_transform(_off - cam.round())
	for c in room.crystals: if c.t == 0: _glow(c.x + 3, c.y + 3, 18 + sin(t / 15.0) * 2, Color("#ffc850"), 0.42)
	for w in room.words: if not w.got: _glow(w.x + 3, w.y + 3, 22 + sin(t / 18.0) * 3, Color("#ffd86b"), 0.45)
	for q in room.seals: _glow(q.x + 6, q.y + 6, 24 if q.lit else 14, Color("#ffcf6b") if q.lit else Color("#8f8fd0"), 0.45 if q.lit else 0.25)
	for l in room.lamps: if l.lit: _glow(l.x, l.y - 4, 40 + sin(t / 6.0 + l.x) * 2, Color("#5a9aff") if l.has("torch") else Color("#ffa040"), 0.36 if l.has("torch") else 0.42)
	for q in room.bells: _glow(q.x + 5, q.y + 5, 20, Color("#ff7a5a") if not room.tog else Color("#5ab0ff"), 0.35)
	for q in room.keyo: if not q.got: _glow(q.x + 4, q.y + 4, 20, Color("#ffd860"), 0.4)
	for q in room.rotors:
		for i in int(q.n): var b = Phys.rotor_pos(q, i, room.t); _glow(b.x, b.y, 17, Color("#ff7a3a"), 0.5)
	var look = _look()
	for q in lights: if q.on: _glow(q.x, q.y, 38 + sin(t / 9.0 + q.x) * 2, Color("#ffb050"), 0.4)
	for n in room.npcs:
		if look == "fogueira": _glow(n.x + 4, n.y, 46 + sin(t / 5.0) * 3, Color("#ff9a3a"), 0.3)
		elif look == "tabua": _glow(n.x + 4, n.y - 6, 20, P.acc, 0.28)
		elif look == "sem": _glow(n.x + (-6 if p != null and p.x < n.x else 14), n.y - 8, 28, Color("#ffc860"), 0.4)
	for e in room.enemies: if e.alive: _glow(e.x + 3, e.y + 1, 13, Color("#ffd070") if e.kind == "walker" else Color("#d060ff"), 0.25)
	if boss != null:
		for h in boss.hands: if h.gold: _glow(h.x, h.y, 44 + sin(t / 4.0) * 5, Color("#ffc040"), 0.55)
		for q in boss.orbs: _glow(q.x, q.y, 14, Color("#ffb040"), 0.5)
		if boss.gold_heart: _glow(boss.fx, boss.heart_y(), 56 + sin(t / 4.0) * 6, Color("#ffc040"), 0.6)
		if boss.mode == "dead": _glow(boss.fx, boss.fy, 110, Color("#ffe0a0"), minf(0.5, boss.t / 200.0))
		elif boss.expr == 1: for s in [-14, 14]: _glow(boss.fx + s, boss.fy + 8, 14, Color("#ff5a3a"), 0.5)
	if p != null and not p.dead: _glow(_lamp_pos.x, _lamp_pos.y, 34 if _lamp_lit else 16, Color("#ffb84a") if _lamp_lit else Color("#6a7aa8"), (0.2 if pal_name in ["ruin", "sand"] else 0.3) if _lamp_lit else 0.25)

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
	for d in room.doors: if not d.open: L.append(Vector4((d.x + d.x2 + 1) * 4, (d.y + d.y2 + 1) * 4, 26, 0))
	var cl = ROOMS[idx].def.get("clue")
	if cl != null and room.order != null: L.append(Vector4(cl[0] * T + 25, cl[1] * T + 7, 44, 0))
	for w in room.words: if not w.got: L.append(Vector4(w.x + 3, w.y + 3, 24, 0))
	for q in room.seals: L.append(Vector4(q.x + 6, q.y + 6, 44 if q.lit else 20, 0))
	for n in room.npcs: L.append(Vector4(n.x + 4, n.y + 2, 60 if _look() == "fogueira" else 30, 0))
	for e in room.enemies: if e.alive: L.append(Vector4(e.x + 3, e.y + 3, 14, 0))
	L = L.filter(func(q): return q.x + o.x > -80 and q.x + o.x < W + 80 and q.y + o.y > -80 and q.y + o.y < H + 80)
	while L.size() < 32: L.append(Vector4(-999, -999, 1, 0))
	var arr = PackedVector4Array(); for l in L.slice(0, 32): arr.append(Vector4(l.x + o.x, l.y + o.y, l.z, 0))
	dark_rect.material.set_shader_parameter("lights", arr)
	dark_rect.material.set_shader_parameter("amount", 0.8 if room.dark else 0.5)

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

func make_face(who: String) -> Texture2D: return tex["face_" + S.FACE.get(who, "dag")]

# ---------- autoteste (só com: -- --autotest=DIR) ----------
func _autotest_dir() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--autotest="): return a.substr(11)
	return ""

func _shot(dir: String, name: String) -> void:
	hold = true; RenderingServer.render_loop_enabled = true    # nos testes só se desenha na hora da foto
	for k in 2: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")
	RenderingServer.render_loop_enabled = false
	await get_tree().physics_frame
	hold = false

func _autotest(dir: String) -> void:
	var wait = func(n): for i in n: await get_tree().physics_frame
	testing = true; await wait.call(30); await _shot(dir, "title")
	testing = true; seed(5)
	var acts = ["left", "right", "up", "down", "jump", "dash", "grab"]
	var press = func(f):
		for a in acts: Input.action_release(a)
		if f[0] < 0: Input.action_press("left")
		if f[0] > 0: Input.action_press("right")
		if f[1] < 0: Input.action_press("up")
		if f[1] > 0: Input.action_press("down")
		if f[2] == 1: Input.action_press("jump")
		if f[3] == 1: Input.action_press("dash")
		if f[4] == 1: Input.action_press("grab")
	# joga o jogo inteiro com as soluções do QA, pelo laço real do jogo
	var sd = "res://tools"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--sols="): sd = a.substr(7)
	var sols = JSON.parse_string(FileAccess.get_file_as_string(sd + "/solutions.json"))
	var bs = JSON.parse_string(FileAccess.get_file_as_string(sd + "/boss_solution.json"))
	bot_seed = int(bs.seed)
	no_talk = true; muted = true; music.stop()
	if "--flow" in OS.get_cmdline_user_args():
		await _flow_test(dir, wait, press); return
	if "--party" in OS.get_cmdline_user_args(): _all_talked()          # a comitiva atravessa todas as salas junto com o robô
	var lo = 0; var hi = ROOMS.size() - 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rooms="): lo = int(a.substr(8).split("-")[0]); hi = mini(hi, int(a.substr(8).split("-")[1]))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fuzz="): await _fuzz(dir, wait, press, lo, hi, int(a.substr(7))); return
	enter_room(lo, false)
	for i in range(lo, hi + 1):
		var id = ROOMS[i].def.id
		if room.final and i == idx: break
		var seq = bs.inputs if ROOMS[i].def.get("boss", false) else sols.get(id, [])
		var guard = 0
		while i > lo and (idx != i or fade_dir == 1) and guard < 300:
			guard += 1; await get_tree().physics_frame
		if idx != i:
			print("TRAVOU antes de ", id, " idx=", idx, " estado=", state, " p=", p.x, ",", p.y, " dead=", p.dead); break
		freeze = 0
		var n = 0
		for f in seq:
			press.call(f); n += 1
			await get_tree().physics_frame
			if (boss == null and n == seq.size() / 2) or (boss != null and n % 130 == 0): await _shot(dir, "%s_%04d" % [id, n])
			if idx != i or fade_dir == 1: break
		for a in acts: Input.action_release(a)
		if boss != null:
			print("chefe: modo=", boss.mode, " quedas=", deaths); await wait.call(170); await _shot(dir, "10-5_fim")
			press.call([0, 0, 0, 0, 0]); guard = 0
			while fade_dir != 1 and guard < 900:            # sobe pelo sopro até o cume
				guard += 1; press.call([signi(int(160 - p.x - 3)), 0, 0, 0, 0]); await get_tree().physics_frame
			for a in acts: Input.action_release(a)
		print("sala ", id, " quedas ", deaths, " palavras ", words.size())
	await wait.call(60); await _shot(dir, "final")
	print("FINAL idx=", idx, " (", ROOMS[idx].def.id, ") quedas=", deaths, " palavras=", words.size(), "/", TOTAL_WORDS)
	print("AUTOTEST OK"); get_tree().quit()

func _all_talked() -> void:
	for k in S.DIALOGS: if k not in ["10-5", "10-5b", "10-6"] and not k.right(1) in ["0", "1", "2"]: talked[k] = true
	for q in S.PARTY: talked[q.in] = true

# aperta comandos ao acaso em cada sala, com a comitiva junto, e confere que nada sai do lugar nem trava
func _fuzz(dir: String, wait: Callable, press: Callable, lo: int, hi: int, sd: int) -> void:
	var R = RandomNumberGenerator.new(); R.seed = sd; var bad = 0; var modes = {}; var worst = 0
	no_talk = false; _all_talked()
	for i in range(lo, hi + 1):
		var id = ROOMS[i].def.id; enter_room(i, false); var f = [0, 0, 0, 0, 0]
		for n in 520:
			if n % 9 == 0: f = [[-1, 0, 1, 1][R.randi() % 4], R.randi_range(-1, 1), int(R.randf() < 0.5), int(R.randf() < 0.3), int(R.randf() < 0.35)]
			press.call(f); await get_tree().physics_frame
			modes[state] = true
			if R.randf() < 0.012: act(["back", "start", "ok", "up", "down", "left", "right", "alt"][R.randi() % 8])
			if state in ["dialog", "pause", "list", "ctrl", "diary"] and R.randf() < 0.2:
				var a = ["ok", "back", "up", "down", "left", "right"][R.randi() % 6]
				if state == "pause" and a == "ok" and menu_buttons("pause")[sel.pause].get_meta("a") == "quit": a = "down"
				if state == "list" and lst.rows[lst.i][0] == "fs": a = "down"
				if capture != null: capture = null; ctrl_draw()
				act(a)
			worst = maxi(worst, parts.size())
			if state == "title" or room == null: break
			if state == "cine": cine.t = cine.end - 1
			if p.x < -14 or p.x > room.w * T + 14 or p.y < -40 or p.y > room.h * T + 60 or is_nan(p.x): bad += 1; print("FORA em ", id, " ", p.x, ",", p.y)
			for m in party.who: if is_nan(m.x) or absf(m.x - p.x) > 900: bad += 1; print("COMPANHEIRO PERDIDO em ", id, " ", m)
			if bad > 5: break
		# solta tudo: o jogo precisa voltar sozinho a responder
		press.call([0, 0, 0, 0, 0]); var g = 0
		while state != "play" and state != "title" and g < 400: g += 1; act("ok" if state in ["dialog", "cine", "end", "credits"] else "back"); await get_tree().physics_frame; await get_tree().physics_frame
		if g >= 400: bad += 1; print("PRESO em ", id, " estado=", state)
		show_scr("pause", false); show_scr("list", false); show_scr("ctrl", false); show_scr("diary", false); show_scr("title", false); show_scr("end", false); show_scr("credits", false); list_back = []; _default_binds(); _apply_binds(); _all_talked()
	print("ACASO salas ", lo, "-", hi, " problemas=", bad, " estados=", modes.keys(), " partículas máx=", worst); get_tree().quit()

# do título aos créditos, com teclas e botões de verdade
func _flow_test(dir: String, wait: Callable, press: Callable) -> void:
	var key = func(k, down): var e = InputEventKey.new(); e.physical_keycode = k; e.pressed = down; Input.parse_input_event(e)
	var joy = func(b, down): var e = InputEventJoypadButton.new(); e.button_index = b; e.pressed = down; Input.parse_input_event(e)
	var mot = func(a, v): var e = InputEventJoypadMotion.new(); e.axis = a; e.axis_value = v; Input.parse_input_event(e)
	var tap = func(k): key.call(k, true); await wait.call(2); key.call(k, false); await wait.call(3)
	var jtap = func(b): joy.call(b, true); await wait.call(2); joy.call(b, false); await wait.call(3)
	var part = 0
	for a in OS.get_cmdline_user_args(): if a.begins_with("--part="): part = int(a.substr(7))
	var ok = func(what, cond): print("  ok     " if cond else "  FALHOU ", what)
	var go = func(id): enter_room(room_index(id), false); await wait.call(14)
	var talk = func(pick):                               # conversa inteira; devolve o número de passos
		var g = 0
		while state == "dialog" and g < 160:
			g += 1
			if dlg.has("ch_i"): dlg_choice_test(pick)
			if dlg_txt.get_line_count() > 3: print("  FALHOU texto longo em ", dlg.id, ": ", dlg_txt.text)
			act("ok"); await wait.call(1)
		return g
	no_talk = false; for f in [SAVE_PATH, SAVE_PATH + ".bak", SETTINGS_PATH]: if FileAccess.file_exists(f): DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	if part in [0, 1]:
		to_title(); await wait.call(10); ok.call("sem jornada salva, o menu começa em Nova jornada", menu_buttons("title")[0].get_meta("a") == "new")
		print("ABERTURA"); await tap.call(KEY_ENTER); ok.call("cena da queda começou", state == "cine"); 
		for q in [30, 120, 210, 300, 390, 440, 472]:
			while cine != null and cine.t < q: await get_tree().physics_frame
			await _shot(dir, "a_queda_%03d" % q)
		while state == "cine": await get_tree().physics_frame
		ok.call("a queda dura 480 quadros (8 s)", Cine.FALL == 480 and state == "wake"); await _shot(dir, "a_impacto")
		for q in [60, 116, 180]:
			while wake_t < q: await get_tree().physics_frame
			await _shot(dir, "a_acorda_%d" % q)
		while state == "wake": await get_tree().physics_frame
		await wait.call(50); await _shot(dir, "a_dialogo"); ok.call("acorda conversando", state == "dialog" and dlg.id == "acordar")
		for q in 8: act("ok"); await wait.call(1)
		await _shot(dir, "a_dialogo2"); await talk.call(0); ok.call("levanta e joga", state == "play" and wake_t == -1); await wait.call(90); await _shot(dir, "a_cartao"); await wait.call(120)
		print("CIDADE"); var seen = {}; var guard = 0; var still = 0; var shot = {}; var lx = 0.0
		while ROOMS[idx].floor.n == 0 and guard < 9000:
			guard += 1; var id = ROOMS[idx].def.id
			if state == "dialog":
				seen[dlg.id] = true
				if not shot.has(dlg.id): shot[dlg.id] = 1; await wait.call(60); await _shot(dir, "c_%s_%s" % [id, dlg.id])
				await talk.call(1); continue
			if state != "play": print("  FALHOU estado ", state); break
			if near_who != null and not talked.has(near_who.key): press.call([0, 0, 0, 0, 0]); await wait.call(3); press.call([0, -1, 0, 0, 0]); await wait.call(2); continue
			still = still + 1 if absf(p.x - lx) < 0.5 else 0; lx = p.x
			press.call([1, 0, 1 if still > 4 and guard % 24 < 14 else 0, 0, 0]); await get_tree().physics_frame
			if not shot.has(id + "m") and p.x > room.w * 4: shot[id + "m"] = 1; await _shot(dir, "c_%s_meio" % id)
		press.call([0, 0, 0, 0, 0]); print("  conversas na cidade: ", seen.keys(), " em ", guard, " quadros")
		ok.call("chegou à torre com três companheiros", ROOMS[idx].def.id == "1-1" and party.who.size() == 3); await wait.call(120); await _shot(dir, "c_torre")
		await go.call("0-3"); p.x = 1; for q in 90: press.call([-1, 0, 0, 0, 0]); await get_tree().physics_frame
		press.call([0, 0, 0, 0, 0]); await wait.call(30); ok.call("sair pela esquerda volta à sala anterior, na borda direita", ROOMS[idx].def.id == "0-2" and p.x > room.w * T - 80)
		top = room_index("4-2"); await go.call("0-5"); p.x = room.w * T - 12; for q in 60: press.call([1, 0, 0, 0, 0]); await get_tree().physics_frame
		press.call([0, 0, 0, 0, 0]); ok.call("da cidade, a torre retoma onde parou", ROOMS[idx].def.id == "4-2")
	if part in [0, 2]:
		top = room_index("4-2"); _all_talked(); await go.call("0-5"); print("MENUS"); await tap.call(KEY_ESCAPE); ok.call("Esc pausa", state == "pause"); await _shot(dir, "m_pausa"); await tap.call(KEY_DOWN); await tap.call(KEY_ENTER); ok.call("lista de andares", state == "list"); await _shot(dir, "m_andares")
		await tap.call(KEY_DOWN); await tap.call(KEY_DOWN); await tap.call(KEY_ENTER); await wait.call(60); ok.call("viajou para o andar 2", ROOMS[idx].def.id == "2-1" and state == "play")
		await tap.call(KEY_ESCAPE); do_menu("diary"); await wait.call(2); await _shot(dir, "m_diario"); act("right"); await wait.call(2); await _shot(dir, "m_diario2"); act("back"); ok.call("diário fecha na pausa", state == "pause")
		do_menu("options"); await wait.call(2); await _shot(dir, "m_opcoes"); var v = mus_vol; await tap.call(KEY_RIGHT); ok.call("volume da música sobe", mus_vol == v + 1)
		mot.call(1, 0.3); mot.call(1, 0.7); mot.call(1, 0.8); mot.call(1, 0.95); mot.call(1, 1.0); await wait.call(3); ok.call("um empurrão no analógico anda uma linha (lst.i=%d)" % lst.i, lst.i == 1); mot.call(1, 0.0); await wait.call(3)
		joy.call(JOY_BUTTON_DPAD_DOWN, true); await wait.call(3); ok.call("direcional anda uma linha", lst.i == 2); joy.call(JOY_BUTTON_DPAD_DOWN, false); await wait.call(3); ok.call("reconheceu que está no controle", using_pad)
		for q in 4: pad.forced = q; refresh_prompts(); do_menu("ctrl"); await wait.call(3); await _shot(dir, "m_ctrl_%d" % q); act("back")
		pad.forced = 2; await jtap.call(JOY_BUTTON_A); ok.call("Switch: o botão de baixo (B) volta", state == "pause"); pad.forced = 0
		ok.call("nomes: ", Pad.detect("PS4 Controller", 0) == 1 and Pad.detect("DualSense Wireless Controller", 0x054c) == 1 and Pad.detect("Nintendo Switch Pro Controller", 0) == 2 and Pad.detect("Xbox Series X Controller", 0x045e) == 0 and Pad.detect("USB Gamepad", 0x0079) == 3)
		ok.call("todo botão tem símbolo", range(4).all(func(st): pad.forced = st; return ["b0", "b1", "b2", "b3", "b4", "b5", "b6", "b7", "b8", "b9", "b10", "b11", "b12", "b13", "b14", "b15", "b20", "a0-", "a1+", "a2-", "a3+", "a4+", "a5+"].all(func(c): return not pad.glyph(c).begins_with("[")))); pad.forced = -1
		await tap.call(KEY_ESCAPE); ok.call("Esc fecha a pausa", state == "play")
		print("TECLAS"); await tap.call(KEY_ESCAPE); do_menu("ctrl"); await wait.call(2)
		for k in 4: await tap.call(KEY_DOWN)
		await tap.call(KEY_ENTER); var cap = capture != null; await tap.call(KEY_X); await wait.call(16); ok.call("Pular foi para X e Impulso ficou com a antiga", cap and binds.jump.k == [KEY_X] and not binds.dash.k.has(KEY_X) and not binds.dash.k.is_empty())
		await tap.call(KEY_RIGHT); await tap.call(KEY_ENTER); await jtap.call(JOY_BUTTON_Y); await wait.call(16); ok.call("controle: Pular foi para o botão de cima", binds.jump.j == ["b3"])
		for a in ["left", "right", "up", "down", "jump", "dash", "grab", "pause"]: rebind(a, "k", KEY_Q)
		ok.call("nenhum comando fica vazio", binds.values().all(func(q): return not q.k.is_empty()) and binds.values().filter(func(q): return q.k.has(KEY_Q)).size() == 1)
		var sv = JSON.stringify(binds); _default_binds(); _load_settings(); ok.call("teclas salvas e recarregadas", JSON.stringify(binds) == sv); _default_binds(); _apply_binds(); _save_settings(); act("back"); act("back")
		print("JORNADA SALVA"); words = {"0-2:79,5": true}; await go.call("3-1"); write_save(); await go.call("3-2"); var d = load_save(); ok.call("salvou a sala 3-2", d.room == "3-2")
		var bad = func(txt): var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE); f.store_string(txt); f.close()
		bad.call('{"room":"3-'); d = load_save(); ok.call("arquivo cortado ao meio: usa a reserva", d != null and d.room.begins_with("3-"))
		bad.call('{"room":"99-9","words":5}'); ok.call("sala inexistente: usa a reserva", load_save() != null); bad.call('{"room":"2-3","words":[1,null,"x"],"talked":{"a":1},"deaths":"muitas","picks":[]}'); d = load_save(); _use_save(d); ok.call("campos estragados não derrubam o jogo", idx == room_index("2-3") and words.is_empty() and deaths == 0)
		bad.call("["); var fb = FileAccess.open(SAVE_PATH + ".bak", FileAccess.WRITE); fb.store_string("lixo"); fb.close(); ok.call("tudo estragado: começa do zero", load_save() == null)
		var fs = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE); fs.store_string('{"binds":{"jump":{"k":["a"],"j":["zz",3]}},"music":"alto","sfx":99}'); fs.close(); _load_settings(); _apply_binds(); ok.call("opções estragadas são ignoradas", mus_vol >= 0 and sfx_vol == 10 and binds.jump.j == ["b0"]); _default_binds(); _apply_binds(); mus_vol = 7; sfx_vol = 8; _save_settings()
		print("RETORNO"); await go.call("1-4"); p.x = room.lamps[0].x; p.y = room.lamps[0].y - 7; await wait.call(20); var c = Vector2(check.x, check.y); p.x += 60; p.y -= 30; await wait.call(2); die(); await wait.call(60); if Vector2(p.x, p.y).distance_to(c) >= 3: print("    lâmpada ", c, " Dag ", p.x, ",", p.y, " morto=", p.dead, " t=", dead_t, " estado=", state)
		ok.call("morrer devolve à lâmpada", Vector2(p.x, p.y).distance_to(c) < 3)
		await go.call("5-6"); room.doors[1].open = true; room.keyo[0].got = true; room.keyo[1].got = true; room.keys = 1; p.x = room.lamps[0].x - 3; p.y = room.lamps[0].y + 4 - p.h; await wait.call(5); die(); await wait.call(60); ok.call("a lâmpada guarda chave e porta", room.keys == 1 and room.doors[1].open)
	if part in [0, 3]:
		print("CONVERSAS"); talked = {}; top = 0; var nd = 0
		for q in S.PARTY: if q.id != "noa": talked[q.in] = true
		for i in ROOMS.size():
			var id = ROOMS[i].def.id
			if not S.DIALOGS.has(id) or id in ["10-5", "10-6"]: continue
			await go.call(id); p.x = room.npcs[0].x - 12; for q in range(int(p.y), room.h * T): if Phys.solid_rect(room, p.x, p.y + 1, p.w, p.h): break
			else: p.y += 1
			var y0 = room.npcs[0].y + 8 - 11; if not Phys.solid_rect(room, p.x, y0, p.w, p.h): p.y = y0
			for pick in 2:
				if state != "dialog": start_dialog(id)
				await wait.call(46); if pick == 0: await _shot(dir, "f_" + id)
				var g = await talk.call(pick); if g >= 160: print("  FALHOU conversa sem fim ", id)
			nd += 1
		for id in S.DIALOGS: if S.DIALOGS[id] is Array and id not in ["acordar", "10-5", "10-5b", "10-6"] and room_index(id) < 0: start_dialog(id); nd += 1; await talk.call(0); start_dialog(id); await talk.call(1)
		ok.call("%d conversas com as duas respostas" % nd, state == "play"); talked.erase("lia2"); top = room_index("8-1"); await go.call("0-3"); p.x = 24 * T; await wait.call(20); await _shot(dir, "c_fim_0-3"); p.x = 56 * T; await wait.call(60); await _shot(dir, "c_fim_0-3b")
	if part in [0, 4]:
		var guard = 0; _all_talked(); print("CHEFE E FINAL"); await go.call("10-5"); await wait.call(30); ok.call("Sem fala antes da luta", state == "dialog" and dlg.id == "10-5"); await _shot(dir, "z_intro"); await talk.call(0); ok.call("a luta começa", state == "play" and boss.mode == "idle" and cur_music == "boss")
		boss.phase = 1; boss.restart_phase(); die(); await wait.call(60); ok.call("morrer mantém a parte da luta", boss.phase == 1)
		p.x = 40; p.y = 141; boss.phase = 2; boss.hits = 1; var ev = []; boss._hit(p, ev); for e in ev: handle_event(e)
		await wait.call(80); await _shot(dir, "z_vitoria"); guard = 0
		while state != "dialog" and guard < 400: guard += 1; await get_tree().physics_frame
		ok.call("Sem se rende", state == "dialog" and dlg.id == "10-5b"); await wait.call(40); await _shot(dir, "z_rendicao"); await talk.call(1); guard = 0
		while ROOMS[idx].def.get("boss", false) and guard < 900: guard += 1; press.call([signi(int(160 - p.x - 3)), 0, 0, 0, 0]); await get_tree().physics_frame
		ok.call("sobe ao cume", ROOMS[idx].def.id == "10-6"); press.call([0, 0, 0, 0, 0]); await wait.call(60); await _shot(dir, "z_cume"); guard = 0
		while state == "play" and guard < 600: guard += 1; press.call([1, 0, 0, 0, 0]); await get_tree().physics_frame
		press.call([0, 0, 0, 0, 0]); await wait.call(50); await _shot(dir, "z_ninguem"); await talk.call(0); ok.call("a torre desaba", state == "cine" and cine.kind == "collapse")
		for q in [150, 330, 520, 700, 900, 1080, 1190, 1204, 1260, 1420]:
			while cine != null and cine.t < q: await get_tree().physics_frame
			await _shot(dir, "z_torre_%04d" % q)
		while state == "cine": await get_tree().physics_frame
		await wait.call(30); ok.call("final", state == "end"); await _shot(dir, "z_final"); guard = 0
		while state == "end" and guard < 40: act("ok"); guard += 1; await wait.call(3); if guard == 9 or state == "end" and end_lines[end_i] == "STATS": await _shot(dir, "z_final_%d" % guard)
		ok.call("créditos", state == "credits"); await wait.call(260); await _shot(dir, "z_creditos"); guard = 0
		while state == "credits" and guard < 5000: guard += 1; await get_tree().physics_frame
		ok.call("volta ao título", state == "title"); await wait.call(10); await _shot(dir, "z_titulo"); ok.call("a jornada fica guardada", load_save() != null and load_save().done == true)
		await tap.call(KEY_ENTER); await wait.call(40); ok.call("Continuar depois do final abre a cidade", state == "play" and ROOMS[idx].floor.n == 0); act("back"); do_menu("quit"); sel.title = 1; act("ok"); ok.call("Nova jornada pede confirmação", state == "list"); await wait.call(3); await _shot(dir, "m_confirma"); act("back"); ok.call("cancelar não apaga", state == "title" and load_save() != null)
	print("FLUXO OK"); get_tree().quit()

func dlg_choice_test(i: int) -> void: dlg.ch_i = i % dlg.opts.size(); choice_draw()
