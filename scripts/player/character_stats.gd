class_name CharacterStats
extends Resource


enum Ability{NONE, FLASHLIGHT, THROW_PLUSH}

@export var id: StringName = &"osama"
@export var name_key: = "CHAR_OSAMA_NAME"
@export var desc_key: = "CHAR_OSAMA_DESC"
@export var color: = Color(0.35, 0.75, 0.4)

@export var available: = true
@export var speed_mult: = 1.0

@export var run_speed_override: = 0.0

@export var run_noise_bonus: = 0
@export var auto_soft_landing: = false
@export var interact_time_mult: = 1.0
@export var ability: Ability = Ability.NONE
