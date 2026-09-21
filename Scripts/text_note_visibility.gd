extends Node
@onready var text_note : Node3D = get_parent()
@onready var visibility_checker : VisibleOnScreenNotifier3D = $"../VisibleOnScreenNotifier3D"
@export var show_distance : float = 10

var player : CharacterBody3D
var is_visible_on_screen = false

func _ready() -> void:
	visibility_checker.screen_entered.connect(_on_screen_enter)
	visibility_checker.screen_exited.connect(_on_screen_exit)
	is_visible_on_screen = false
	_set_note_visible(false)
	player = %Player

func _on_screen_enter():
	is_visible_on_screen = true

func _on_screen_exit():
	is_visible_on_screen = false
	_set_note_visible(false)

func _process(delta: float) -> void:
	if not is_visible_on_screen:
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
