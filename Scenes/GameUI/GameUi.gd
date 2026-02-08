extends Control

const EXIT = preload("uid://bll0k0gshfrry")

@onready var score_label: Label = $MarginContainer/ScoreLabel
@onready var time_label: Label = $MarginContainer/TimeLabel
@onready var exit_label: Label = $MarginContainer/ExitLabel
@onready var game_over_label: Label = $ColorRect/GameOverLabel
@onready var color_rect: ColorRect = $ColorRect

var _time: float = 0.0
var _pickups_count: int = 0
var _collected: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().paused = false
	SignalHub.on_player_died.connect(on_player_died)
	SignalHub.on_exit.connect(on_exit)
	SignalHub.on_pickup_collected.connect(on_pickup_collected)
	_pickups_count = get_tree().get_nodes_in_group(PickUp.GROUP_NAME).size()
	update_score()

func _process(delta: float) -> void:
	_time += delta
	time_label.text = "%.1fs" % _time

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("test") == true:
		GameManager.load_main_scene()


func update_score() -> void:
	score_label.text = "%s / %s" % [_collected, _pickups_count]

func on_pickup_collected() -> void:
	_collected += 1
	update_score()
	if _pickups_count <= _collected:
		SignalHub.emit_on_show_exit()
		exit_label.show()

func stop_game() -> void:
	get_tree().paused = true
	color_rect.show()
	set_process(false)


func on_player_died() -> void:
	game_over_label.text = "GAME OVER"
	stop_game()

func on_exit() -> void:
	game_over_label.text = "YOU WIN! You took %.1f seconds" % _time
	stop_game()
