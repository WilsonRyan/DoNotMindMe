extends Area2D

class_name PickUp

const GROUP_NAME: String = "PickUp"

@onready var sound: AudioStreamPlayer2D = $Sound


func _enter_tree() -> void:
	add_to_group(GROUP_NAME)


func count_pickups() -> int:
	return get_tree().get_nodes_in_group("PickUp").size()

func _on_body_entered(_body: Node2D) -> void:
	set_deferred("monitoring", false)
	hide()
	sound.play()
	SignalHub.emit_on_pickup_collected()

func _on_sound_finished() -> void:
	queue_free()
