extends SceneTree

func _init() -> void:
	var packed: PackedScene = load("res://Prefabs/house_type1.tscn")
	if packed == null:
		push_error("Failed to load house_type1.tscn")
		quit(1)
		return
	var inst: Node = packed.instantiate()
	var refs := {}
	for grp in ["Floor", "Walls", "Walls/Partitions/Apartment_A", "Ceiling"]:
		for m in inst.get_node(grp).get_children():
			var mat: Material = m.material_override
			if mat:
				refs[mat.resource_path.get_file()] = true
	print("materials used: ", ", ".join(refs.keys()))
	for n in ["facade_04", "interior_wall_04", "floor_04", "ceiling_04", "doors_04", "windows_04", "roof_04", "metal_04", "deco_04", "road_04", "sidewalk_04"]:
		var m: StandardMaterial3D = load("res://Materials/House/%s.tres" % n)
		print("  %-18s -> %s" % [n, "OK" if m and m.albedo_texture else "FAIL"])
	inst.free()
	quit()
