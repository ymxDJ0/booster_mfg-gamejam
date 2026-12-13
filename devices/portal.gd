extends Area2D

enum elements{
	FIRE, #0
	ICE, #1
	EARTH, #2
	AIR, #3
	ELEC, #4
	ENER, #5
	BASE #6
}
@export var type : elements = elements.BASE
@onready var sfx = $AudioStreamPlayer2D

func _ready() -> void:
	material.set_shader_parameter("variant",type)

func _on_area_entered(_area: Area2D) -> void:
	sfx.pitch_scale = randf_range(0.9,1.1)
	sfx.play()
	Gamestate.jumptype = int(type) as Gamestate.elements
