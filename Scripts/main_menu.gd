extends Control
# Главное меню: тёмный экран, название, кнопка Play.
# Без выхода (игра в браузере на itch.io).

@onready var fade: ColorRect = $FadeLayer/Fade
@onready var play_button: Button = $Play

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_button.pressed.connect(_on_play)
	fade.color.a = 1.0
	await fade.from_black(0.8)

func _on_play() -> void:
	play_button.disabled = true
	await fade.to_black(0.5)
	get_tree().change_scene_to_file("res://Scenes/world.tscn")
