extends Control
class_name CodeEntry
# Экран ввода кода: одна строка (4 цифры). Открытие/закрытие по G (KEY_G).
# Успешные коды: CODES. Результат: зелёный "Code received" или красный "Code is not received".

signal code_submit(code:String)

const CODES := ["9812", "1234", "0000", "1111", "2222", "3333", "4444", "5555", "6666", "7777", "8888", "9999"]

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

@onready var panel: Panel = $Panel
@onready var input: LineEdit = $Panel/Input
@onready var result_label: Label = $Panel/Result
@onready var close_button: Button = $Panel/Close

var _open := false

func _ready() -> void:
	hide()
	panel.visible = false
	close_button.pressed.connect(_close)
	input.text_changed.connect(_on_text_changed)
	input.text_submitted.connect(_on_submitted)
	result_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_G:
		if _open:
			_close()
		else:
			_open_ui()
		get_viewport().set_input_as_handled()

func _open_ui() -> void:
	_open = true
	show()
	panel.visible = true
	result_label.visible = false
	input.text = ""
	input.editable = true
	input.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true

func _close() -> void:
	_open = false
	hide()
	panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false

func _on_text_changed(new_text: String) -> void:
	var filtered := ""
	for ch in new_text:
		if ch.is_valid_int():
			filtered += ch
	filtered = filtered.left(4)
	if filtered != input.text:
		input.text = filtered
		input.caret_column = filtered.length()

func _on_submitted(_text: String) -> void:
	_check_code()

func _check_code() -> void:
	var code := input.text
	if code.length() != 4:
		return
	var ok := code in CODES
	if ok:
		result_label.text = "Code received\nNext step available"
		result_label.modulate = Color(0.15, 0.6, 0.2, 1)
		code_submit.emit(code)
	else:
		result_label.text = "Code is not received"
		result_label.modulate = Color(0.8, 0.15, 0.15, 1)
	result_label.visible = true
