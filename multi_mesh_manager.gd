class_name MultiMeshManager extends MultiMeshInstance2D


var retired_ids: Array[int] = []
var screen_size = Vector2(1920,1080)
var aabb: AABB = AABB(Vector3.ZERO, Vector3(screen_size.x, screen_size.y,0))
@onready var cam: Camera2D = $"../Camera2D"
@export var leaf_size := 32.0

func _ready() -> void:
	multimesh.instance_count = 40000
	multimesh.visible_instance_count = 0
	multimesh.mesh.set("size",Vector2(leaf_size,leaf_size))

func register_instance(_node: Node2D) -> int:
	if not retired_ids.is_empty():
		var id: int = retired_ids.pop_front()
		multimesh.set_instance_color(id, Color.WHITE)
		return id
	var id: int = multimesh.visible_instance_count
	multimesh.visible_instance_count += 1
	multimesh.set_instance_color(id, Color.WHITE)
	return id

func remove_instance(node: Node2D) -> void:
	retired_ids.append(node.instance_id)
	#make the instance invisible and move it far away
	multimesh.set_instance_color(node.instance_id, Color.TRANSPARENT)
	multimesh.set_instance_transform_2d(node.instance_id, Transform2D(.8, Vector2(1.3,1.4), .54, Vector2(2000000, 2000000)))


func _physics_process(_delta: float) -> void:
	aabb.position = Vector3(cam.position.x, cam.position.y, 0) -  Vector3(screen_size.x, screen_size.y, 0)/2.
	multimesh.custom_aabb = aabb
