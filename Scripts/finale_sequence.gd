extends Node3D
class_name FinaleSequence
# Финал: после ввода последнего кода персонажи (группа finale_speakers,
# внутри FinaleCast) выходят на дорогу у Quadron 11 и говорят по очереди.
# Когда игрок подлетает ближе start_distance — начинается сцена:
# управление отключается, камера переезжает на camera_anchor, идёт fade,
# камера сама наводится на текущего говорящего. После последней реплики —
# скример (все лица перед камерой), затем затемнение и выход в главное меню.

@export var camera: Camera3D
@export var player: CharacterBody3D
@export var cast: Node3D
@export var camera_anchor: Node3D
@export var fade: ColorRect
@export var trigger_code: String = "7831"
@export var start_distance: float = 5.0
@export var line_delay: float = 4.0
@export var creep_delay: float = 2.5
@export var creepy_label: Label3D
@export var scare_distance: float = 0.5
@export var scare_scale: float = 1.5
@export var fade_time: float = 0.6
@export var exit_delay: float = 2.5
@export var menu_scene: String = "res://Scenes/main_menu.tscn"

var _speakers: Array[Node3D] = []
var _armed := false
var _starting := false
var _started := false
var _done := false
var _index := -1
var _timer := 0.0

func _ready() -> void:
	if cast:
		cast.visible = false
	for n in get_tree().get_nodes_in_group("finale_speakers"):
		if n is Node3D:
			_speakers.append(n)
	_hide_notes()
	if creepy_label:
		creepy_label.visible = false
	if trigger_code != "":
		%CodeEntry.code_submit.connect(_on_code_submit)

func _on_code_submit(code: String) -> void:
	if code == trigger_code:
		_armed = true

func _process(delta: float) -> void:
	if not _armed or _done or _starting:
		return
	if not _started:
		if cast and camera and cast.global_position.distance_to(camera.global_position) <= start_distance:
			_begin()
		return
	_timer += delta
	if _index < _speakers.size() - 1:
		if _timer >= line_delay:
			_index += 1
			_show_line(_index)
			_aim_camera()
			_timer = 0.0
	elif _timer >= line_delay + creep_delay:
		_jumpscare()

func _begin() -> void:
	if _speakers.is_empty():
		return
	_starting = true
	_lock_player()
	if player and camera_anchor:
		player.global_position = camera_anchor.global_position
	if fade:
		await fade.to_black(fade_time)
	cast.visible = true
	_index = 0
	_show_line(0)
	_aim_camera()
	_timer = 0.0
	if fade:
		await fade.from_black(fade_time)
	_starting = false
	_started = true

func _lock_player() -> void:
	if player:
		player.process_mode = Node.PROCESS_MODE_DISABLED
	var entry := get_node_or_null("%CodeEntry")
	if entry:
		entry.process_mode = Node.PROCESS_MODE_DISABLED

func _aim_camera() -> void:
	if camera == null or _index < 0 or _index >= _speakers.size():
		return
	camera.look_at(_speakers[_index].global_position + Vector3(0, 0.22, 0), Vector3.UP)

func _show_line(i: int) -> void:
	for idx in _speakers.size():
		_note(idx).visible = idx == i

func _hide_notes() -> void:
	for idx in _speakers.size():
		_note(idx).visible = false

func _note(idx: int) -> Node3D:
	return _speakers[idx].get_node("Body/Note") as Node3D

func _jumpscare() -> void:
	_done = true
	_hide_notes()
	if camera == null:
		return
	var basis := camera.global_transform.basis
	var fwd := -basis.z
	for i in _speakers.size():
		var angle := TAU * float(i) / float(_speakers.size())
		var offset := basis.x * cos(angle) * scare_distance + basis.y * sin(angle) * scare_distance * 0.85
		_speakers[i].scale = Vector3.ONE * scare_scale
		_speakers[i].global_position = camera.global_position + fwd * scare_distance + offset
	if creepy_label:
		creepy_label.visible = true
	await get_tree().create_timer(exit_delay).timeout
	if fade:
		await fade.to_black(fade_time)
	get_tree().change_scene_to_file(menu_scene)
