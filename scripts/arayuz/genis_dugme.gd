class_name GenisDugme
extends Button
## Görünen boyu 96 pikselden küçük olsa da dokunma alanı 96 × 96'ya tamamlanan düğme (CLAUDE.md'deki
## dokunma kuralı): üst çubuk ve panel başlığı gibi ince satırlarda kullanılır.


func _init(metin: String = "", simge: String = "", boyut: Vector2 = Vector2(96.0, 72.0), tur: StringName = &"") -> void:
	text = metin
	custom_minimum_size = boyut
	theme_type_variation = tur
	focus_mode = Control.FOCUS_NONE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if simge != "":
		icon = Simgeler.doku(simge)
		if metin == "":
			icon_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _has_point(nokta: Vector2) -> bool:
	var pay: Vector2 = ((Vector2.ONE * ArayuzTemasi.DOKUNMA - size) * 0.5).max(Vector2.ZERO)
	return Rect2(-pay, size + pay * 2.0).has_point(nokta)
