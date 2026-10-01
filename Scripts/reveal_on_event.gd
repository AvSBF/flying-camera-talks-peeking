extends Node
class_name RevealOnEvent
# Показывает target (или все узлы группы target_group) после события:
# прибытия source (PathWalker.arrived) или ввода кода (trigger_code).
# Вешаем отдельным Node рядом с target, всё задаётся в инспекторе.
#
# Если у target есть свойство active (text_note_visibility.gd) — включаем его,
# иначе переключаем visible. Срабатывание также открывает unlock_code (GameState).
#
# Примеры:
# - Code скрыт, пока Felix не дойдёт до конца Path3D (source, unlock_code = "1572")
# - следующий Code появляется после ввода кода 1572 (trigger_code = "1572")
# - все таблички вечеринки появляются, когда гид дошёл до конца пути
#   (source, target_group = "party_signs", unlock_code = "2989")

@export var source: PathWalker
# Код, ввод которого сразу показывает target ("" — не слушать ввод).
@export var trigger_code: String = ""
@export var target: Node
# Имя группы: показать все узлы группы ("" — не использовать).
@export var target_group: StringName = &""
@export var start_hidden: bool = true
# Код, который станет доступным для ввода после события ("" — ничего не открывать).
@export var unlock_code: String = ""
# Кого отправить в путь после события ("" — никого не запускать).
@export var start_walker: PathWalker

var _done := false

func _ready() -> void:
	if target == null and target_group == &"":
		target = get_parent()
	if start_hidden:
		_set_revealed(false)
		for n in get_tree().get_nodes_in_group(target_group):
			_reveal_node(n, false)
	if source:
		source.arrived.connect(_on_trigger)
	if trigger_code != "":
		%CodeEntry.code_submit.connect(_on_code_submit)

func _on_code_submit(code: String) -> void:
	if code == trigger_code:
		_on_trigger()

func _on_trigger() -> void:
	if _done:
		return
	_done = true
	_set_revealed(true)
	for n in get_tree().get_nodes_in_group(target_group):
		_reveal_node(n, true)
	if start_walker:
		start_walker.allow_movement()
	if unlock_code != "":
		GameState.unlock_code(unlock_code)

func _set_revealed(v: bool) -> void:
	if target == null:
		return
	_reveal_node(target, v)

func _reveal_node(node: Node, v: bool) -> void:
	if node.get("active") != null:
		node.set("active", v)
	elif node is Node3D:
		node.visible = v
