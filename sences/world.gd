extends Node2D

@onready var score_label: Label = %ScoreLabel
@onready var win: Label = %WIN

@onready var multi_mesh_manager: MultiMeshManager = $LeafMultiMeshInstance2D
@export var leaf_count: int = 10000
@export var click_radius: float = 32.0
@export var blower_radius := 100
@export var blower_Force := 500

# 1. The new Score Variable!
var score: int = 0

# 2. Boundary limits for when a leaf "exits the view"
# Since your leaves spawn between -900/900 and -500/500, anything past 1000 or 600 is off-screen.
var limit_x: float = 1000.0
var limit_y: float = 600.0

var leaf_positions: Array[Vector2] = []

func _ready() -> void:
	multi_mesh_manager.multimesh.instance_count = leaf_count
	multi_mesh_manager.multimesh.visible_instance_count = leaf_count
	
	for i in leaf_count:
		var pos: Vector2 = Vector2(randf_range(-900,900), randf_range(-500,500))
		leaf_positions.append(pos)
		multi_mesh_manager.multimesh.set_instance_transform_2d(i, Transform2D(0, pos))
		multi_mesh_manager.multimesh.set_instance_color(i, Color.WHITE)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var mouse_pos = multi_mesh_manager.get_local_mouse_position()
			_try_collect_leaf(mouse_pos)

func _try_collect_leaf(click_pos: Vector2) -> void:
	for i in range(leaf_positions.size() -1 , -1 , -1):
		var leaf_pos = leaf_positions[i]
		
		# Skip if already collected
		if leaf_pos.x == -999999:
			continue
		
		# SCORE BY CLICKING
		if click_pos.distance_to(leaf_pos) < click_radius:
			multi_mesh_manager.multimesh.set_instance_transform_2d(i, Transform2D(0, Vector2(-999999, -999999)))
			leaf_positions[i] = Vector2(-999999, -999999)
			
			# Add to score!
			score += 1
			update_score_display()
			print("Leaf clicked! Score: ", score)
			
			break

func update_score_display() -> void:
	if score > 9990:
		win.visible = true
		
	score_label.text = "Leafs : " + str(score)


func _physics_process(delta: float) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		var mouse_pos := multi_mesh_manager.get_local_mouse_position()
		
		for i in range(leaf_positions.size() -1 , -1 , -1):
			var leaf_pos = leaf_positions[i]
			
			if leaf_pos.x == -999999:
				continue
			
			var distance = mouse_pos.distance_to(leaf_pos)
			
			if distance < blower_radius:
				var push_dir = mouse_pos.direction_to(leaf_pos)
				var push_str = 1.0 - (distance / blower_radius)
				
				var movement = push_str * push_dir * blower_Force * delta
				leaf_positions[i] += movement
				
				var new_pos = leaf_positions[i]
				
				# SCORE BY BLOWING OFF SCREEN
				# If the leaf gets pushed past our limits, it counts as collected!
				if new_pos.x < -limit_x or new_pos.x > limit_x or new_pos.y < -limit_y or new_pos.y > limit_y:
					multi_mesh_manager.multimesh.set_instance_transform_2d(i, Transform2D(0, Vector2(-999999, -999999)))
					leaf_positions[i] = Vector2(-999999, -999999)
					
					# Add to score!
					score += 1
					update_score_display()
					print("Leaf blown out of bounds! Score: ", score)
					
				else:
					# Otherwise, just update its visual position normally
					var newTransform = Transform2D(0, new_pos)
					multi_mesh_manager.multimesh.set_instance_transform_2d(i, newTransform)
