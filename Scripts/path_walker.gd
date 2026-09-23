extends Node
class_name PathWalker
# Ходьба персонажа по Path3D.
# Вешаем на дочерний Node-контроллер персонажа (не на сам персонаж).
# Персонаж = get_parent(), Path3D ищется в деде (брат персонажа) или вручную.

@export var path: Path3D
@export var speed: float = 1.0
@export var follow_height: bool = false

var _progress: float = 0.0
var can_move : bool = false

func allow_movement():
	can_move = true

func _ready() -> void:
	var character: Node3D = get_parent()
	if path == null:
		var grandparent := character.get_parent()
		path = grandparent.get_node_or_null("Path3D") as Path3D
	# запустить анимацию ходьбы через AnimationPlayer
	var ap := character.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if ap and ap.has_animation("walking"):
		ap.play("walking")

func _physics_process(delta: float) -> void:
	if !can_move:
		return
	var character: Node3D = get_parent()
	if path == null or path.curve == null:
		return
	var curve: Curve3D = path.curve
	var total := curve.get_baked_length()
	if total <= 0.0:
		return

	_progress = fmod(_progress + speed * delta, total)
	var base: Transform3D = path.global_transform

	var pos: Vector3 = base * curve.sample_baked(_progress)
	var ahead: Vector3 = base * curve.sample_baked(fmod(_progress + 0.05, total))
	var dir := ahead - pos
	dir.y = 0
	if dir.length_squared() > 0.0001:
		character.rotation.y = atan2(dir.x, dir.z)

	if follow_height:
		character.global_position = pos
	else:
		character.global_position = Vector3(pos.x, character.global_position.y, pos.z)
