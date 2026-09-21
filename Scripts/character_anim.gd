extends Node3D

# Компонент анимаций персонажа.
# Автоматически добавляет анимации из res://Models/Animations/*.tres
# в AnimationPlayer персонажа и делает доступными через метод play_anim().
#
# Использование:
#   $Character.play_anim("walk")     # зацикленная ходьба
#   $Character.play_anim("punch")    # одноразовый удар
#   $Character.play_anim("idle")     # вернуть к mixamo_com (T-pose)

const ANIM_DIR := "res://Models/Animations/"

@onready var anim_player: AnimationPlayer = get_node_or_null("AnimationPlayer")

@export var anim_name : String = "mixamo_com"

var _anims: Dictionary = {}

func _ready() -> void:
	if anim_player == null:
		return
	_load_anims()
	# по умолчанию — T-pose
	if anim_player.has_animation(anim_name):
		anim_player.play(anim_name)

func _load_anims() -> void:
	var dir := DirAccess.open(ANIM_DIR)
	if dir == null:
		return
	# анимации в Godot 4 живут в AnimationLibrary
	var library: AnimationLibrary = anim_player.get_animation_library("")
	if library == null:
		library = AnimationLibrary.new()
		anim_player.add_animation_library("", library)
	for fname in dir.get_files():
		if not fname.ends_with(".tres"):
			continue
		var anim_name := fname.trim_suffix(".tres")
		var anim: Animation = load(ANIM_DIR + fname)
		if anim == null:
			continue
		_anims[anim_name] = anim
		if not library.has_animation(anim_name):
			library.add_animation(anim_name, anim)

# Сыграть анимацию по короткому имени (walk, dance, punch, ...).
# if loop=true анимация зацикливается.
func play_anim(name: String, loop: bool = true) -> void:
	if anim_player == null:
		return
	var anim: Animation = _anims.get(name, null)
	if anim == null:
		push_warning("Нет анимации: " + name)
		return
	anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	anim_player.play(name)

func stop_anim() -> void:
	if anim_player == null:
		return
	anim_player.stop()

# Вернуть в позу по умолчанию (T-pose / idle).
func idle() -> void:
	if anim_player == null:
		return
	if anim_player.has_animation("mixamo_com"):
		anim_player.play("mixamo_com")

func anim_names() -> Array:
	return _anims.keys()
