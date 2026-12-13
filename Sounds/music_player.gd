extends CAudioPlayer

var timestamp : float = 0.0

func _ready() -> void:
	super()
	SignalBus.resetMusic.connect(func():
		timestamp = 0.0)
	SignalBus.stopMusic.connect(func():
		timestamp = get_playback_position()
		stop())
	SignalBus.resumeMusic.connect(func():
		play(timestamp))
