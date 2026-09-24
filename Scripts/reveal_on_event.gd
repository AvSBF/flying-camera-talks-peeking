extends Node
class_name RevealOnEvent
# Показывает target только после события от source (PathWalker.arrived).
# Вешаем отдельным Node рядом с target, source и target задаются в инспекторе.
#
# Если у target есть свойство active (text_note_visibility.gd) — включаем его,
# иначе просто переключаем target.visible.
#
# Пример: Code скрыт всё время, пока Character_13 не дойдёт до конца Path3D.

@export var source: PathWalker
@export var target: Node
@export var start_hidden: bool = true
# Код, который станет доступным для ввода после события ("" — ничего не открывать).
@export var unlock_code: String = ""

func _ready() -> void:
	if target == null:
		target = get_parent()
	if start_hidden:
		_set_revealed(false)
	if source:
		source.arrived.connect(_on_arrived)

func _on_arrived() -> void:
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
