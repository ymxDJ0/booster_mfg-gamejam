extends Control

# 0 for main
# 1 for credits
# 2 for settings
# 3 for levels
var active_page = 0
@onready var pages = [
	$mainPage,
	$CreditsPage,
	$SettingsPage,
	$LevelSelect
]
@onready var fade_in: ColorRect = $fadeIn
@onready var music_slider: HSlider = $SettingsPage/MarginContainer/options/volumeSliders/music/HSlider
@onready var sfx_slider: HSlider = $SettingsPage/MarginContainer/options/volumeSliders/sfx/HSlider2

@onready var level_container: GridContainer = $LevelSelect/MarginContainer/options/levelContainer

func _ready() -> void:
	for i in pages:
		i.hide()
	pages[active_page].call("show")
	var t = create_tween()
	t.tween_property(fade_in,"modulate:a",0,0.2)
	await t.finished
	t.kill()
	fade_in.queue_free()

func loadLevels():
	for i in Gamestate.levels:
		var x = Button.new()
		var index = Gamestate.levels.find(i)
		x.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		x.text = " Level " + str(index) + " "
		x.add_theme_font_size_override("font_size",24)
		x.name = str(index)
		x.pressed.connect(func():
			Gamestate.current_level = index
			SceneManager.switch_to(Gamestate.levels[index]))
		level_container.add_child(x)

func switch_page(n: int):
	var current = pages[active_page]
	var target = pages[n]
	var t = create_tween()
	t.parallel().tween_property(current,"modulate:a",0,0.25)
	t.parallel().tween_property(current,"position:x",1080,0.25)
	await t.finished
	current.set("visible",false)
	t.kill()
	target.set("visible",true)
	t = create_tween()
	t.parallel().tween_property(target,"modulate:a",1,0.25)
	t.parallel().tween_property(target,"position:x",0,0.25)
	await t.finished
	t.kill()
	active_page = n

func _on_credits_pressed() -> void:
	switch_page(1)
func _on_settings_pressed() -> void:
	switch_page(2)
func _on_play_pressed() -> void:
	loadLevels()
	switch_page(3)
func back_to_main() -> void: # will be linked with all "back" buttons
	switch_page(0)

func _on_exit_button_pressed() -> void:
	SceneManager.switch_to("exit")

func _on_music_volume_changed() -> void:
	Save.musicVol = music_slider.value
func _on_sfx_volume_changed() -> void:
	Save.sfxVol = sfx_slider.value
