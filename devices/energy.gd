extends Area2D

@onready var sfx: CAudioPlayer = $CAudioPlayer
@onready var hitbox: CollisionShape2D = $CollisionShape2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	spawn()
	SignalBus.respawnPress.connect(spawn)

func spawn():
	anim.visible = true
	anim.modulate = Color.WHITE
	anim.play("default")
	hitbox.set_deferred("disabled",false)
func despawn():
	hitbox.set_deferred("disabled",true)
	anim.stop()
	var t = create_tween()
	t.tween_property(anim,"modulate",Color(1,1,1,0),0.1)
	await t.finished
	anim.visible = false
	

func collect() -> void:
	sfx.pitch_scale = randf_range(0.9,1.2)
	sfx.play()
	Gamestate.restoreJumps()
	despawn()

func _on_area_entered(area: Area2D) -> void:
	collect()
