extends CharacterBody2D


enum EnemyState { Patrolling, Chasing, Searching }

const BULLET = preload("uid://bl3aa5twetsum")

@onready var debug_label: Label = $DebugLabel
@onready var nav_agent: NavigationAgent2D = $NavAgent
@onready var player_detect: RayCast2D = $PlayerDetect
@onready var gasp_sound: AudioStreamPlayer2D = $GaspSound
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var warning: Sprite2D = $Warning
@onready var bullet_timer: Timer = $BulletTimer
@onready var laser_sound: AudioStreamPlayer2D = $LaserSound

const SPEED: Dictionary[EnemyState, float] = {
	EnemyState.Patrolling: 60.0,
	EnemyState.Chasing: 80.0,
	EnemyState.Searching: 100.0
}

const FOV: Dictionary[EnemyState, float] = {
	EnemyState.Patrolling: 60.0,
	EnemyState.Chasing: 100.0,
	EnemyState.Searching: 140.0
}

@export var patrol_points: NodePath

var _waypoints: Array[Vector2] = []
var _current_wp: int = 0
var _state: EnemyState = EnemyState.Patrolling
var _player_ref: Player


func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("move"):
		nav_agent.target_position = get_global_mouse_position()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_player_ref = get_tree().get_first_node_in_group(Player.GROUP_NAME)
	if !_player_ref: queue_free()
	create_wp()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	detect_player()
	process_behaviour()
	update_movement()
	update_raycast()
	set_label()

func shoot() -> void:
	if _state != EnemyState.Chasing: return
	var b = BULLET.instantiate()
	b.global_position = global_position
	get_tree().current_scene.call_deferred("add_child", b)
	laser_sound.play()

func can_see_player() -> bool:
	return abs(get_fov_angle()) < FOV[_state] and player_is_visible()

func get_fov_angle() -> float:
	var dtp: Vector2 = global_position.direction_to(_player_ref.global_position)
	var atp: float = transform.x.angle_to(dtp)
	return rad_to_deg(atp)

func player_is_visible() -> bool:
	return player_detect.get_collider() is Player

func update_raycast() -> void:
	player_detect.look_at(_player_ref.global_position)

func create_wp() -> void:
	for c in get_node(patrol_points).get_children():
		_waypoints.append(c.global_position)

func navigate_wp() -> void:
	if _waypoints.is_empty(): return
	nav_agent.target_position = _waypoints[_current_wp]
	_current_wp = (_current_wp + 1) % _waypoints.size()
	#if _current_wp >= _waypoints.size()-1:
		#_current_wp = 0
	#else:
		#_current_wp += 1

func update_movement() -> void:
	if nav_agent.is_navigation_finished(): return
	var npp: Vector2 = nav_agent.get_next_path_position()
	rotation = global_position.direction_to(npp).angle()
	#nav_agent.velocity = transform.x * SPEED
	velocity = transform.x * SPEED[_state]
	move_and_slide()

func process_patrolling() -> void:
	if nav_agent.is_navigation_finished(): 
		navigate_wp()

func process_chasing() -> void:
	nav_agent.target_position = _player_ref.global_position

func process_searching() -> void:
	if nav_agent.is_navigation_finished():
		set_state(EnemyState.Patrolling)

func process_behaviour() -> void:
	match _state:
		EnemyState.Patrolling:
			process_patrolling()
		EnemyState.Chasing:
			process_chasing()
		EnemyState.Searching:
			process_searching()

func set_state(new_state: EnemyState) -> void:
	if new_state == _state: return
	if _state == EnemyState.Searching:
		warning.hide()
	if new_state == EnemyState.Searching:
		warning.show()
	elif new_state == EnemyState.Chasing:
		gasp_sound.play()
		animation_player.play("alert")
		bullet_timer.start()
	elif new_state == EnemyState.Patrolling:
		animation_player.play("RESET")
	_state = new_state

func detect_player() -> void:
	if can_see_player():
		set_state(EnemyState.Chasing)
	elif _state == EnemyState.Chasing:
		set_state(EnemyState.Searching)

func set_label() -> void:
	var s: String = "FINISH:%s\n" % nav_agent.is_navigation_finished()
	s += "VIS:%s\n" % player_is_visible()
	s += "FOV:%.0f\n" % get_fov_angle()
	s += "CANSEE:%s\n" % can_see_player()
	s += "STATE:%s" % EnemyState.keys()[_state]
	debug_label.text = s
	debug_label.rotation = -rotation


#func _on_nav_agent_velocity_computed(safe_velocity: Vector2) -> void:
	#velocity = safe_velocity
	#move_and_slide()


func _on_bullet_timer_timeout() -> void:
	shoot()
	bullet_timer.start()


func _on_hit_box_body_entered(body: Node2D) -> void:
	if body is Player:
		SignalHub.emit_on_player_died()
