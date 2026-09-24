extends Node3D
# Разворачивает табличку к камере игрока только по горизонтали (без наклона).
# Нужен, когда подпись собрана из нескольких Label3D (цветные слова): весь блок
# поворачивается целиком и слова не разъезжаются, в отличие от billboard,
# где каждый Label3D вращается сам по себе.

@export var camera: Camera3D

func _process(_delta: float) -> void:
	if camera == null:
		return
	var pos := global_position
	var target := camera.global_position
	target.y = pos.y
	var dx := target.x - pos.x
	var dz := target.z - pos.z
	if dx * dx + dz * dz > 0.000001:
		global_rotation = Vector3(0, atan2(dx, dz), 0)
