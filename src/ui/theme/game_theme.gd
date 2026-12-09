class_name GameTheme
extends RefCounted
## The one UI theme (story 016): Godot's default font, restyled in the sunny-orchard palette.
## Build it once with GameTheme.build() and set it on a screen's root Control; children inherit it.

const WOOD := Color(0.58, 0.42, 0.26)          ## button face, same as the orchard fences
const WOOD_HOVER := Color(0.68, 0.50, 0.31)
const WOOD_PRESSED := Color(0.44, 0.31, 0.19)
const WOOD_DISABLED := Color(0.40, 0.34, 0.28, 0.85)
const WOOD_EDGE := Color(0.30, 0.20, 0.12)     ## border and label outline
const PANEL := Color(0.22, 0.16, 0.10, 0.90)
const SCREEN_DIM := Color(0.10, 0.18, 0.08, 0.80)  ## dark grass green behind home, end and menu screens
const SCREEN_SOLID := Color(0.12, 0.20, 0.10, 1.0) ## profile and leaderboard pages
const CREAM := Color(1.0, 0.96, 0.85)          ## text
const CREAM_DISABLED := Color(0.72, 0.68, 0.58)
const PICKED := Color(0.40, 0.60, 0.28)        ## selected toggle (grass green)
const TEAL := Color(0.33, 0.68, 0.70)          ## player
const ORANGE := Color(0.82, 0.40, 0.28)        ## enemy
const GOLD := Color(1.0, 0.78, 0.15)
const SWEEP := Color(0.0, 0.0, 0.0, 0.62)      ## cooldown overlay

const BUTTON_FACES := {normal = WOOD, hover = WOOD_HOVER, pressed = WOOD_PRESSED, disabled = WOOD_DISABLED,
	hover_pressed = PICKED, focus = Color(0, 0, 0, 0)}  ## Button state -> face colour

const RADIUS := 10            ## px, rounded corners
const BORDER := 3             ## px
const MARGIN_X := 16          ## px, button text padding
const MARGIN_Y := 12          ## px; with the 20 px font this keeps every button over 48 px high
const FONT_SIZE := 20
const OUTLINE := 4            ## px, label outline


## Returns a new Theme with button, panel, label and line-edit styles.
static func build() -> Theme:
	var t := Theme.new()
	t.default_font_size = FONT_SIZE
	for s in BUTTON_FACES:
		t.set_stylebox(s, "Button", box(BUTTON_FACES[s], WOOD_EDGE if s != "focus" else Color(0, 0, 0, 0), MARGIN_X, MARGIN_Y))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", CREAM)
	t.set_color("font_disabled_color", "Button", CREAM_DISABLED)
	t.set_color("font_outline_color", "Button", WOOD_EDGE)
	t.set_constant("outline_size", "Button", 3)
	for type in ["Panel", "PanelContainer"]:
		t.set_stylebox("panel", type, box(PANEL, WOOD_EDGE, 10, 10))
	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_outline_color", "Label", WOOD_EDGE)
	t.set_constant("outline_size", "Label", OUTLINE)
	t.set_stylebox("normal", "LineEdit", box(CREAM, WOOD_EDGE, MARGIN_X, MARGIN_Y))
	t.set_stylebox("focus", "LineEdit", box(Color.WHITE, PICKED, MARGIN_X, MARGIN_Y))
	t.set_color("font_color", "LineEdit", WOOD_EDGE)
	t.set_color("font_outline_color", "LineEdit", Color(0, 0, 0, 0))
	t.set_color("font_placeholder_color", "LineEdit", Color(WOOD_EDGE, 0.55))
	return t


## A rounded StyleBoxFlat with a border and content margins (x left/right, y top/bottom).
static func box(bg: Color, edge: Color, mx: int, my: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = edge
	b.set_border_width_all(BORDER)
	b.set_corner_radius_all(RADIUS)
	b.content_margin_left = mx
	b.content_margin_right = mx
	b.content_margin_top = my
	b.content_margin_bottom = my
	return b
