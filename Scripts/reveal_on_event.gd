extends Node
class_name RevealOnEvent
# Показывает target после события: прибытия source (PathWalker.arrived)
# или ввода кода (trigger_code). Вешаем отдельным Node рядом с target,
# source/target/trigger_code задаются в инспекторе.
#
# Если у target есть свойство active (text_note_visibility.gd) — включаем его,
# иначе просто переключаем target.visible.
#
# Срабатывание также открывает unlock_code для ввода (GameState).
#
# Примеры:
# - Code скрыт, пока Felix не дойдёт до конца Path3D (source, unlock_code = "1572")
# - следующий Code появляется после ввода кода 1572 (trigger_code = "1572")

@export var source: PathWalker
# Код, ввод которого сразу показывает target ("" — не слушать ввод).
@export var trigger_code: String = ""
@export var target: Node
@export var start_hidden: bool = true
# Код, который станет доступным для ввода после события ("" — ничего не открывать).
@export var unlock_code: String = ""

var _done := false

func _ready() -> void:
	if target == null:
		target = get_parent()
	if start_hidden:
		_set_revealed(false)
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
	if unlock_code != "":
		GameState.unlock_code(unlock_code)

func _set_revealed(v: bool) -> void:
	if target == null:
		return
	if target.get("active") != null:
		target.set("active", v)
	else:
		target.visible = v
