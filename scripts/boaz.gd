# Boaz: anda pelo mesmo caminho de Dag, com atraso. Quando chamado para segurar um lugar, vai até lá com a porta às costas.
class_name Boaz
extends RefCounted

const DELAY := 22
const MAXT := 900
var on := false              # está junto agora
var x := 0.0
var y := 0.0                 # pés
var f := 1
var fr := 0
var a := 1.0                 # opacidade
var mode := "slot"           # slot: parado ao lado · trail: seguindo · go/hold: segurando um lugar · back: voltando
var k := 0
var run := 0.0
var sx := 0.0
var from := Vector2.ZERO
var bt := 0
var trail: Array = []        # [{x, y(pés), f, fr, g}]
var last := Vector2(-999, -999)

func setup(here: bool, room, p) -> void:
	on = here; trail = []; last = Vector2(-999, -999); mode = "slot"; k = 0; a = 0.0
	x = p.x + 3.0 - p.facing * 12.0; y = p.y + 11.0; sx = x; f = p.facing; fr = 0
	if not _floor(room, x, roundf(y)): x = p.x + 3.0; sx = x

func _floor(room, px: float, py: float) -> bool:            # chão firme, com espaço livre em cima
	var tx := int(floorf(px / 8.0)); var ty := int(floorf(py / 8.0))
	if fposmod(py, 8.0) > 0.6: return false
	return Phys.tile_at(room, tx, ty) in ["#", "p", "="] and Phys.tile_at(room, tx, ty - 1) not in ["#", "p", "^", "v", "<", ">"] and Phys.tile_at(room, tx, ty - 2) not in ["#", "p"]

func follows() -> bool: return on and mode in ["slot", "trail"]

# muda de sala junto com Dag: o caminho que ele ainda vai andar vem junto
func shift(sh: Vector2) -> void:
	x += sh.x; y += sh.y; sx += sh.x; last += sh; from += sh
	for q in trail: q.x += sh.x; q.y += sh.y; q.g = false

# fica ao lado de Dag, no mesmo chão (nas conversas)
func gather(room, p, away := 0.0) -> void:
	if not on or mode in ["go", "hold"]: return
	var py := roundf(p.y + 11.0); var cx: float = p.x + 3.0
	if not _floor(room, cx, py): return
	var side: int = -p.facing if away == 0.0 else signi(int(cx - away)); var best := cx
	for s in [side, -side]:
		var d := 0.0
		while d < 15 and _floor(room, cx + s * (d + 5), py): d += 1.0
		if d >= 9: best = cx + s * d; break
	sx = best
	if absf(y - py) > 1 or absf(x - cx) > 120: x = sx; a = 0.0
	y = py; mode = "slot"; trail = []; last = Vector2(p.x, p.y)

func record(room, p, dag: int) -> void:
	var v := Vector2(p.x, p.y)
	if not on or v.distance_to(last) < 0.05: return
	last = v
	var g := dag - 1
	if dag <= 2 or dag == 14: g = 0
	elif dag == 13: g = 8
	trail.append({"x": p.x + 3.0, "y": p.y + 11.0, "f": p.facing, "fr": g, "g": p.on_ground and not p.climbing and _floor(room, p.x + 3.0, roundf(p.y + 11.0))})
	if trail.size() > MAXT: trail = trail.slice(200); k = maxi(0, k - 200)

func update(t: int, room) -> void:
	if not on: return
	a = minf(1.0, a + 0.08)
	var z: Dictionary = room.boaz; var n := trail.size()
	if z.m > 0:                                               # corre para o lugar pedido e fica
		if mode not in ["go", "hold"]: from = Vector2(x, y); mode = "go"
		if z.m == 2: mode = "hold"; x = z.x; y = z.y; fr = 0
		else:
			var u: float = 1.0 - z.t / float(Phys.BOAZ_T); x = lerpf(from.x, z.x, smoothstep(0, 1, u)); y = lerpf(from.y, z.y, u) - sin(u * PI) * 12.0; run += 0.4; fr = 2 + int(run) % 6
			if absf(z.x - from.x) > 1: f = 1 if z.x > from.x else -1
		return
	if mode in ["go", "hold"]: from = Vector2(x, y); mode = "back"; bt = 0
	if mode == "back":                                        # chamado de volta: um salto até perto de Dag
		bt += 1; k = maxi(0, n - 1 - DELAY); var to := Vector2(trail[k].x, trail[k].y) if n > 0 else Vector2(sx, y)
		var u := bt / 22.0; x = lerpf(from.x, to.x, smoothstep(0, 1, u)); y = lerpf(from.y, to.y, u) - sin(u * PI) * 16.0; run += 0.4; fr = 2 + int(run) % 6; f = 1 if to.x > from.x else -1
		if bt >= 22: mode = "trail" if n > 0 else "slot"
		return
	if mode == "slot":
		if n > DELAY:                                          # Dag foi embora: caminha até onde ele começou a andar
			var d: float = trail[0].x - x
			if absf(d) <= 2.0: mode = "trail"; k = 0
			else: _walk(signf(d) * minf(absf(d), 1.9)); return
		else:
			var d := sx - x
			if absf(d) > 1.2: _walk(signf(d) * 1.4)
			else: fr = 1 if t % 70 > 38 else 0
			return
	var goal := maxi(0, n - 1 - DELAY); var step := 0
	if k < goal: step = 1 + (1 if goal - k > 24 else 0) + (2 if goal - k > 90 else 0)
	elif k < n - 1 and not trail[k].g: step = 1
	if step > 0: k = mini(n - 1, k + step); var q = trail[k]; x = q.x; y = q.y; f = q.f; fr = q.fr
	else: fr = 1 if t % 70 > 38 else 0

func _walk(v: float) -> void:
	x += v; f = 1 if v > 0 else -1; run += absf(v) * 0.16; fr = 2 + int(run) % 6
