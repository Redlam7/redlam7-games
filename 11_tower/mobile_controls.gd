extends Control

const BTN_H := 74.0
const MARGIN := 10.0
const LABELS := ["GUN\n60", "ICE\n80", "CANNON\n110"]
const COLORS := [Color("57c7d9"), Color("7de3cf"), Color("e5a451")]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _process(_delta: float) -> void:
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch or event is InputEventMouseButton):
		return
	if not event.pressed:
		return
	var p: Vector2 = event.position
	var size := get_viewport_rect().size
	if p.y < size.y - BTN_H - MARGIN:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	var usable_w := min(size.x - MARGIN * 2.0, 600.0)
	var start_x := (size.x - usable_w) * 0.5
	if p.x < start_x or p.x > start_x + usable_w:
		return
	var idx := clampi(int((p.x - start_x) / (usable_w / 3.0)), 0, 2)
	var game = get_parent()
	game.selected_type = idx
	game.selected_tower = {}
	game.message = "%s SELECTED" % game.TOWER_NAMES[idx]
	game.message_timer = 1.0
	accept_event()

func _input(event: InputEvent) -> void:
	# Restore capture when a new touch starts so the bottom bar always wins.
	if event is InputEventScreenTouch and event.pressed:
		mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	var size := get_viewport_rect().size
	var usable_w := min(size.x - MARGIN * 2.0, 600.0)
	var start_x := (size.x - usable_w) * 0.5
	var y := size.y - BTN_H - MARGIN
	var bw := usable_w / 3.0
	var game = get_parent()
	for i in range(3):
		var rect := Rect2(start_x + i * bw + 3.0, y, bw - 6.0, BTN_H)
		var fill := Color("18221d")
		if game.selected_type == i:
			fill = COLORS[i].darkened(0.55)
		draw_rect(rect, fill, true)
		draw_rect(rect, COLORS[i], false, 4.0 if game.selected_type == i else 2.0)
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 27), LABELS[i].replace("\n", "  "), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 20, 18, Color.WHITE)
