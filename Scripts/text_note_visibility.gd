extends Node
@onready var text_note : Node3D = get_parent()
@export var show_distance : float = 10
# Пока false — контроллер ничего не показывает (note всегда скрыт).
# Включается снаружи (например RevealOnEvent) когда note пора показать.
@export var active : bool = true:
	set(value):
		active = value
		if is_node_ready() and not active:
			_set_note_visible(false)

var player : CharacterBody3D

func _ready() -> void:
	_set_note_visible(false)
	player = %Player

# Показываем по расстоянию до игрока, без проверки «на экране»:
# иначе при подлёте вплотную подпись пропадала.
func _process(_delta: float) -> void:
	if not active:
		return
	var dist := player.global_position.distance_to(text_note.global_position)
	_set_note_visible(dist <= show_distance)

func _set_note_visible(v: bool) -> void:
	var bg := text_note.get_node_or_null("Background")
	var label := text_note.get_node_or_null("Label")
	if bg:
		bg.visible = v
	if label:
		label.visible = v
