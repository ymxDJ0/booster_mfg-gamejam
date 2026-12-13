class_name CAudioPlayer
extends AudioStreamPlayer

enum types{SFX,MUSIC}
@export var type : types = types.SFX

func _ready() -> void:
	SignalBus.updateSettings.connect(update)
	update()

func update() -> void:
	match type:
		types.MUSIC:
			volume_db += Save.musicVol
		types.SFX:
			volume_db += Save.sfxVol
