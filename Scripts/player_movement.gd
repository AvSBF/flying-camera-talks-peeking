extends Node

@onready var player : CharacterBody3D = get_parent()
@onready var camera : Camera3D = $"../Camera3D"
@export var move_speed : float = 3
@export var sprint_speed : float = 6
@export var zoom_borders : Vector2 = Vector2(15,80)

const ZOOM_STEP : float = 5

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoom_out"):
		camera.fov = min(zoom_borders.y, camera.fov + ZOOM_STEP)
	elif event.is_action_pressed("zoom_in"):
		camera.fov = max(zoom_borders.x, camera.fov - ZOOM_STEP)

func _physics_process(delta: float) -> void:
	var input_dir := Vector3(
		Input.get_axis("move_left","move_right"),
		Input.get_axis("move_down","move_up"),
		Input.get_axis("move_back","move_forward")
	)
	
	var forward := -camera.global_transform.basis.z
	var right := camera.global_transform.basis.x
	forward.y = 0
	right.y = 0
	forward = forward.normalized()
	right = right.normalized()
	
	var dir := (right * input_dir.x + Vector3.UP * input_dir.y + forward * input_dir.z).normalized()
	
	var speed := sprint_speed if Input.is_action_pressed("sprint") else move_speed
	player.velocity = dir * speed
	player.move_and_slide()
