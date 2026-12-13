class_name Level
extends Node2D

@export var spawnpoint : Marker2D
@export var attemptCount : int = 0:
	set(v):
		attemptCount = v
		Save.attempts[ID] = v
@onready var ID = self.name 

func _ready() -> void:
	SignalBus.spawnPlayer.emit(spawnpoint.global_position)
	SignalBus.connect("respawnPress",respawn)
	SignalBus.connect("death",func(): attemptCount+=1)
	if ID in Save.attempts:
		attemptCount = Save.attempts[ID]
	else:
		Save.attempts[ID] = 0

func respawn():
	SignalBus.spawnPlayer.emit(spawnpoint.global_position)
