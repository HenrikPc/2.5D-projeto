class_name SceneFadeLayer
extends CanvasLayer

## Total fade time in seconds, split evenly between darkening and revealing.
## Loading time is extra. Set to 0 for an instant transition.
@export_range(0.0, 3.0, 0.05, "or_greater", "suffix:s") var transition_duration: float = 0.5

@onready var curtain: ColorRect = $Curtain
var is_transitioning: bool = true


func _ready() -> void:
	# The autoload is ready before the first playable scene.
	await get_tree().process_frame
	await _fade_to(0.0, transition_duration * 0.5)
	_finish()


## The caller can be freed during the swap; the autoload owns the whole sequence.
func travel_to(destination: String, arrival_name: StringName = &"") -> void:
	if is_transitioning:
		return
	is_transitioning = true
	curtain.show()
	var half_duration: float = transition_duration * 0.5
	await _fade_to(1.0, half_duration)
	var tree: SceneTree = get_tree()
	var result: Error = tree.change_scene_to_file(destination)
	if result == OK:
		await tree.scene_changed
		if arrival_name != &"":
			var scene: Node = tree.current_scene
			var marker: Marker3D = scene.get_node_or_null(NodePath("%" + String(arrival_name))) as Marker3D
			var player: MapPlayer = scene.get_node_or_null("Player") as MapPlayer
			if marker != null and player != null:
				player.arrive_at_door(marker)
			else:
				push_warning("Missing arrival marker or Player in %s: %s. Using scene spawn." % [destination, arrival_name])
	else:
		push_error("Cannot enter %s: %s" % [destination, error_string(result)])
	await _fade_to(0.0, half_duration)
	_finish()


func _fade_to(opacity: float, seconds: float) -> void:
	if seconds <= 0.0:
		curtain.modulate.a = opacity
		return
	var tween: Tween = create_tween().set_ignore_time_scale(true)
	tween.tween_property(curtain, ^"modulate:a", opacity, seconds)
	await tween.finished


func _finish() -> void:
	curtain.hide()
	is_transitioning = false
