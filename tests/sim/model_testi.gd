extends RefCounted
## Haritadaki 3B modellerin dosyaları (TASARIM.md 10d-1): hepsi vardır, oyunun beklediği boy ve biçimdedir.


func sina_modeller_eksiksiz() -> String:
	# Uçağın yerde gölgesi yoktur; ötekilerin hepsi GOLGELER'dedir.
	for ad: String in ModelAtolyesi.GOLGELER.keys() + ["ucak"]:
		var m: ArrayMesh = ModelAtolyesi.model(ad)
		if m == null or m.get_surface_count() == 0:
			return "%s modeli yüklenemedi." % ad
		var bicim: int = m.surface_get_format(0)
		if bicim & Mesh.ARRAY_FORMAT_CUSTOM0 == 0 or bicim & Mesh.ARRAY_FORMAT_CUSTOM1 == 0:
			return "%s: köşe rengi ya da kontur normali yok." % ad
		var kutu: AABB = m.get_aabb()
		if kutu.size.x > 3.0 or kutu.size.z > 2.3 or (ad != "ucak" and absf(kutu.position.y) > 0.02):
			return "%s: boyu ya da tabanı beklenmedik: %s" % [ad, kutu]
		if m.surface_get_array_index_len(0) > 6000 * 3:
			return "%s: telefon için çok üçgenli." % ad
	return ""
