extends Camera3D

@onready var player : Node3D = get_parent()

@export var mouse_sensitivity : float = 0.003
@export var min_pitch : float = -80
@export var max_pitch : float = 80

var pitch : float = 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	make_current()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		var motion : InputEventMouseMotion = event as InputEventMouseMotion

		player.rotate_y(-motion.relative.x * mouse_sensitivity)

		pitch = clampf(
			pitch - motion.relative.y * mouse_sensitivity,
			deg_to_rad(min_pitch),
			deg_to_rad(max_pitch)
		)
		rotation.x = pitch