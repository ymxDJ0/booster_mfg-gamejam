extends Node

var musicVol : int = 0:
	set(v):
		musicVol = v
		SignalBus.updateSettings.emit()
var sfxVol : int = 0:
	set(v):
		sfxVol = v
		SignalBus.updateSettings.emit()

var attempts = {}
