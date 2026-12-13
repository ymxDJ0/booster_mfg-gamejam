extends Camera2D

@export var topleft : Marker2D
@export var botright : Marker2D

@export var target : Node2D

func _ready() -> void:
	limit_bottom = int(botright.global_position.y)
	limit_right = int(botright.global_position.x)
	
	limit_left = int(topleft.global_position.x)
	limit_top = int(topleft.global_position.y)
	
	SignalBus.camtarget.connect(setTarget)

func _process(_delta: float) -> void:
	if target:
		position = position.lerp(target.global_position,1)

func setTarget(new : Node2D):
	process_mode = Node.PROCESS_MODE_DISABLED
	set_deferred("target",new)
	process_mode = Node.PROCESS_MODE_INHERIT
