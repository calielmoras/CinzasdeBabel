# Controles: reconhece Xbox, PlayStation, Switch e genérico, mostra o símbolo certo de cada botão e cuida da vibração.
class_name Pad
extends RefCounted

const STYLES := ["Xbox", "PlayStation", "Switch", "Genérico"]
const BASE := 0xE000

var forced := -1             # -1 = automático
var dev := -1                # último controle usado
const FORCA := 5            # nível de fábrica: a força com que cada tremor foi pensado
var vib := FORCA             # 0 (desligada) a 10 (o dobro da de fábrica)
var font: FontFile

func _init() -> void:
	font = _make_font()

static func detect(name: String, vendor: int) -> int:
	match vendor:
		0x054c: return 1
		0x057e: return 2
		0x045e: return 0
	var n := name.to_lower()
	for k in ["playstation", "dualshock", "dualsense", "ps3", "ps4", "ps5", "sony"]: if n.contains(k): return 1
	for k in ["nintendo", "switch", "joy-con", "joycon"]: if n.contains(k): return 2
	for k in ["xbox", "x-box", "xinput", "x360", "steam", "microsoft"]: if n.contains(k): return 0
	return 3

func style() -> int:
	if forced >= 0: return forced
	var c := Input.get_connected_joypads()
	if c.is_empty(): return 0
	var d: int = dev if dev in c else c[0]
	var v := 0; var info := Input.get_joy_info(d)
	if info.has("vendor_id"): v = int(str(info.vendor_id))
	return detect(Input.get_joy_name(d), v)

func style_name() -> String:
	return "Automático (%s)" % STYLES[style()] if forced < 0 else STYLES[forced]

# "b0", "a5+" -> símbolo na fonte de botões
func glyph(code: String) -> String:
	var i := 0
	if code[0] == "b": i = int(code.substr(1))
	else: i = 32 + int(code.substr(1, code.length() - 2)) * 2 + (1 if code.ends_with("+") else 0)
	var ch := BASE + style() * 64 + i
	return char(ch) if font.has_char(ch) else "[%s]" % code

# botão de confirmar e de voltar: no Switch, o da direita confirma
func ok_button() -> int: return JOY_BUTTON_B if style() == 2 else JOY_BUTTON_A
func back_button() -> int: return JOY_BUTTON_A if style() == 2 else JOY_BUTTON_B

func buzz(weak: float, strong: float, secs: float) -> void:
	var f := force(weak, strong)
	if f != Vector2.ZERO and dev >= 0 and dev in Input.get_connected_joypads(): Input.start_joy_vibration(dev, f.x, f.y, secs)

# os dois motores (fraco e forte) na força que o jogador escolheu
func force(weak: float, strong: float) -> Vector2: return (Vector2(weak, strong) * vib / FORCA).clampf(0.0, 1.0)

func stop() -> void:
	for d in Input.get_connected_joypads(): Input.stop_joy_vibration(d)

func _make_font() -> FontFile:
	var f := FontFile.new(); var sz := Vector2i(11, 0)
	f.fixed_size = 11; f.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_DISABLE; f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.set_cache_ascent(0, 11, 9); f.set_cache_descent(0, 11, 2)
	var img: Image = (load("res://fonts/botoes.png") as Texture2D).get_image()
	if img.is_compressed(): img.decompress()
	img.convert(Image.FORMAT_RGBA8); f.set_texture_image(0, sz, 0, img)
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fonts/botoes.json"))
	for k in J:
		var g := int(k); var w := float(J[k][1])
		f.set_glyph_advance(0, 11, g, Vector2(w + 1, 0)); f.set_glyph_offset(0, sz, g, Vector2(0, -9)); f.set_glyph_size(0, sz, g, Vector2(w, 11))
		f.set_glyph_uv_rect(0, sz, g, Rect2(J[k][0], 0, w, 11)); f.set_glyph_texture_idx(0, sz, g, 0)
	return f
