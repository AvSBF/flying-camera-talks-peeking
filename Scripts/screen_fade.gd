extends ColorRect
# Чёрный экран поверх всего: fade to black / from black.
# Вешаем на ColorRect внутри CanvasLayer (mouse_filter = Ignore).

func _ready() -> void:
	color.a = 0.0

func to_black(duration: float = 0.6) -> void:
	var tw := create_tween()
	tw.tween_property(self, "color:a", 1.0, duration)
	await tw.finished

func from_black(duration: float = 0.6) -> void:
	var tw := create_tween()
	tw.tween_property(self, "color:a", 0.0, duration)
	await tw.finished
