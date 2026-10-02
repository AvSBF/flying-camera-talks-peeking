extends MeshInstance3D
# Окно для загадки: периодически загорается цветом (on_material) и тухнет
# (off_material). phase сдвигает цикл, чтобы окна мигали вразнобой.

@export var on_material: Material
@export var off_material: Material
@export var on_time: float = 1.3
@export var off_time: float = 1.0
@export var phase: float = 0.0

var _t := 0.0

func _process(delta: float) -> void:
	_t += delta
	var lit := fmod(_t + phase, on_time + off_time) < on_time
	material_override = on_material if lit else off_material
