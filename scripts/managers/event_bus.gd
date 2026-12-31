extends Node


@warning_ignore_start("unused_signal")
signal noise_emitted(pos: Vector2, level: int, radius: float)
signal zzz_changed(current: int, maximum: int)
signal zzz_lost(pos: Vector2)

signal sleep_changed(sleep: float, maximum: int)

signal father_disturbed(amount: float, pos: Vector2)

signal father_stir_changed(phase: int)

signal father_looking(active: bool)

signal father_soothed

signal alarm_progress(progress: float)
signal father_woke

signal player_caught

signal game_over
signal player_respawned
signal checkpoint_reached(pos: Vector2)
signal keys_state_changed(state: int)
signal candies_changed(count: int)
signal level_started
signal level_finished(result: Dictionary)
signal input_mode_changed(mode: int)
signal interact_prompt_changed(shown: bool)

signal hint_changed(key: String)
signal locale_changed(code: String)
@warning_ignore_restore("unused_signal")
