extends Node

@onready var black: ColorRect = $CanvasLayer/ColorRect

func switch_to(path : String):
	SignalBus.stopMusic.emit()
	if path == "res://menu/main_menu.tscn":
		SignalBus.resetMusic.emit()
	var t = create_tween()
	t.tween_property(black,"modulate:a",1,0.5)
	await t.finished
	t.kill()
	if path == "exit":
		get_tree().quit(0)
	else:
		get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	t = create_tween()
	t.tween_property(black,"modulate:a",0,0.5)
	SignalBus.resumeMusic.emit()

func next_level():
	Gamestate.current_level += 1
	if Gamestate.current_level > len(Gamestate.levels):
		switch_to("res://menu/completion_screen.tscn")
		return
	var level_path = Gamestate.levels[Gamestate.current_level]
	switch_to(level_path)
