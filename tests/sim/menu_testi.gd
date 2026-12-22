extends RefCounted
## Ana menü sayfalarının seçim mantığını ve el kitabını (TASARIM.md 5) sınar. Sayfalar ağaca eklenmeden
## kurulur; oyuncunun satın alımlarına dokunulmaz.

const SIMGE_KLASORU: String = "res://art/icons/%s.svg"


func sina_yeni_oyun_secimleri_tutar() -> String:
	var onceki: Dictionary = Magaza.sahip_olunanlar.duplicate()
	Magaza.sahip_olunanlar = {}
	var sayfa: YeniOyunPaneli = YeniOyunPaneli.new()
	sayfa.yenile()
	var hata: String = ""
	if sayfa.secili_sefer() != "" or sayfa.secili_senaryo() != Senaryo.VARSAYILAN or sayfa.secili_zorluk() != Zorluk.VARSAYILAN \
			or not sayfa.savas_sisi() or not sayfa.acik_mi():
		hata = "Sayfa bütün dünya, serbest oyun, normal zorluk ve açık sisle açılmalı."
	sayfa.seferi_sec("guney_amerika")
	if hata == "" and (sayfa.secili_sefer() != "guney_amerika" or not sayfa.acik_mi()):
		hata = "Ücretsiz sefer seçilince başlanabilmeli."
	sayfa.senaryoyu_sec("devler")
	if hata == "" and (sayfa.secili_senaryo() != "devler" or sayfa.acik_mi()):
		hata = "Kilitli senaryo seçilince başlanamamalı."
	Magaza.sahip_olunanlar = {"tam_surum": true}
	sayfa.yenile()
	if hata == "" and not sayfa.acik_mi():
		hata = "Tam sürüm alınınca kilitli senaryo açılmalı."
	Magaza.sahip_olunanlar = onceki
	sayfa.free()
	return hata


func sina_kilitli_kural_oyuna_gecmez() -> String:
	var onceki: Dictionary = Magaza.sahip_olunanlar.duplicate()
	Magaza.sahip_olunanlar = {}
	var sayfa: KurallarPaneli = KurallarPaneli.new()
	sayfa.secimler = {"ekonomi_hizi": "hizli", "baris": "yok"}
	sayfa.yenile()
	var acik: Dictionary[String, String] = sayfa.acik_secimler()
	Magaza.sahip_olunanlar = onceki
	sayfa.free()
	if acik.size() != 1 or acik.get("ekonomi_hizi", "") != "hizli":
		return "Yalnızca kilidi açık kurallar oyuna geçmeli: %s" % str(acik)
	return ""


func sina_el_kitabi_eksiksiz() -> String:
	var konular: Array = VeriOkuyucu.sozluk_oku(ElKitabiPaneli.VERI_DOSYASI).get("konular", [])
	if konular.size() < 5:
		return "El kitabında en az beş konu olmalı."
	var idler: Dictionary = {}
	for konu: Dictionary in konular:
		if idler.has(konu["id"]) or str(konu["baslik"]) == "" or not FileAccess.file_exists(SIMGE_KLASORU % konu["simge"]):
			return "Konu yinelenmiş, adsız ya da simgesiz: %s" % str(konu["id"])
		idler[konu["id"]] = true
		for madde: Dictionary in (konu["maddeler"] as Array):
			if str(madde["baslik"]) == "" or str(madde["metin"]) == "":
				return "%s konusunda boş madde var." % str(konu["id"])
			if str(madde["metin"]).replace("{zafer}", "").contains("{"):
				return "Bilinmeyen yer tutucu: %s" % str(madde["metin"])
	return ""


## data/ içindeki her "simge" art/icons'ta vardır.
func sina_verideki_simgeler_var() -> String:
	for dosya: String in DirAccess.get_files_at("res://data"):
		if dosya.ends_with(".json") and dosya != "geometry.json":
			var ayristirici: JSON = JSON.new()
			if ayristirici.parse(FileAccess.get_file_as_string("res://data".path_join(dosya))) != OK:
				return "%s okunamadı." % dosya
			var eksik: String = _eksik_simge(ayristirici.data)
			if eksik != "":
				return "%s dosyasındaki simge yok: %s" % [dosya, eksik]
	return ""


func _eksik_simge(deger: Variant) -> String:
	var eksik: String = ""
	if deger is Dictionary:
		var simge: Variant = (deger as Dictionary).get("simge")
		if simge is String and not FileAccess.file_exists(SIMGE_KLASORU % simge):
			return simge
		for ic: Variant in (deger as Dictionary).values():
			eksik = eksik if eksik != "" else _eksik_simge(ic)
	elif deger is Array:
		for ic: Variant in (deger as Array):
			eksik = eksik if eksik != "" else _eksik_simge(ic)
	return eksik
