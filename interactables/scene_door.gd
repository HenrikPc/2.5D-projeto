class_name SceneDoor
extends Area3D

## Scene to enter when the player pushes through the threshold in its local -Z direction.
@export_file("*.tscn") var destination_scene: String = ""
## Scene-unique Marker3D name in the destination, without %. Place it on the walkable side as a child of the receiving door.
@export var destination_arrival: StringName = &""

@onready var _transition: SceneFadeLayer = get_node("/root/SceneTransition")
var _waiting_for_release: bool = false


func _physics_process(_delta: float) -> void:
	var movement: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var inward: Vector3 = -global_basis.z
	# Test intended movement, not velocity: the solid wall may already have stopped the player.
	if movement.dot(Vector2(inward.x, inward.z).normalized()) <= 0.5:
		_waiting_for_release = false
		return
	if _waiting_for_release or _transition.is_transitioning or destination_scene.is_empty():
		return
	for body: Node3D in get_overlapping_bodies():
		if body is MapPlayer:
			_waiting_for_release = true
			_transition.travel_to.call_deferred(destination_scene, destination_arrival)
			return
