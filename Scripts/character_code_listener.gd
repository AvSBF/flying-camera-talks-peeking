extends Node

@export var needed_code : String

var started : bool = false

func _ready() -> void:
	%CodeEntry.code_submit.connect(_on_code_submit)

func _on_code_submit(code : String):
	if started:
		return
	if code != needed_code:
		return
	print("code recieved for " + get_parent().name)
	get_parent().get_node("PathWalker").allow_movement()
	started = true
