extends Node



const DIR: = "res://assets/audio/sfx/"

const GAIN: = {
	&"step_wood": -6.0, &"step_soft": -18.0, &"creak": 0.0, &"land": -8.0, &"land_soft": -12.0, 
	&"toy": -4.0, &"tv_static": -6.0, &"bark": -3.0, &"snore": 8.0, &"stir": 0.0, &"disturbed": 0.0, 
	&"wake": 2.0, &"game_over": -4.0, &"keys": -6.0, &"candy": -8.0, &"checkpoint": -8.0, 
	&"win": -4.0, &"click": -10.0, &"chime": -8.0, &"door": -6.0, 
}
const VARIANTS: = {&"step_wood": 3, &"step_soft": 2, &"creak": 3}
const POOL: = 10
const MUSIC_DIR: = "res://assets/audio/music/"


const MUSIC: = {
	&"portada": -9.0, &"sigilo_dormitorio": -14.0, &"coche": -8.0, &"vuelta": -9.0, &"devolver": -16.0, 
}

const MUSIC_LOOP_FROM: = {&"coche": 4.5}
const VOICES_DIR: = "res://assets/audio/voices/"

const BUSES: Array[StringName] = [&"Music", &"Sfx", &"Voices"]

const OOPS_EVERY: = 6.0
const DREAM_EVERY: = 20.0

var _streams: = {}
var _players: Array[AudioStreamPlayer] = []
var _next: = 0
var _music: AudioStreamPlayer
var _track: = &""

var _dad_voice: AudioStreamPlayer
var _kid_voice: AudioStreamPlayer
var _oops_at: = - OOPS_EVERY
var _dream_at: = 0.0


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in BUSES:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		_apply_volume(bus, volume(bus))
	for sound: StringName in GAIN:
		var list: Array[AudioStream] = []
		var count: int = VARIANTS.get(sound, 0)
		if count == 0:
			list.append(load("%s%s.ogg" % [DIR, sound]))
		for i in count:
			list.append(load("%s%s_%d.ogg" % [DIR, sound, i + 1]))
		_streams[sound] = list
	for i in POOL:
		var player: = AudioStreamPlayer.new()
		player.bus = &"Sfx"
		add_child(player)
		_players.append(player)

	_dad_voice = AudioStreamPlayer.new()
	_dad_voice.bus = &"Voices"
	add_child(_dad_voice)
	_kid_voice = AudioStreamPlayer.new()
	_kid_voice.bus = &"Voices"
	add_child(_kid_voice)
	_connect_voices()


	EventBus.level_started.connect(_play_level_music)
	EventBus.player_respawned.connect(_play_level_music)
	EventBus.father_woke.connect(stop_music.bind(0.15))
	EventBus.level_finished.connect( func(_r: Dictionary) -> void : stop_music(1.0))

	EventBus.father_disturbed.connect( func(amount: float, _p: Vector2) -> void :
		if amount >= 0.3:
			play(&"disturbed"))
	EventBus.father_stir_changed.connect( func(phase: int) -> void :
		if phase == 2:
			play(&"stir"))
	EventBus.father_woke.connect( func() -> void : play(&"wake"))
	EventBus.player_caught.connect( func() -> void : play(&"stir", -4.0))
	EventBus.game_over.connect( func() -> void : play(&"game_over"))
	EventBus.level_finished.connect( func(_r: Dictionary) -> void : play(&"door");play(&"win"))
	EventBus.checkpoint_reached.connect( func(_p: Vector2) -> void : play(&"checkpoint"))
	EventBus.father_soothed.connect( func() -> void : play(&"checkpoint", -4.0))
	EventBus.keys_state_changed.connect( func(state: int) -> void :
		if GameManager.level_time > 0.1 and state != GameManager.KeysState.IN_PANTS:
			play(&"keys"))



func volume(bus: StringName) -> float:
	return clampf(float(SaveManager.get_value("settings", _volume_key(bus), 1.0)), 0.0, 1.0)


func set_volume(bus: StringName, value: float) -> void :
	value = clampf(value, 0.0, 1.0)
	SaveManager.set_value("settings", _volume_key(bus), value)
	_apply_volume(bus, value)


func _volume_key(bus: StringName) -> String:
	return "volume_" + String(bus).to_lower()



func _apply_volume(bus: StringName, value: float) -> void :
	var index: = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, value <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value * value, 0.0001)))



