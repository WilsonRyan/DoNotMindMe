extends CharacterBody2D

class_name Player

const SPEED: float = 500
const GROUP_NAME: String = "player"


func _enter_tree() -> void:
	add_to_group(GROUP_NAME)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	velocity = get_input() * SPEED
	if velocity != Vector2.ZERO: rotation = velocity.angle()
	move_and_slide()
	#var input = get_input()
	#rotate_player(input)
	#global_position += input * delta * SPEED
	

func rotate_player(dir: Vector2) -> void:
	if dir == Vector2(0,0):
		return
	else:
		rotation = dir.angle()

func get_input() -> Vector2:
	return Vector2(Input.get_axis("left","right"), Input.get_axis("up","down")).normalized()
	#var v = Vector2(Input.get_axis("left","right"), Input.get_axis("up","down"))
	#return v.normalized()
