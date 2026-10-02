extends Node3D
class_name PeekWatcher
# Шаг 7: «он смотрит в ответ». В окнах (узлы группы targets_group) по очереди
# появляются персонажи (дети окна с именем Actor) — игрок должен удерживать
# их в кадре камеры hold_time секунд. Пока держит, персонаж вылезает из окна
# всё дальше. Обошёл все окна — показывает target (или группу) и открывает
# unlock_code. Запускается вводом trigger_code.
#
# Порядок окон перемешивается при старте, каждое появление — случайная анимация.

signal caught

@export var camera: Camera3D
@export var targets_group: StringName = &""
@export var trigger_code: String = ""
@export var target: Node
@export var target_group: StringName = &""
@export var unlock_code: String = ""
@export var hold_time: float = 3.0
@export var max_distance: float = 14.0
@export var aim_dot: float = 0.965
# Анимации, из которых случайно выбирается одна при появлении персонажа.
@export var actor_anims: PackedStringArray = ["dance", "excited", "phone", "punch", "thinking"]
# Базовое значение альфы свечения и насколько оно разгорается при удержании.
@export var glow_min_alpha: float = 0.22
@export var glow_max_alpha: float = 0.85

var _targets: Array[Node3D] = []
var _index := -1
var _progress := 0.0
var _done := false

func _ready() -> void:
	_hide_actors()
	if trigger_code != "":
		%CodeEntry.code_submit.connect(_on_code_submit)

func _on_code_submit(code: String) -> void:
	if code == trigger_code:
		_start()

func _start() -> void:
	if _done or _index >= 0:
		return
	for n in get_tree().get_nodes_in_group(targets_group):
		if n is Node3D:
			_targets.append(n)
	if _targets.is_empty():
		return
	_targets.shuffle()
	_index = 0
	_place()

func _place() -> void:
	_progress = 0.0
	_hide_actors()
	var actor := _actor_at(_index)
	if actor:
		actor.visible = true
		_play_random(actor)
	_update_feedback()

func _process(delta: float) -> void:
	if _index < 0 or _done or camera == null:
		return
	var actor := _actor_at(_index)
	if actor == null or not actor.visible:
		return
	var to_actor := actor.global_position - camera.global_position
	var dist := to_actor.length()
	var looking := dist > 0.001 and (-camera.global_transform.basis.z).dot(to_actor / dist) >= aim_dot
	if looking and dist <= max_distance:
		_progress += delta
	else:
		_progress = maxf(_progress - delta * 1.5, 0.0)
	_update_feedback()
	if _progress >= hold_time:
		_index += 1
		if _index >= _targets.size():
			_finish()
		else:
			_place()

func _update_feedback() -> void:
	var actor := _actor_at(_index)
	if actor == null:
		return
	var glow := actor.get_node_or_null("Glow")
	if glow == null:
		return
	var m = glow.get("material_override")
	if m is StandardMaterial3D:
		var k: float = clampf(_progress / hold_time, 0.0, 1.0)
		var a: float = lerpf(glow_min_alpha, glow_max_alpha, k)
		(m as StandardMaterial3D).albedo_color = Color(1, 0.85, 0.5, a)

func _play_random(actor: Node3D) -> void:
	if actor_anims.is_empty() or not actor.has_method("play_anim"):
		return
	actor.play_anim(actor_anims[randi() % actor_anims.size()], true)

func _actor_at(index: int) -> Node3D:
	if index < 0 or index >= _targets.size():
		return null
	var a := _targets[index].get_node_or_null("Actor")
	return a as Node3D

func _hide_actors() -> void:
	for n in get_tree().get_nodes_in_group(targets_group):
		var a := n.get_node_or_null("Actor")
		if a is Node3D:
			(a as Node3D).visible = false

func _finish() -> void:
	_done = true
	_hide_actors()
	_reveal(target)
	for n in get_tree().get_nodes_in_group(target_group):
		_reveal(n)
	if unlock_code != "":
		GameState.unlock_code(unlock_code)
	caught.emit()

func _reveal(node: Node) -> void:
	if node == null:
		return
	if node.get("active") != null:
		node.set("active", true)
	elif node is Node3D:
		node.visible = true
