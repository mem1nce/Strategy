class_name VeriOkuyucu
extends RefCounted
## data/ klasöründeki JSON dosyalarını okur.

## Çevrilen metin alanları (tools/metinleri_topla.py ile aynı).
const METIN_ALANLARI: Array[String] = ["ad", "aciklama", "baslik", "metin"]
const CEVRILMEYENLER: Array[String] = ["world.json", "regions.json", "geometry.json", "translation_en.json", "terrain.json"]


## Dosyayı okuyup kökteki sözlüğü döndürür. Hata olursa nedenini yazar ve boş sözlük döndürür.
static func sozluk_oku(yol: String) -> Dictionary:
	if not FileAccess.file_exists(yol):
		push_error("Veri dosyası bulunamadı: %s" % yol)
		return {}
	var ayristirici: JSON = JSON.new()
	if ayristirici.parse(FileAccess.get_file_as_string(yol)) != OK:
		push_error("%s bozuk (satır %d): %s" % [yol, ayristirici.get_error_line(), ayristirici.get_error_message()])
		return {}
	if not ayristirici.data is Dictionary:
		push_error("%s bir sözlükle ({ ... }) başlamalı." % yol)
		return {}
	var sonuc: Dictionary = ayristirici.data
	# İngilizce seçiliyse metin alanları çevrilir (bkz. Dil); dünya dosyalarında adlar `ad_en`'den gelir.
	if Dil.kod != "tr" and not yol.get_file() in CEVRILMEYENLER:
		_cevir(sonuc)
	return sonuc


static func _cevir(deger: Variant) -> void:
	if deger is Dictionary:
		var sozluk: Dictionary = deger
		for anahtar: Variant in sozluk:
			var ic: Variant = sozluk[anahtar]
			if ic is String and METIN_ALANLARI.has(anahtar):
				sozluk[anahtar] = Dil.m(ic)
			else:
				_cevir(ic)
	elif deger is Array:
		for ic: Variant in (deger as Array):
			_cevir(ic)
