extends CanvasLayer

@onready var rich_text_label: RichTextLabel = $win/VBoxContainer/RichTextLabel

func _ready() -> void:
	var total = 0
	for n in Save.attempts:
		total += Save.attempts[n]
	rich_text_label.text = "[wave]All Levels Complete![/wave]\nTotal Attempts: " + str(total)
func _on_menu_pressed() -> void:
	SceneManager.switch_to("res://menu/main_menu.tscn")
