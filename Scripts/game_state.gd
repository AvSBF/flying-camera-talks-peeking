extends Node
# Автолоад (project.godot -> [autoload] GameState).
# Прогресс кодов: какие коды сейчас можно вводить.
#
# 9812 доступен с самого начала (код на стене в Quadron 1).
# 1572 открывается по событию (RevealOnEvent.unlock_code), когда Character_13
# дошёл до конца Step2Walk — т.е. второй код нельзя ввести раньше первого.

signal code_accepted(code: String)
signal code_unlocked(code: String)

var available_codes: Array[String] = ["9812","1572"]
var accepted_codes: Array[String] = []

func is_available(code: String) -> bool:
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
