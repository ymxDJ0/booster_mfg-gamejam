extends CanvasLayer

#mirrors the jumptype enum in playerscript.gd
var elements = [ 
	"res://assets/jump_0.png",
	"res://assets/jump_1.png",
	"res://assets/jump_2.png",
	"res://assets/jump_3.png",
	"res://assets/jump_4.png",
	"res://assets/jump_5.png",
	"res://assets/jump_6.png"
]
@export var jumpCounter : RichTextLabel
@onready var respawnPopup = $respawn
@onready var respawnLabel: RichTextLabel = $respawn/VBoxContainer/RichTextLabel
@onready var winPopup = $win
@onready var winLabel: RichTextLabel = $win/VBoxContainer/RichTextLabel

func _ready() -> void:
	SignalBus.jumpupdate.connect(updateJumpCount)
	SignalBus.death.connect(deathpopup)
	SignalBus.levelwin.connect(win)
	respawnPopup.hide()
	winPopup.hide()
	updateJumpCount()
	jumpCounter.show()

func updateJumpCount():
	jumpCounter.text = "[img width=64]"+elements[Gamestate.jumptype]+"[/img] Jumps : " + str(Gamestate.jumps)

func deathpopup() -> void:
	respawnLabel.text = "Current Attempts: " + str(Save.attempts[get_parent().name]) + "\n[wave]Try again?[/wave]"
	respawnPopup.visible = true
	jumpCounter.visible = false
func win():
	winLabel.text = "[wave]Level Complete![/wave]\nAttempts: " + str(Save.attempts[get_parent().name])
	winPopup.modulate = Color(1,1,1,0)
	winPopup.show()
	var t = create_tween()
	t.tween_property(winPopup,"modulate:a",1,0.5)
	t.finished.connect(func(): t.kill())

func _on_respawn_pressed() -> void:
	SignalBus.respawnPress.emit()
	respawnPopup.visible = false
	jumpCounter.visible = true
func _on_menu_pressed() -> void: # works for both menu buttons
	SceneManager.switch_to("res://menu/main_menu.tscn")
func _on_next_pressed() -> void:
	SceneManager.next_level()
	
