class_name MovementParams
extends Resource



@export_group("Velocidades (px/s)")
@export var tiptoe_speed: = 40.0
@export var walk_speed: = 90.0
@export var run_speed: = 140.0
@export var ground_accel: = 900.0
@export var air_accel: = 600.0

@export_group("Salto")
@export var jump_height: = 56.0
@export var time_to_apex: = 0.35
@export var fall_gravity_mult: = 1.5
@export var max_fall_speed: = 360.0
@export var jump_cut: = 0.5
@export var coyote_time: = 0.1
@export var jump_buffer: = 0.1

@export_group("Aterrizaje suave (s)")
@export var soft_land_window: = 0.133
@export var soft_land_window_touch: = 0.2


func gravity_up() -> float:
	return 2.0 * jump_height / (time_to_apex * time_to_apex)


func jump_velocity() -> float:
	return 2.0 * jump_height / time_to_apex
