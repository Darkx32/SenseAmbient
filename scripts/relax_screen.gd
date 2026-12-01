extends Control

@onready var background: ColorRect = $Background

@export var radius: float = 20.0
@export var edge_padding: float = 36.0
@export var max_circles: int = 3
@export var respawn_delay: float = 1.0

@export_group("Chaos Event")
@export var min_bubbles_for_chaos: int = 30
@export var max_bubbles_for_chaos: int = 50
@export var chaos_bubble_count: int = 25
@export var chaos_spawn_interval: float = 0.025

var color: Color = Color.ALICE_BLUE
var circles: Array[Vector2] = []
var popped_count: int = 0
var bubbles_for_chaos: int = 30
var is_chaos_active: bool = false
var chaos_tween: Tween

var min_x: float
var max_x: float
var min_y: float
var max_y: float

const BUBBLE_PARTICLE = preload("res://prefabs/bubble_particle.tscn")
const BUBBLE_SOUND = preload("res://prefabs/bubble_sound.tscn")

func _ready() -> void:
	color.a = 0.5
	background.resized.connect(_update_bounds)
	_update_bounds()
	_roll_next_chaos_target()

	background.draw.connect(_on_background_draw)

	for i in max_circles:
		spawn_circle()

func _roll_next_chaos_target() -> void:
	bubbles_for_chaos = randi_range(min_bubbles_for_chaos, max_bubbles_for_chaos)

func _update_bounds() -> void:
	var area_size := background.size
	if area_size.x <= 0.0 or area_size.y <= 0.0:
		area_size = get_viewport_rect().size

	var total_padding := radius + edge_padding
	min_x = total_padding
	min_y = total_padding
	max_x = maxf(total_padding, area_size.x - total_padding)
	max_y = maxf(total_padding, area_size.y - total_padding)

func _on_background_draw() -> void:
	for pos in circles:
		background.draw_circle(pos, radius, color)

func spawn_circle() -> void:
	var new_pos = Vector2(randf_range(min_x, max_x), randf_range(min_y, max_y))
	circles.append(new_pos)
	background.queue_redraw()

func _on_respawn_timeout() -> void:
	if not is_chaos_active and circles.size() < max_circles:
		spawn_circle()

func _trigger_chaos() -> void:
	is_chaos_active = true
	popped_count = 0

	if chaos_tween and chaos_tween.is_running():
		chaos_tween.kill()

	chaos_tween = create_tween()
	for i in range(chaos_bubble_count):
		chaos_tween.tween_callback(spawn_circle)
		chaos_tween.tween_interval(chaos_spawn_interval)

func _end_chaos() -> void:
	is_chaos_active = false
	popped_count = 0
	_roll_next_chaos_target()

	get_tree().create_timer(respawn_delay).timeout.connect(func():
		if not is_chaos_active:
			for i in range(max_circles - circles.size()):
				spawn_circle()
	)

func on_tap(local_position: Vector2) -> void:
	for i in range(circles.size() - 1, -1, -1):
		var c_pos = circles[i]
		if local_position.distance_to(c_pos) <= radius:
			spawn_particles(c_pos)
			circles.remove_at(i)
			background.queue_redraw()

			if is_chaos_active:
				if circles.is_empty() and (chaos_tween == null or not chaos_tween.is_running()):
					_end_chaos()
			else:
				popped_count += 1
				if popped_count >= bubbles_for_chaos:
					_trigger_chaos()
				elif circles.size() < max_circles:
					get_tree().create_timer(respawn_delay).timeout.connect(_on_respawn_timeout)

			break

func spawn_particles(local_position: Vector2) -> void:
	var particles = BUBBLE_PARTICLE.instantiate() as GPUParticles2D
	particles.emitting = true
	particles.position = local_position
	particles.finished.connect(particles.queue_free)

	var sound = BUBBLE_SOUND.instantiate() as AudioStreamPlayer
	sound.finished.connect(sound.queue_free)

	add_child(particles)
	add_child(sound)

func clear() -> void:
	if chaos_tween and chaos_tween.is_running():
		chaos_tween.kill()

	is_chaos_active = false
	while circles.size() < max_circles:
		spawn_circle()

	for child in get_children():
		if child is GPUParticles2D or child is AudioStreamPlayer:
			if is_instance_valid(child):
				child.queue_free()
