class_name AfterimageComponent
extends Node

@export_group("References")
@export var animated_sprite: AnimatedSprite2D
@export var spawn_timer: Timer

@export_group("Spawn Timing")
## Seconds between each spawned ghost sprite
@export var spawn_interval: float = 0.035
## How long each ghost takes to fade to transparent (seconds)
@export var fade_duration: float = 0.22

@export_group("Appearance")
@export var ghost_tint: Color = Color(0.45, 0.85, 1.0, 1.0)
@export var starting_alpha: float = 1
@export var z_index_offset: int = 5

func _ready() -> void:
	if not animated_sprite:
		var p := get_parent()
		if p:
			animated_sprite = p.find_child("*AnimatedSprite2D*", true, false) as AnimatedSprite2D

	if not spawn_timer:
		spawn_timer = get_node_or_null("SpawnTimer") as Timer

	if not spawn_timer:
		spawn_timer = Timer.new()
		spawn_timer.name = "SpawnTimer"
		add_child(spawn_timer)

	spawn_timer.one_shot = false
	spawn_timer.wait_time = spawn_interval
	if not spawn_timer.timeout.is_connected(_spawn_ghost):
		spawn_timer.timeout.connect(_spawn_ghost)

func start_spawning() -> void:
	if not animated_sprite or not animated_sprite.sprite_frames:
		push_warning("AfterimageComponent: No AnimatedSprite2D or SpriteFrames found.")
		return
	spawn_timer.wait_time = spawn_interval
	_spawn_ghost()
	spawn_timer.start()

func stop_spawning() -> void:
	if spawn_timer:
		spawn_timer.stop()

func _spawn_ghost() -> void:
	if not animated_sprite or not animated_sprite.sprite_frames:
		return

	var current_anim := animated_sprite.animation
	if not animated_sprite.sprite_frames.has_animation(current_anim):
		return

	var texture := animated_sprite.sprite_frames.get_frame_texture(current_anim, animated_sprite.frame)
	if not texture:
		return

	var ghost := Sprite2D.new()
	ghost.texture = texture
	ghost.material = null
	ghost.global_position = animated_sprite.global_position
	ghost.global_rotation = animated_sprite.global_rotation
	ghost.global_scale = animated_sprite.global_scale
	ghost.centered = animated_sprite.centered
	ghost.offset = animated_sprite.offset
	ghost.flip_h = animated_sprite.flip_h
	ghost.flip_v = animated_sprite.flip_v
	ghost.z_as_relative = animated_sprite.z_as_relative
	ghost.z_index = animated_sprite.z_index + z_index_offset

	var color := ghost_tint
	color.a = starting_alpha
	ghost.modulate = color

	var parent_node := get_tree().current_scene if get_tree().current_scene else get_parent()
	parent_node.add_child(ghost)

	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, fade_duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(ghost.queue_free)
