# Abrão: anda pelo mesmo caminho de Dag, logo atrás. Quando chamado para segurar um lugar, vai até lá com a porta às costas.
# Nunca corre para compensar: se fica um pouco para trás aperta o passo de leve; se está longe demais para um salto, some ali e aparece perto.
class_name Abrao
extends RefCounted

const DELAY := 14            # quadros atrás de Dag
const PRESSA := 1.35         # o mais rápido que ele refaz o caminho, em relação a Dag
const LONGE := 96.0          # daqui para cima não há salto que convença
const PULO := 22
const MAXT := 900
var on := false              # está junto agora
var x := 0.0
var y := 0.0                 # pés
var f := 1
var fr := 0
var a := 1.0                 # opacidade
var mode := "slot"           # slot: parado ao lado · trail: seguindo · go/hold: segurando um lugar · back: voltando
var k := 0.0                 # em que ponto do caminho está (com fração)
var run := 0.0
var sx := 0.0
var from := Vector2.ZERO
var bt := 0
var door := 0                # quadros que faltam para terminar a troca de sala
var hop := false            # troca pelo vão do teto ou do chão
var behind := 0              # quantos quadros atrás de Dag ele termina a troca
var trail: Array = []        # [{x, y(pés), f, fr, g}]
var last := Vector2(-999, -999)

func setup(here: bool, room, p) -> void:
	on = here; trail = []; last = Vector2(-999, -999); mode = "slot"; k = 0.0; door = 0; a = 0.0
	x = p.x + 3.0 - p.facing * 12.0; y = p.y + 11.0; sx = x; f = p.facing; fr = 0
	if not _floor(room, x, roundf(y)): x = p.x + 3.0; sx = x

func _floor(room, px: float, py: float) -> bool:            # chão firme, com espaço livre em cima
	var tx := int(floorf(px / 8.0)); var ty := int(floorf(py / 8.0))
	if fposmod(py, 8.0) > 0.6: return false
	return Phys.tile_at(room, tx, ty) in ["#", "p", "="] and Phys.tile_at(room, tx, ty - 1) not in ["#", "p", "^", "v", "<", ">"] and Phys.tile_at(room, tx, ty - 2) not in ["#", "p"]

func follows() -> bool: return on and mode in ["slot", "trail"]

# muda de sala junto com Dag: o caminho que ele ainda vai andar vem junto, e ele chega à sala nova nos mesmos n quadros em que a câmera desliza
func shift(sh: Vector2, n: int, side: String) -> void:
	x += sh.x; y += sh.y; sx += sh.x; last += sh; from += sh
	for q in trail: q.x += sh.x; q.y += sh.y; q.g = false
	if mode == "slot" and not trail.is_empty(): _set_off()
	if trail.is_empty(): return
	door = n; hop = side not in ["L", "R"]; behind = {"U": 6, "D": 1}.get(side, 2)      # pelo vão os dois saltam: Abrão pousa logo depois
	if trail.size() - 1 - k > 40: k = trail.size() - 9.0; a = 0.0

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
	if trail.size() > MAXT: trail = trail.slice(200); k = maxf(0, k - 200)

func update(t: int, room) -> void:
	if not on: return
	a = minf(1.0, a + 0.08)
	var z: Dictionary = room.abrao; var n := trail.size()
	if z.m > 0:                                               # vai para o lugar pedido e fica
		if mode not in ["go", "hold"]: from = Vector2(x, y); mode = "go"
		if z.m == 2: mode = "hold"; x = z.x; y = z.y; fr = 0
		else: _leap(Vector2(z.x, z.y), 1.0 - z.t / float(Phys.ABRAO_T), 12.0)
		return
	if mode in ["go", "hold"]: _back()
	if mode == "back":                                        # chamado de volta: até perto de Dag
		bt += 1; k = maxf(0, n - 1 - DELAY); _leap(Vector2(trail[int(k)].x, trail[int(k)].y) if n > 0 else Vector2(sx, y), bt / float(PULO), 16.0)
		if bt >= PULO: mode = "trail" if n > 0 else "slot"
		return
	if door > 0 and n > 0: _step((n - 1 - behind + (door - 1 if hop else 0) - k) / door); door -= 1; return      # no salto, Dag ainda anda um ponto por quadro até o fim
	if mode == "slot":
		if n > DELAY: _set_off()                               # Dag foi embora
		else:
			var d := sx - x
			if absf(d) > 1.2: _walk(signf(d) * 1.4)
			else: _rest(t)
			return
	var gap: float = n - 1 - DELAY - k
	if gap > 90: _back(); return
	if gap > 0: _step(minf(gap, minf(PRESSA, 1.0 + gap * 0.02)))
	elif k < n - 1 and not trail[int(k)].g: _step(1.0)         # não para no ar nem onde não há chão
	else: _rest(t)

func _back() -> void: from = Vector2(x, y); mode = "back"; bt = 0
func _rest(t: int) -> void: fr = 1 if t % 70 > 38 else 0

# larga o lugar ao lado de Dag: caminha até onde ele começou a andar e segue dali
func _set_off() -> void:
	var to := Vector2(trail[0].x, trail[0].y); var here := Vector2(x, y); mode = "trail"; k = 0.0
	if here.distance_to(to) > LONGE: _back(); return
	var n := int(here.distance_to(to) / 1.6); var pre := []
	for i in n: var q := here.lerp(to, i / float(n)); run += 0.26; pre.append({"x": q.x, "y": q.y, "f": 1 if to.x > here.x else -1, "fr": 2 + int(run) % 6, "g": false})
	trail = pre + trail

# avança v quadros pelo caminho de Dag
func _step(v: float) -> void:
	k = clampf(k + v, 0, trail.size() - 1); var i := int(k); var q = trail[i]; var w = trail[mini(i + 1, trail.size() - 1)]; var u := k - i
	x = lerpf(q.x, w.x, u); y = lerpf(q.y, w.y, u); f = q.f; fr = q.fr

# salto curto de from até o lugar, com u de 0 a 1; de longe, some num ponto e aparece no outro
func _leap(to: Vector2, u: float, h: float) -> void:
	if from.distance_to(to) > LONGE:
		a = absf(1.0 - 2.0 * u); fr = 0; x = from.x if u < 0.5 else to.x; y = from.y if u < 0.5 else to.y; return
	x = lerpf(from.x, to.x, smoothstep(0, 1, u)); y = lerpf(from.y, to.y, u) - sin(u * PI) * h; run += 0.4; fr = 2 + int(run) % 6
	if absf(to.x - from.x) > 1: f = 1 if to.x > from.x else -1

func _walk(v: float) -> void:
	x += v; f = 1 if v > 0 else -1; run += absf(v) * 0.16; fr = 2 + int(run) % 6
