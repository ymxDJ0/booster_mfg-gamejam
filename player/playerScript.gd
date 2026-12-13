extends CharacterBody2D

enum states{GROUND,AIR}

#also used in the UI thing and gamestate.gd
enum elements{
	FIRE, #0 stronger dash
	ICE, #1 slow time
	EARTH, #2 no gravity
	AIR, #3 fly up
	ELEC, #4 clone </3
	ENER, #5 bomb
	BASE #6 none
}

@onready var walkSfx = $walkSfx
@onready var animTree : AnimationTree = $AnimationTree
@onready var dashActiveFrames : Timer = $dashActive
@onready var upcamoffset : Node2D = $camOffset/up
@onready var downcamoffset : Node2D = $camOffset/down
var active : bool = true
var jumpPower : int = 675
var cameraskew : bool = false
var downhelddelta : float = 0.0
var uphelddelta : float = 0.0

var pauseWgravity : bool = false # gonna replace with a state machine hopefully
var grounded : bool = true

const HOLDTIME = 0.5
const ACC = 15
const FRIC = 10
const MAXSPEED = 250
var GRAVITY = 980

func _ready() -> void:
	SignalBus.spawnPlayer.connect(spawn)
	SignalBus.levelwin.connect(win)
	SignalBus.pausePlayer.connect(pause)
	SignalBus.resumePlayer.connect(func():
		pauseWgravity = false
		active = true)
	reload_jumps()

func pause(gravity: bool):
	animTree.get("parameters/playback").travel("idle")
	active = false
	if gravity:
		pauseWgravity = true
	else:
		pauseWgravity = false

func reload_jumps():
	Gamestate.jumps = Gamestate.max_jumps

func win():
	await get_tree().process_frame
	active = false
	animTree.get("parameters/playback").travel("idle")

func _physics_process(delta: float) -> void:
	if !active:
		if pauseWgravity:
			velocity.x = lerp(velocity.x,0.0, FRIC * delta)
			velocity.y += GRAVITY * delta
			move_and_slide()
		return
	
	var input_vector : Vector2 = Vector2(
		Input.get_axis("Left","Right"),
		Input.get_axis("Up","Down")
	)
	sync_anim_tree(input_vector)
	
	if is_on_floor():
		reload_jumps()
		if not grounded:
			walkSfx.play()
			grounded = true
		if input_vector.x != 0.0:
			animTree.get("parameters/playback").travel("walk")
		else:
			animTree.get("parameters/playback").travel("idle")
		
		if Input.is_action_pressed("Down"):
			downhelddelta += delta
		elif Input.is_action_pressed("Up"):
			uphelddelta += delta
		if Input.is_action_just_released("Down"):
			if downhelddelta >= HOLDTIME and cameraskew:
				SignalBus.emit_signal("camtarget",self)
				cameraskew = false
			downhelddelta = 0.0
		if Input.is_action_just_released("Up"):
			if uphelddelta >= HOLDTIME and cameraskew:
				SignalBus.emit_signal("camtarget",self)
				cameraskew = false
			uphelddelta = 0.0
		
		if downhelddelta >= HOLDTIME and !cameraskew:
			cameraskew = true
			SignalBus.emit_signal("camtarget",downcamoffset)
		elif uphelddelta >= HOLDTIME and !cameraskew:
			cameraskew = true
			SignalBus.emit_signal("camtarget",upcamoffset)
		
	elif dashActiveFrames.is_stopped():
		animTree.get("parameters/playback").travel("jump")
	var vel_weight : float = delta * (ACC if input_vector.x else FRIC)
	# x movement
	velocity.x = lerp(velocity.x,input_vector.x * MAXSPEED, vel_weight)
	velocity.y += GRAVITY * delta
	
	if Input.is_action_just_pressed("Jump") and Gamestate.jump_unlocked:
		jump(input_vector)
	move_and_slide()

func jump(input : Vector2):
	if is_on_floor():
		animTree.get("parameters/playback").travel("jump")
		velocity.y = -450
	else:
		if Gamestate.jumps <= 0:
			return
		Gamestate.jumps -= 1
		animTree.get("parameters/playback").travel("dash")
		animTree.set("parameters/dash/blend_position",input)
		dashActiveFrames.start()
		$dash.pitch_scale = randf_range(0.9,1.1)
		$dash.play()
		var dash_vector = input.normalized()
		velocity = Vector2(
			dash_vector.x * jumpPower * 2.5,
			dash_vector.y * jumpPower
		)
		match Gamestate.jumptype:
			elements.BASE:
				pass
			elements.FIRE:
				$firesfx.pitch_scale = randf_range(0.9,1.1)
				$firesfx.play()
				velocity.x *= 3
				velocity.y *= 1.25
			elements.ICE:
				Engine.time_scale = 0.5
				$icesfx.pitch_scale = randf_range(0.9,1.1)
				$icesfx.play()
				var icet = create_tween()
				icet.tween_property($iceShader/TextureRect,"modulate:a",0.5,0.2).from(0)
				var t = get_tree().create_timer(1)
				await t.timeout
				$icesfx.stop()
				icet.kill()
				icet = create_tween()
				icet.tween_property($iceShader/TextureRect,"modulate:a",0,0.2)
				icet.finished.connect(func(): icet.kill())
				Engine.time_scale = 1
			elements.EARTH:
				GRAVITY = 0
				var t = get_tree().create_timer(0.75)
				t.timeout.connect(func(): GRAVITY = 980)
			elements.AIR:
				GRAVITY = -200
				var t = get_tree().create_timer(1.5)
				t.timeout.connect(func(): GRAVITY = 980)
			elements.ELEC:
				pass
			elements.ENER:
				pass
	grounded = false

func sync_anim_tree(input : Vector2):
	if input.x != 0.0:
		animTree.set("parameters/dash/edgecase(0dash)/blend_position",input.x)
		animTree.set("parameters/dash/down/blend_position",input.x)
		animTree.set("parameters/dash/up/blend_position",input.x)
		animTree.set("parameters/idle/blend_position",input.x)
		animTree.set("parameters/jump/blend_position",input.x)
		animTree.set("parameters/walk/blend_position",input.x)

func _on_hurtbox_area_entered(_area: Area2D) -> void:
	$death.pitch_scale = randf_range(1.2,2)
	$death.play()
	SignalBus.death.emit()
	visible = false
	active = false

func spawn(pos : Vector2) -> void:
	Gamestate.jumptype = Gamestate.elements.BASE
	GRAVITY = 980
	active = true
	global_position = pos
	visible = true

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("test"):
		Gamestate.rotateType()

func playStepSound():
	walkSfx.pitch_scale = randf_range(0.75,1.25)
	walkSfx.play()
