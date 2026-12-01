extends Control

@onready var container: Control = $ScreenContainer

var current_screen: int = 0
var active_screen_index: int = -1
var total_screens: int = 0
var screen_width: float

var touch_start := Vector2.ZERO
var active_touch_index: int = -1
var is_dragging := false
var gesture_consumed := false
var active_tween: Tween

const DRAG_THRESHOLD := 30.0
const SWIPE_THRESHOLD := 0.20
const EDGE_RESISTANCE := 0.30


func _ready() -> void:
	resized.connect(_on_resized)
	_layout_screens()
	_update_active_screen(true)


func _on_resized() -> void:
	_layout_screens()
	if active_tween and active_tween.is_running():
		active_tween.kill()
	container.position.x = -current_screen * screen_width


func _layout_screens() -> void:
	screen_width = size.x
	total_screens = container.get_child_count()

	for i in range(total_screens):
		var screen := container.get_child(i) as Control
		if screen == null:
			continue

		screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
		screen.size = size
		screen.position = Vector2(i * screen_width, 0)
		screen.visible = true


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if active_touch_index != -1:
				return

			active_touch_index = event.index
			touch_start = event.position
			is_dragging = false
			gesture_consumed = false

			if active_tween and active_tween.is_running():
				active_tween.kill()
				gesture_consumed = true
		else:
			if event.index != active_touch_index:
				return

			active_touch_index = -1

			if is_dragging:
				is_dragging = false
				var distance: float = event.position.x - touch_start.x
				_finish_swipe(distance)
			elif gesture_consumed:
				# Interrompeu uma animação sem arrastar: garante o alinhamento na página atual
				_snap_to_page(current_screen)
			else:
				_dispatch_tap(event.position)

			get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag:
		if event.index != active_touch_index:
			return

		if not is_dragging and touch_start.distance_to(event.position) > DRAG_THRESHOLD:
			is_dragging = true
			gesture_consumed = true

		if is_dragging:
			var min_x := -maxf(0, total_screens - 1) * screen_width
			var max_x := 0.0
			var delta_x: float = event.relative.x

			if container.position.x + delta_x > max_x or container.position.x + delta_x < min_x:
				delta_x *= EDGE_RESISTANCE

			container.position.x += delta_x

		get_viewport().set_input_as_handled()


func _finish_swipe(distance: float) -> void:
	var threshold := screen_width * SWIPE_THRESHOLD

	if distance < -threshold:
		current_screen = min(current_screen + 1, total_screens - 1)
	elif distance > threshold:
		current_screen = max(current_screen - 1, 0)

	_snap_to_page(current_screen)


func _snap_to_page(index: int) -> void:
	var target_x := -index * screen_width

	if active_tween and active_tween.is_running():
		active_tween.kill()

	active_tween = create_tween()
	active_tween.set_trans(Tween.TRANS_QUINT)
	active_tween.set_ease(Tween.EASE_OUT)

	active_tween.tween_property(
		container,
		"position:x",
		target_x,
		0.4
	)

	active_tween.finished.connect(func(): _update_active_screen(false))


func _update_active_screen(force: bool = false) -> void:
	var screen_changed := force or (current_screen != active_screen_index)
	active_screen_index = current_screen

	for i in range(total_screens):
		var screen := container.get_child(i) as Control
		if screen == null:
			continue

		var is_current := (i == current_screen)

		# Só limpa as telas inativas, e apenas quando houve troca de tela
		if screen_changed and not is_current and screen.has_method("clear"):
			screen.clear()

		if screen_changed:
			if screen.has_method("set_active"):
				screen.set_active(is_current)

			if screen.has_method("selected"):
				screen.selected(is_current)


func _dispatch_tap(pos: Vector2) -> void:
	if total_screens == 0 or is_dragging:
		return

	var screen := container.get_child(current_screen) as Control

	if screen and screen.has_method("on_tap"):
		var local_pos := (
			screen.get_global_transform_with_canvas().affine_inverse()
			* pos
		)

		screen.on_tap(local_pos)
