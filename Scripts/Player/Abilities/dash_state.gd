class_name DashState
extends State
@export var label: Label

var dash_ability: DashAbility

func enter() -> void:
	if label:
		label.text = "ENTERED DASH STATE"
		print("Label said so")
	print(">>> ENTERED DASH STATE")
	if player.ability_manager and player.ability_manager.abilities.has("dash"):
		dash_ability = player.ability_manager.abilities["dash"] as DashAbility

	if player.animation_component:
		player.animation_component.handle_dash_animation()

	var dash_executed := player.ability_manager.trigger_ability("dash")
	if not dash_executed:
		print(">>> Dash execution failed, returning to default state.")
		_return_to_default_state()

func exit() -> void:
	print("<<< EXITED DASH STATE")
	if dash_ability and dash_ability.camera and dash_ability.camera.camera:
		dash_ability.camera.camera.position_smoothing_speed = 5.0

func physics_update(delta: float) -> void:
	var input: InputComponent = player.input_component
	var want_to_jump: bool = input.get_jump_input()
	var jump_released: bool = input.get_jump_input_released()
	var is_dropping: bool = input.get_drop_input()

	player.jump_component.handle_jump(player, want_to_jump and not is_dropping, jump_released)

	if player.knockback_component and player.knockback_component.is_knockback_active():
		state_machine.transition_to(&"KnockbackState")
		return

	player.gravity_component.handle_gravity(player, delta)

	if player.input_component and player.input_component.stock_stop_input():
		state_machine.transition_to(&"StopState")
		return

	if dash_ability and not dash_ability.is_dashing:
		_return_to_default_state()

func post_physics_update(_was_on_floor: bool) -> void:
	if not dash_ability or not dash_ability.is_dashing:
		_return_to_default_state()

func _return_to_default_state() -> void:
	if player.is_on_floor():
		var input := player.input_component
		if input and input.stock_stop_input():
			state_machine.transition_to(&"StopState")
		elif input and input.stock_horizontal != 0.0:
			player.animation_component.handle_land_animation(true)
			state_machine.transition_to(&"RunState")
		else:
			player.animation_component.handle_land_animation(true)
			state_machine.transition_to(&"IdleState")
	else:
		# Always return to AirState (forcing the player to release and re-hold float to glide again)
		player.animation_component.handle_fall_animation(true)
		state_machine.transition_to(&"AirState")