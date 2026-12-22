class_name Paths
extends RefCounted
## Finds walking and sailing routes. Every tile stores which of its eight neighbours can be stepped to,
## so a search only has to look up bits. Tiles that can reach each other share an area number.

const STEPS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]

var w := 0
var mask := PackedByteArray()
var area := PackedInt32Array()
## Set for the sea, where some water is closed until the player's level is high enough.
var gated := false
var _join: Dictionary = {}
var _jump := PackedInt32Array()
var _seen := PackedInt32Array()
var _cost := PackedInt32Array()
var _from := PackedInt32Array()
var _stamp := 0

func setup(width: int, step_mask: PackedByteArray, areas: PackedInt32Array) -> void:
	w = width
	mask = step_mask
	area = areas
	_jump.clear()
	for s in STEPS: _jump.append(s.x + s.y * w)
	_seen.resize(mask.size())
	_cost.resize(mask.size())
	_from.resize(mask.size())

func id_of(t: Vector2i) -> int: return t.y * w + t.x
func tile_of(i: int) -> Vector2i: return Vector2i(i % w, i / w)

# ---------------------------------------------------------------- areas
func root(a: int) -> int:
	while _join.has(a): a = _join[a]
	return a

func area_at(t: Vector2i) -> int: return root(area[id_of(t)])
func same_area(a: Vector2i, b: Vector2i) -> bool: return area[id_of(a)] > 0 and area_at(a) == area_at(b)

## Called when a door opens, so that the two sides count as one area.
func join(a: Vector2i, b: Vector2i) -> void:
	var x := area_at(a)
	var y := area_at(b)
	if x != y and x > 0 and y > 0: _join[maxi(x, y)] = mini(x, y)

## Numbers every group of connected tiles, starting from 1. Tiles nobody can stand on get 0.
static func label(width: int, step_mask: PackedByteArray) -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(step_mask.size())
	var jump := PackedInt32Array()
	for s in STEPS: jump.append(s.x + s.y * width)
	var next := 1
	var stack := PackedInt32Array()
	for i in step_mask.size():
		if step_mask[i] == 0 or out[i] != 0: continue
		out[i] = next
		stack.append(i)
		while not stack.is_empty():
			var c := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			var m := step_mask[c]
			for d in 8:
				if m & (1 << d):
					var j := c + jump[d]
					if out[j] == 0:
						out[j] = next
						stack.append(j)
		next += 1
	return out

## The closest tile to `b` that can be reached from `a`.
func nearest(a: Vector2i, b: Vector2i, reach := 24) -> Vector2i:
	if same_area(a, b): return b
	var want := area_at(a)
	var rows := mask.size() / w
	for r in range(1, reach + 1):
		var best := Vector2i(-1, -1)
		var bd := INF
		for j in range(-r, r + 1):
			var y := b.y + j
			if y < 0 or y >= rows: continue
			var step := 1 if absi(j) == r else 2 * r
			for i in range(-r, r + 1, step):
				var x := b.x + i
				if x < 0 or x >= w: continue
				var k := y * w + x
				if area[k] > 0 and root(area[k]) == want:
					var d := i * i + j * j
					if d < bd: bd = d; best = Vector2i(x, y)
		if best.x >= 0: return best
	return Vector2i(-1, -1)

# ---------------------------------------------------------------- searching
## Tiles from a (not included) to b. If b cannot be reached, the route ends as close to it as possible.
func find(a: Vector2i, b: Vector2i, most := 60000) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if a == b: return out
	var goal := nearest(a, b)
	if goal.x < 0:
		goal = b
		most = mini(most, 3000)
	var start := id_of(a)
	var end := id_of(goal)
	if start == end: return out
	_stamp += 1
	var bx := goal.x
	var by := goal.y
	var buckets: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
	var h := maxi(absi(a.x - bx), absi(a.y - by))
	var best := start
	var best_h := h
	buckets[h % 3].append(start)
	_seen[start] = _stamp
	_from[start] = start
	_cost[start] = 0
	var f := h
	var empty := 0
	var visited := 0
	while empty < 3:
		var cur := buckets[f % 3]
		var n := cur.size()
		if n == 0:
			f += 1
			empty += 1
			continue
		empty = 0
		var i := cur[n - 1]
		cur.resize(n - 1)
		buckets[f % 3] = cur
		var g := _cost[i]
		var ih := maxi(absi(i % w - bx), absi(i / w - by))
		if g + ih != f: continue
		visited += 1
		if visited > most: break
		if ih < best_h:
			best_h = ih
			best = i
			if i == end: break
		var m := mask[i]
		var ng := g + 1
		for d in 8:
			if m & (1 << d):
				var j := i + _jump[d]
				if _seen[j] == _stamp and _cost[j] <= ng: continue
				if gated and mask[j] == 0: continue
				_seen[j] = _stamp
				_cost[j] = ng
				_from[j] = i
				buckets[(ng + maxi(absi(j % w - bx), absi(j / w - by))) % 3].append(j)
	var c := best
	while c != start:
		out.append(tile_of(c))
		c = _from[c]
	out.reverse()
	return _tidy(a, out)

## Walks a straight line the way old games do: diagonally first, then straight. Empty if something is in the way.
func _line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var c := a
	while c != b:
		var d := Vector2i(signi(b.x - c.x), signi(b.y - c.y))
		if mask[id_of(c)] & (1 << STEPS.find(d)) == 0: return []
		c += d
		out.append(c)
	return out

## Replaces zigzags with straight stretches of the same length.
func _tidy(a: Vector2i, path: Array[Vector2i]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from := a
	var i := 0
	while i < path.size():
		var j := mini(i + 23, path.size() - 1)
		var line: Array[Vector2i] = []
		while j > i:
			var span := maxi(absi(path[j].x - from.x), absi(path[j].y - from.y))
			if span == j - i + 1:
				line = _line(from, path[j])
				if not line.is_empty(): break
			j = i + (j - i) / 2
		if line.is_empty():
			out.append(path[i])
			from = path[i]
			i += 1
		else:
			out.append_array(line)
			from = path[j]
			i = j + 1
	return out
