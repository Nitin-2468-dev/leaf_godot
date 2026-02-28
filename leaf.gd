extends Node2D

@onready var multi_mesh_manager: MultiMeshManager = $"../MultiMeshInstance2D"
# @onready var hat_multi_mesh_manager: MultiMeshManager = $"../HatMultiMeshInstance2D"
#@onready var shadow_multi_mesh_manager: MultiMeshManager = $"../ShadowMultiMeshInstance2D"


var instance_id: int = -1
# var hat_instance_id: int = -1
var shadow_instance_id: int = -1 

func _ready() -> void:
	instance_id = multi_mesh_manager.register_instance(self)
	#hat_instance_id = hat_multi_mesh_manager.register_instance(self)
	#shadow_instance_id = shadow_multi_mesh_manager.register_instance(self)
	global_position = Vector2(randf_range(-900,900), randf_range(-500,500))
	multi_mesh_manager.multimesh.set_instance_transform_2d(instance_id, global_transform)
	#hat_multi_mesh_manager.multimesh.set_instance_transform_2d(instance_id, Transform2D(0, global_position + Vector2(0, -8)))
	#shadow_multi_mesh_manager.multimesh.set_instance_transform_2d(instance_id, Transform2D(0, global_position + Vector2(0, 5)))
