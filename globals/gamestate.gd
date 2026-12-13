extends Node

enum elements{
	FIRE, #0
	ICE, #1
	EARTH, #2
	AIR, #3
	ELEC, #4
	ENER, #5
	BASE #6
}
var jump_unlocked : bool = true
var max_jumps : int = 2
var jumptype : elements = elements.BASE
var jumps = 2:
	set(v):
		if v < 0:
			jumps = 0
		else:
			jumps = v
		SignalBus.jumpupdate.emit()

func restoreJumps():
	jumps = max_jumps
func rotateType(n : int = 1):
	if (int(jumptype) + n) > 6:
		jumptype = (-1 + n) as elements
	else:
		jumptype = (int(jumptype) + 1) as elements

var current_level = 2
var levels : Array[String] = [
	"res://levels/tutorial.tscn",
	"res://levels/level_1.tscn",
	"res://levels/level_2.tscn",
	"res://levels/level_3.tscn"
]
