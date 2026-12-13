extends CanvasLayer

signal next #local signal for detecting input after a dialogue page

@onready var panel = $MarginContainer/PanelContainer
@onready var headerlabel = $MarginContainer/PanelContainer/VBoxContainer/speaker
@onready var bodylabel = $MarginContainer/PanelContainer/VBoxContainer/body
@onready var bobber = $MarginContainer/PanelContainer/VBoxContainer/bobber
@onready var panelSfx = $panel
@onready var typing: AudioStreamPlayer = $typing
@onready var letter: Timer = $letter

@export var dialPath : String = "res://dialogue/fallback.json"

func _ready() -> void:
	bobber.hide()
	if dialPath:
		await main()
	else:
		print("no dial path on load")
	queue_free()
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("next"):
		next.emit()

func main():
	SignalBus.pausePlayer.emit(true)
	var camt = create_tween()
	camt.tween_property(get_viewport().get_camera_2d(),"zoom",Vector2(2.5,2.5),0.5)
	await camt.finished
	camt.kill()
	await showPanel()
	await parseDialogue(dialPath)
	camt = create_tween()
	hidePanel()
	camt.tween_property(get_viewport().get_camera_2d(),"zoom",Vector2(2,2),0.5)
	await camt.finished
	camt.kill()
	SignalBus.resumePlayer.emit()

func showPanel():
	panelSfx.pitch_scale = randf_range(0.9,1.1)
	panelSfx.play()
	var t = create_tween()
	t.tween_property(panel,"offset_transform_scale:x",1,0.25).from(0)
	await t.finished
	t.kill()
func hidePanel():
	panelSfx.pitch_scale = randf_range(0.9,1.1)
	panelSfx.play()
	var t = create_tween()
	t.tween_property(panel,"offset_transform_scale:x",0,0.25)
	await t.finished
	t.kill()

func parseDialogue(filepath : String):
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(filepath))
	headerlabel.text = parsed["speaker"]
	for i in parsed["body"]:
		await showtext(i)
		bobber.show()
		await next
		bobber.hide()
func showtext(text: String):
	typing.play(randf_range(0,4))
	bodylabel.text = ""
	for i in text:
		bodylabel.text += i
		letter.start()
		await letter.timeout
	typing.stop()
