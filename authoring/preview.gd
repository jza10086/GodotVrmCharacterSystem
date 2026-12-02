extends Node3D

## Alternates the shared motion clips on both preview models.
const VrmCharacter = preload("res://games/assets/TGP_vrm_character_system/vrm_character.gd")

@onready var twist_sample: VrmCharacter = %TwistSample
@onready var seed_san: VrmCharacter = %SeedSan
var next_motion: StringName = &"turn"


func _on_timer_timeout() -> void:
	twist_sample.play_motion(next_motion)
	seed_san.play_motion(next_motion)
	next_motion = &"idle" if next_motion == &"turn" else &"turn"
