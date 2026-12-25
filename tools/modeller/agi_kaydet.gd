extends SceneTree
## tools/modeller/*.py'nin yazdığı üçgen listelerini assets/models/*.res ağlarına çevirir (TASARIM.md 10d-1).
## Godot --headless --path . --script res://tools/modeller/agi_kaydet.gd -- <json klasörü>


func _initialize() -> void:
	var klasor: String = OS.get_cmdline_user_args()[0]
	for dosya: String in DirAccess.get_files_at(klasor):
		if dosya.get_extension() != "json":
			continue
		var veri: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(klasor.path_join(dosya)))
		var arac: SurfaceTool = SurfaceTool.new()
		arac.begin(Mesh.PRIMITIVE_TRIANGLES)
		arac.set_custom_format(0, SurfaceTool.CUSTOM_RGBA8_UNORM)
		arac.set_custom_format(1, SurfaceTool.CUSTOM_RGBA8_SNORM)
		var k: Array = veri["konum"]
		var n: Array = veri["normal"]
		var r: Array = veri["renk"]
		var d: Array = veri["dis"]
		@warning_ignore("integer_division")
		for ucgen: int in k.size() / 9:
			for kose: int in [0, 2, 1]:  # Godot'da ön yüz saat yönündedir.
				var i: int = (ucgen * 3 + kose) * 3
				@warning_ignore("integer_division")
				var j: int = i / 3 * 4
				arac.set_custom(0, Color(r[j], r[j + 1], r[j + 2], r[j + 3]))
				arac.set_custom(1, Color(d[i], d[i + 1], d[i + 2], 0.0))
				arac.set_normal(Vector3(n[i], n[i + 1], n[i + 2]))
				arac.add_vertex(Vector3(k[i], k[i + 1], k[i + 2]))
		arac.index()
		var ag: ArrayMesh = arac.commit()
		var yol: String = "res://assets/models/%s.res" % dosya.get_basename()
		var hata: Error = ResourceSaver.save(ag, yol, ResourceSaver.FLAG_COMPRESS)
		print("%s: %d köşe, %d üçgen, hata %d" % [yol, ag.surface_get_array_len(0), ag.surface_get_array_index_len(0) / 3, hata])
	quit()
