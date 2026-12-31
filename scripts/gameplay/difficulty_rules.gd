class_name DifficultyRules
extends RefCounted






const NAMES: Array[String] = ["DIFFICULTY_EASY", "DIFFICULTY_NORMAL", "DIFFICULTY_HARD"]
const TABLE: = {

	&"hearts": [5, 3, 2], 

	&"stir_scale": [1.5, 1.0, 0.7], 
	&"stir_length": [2.5, 2.5, 3.5], 

	&"look_time": [0.0, 1.5, 2.5], 
	&"look_width": [24.0, 24.0, 36.0], 

	&"recover_delay": [2.0, 3.0, 3.0], 
	&"recover_rate": [0.2, 0.12, 0.0], 

	&"snore_every": [1.0, 1.0, 1.4], 
	&"snore_length": [1.45, 1.0, 0.65], 

	&"checkpoints": [true, true, false], 

	&"alarm_scale": [0.0, 1.0, 0.77], 

	&"hints": [2, 1, 0], 

	&"dog_hearing": [0.7, 1.0, 1.4], 
	&"jingle": [0.7, 1.0, 1.3], 

	&"trip_time": [3.0, 2.0, 1.2], 
}


static func value(key: StringName) -> Variant:
	return TABLE[key][GameManager.difficulty]


static func number(key: StringName) -> float:
	return float(TABLE[key][GameManager.difficulty])
