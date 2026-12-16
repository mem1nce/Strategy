extends RefCounted
## Görünüm paketi (TASARIM.md 10e-3): harita temaları ve ses paketleri.


func _wav_dosyalari(klasor: String) -> PackedStringArray:
	var sonuc: PackedStringArray = PackedStringArray()
	for ad: String in DirAccess.get_files_at(klasor):
		if ad.ends_with(".wav"):
			sonuc.append(ad)
	sonuc.sort()
	return sonuc


func sina_temalar_gecerli() -> String:
	var veri: Dictionary = VeriOkuyucu.sozluk_oku("res://data/map_themes.json")
	var idler: Dictionary = {}
	for t: Dictionary in (veri.get("temalar", []) as Array):
		idler[t["id"]] = true
		if (t.get("ulkeler", []) as Array).size() != 9:
			return "%s: 9 ülke rengi olmalı." % t["id"]
		for anahtar: String in ["derin", "orta", "kiyi"]:
			if not (t.get("deniz", {}) as Dictionary).has(anahtar):
				return "%s: deniz rengi %s yok." % [t["id"], anahtar]
	var paketler: Dictionary = {"buzul": "gorunum_paketi", "col": "gorunum_paketi",
		"gun_batimi": "gorunum_paketi_2", "orman": "gorunum_paketi_2"}
	for id: String in paketler:
		if not idler.has(id):
			return "%s teması olmalı." % id
		if str(Magaza.paketi("tema", id).get("id", "")) != paketler[id]:
			return "%s, %s ile açılmalı." % [id, paketler[id]]
	return ""


func sina_ses_paketleri_tam() -> String:
	var standart_muzik: PackedStringArray = _wav_dosyalari("res://music")
	var standart_ses: PackedStringArray = _wav_dosyalari("res://sounds")
	if standart_muzik.size() != 3 or standart_ses.is_empty():
		return "Standart müzik ve sesler bulunamadı."
	for t: Dictionary in SesPaketleri.tanimlar():
		if _wav_dosyalari(str(t["muzik"])) != standart_muzik:
			return "%s paketinde her müzik parçası olmalı." % t["id"]
		if _wav_dosyalari(str(t["ses"])) != standart_ses:
			return "%s paketinde her ses olmalı." % t["id"]
	if str(Magaza.paketi("ses", "seyir").get("id", "")) != "gorunum_paketi":
		return "Seyir paketi görünüm paketiyle açılmalı."
	if str(Magaza.paketi("ses", "bozkir").get("id", "")) != "gorunum_paketi_2":
		return "Bozkır paketi görünüm paketi 2 ile açılmalı."
	if not Magaza.acik_mi("ses", "standart"):
		return "Standart ses paketi ücretsiz olmalı."
	return ""


func sina_kilitli_paket_standarda_duser() -> String:
	var eski_paket: String = Ayarlar.ses_paketi
	var eski_sahiplik: Dictionary = Magaza.sahip_olunanlar.duplicate()
	Magaza.sahip_olunanlar = {}
	Ayarlar.ses_paketi = "seyir"
	var hata: String = ""
	if SesPaketleri.secili().get("id", "") != "standart" or SesPaketleri.yol("muzik", "menu.wav") != "res://music/menu.wav":
		hata = "Kilitli paket seçiliyse standart kullanılmalı."
	elif SesPaketleri.sonraki() != "standart":
		hata = "Kilitli paket atlanmalı."
	Magaza.sahip_olunanlar = {"gorunum_paketi": true}
	if hata == "" and SesPaketleri.yol("ses", "click.wav") != "res://sounds/seyir/click.wav":
		hata = "Paket alınınca seyir sesleri kullanılmalı."
	Magaza.sahip_olunanlar = eski_sahiplik
	Ayarlar.ses_paketi = eski_paket
	return hata