func _connect_voices() -> void :
	EventBus.level_started.connect( func() -> void :
		_dream_at = _now()
		_oops_at = - OOPS_EVERY
		_dad_voice.stop()
		say_kid(&"start", -10.0))
	EventBus.father_disturbed.connect( func(amount: float, _p: Vector2) -> void :
		if amount >= 0.3 and _now() - _oops_at >= OOPS_EVERY:
			_oops_at = _now()
			say_kid(&"oops", -6.0))
	EventBus.father_stir_changed.connect( func(phase: int) -> void :
		if phase == 2 and randf() < 0.5:
			say_dad([&"stir_1", &"stir_2"].pick_random(), -7.0))
	EventBus.father_soothed.connect( func() -> void : say_dad(&"sheep", -7.0))
	EventBus.father_woke.connect( func() -> void :
		_kid_voice.stop()
		say_dad(&"wake", 0.0, true))
	EventBus.player_caught.connect( func() -> void : say_dad(&"scold", 1.0, true))
	EventBus.game_over.connect( func() -> void : say_kid(&"caught", -3.0))
	EventBus.player_respawned.connect(stop_voices)
	EventBus.keys_state_changed.connect( func(state: int) -> void :
		if GameManager.level_time <= 0.1 or not GameManager.level_running:
			return
		if GameManager.goal == GameManager.Goal.GET_KEYS and state == GameManager.KeysState.IN_INVENTORY:
			say_kid(&"keys", -6.0)
		elif state == GameManager.KeysState.RETURNED:
			say_kid(&"returned", -6.0))
	EventBus.level_finished.connect( func(_r: Dictionary) -> void :
		_dad_voice.stop()
		if GameManager.goal == GameManager.Goal.RETURN_KEYS:
			say_kid(&"win", -3.0))



func say_dad(line: StringName, volume_db: float = 0.0, force: bool = false) -> void :
	if force or not _dad_voice.playing:
		_say(_dad_voice, &"dad", line, volume_db)



func snore() -> void :
	if _now() - _dream_at >= DREAM_EVERY and randf() < 0.4:
		_dream_at = _now()
		say_dad([&"dream_1", &"dream_2"].pick_random(), -8.0)
	else:
		play(&"snore", 0.0, 0.1)



func say_kid(line: StringName, volume_db: float = 0.0) -> void :
	_say(_kid_voice, GameManager.character.id, line, volume_db)


func stop_voices() -> void :
	_dad_voice.stop()
	_kid_voice.stop()


func voice_path(locale: String, who: StringName, line: StringName) -> String:
	return "%s%s/%s_%s.ogg" % [VOICES_DIR, locale, who, line]


func _say(player: AudioStreamPlayer, who: StringName, line: StringName, volume_db: float) -> void :
	player.stream = load(voice_path(Loc.current, who, line))
	player.volume_db = volume_db
	player.play()


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _play_level_music() -> void :
	play_music(&"devolver" if GameManager.goal == GameManager.Goal.RETURN_KEYS else &"sigilo_dormitorio")



func play_music(track: StringName) -> void :
	if _track == track:
		return
	stop_music(0.4)
	var stream: = load("%s%s.ogg" % [MUSIC_DIR, track]) as AudioStreamOggVorbis
	stream.loop = true
	stream.loop_offset = MUSIC_LOOP_FROM.get(track, 0.0)
	_track = track
	_music = AudioStreamPlayer.new()
	_music.stream = stream
	_music.bus = &"Music"
	_music.volume_db = MUSIC[track]
	add_child(_music)
	_music.play()



func current_music() -> StringName:
	return _track


func is_music_playing() -> bool:
	return _music != null and _music.playing


func stop_music(fade: float = 0.5) -> void :
	if _music == null:
		return
	var old: = _music
	_music = null
	_track = &""
	var tween: = create_tween()
	tween.tween_property(old, ^"volume_db", -60.0, fade)
	tween.tween_callback(old.queue_free)


func play(sound: StringName, volume_db: float = 0.0, pitch_variation: float = 0.06) -> void :
	var list: Array = _streams.get(sound, [])
	if list.is_empty():
		push_warning("Sonido desconocido: %s" % sound)
		return
	var player: = _players[_next]
	_next = (_next + 1) % POOL
	player.stream = list.pick_random()
	player.volume_db = float(GAIN[sound]) + volume_db
	player.pitch_scale = 1.0 + randf_range( - pitch_variation, pitch_variation)
	player.play()



func play_step(surface: int, level: int, landing: bool = false) -> void :
	if level <= NoiseRules.Level.NONE:
		return
	var volume: = (level - NoiseRules.Level.LOUD) * 5.0
	if surface == NoiseRules.Surface.NOISY:
		play(&"creak", volume)
	elif landing:
		play(&"land_soft" if surface == NoiseRules.Surface.SOFT else &"land", volume)
	else:
		play(&"step_soft" if surface == NoiseRules.Surface.SOFT else &"step_wood", volume)
