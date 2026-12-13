extends Area2D

@onready var sfx: CAudioPlayer = $CAudioPlayer
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@export var clockwise : bool = true

func _ready() -> void:
	if clockwise:
		anim.play("clockwise")
	else:
		anim.play("anticlockwise")

func _on_area_entered(area: Area2D) -> void:
	var player : CharacterBody2D = area.get_parent()
	var current = player.velocity
	player.set_deferred("velocity",current.rotated(-PI/2 if clockwise else PI/2) * 2)
	player.call_deferred("move_and_slide")
	sfx.pitch_scale = randf_range(0.8,1.2)
	sfx.play()
