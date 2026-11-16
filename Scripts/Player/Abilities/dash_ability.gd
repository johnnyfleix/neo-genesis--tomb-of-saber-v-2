class_name DashAbility
extends AbilityComponent

signal dash_started
signal dash_ended

@export_group("Dash Physics")
@export var tap_dash_speed: float = 800.0
@export var tap_duration: float = 0.2
@export var hold_dash_speed: float = 1200.0

@export_group("Visuals")
## Reference to the blue trail GPUParticles2D node under the player
@export var particle_trail: GPUParticles2D
@export var camera: CameraShakeComponent

var is_dashing: bool = false
var is_holding_dash: bool = false
var can_air_dash: bool = true

func execute(user: Player) -> bool:
	if not super.can_use() or is_dashing:
		return false

	if not user.is_on_floor():
		if not can_air_dash:
			return false
		can_air_dash = false

	data.start_cooldown()
	is_dashing = true
	dash_started.emit()
	ability_activated.emit(data.ability_name)

	# Turn on particle trail
	if particle_trail:
		particle_trail.emitting = true

	var dir_x := _get_dash_direction_x(user)
	is_holding_dash = Input.is_action_pressed("dash") and user.is_on_floor()

	if is_holding_dash:
		_perform_hold_dash(user, dir_x)
	else:
		_perform_tap_dash(user, dir_x)

	return true

func replenish_dash() -> void:
	can_air_dash = true

func _perform_tap_dash(user: Player, dir_x: float) -> void:
	user.velocity.x = dir_x * tap_dash_speed
	user.velocity.y = 0
	await get_tree().create_timer(tap_duration).timeout
	
	# Turn off particle trail
	if particle_trail:
		particle_trail.emitting = false

	is_dashing = false
	dash_ended.emit()

func _perform_hold_dash(user: Player, dir_x: float) -> void:
	user.velocity.x = dir_x * hold_dash_speed
	
	if camera and camera.camera:
		camera.camera.position_smoothing_speed = 22.0

	while is_dashing and Input.is_action_pressed("dash"):
		var current_dir := _get_dash_direction_x(user)
		if current_dir != 0.0:
			dir_x = current_dir
		
		user.velocity.x = dir_x * hold_dash_speed
		user.movement_component.flip_body(user)
		await get_tree().process_frame
	
	# Reset camera smoothing when hold dash ends
	if camera and camera.camera:
		camera.camera.position_smoothing_speed = 5.0

	if particle_trail:
		particle_trail.emitting = false

	is_dashing = false
	dash_ended.emit()

func _get_dash_direction_x(user: Player) -> float:
	var dir_x := 0.0
	if user.input_component:
		dir_x = user.input_component.stock_horizontal
		if dir_x == 0.0:
			dir_x = user.input_component.input_horizontal
	if dir_x == 0.0:
		dir_x = 1.0 if user.scale.x > 0.0 else -1.0
	return dir_x