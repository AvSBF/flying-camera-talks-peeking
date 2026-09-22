extends Control

# Экран ввода кода: 4 цифры. Открытие/закрытие по кнопке G (KEY_G).
# Успешные коды: CODES. Результат: зелёный "Code received" или красный "Code is not received".

const CODES := ["9812", "1234", "0000", "1111", "2222", "3333", "4444", "5555", "6666", "7777", "8888", "9999"]

func _init() -> void:
	# работать даже когда игра на паузе
	process_mode = Node.PROCESS_MODE_ALWAYS

@onready var panel: Panel = $Panel
@onready var digits: Array[LineEdit] = [
	$Panel/Row/D0,
	$Panel/Row/D1,
	$Panel/Row/D2,
	$Panel/Row/D3,
]
@onready var result_label: Label = $Panel/Result
@onready var close_button: Button = $Panel/Close

var _open := false

func _ready() -> void:
	hide()
	panel.visible = false
	close_button.pressed.connect(_close)
	for i in digits.size():
		digits[i].text_changed.connect(_on_digit_changed.bind(i))
	for d in digits:
		d.text_submitted.connect(_on_submitted.bind(d))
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
	for d in digits:
		d.text = ""
		d.editable = true
	digits[0].grab_focus()
	get_tree().paused = true

func _close() -> void:
	_open = false
	hide()
	panel.visible = false
	get_tree().paused = false

func _on_digit_changed(new_text: String, idx: int) -> void:
	var filtered := ""
	for ch in new_text:
		if ch.is_valid_int():
			filtered += ch
	digits[idx].text = filtered
	if filtered.length() > 1:
		digits[idx].text = filtered.right(1)
	if filtered.length() == 1 and idx < digits.size() - 1:
		digits[idx + 1].grab_focus()
		digits[idx + 1].select_all()

func _on_submitted(_text: String, field: LineEdit) -> void:
	var idx := digits.find(field)
	if idx < digits.size() - 1:
		digits[idx + 1].grab_focus()
		digits[idx + 1].select_all()
	else:
		_check_code()

func _check_code() -> void:
	var code := ""
	for d in digits:
		code += d.text
	if code.length() != 4:
		return
	var ok := code in CODES
	if ok:
		result_label.text = "Code received\nNext step available"
		result_label.modulate = Color(0.2, 1.0, 0.3, 1)
	else:
		result_label.text = "Code is not received"
		result_label.modulate = Color(1.0, 0.3, 0.3, 1)
	result_label.visible = true
