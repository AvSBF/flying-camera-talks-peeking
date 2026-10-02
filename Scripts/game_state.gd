extends Node
# Автолоад (project.godot -> [autoload] GameState).
# Прогресс кодов: какие коды сейчас можно вводить.
#
# 9812 доступен с самого начала (код на стене в Quadron 1).
# 1572 открывается по событию (RevealOnEvent.unlock_code), когда Felix
# дошёл до конца Step2Walk — т.е. второй код нельзя ввести раньше первого.
#
# Тестовый режим: debug_all_codes = true делает все коды из ALL_CODES
# доступными для ввода в любой момент (переключается клавишей F10).

signal code_accepted(code: String)
signal code_unlocked(code: String)

# Все коды игры — для тестового режима и как шпаргалка.
const ALL_CODES := ["9812", "1572", "3759", "2989", "6143", "5433", "7831"]

var available_codes: Array[String] = ["9812"]
var accepted_codes: Array[String] = []
var debug_all_codes := false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F10:
		debug_all_codes = not debug_all_codes
		print("GameState.debug_all_codes = ", debug_all_codes)
		get_viewport().set_input_as_handled()

func is_available(code: String) -> bool:
	if debug_all_codes and code in ALL_CODES:
		return true
	return code in available_codes

func accept(code: String) -> void:
	if code in accepted_codes:
		return
	accepted_codes.append(code)
	code_accepted.emit(code)

func unlock_code(code: String) -> void:
	if code in available_codes:
		return
	available_codes.append(code)
	code_unlocked.emit(code)
