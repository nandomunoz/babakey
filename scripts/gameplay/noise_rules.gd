class_name NoiseRules
extends RefCounted


enum Level{NONE, LOW, MEDIUM, LOUD}
enum Surface{SOFT, NORMAL, NOISY}
enum Gait{TIPTOE, WALK, RUN}



const FALL_LOW_TILES: = 4.0
const FALL_HIGH_TILES: = 7.0

const _STEP: = [
	[Level.NONE, Level.NONE, Level.LOW], 
	[Level.NONE, Level.LOW, Level.MEDIUM], 
	[Level.LOW, Level.MEDIUM, Level.LOUD], 
]
const _LANDING: = [
	[Level.NONE, Level.LOW, Level.MEDIUM], 
	[Level.NONE, Level.MEDIUM, Level.LOUD], 
	[Level.LOW, Level.LOUD, Level.LOUD], 
]


static func step_level(gait: Gait, surface: Surface, bonus: int = 0) -> Level:
	var base: int = _STEP[gait][surface]


	if base > Level.NONE and base < Level.MEDIUM:
		base = mini(base + bonus, Level.MEDIUM)
	return clampi(base, Level.NONE, Level.LOUD) as Level


static func landing_level(fall_tiles: float, surface: Surface, soft: bool) -> Level:
	var row: = 0
	if fall_tiles > FALL_HIGH_TILES:
		row = 2
	elif fall_tiles > FALL_LOW_TILES:
		row = 1
	var level: int = _LANDING[row][surface]
	if soft:
		level -= 1
	return clampi(level, Level.NONE, Level.LOUD) as Level
