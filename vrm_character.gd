extends Node3D
## Displays an editor-imported VRM. Body motion targets the normalized skeleton;
## the model's own animation player retains its expression tracks.

const ImportedAvatar = preload("res://addons/vrm/vrm_toplevel.gd")
const AvatarMetadata = preload("res://addons/vrm/vrm_meta.gd")

@export var avatar_scene: PackedScene
@export var motions: AnimationLibrary
@export var initial_motion: StringName = &"idle"

var avatar: ImportedAvatar
var metadata: AvatarMetadata
var skeleton: Skeleton3D
var expressions: AnimationPlayer

@onready var body: AnimationPlayer = %BodyMotion


func _ready() -> void:
	if avatar_scene == null or motions == null:
		push_error("VRM character requires an imported avatar scene and a motion library.")
		return
	var instance: Node = avatar_scene.instantiate()
	if not instance is ImportedAvatar:
		instance.free()
		push_error("Expected a scene imported by godot-vrm: %s" % avatar_scene.resource_path)
		return
	avatar = instance as ImportedAvatar
	add_child(avatar)
	metadata = avatar.vrm_meta
	skeleton = avatar.get_node("%GeneralSkeleton")
	expressions = avatar.get_node("AnimationPlayer")
	body.root_node = body.get_path_to(skeleton)
	var result: Error = body.add_animation_library(&"", motions)
	if result != OK:
		push_error("Could not bind VRM motions: %s" % error_string(result))
		return
	if not initial_motion.is_empty():
		play_motion(initial_motion)


## Plays a named body clip. Blend time is in seconds.
func play_motion(motion: StringName, blend_seconds: float = 0.15) -> Error:
	if not body.has_animation(motion):
		push_error("Unknown VRM body motion: %s" % motion)
		return ERR_DOES_NOT_EXIST
	body.play(motion, blend_seconds)
	return OK
