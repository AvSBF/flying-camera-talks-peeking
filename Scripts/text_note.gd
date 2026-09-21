@tool
extends Node3D

# Текстовая заметка над персонажем.
# Автоматически подгоняет размер фона под текст и всегда смотрит на камеру (billboard).

@export var label_text: String = "Текст заметки":
	set(value):
		label_text = value
		_update()

@export var font_size: int = 48:
	set(value):
		font_size = max(value, 1)
		_update()

@export var max_width: float = 6.0:
	set(value):
		max_width = max(value, 0.2)
		_update()

@export var padding: float = 0.4:
	set(value):
		padding = value
		_update()

@export var background_color: Color = Color(0.05, 0.06, 0.08, 0.85):
	set(value):
		background_color = value
		_update()

var _label: Label3D
var _bg: MeshInstance3D
var _quad: QuadMesh
var _mat: StandardMaterial3D

func _ready() -> void:
	_cache()
	_update()

func _cache() -> void:
	_label = get_node_or_null("Label") as Label3D
	_bg = get_node_or_null("Background") as MeshInstance3D
	if _bg:
		_quad = _bg.mesh as QuadMesh
		_mat = _bg.material_override as StandardMaterial3D

func _update() -> void:
	if not is_inside_tree():
		return
	if _label == null or _quad == null:
		_cache()
	if _label == null or _quad == null:
		return

	_label.text = label_text
	_label.font_size = font_size

	# автоперенос, если текст шире max_width (в мировых единицах)
	var px: float = _label.pixel_size
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var wrap_width := int(round(max_width / px))
	_label.width = wrap_width

	var font: Font = _label.font
	if font == null:
		font = ThemeDB.fallback_font

	var text_size: Vector2 = font.get_multiline_string_size(
		label_text, HORIZONTAL_ALIGNMENT_LEFT, wrap_width, font_size)

	# минимальный размер, даже если текст пустой
	var w := maxf(text_size.x + padding * font_size, 0.1 / px)
	var h := maxf(text_size.y + padding * font_size, 0.1 / px)
	_quad.size = Vector2(w * px, h * px)

	if _mat:
		_mat.albedo_color = background_color