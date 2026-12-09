class_name AbilityIcon
extends Control
## A small icon drawn in code for one ability kind (abilities.csv `kind`) or "upgrade", with a dark
## radial cooldown sweep over it. Display only: the owner sets `kind` and `sweep` (0 ready .. 1 just used).

const SIZE := 40.0            ## px
const COLORS := {"buff": Color(0.95, 0.75, 0.2), "projectile": Color(0.95, 0.85, 0.3), "clone": Color(0.5, 0.8, 0.9),
	"area_poison": Color(0.5, 0.8, 0.3), "area_damage": Color(0.9, 0.4, 0.25), "mind_control": Color(0.7, 0.5, 0.9),
	"build": Color(0.75, 0.6, 0.4), "upgrade": Color(0.4, 0.7, 0.3)}
const SWEEP_STEPS := 32       ## polygon points for a full circle

var kind := "upgrade": set = set_kind
var sweep := 0.0: set = set_sweep


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Changes the shape and colour; redraws when it differs.
func set_kind(k: String) -> void:
	if k != kind:
		kind = k
		queue_redraw()


## Sets the dark overlay, 0 (none) to 1 (full); redraws when it changes.
func set_sweep(s: float) -> void:
	s = clampf(s, 0.0, 1.0)
	if not is_equal_approx(s, sweep):
		sweep = s
		queue_redraw()


func _draw() -> void:
	var c := Vector2(SIZE, SIZE) / 2.0
	var r := SIZE / 2.0
	var col: Color = COLORS.get(kind, COLORS.build)
	draw_circle(c, r, GameTheme.WOOD_EDGE)
	draw_circle(c, r - 3.0, col.darkened(0.25))
	var k := r * 0.55
	match kind:
		"buff", "upgrade":  # up arrow
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -k), c + Vector2(k, 0.1 * k), c + Vector2(-k, 0.1 * k)]), col.lightened(0.5))
			draw_rect(Rect2(c + Vector2(-k * 0.3, 0.1 * k), Vector2(k * 0.6, k * 0.9)), col.lightened(0.5))
		"projectile":  # shot
			draw_circle(c, k * 0.8, col.lightened(0.5))
		"clone":  # two overlapping circles
			draw_circle(c + Vector2(-k * 0.4, 0), k * 0.7, col.lightened(0.5))
			draw_circle(c + Vector2(k * 0.4, 0), k * 0.7, col.lightened(0.3))
		"area_poison":  # drop
			draw_circle(c + Vector2(0, k * 0.3), k * 0.7, col.lightened(0.5))
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -k), c + Vector2(k * 0.65, k * 0.1), c + Vector2(-k * 0.65, k * 0.1)]), col.lightened(0.5))
		"area_damage":  # diamond
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -k), c + Vector2(k, 0), c + Vector2(0, k), c + Vector2(-k, 0)]), col.lightened(0.5))
		"mind_control":  # ring
			draw_arc(c, k * 0.8, 0.0, TAU, SWEEP_STEPS, col.lightened(0.5), 4.0)
		_:  # build: block
			draw_rect(Rect2(c - Vector2(k, k) * 0.8, Vector2(k, k) * 1.6), col.lightened(0.5))
	if sweep > 0.0:  # clock-style wedge, clockwise from 12 o'clock, shrinking as the cooldown runs out
		var pts := PackedVector2Array([c])
		var steps := maxi(2, ceili(SWEEP_STEPS * sweep))
		for i in steps + 1:
			var a := -PI / 2.0 + TAU * sweep * i / steps
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(pts, GameTheme.SWEEP)
