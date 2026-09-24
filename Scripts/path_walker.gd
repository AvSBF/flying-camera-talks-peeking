extends Node
class_name PathWalker
# Ходьба персонажа по Path3D.
# Вешаем на дочерний Node-контроллер персонажа (не на сам персонаж).
# Персонаж = get_parent(), Path3D ищется в деде (брат персонажа) или вручную.
#
# Поведение:
# - allow_movement() -> старт движения, играет move_animation (например "walking")
# - достиг конца пути -> останавливается на месте, играет idle_animation (например "dance")
# Всё настраивается в инспекторе.
# Сигнал arrived — для других компонентов (например RevealOnEvent).

signal arrived

@export var path: Path3D
@export var speed: float = 1.0
@export var follow_height: bool = false
@export var move_animation: String = "walking"
@export var idle_animation: String = "dance"
@export var looping: bool = false
@export var can_move := false

var _progress: float = 0.0
var _arrived := false

func allow_movement() -> void:
	can_move = true
	_arrived = false
	_play(move_animation)

func _ready() -> void:
	var character: Node3D = get_parent()
	if path == null:
		var grandparent := character.get_parent()
		path = grandparent.get_node_or_null("Path3D") as Path3D
	# стартовое состояние — стоим на месте, idle анимация
	_play(idle_animation)

func _physics_process(delta: float) -> void:
	var character: Node3D = get_parent()
	if not can_move or _arrived:
		return
	if path == null or path.curve == null:
		return
	var curve: Curve3D = path.curve
	var total := curve.get_baked_length()
	if total <= 0.0:
		_on_arrived()
		return

	if looping:
		_progress = fmod(_progress + speed * delta, total)
	else:
		_progress += speed * delta
		if _progress >= total:
			_progress = total
			_on_arrived()

	var base: Transform3D = path.global_transform
	var pos: Vector3 = base * curve.sample_baked(_progress)
	var ahead_t: float = min(_progress + 0.05, total)
	var ahead: Vector3 = base * curve.sample_baked(ahead_t)
	var dir: Vector3 = ahead - pos
	dir.y = 0
	if dir.length_squared() > 0.0001:
		character.rotation.y = atan2(dir.x, dir.z)

	if follow_height:
		character.global_position = pos
	else:
		character.global_position = Vector3(pos.x, character.global_position.y, pos.z)

func _on_arrived() -> void:
	_arrived = true
	_play(idle_animation)
	arrived.emit()

func _play(anim_name: String) -> void:
	var character: Node3D = get_parent()
	var ap := character.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if ap and ap.has_animation(anim_name):
		ap.play(anim_name)
