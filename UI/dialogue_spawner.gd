extends Area2D

@onready var hitbox = $CollisionShape2D
@export var dialoguePath : String = "res://dialogue/fallback.json"
const dialogueScene = preload("res://UI/dialogue_panel.tscn")

func _on_area_entered(_area: Area2D) -> void:
	hitbox.set_deferred("disabled",true)
	var x = dialogueScene.instantiate()
	x.set_deferred("dialPath",dialoguePath)
	add_sibling(x)
	queue_free()
