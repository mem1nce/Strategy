extends RefCounted
## Mağaza (TASARIM.md 10e-2): kilitler, deneme ödemesi, sağlayıcısız yayın sürümü, kalıcılık.


func _hazirla() -> void:
	Magaza.sahip_olunanlar = {}
	Magaza.odeme = DenemeOdeme.new()


func sina_urun_tanimlari_gecerli() -> String:
	var temalar: Array = []
	for t: Dictionary in (VeriOkuyucu.sozluk_oku("res://data/map_themes.json")["temalar"] as Array):
		temalar.append(t["id"])
		if (t["ulkeler"] as Array).size() != 9:
			return "%s teması 9 ülke rengi içermeli." % t["id"]
	for u: Dictionary in Magaza.urunler():
		for id: Variant in ((u["acar"] as Dictionary).get("senaryo", []) as Array):
			if Senaryo.tanim(str(id)).is_empty():
				return "%s bilinmeyen senaryo açıyor: %s" % [u["id"], id]
		for id: Variant in ((u["acar"] as Dictionary).get("tema", []) as Array):
			if not temalar.has(id):
				return "%s bilinmeyen tema açıyor: %s" % [u["id"], id]
	return ""


func sina_ucretsizler_acik_ucretliler_kilitli() -> String:
	_hazirla()
	if not Magaza.acik_mi("senaryo", "serbest") or not Magaza.acik_mi("tema", "standart") \
			or not Magaza.acik_mi("tema", "kolay_ayirt"):
		return "Serbest oyun, standart tema ve kolay ayırt edilen tema ücretsiz olmalı."
	if Magaza.acik_mi("senaryo", "ates_cemberi") or Magaza.acik_mi("tema", "gece"):
		return "Ücretli içerik alınmadan kilitli olmalı."
	return ""


func sina_satin_alim_kilidi_acar() -> String:
	_hazirla()
	Magaza.odeme.satin_al("tema_paketi")
	if not Magaza.acik_mi("tema", "gece") or Magaza.acik_mi("senaryo", "ates_cemberi"):
		return "Tema paketi yalnızca temaları açmalı."
	Magaza.odeme.satin_al("tam_surum")
	if not Magaza.acik_mi("senaryo", "ates_cemberi"):
		return "Tam sürüm senaryoları açmalı."
	return ""


func sina_ayni_icerik_iki_kez_satilmaz() -> String:
	_hazirla()
	var sonuclar: Dictionary = {}
	Magaza.odeme.satin_al("tam_surum")
	for u: Dictionary in Magaza.urunler():
		sonuclar[u["id"]] = Magaza.zaten_acik_mi(u)
	_hazirla()
	if not sonuclar["tema_paketi"] or sonuclar["tam_surum"] or sonuclar["destek"]:
		return "Tam sürüm alınınca yalnızca tema paketi 'zaten var' olmalı: %s" % str(sonuclar)
	return ""


func sina_saglayici_yoksa_satis_yok() -> String:
	_hazirla()
	Magaza.odeme = Odeme.new()
	Magaza.odeme.satin_al("tam_surum")
	var sahip: bool = Magaza.sahip_mi("tam_surum")
	var hazir: bool = Magaza.odeme.hazir_mi()
	_hazirla()
	return "Sağlayıcı yokken ürün verilmemeli." if sahip or hazir else ""


func sina_sahiplik_dosyadan_okunur() -> String:
	_hazirla()
	Magaza.odeme.satin_al("tam_surum")
	Magaza.sahip_olunanlar = {}
	Magaza.yukle()
	var tamam: bool = Magaza.sahip_mi("tam_surum")
	(Magaza.odeme as DenemeOdeme).sifirla()
	Magaza.yukle()
	if not tamam or Magaza.sahip_mi("tam_surum"):
		return "Sahiplik dosyada kalmalı, sıfırlanınca silinmeli."
	return ""


func sina_harita_temasi_ayari_kalici() -> String:
	Ayarlar.harita_temasi = "kolay_ayirt"
	Ayarlar.kaydet()
	Ayarlar.harita_temasi = "standart"
	Ayarlar.yukle()
	var tamam: bool = Ayarlar.harita_temasi == "kolay_ayirt"
	Ayarlar.harita_temasi = "standart"
	Ayarlar.kaydet()
	return "" if tamam else "Harita teması ayarı kalıcı olmalı."


func sina_kilitli_tema_uygulanmaz() -> String:
	_hazirla()
	Ayarlar.harita_temasi = "gece"
	HaritaPaleti.temayi_uygula()
	var kilitliyken: String = HaritaPaleti.tema()["id"]
	Magaza.odeme.satin_al("tema_paketi")
	HaritaPaleti.temayi_uygula()
	var alininca: String = HaritaPaleti.tema()["id"]
	_hazirla()
	Ayarlar.harita_temasi = "standart"
	HaritaPaleti.temayi_uygula()
	if kilitliyken != "standart" or alininca != "gece":
		return "Kilitli tema standarda düşmeli, alınınca uygulanmalı: %s / %s" % [kilitliyken, alininca]
	return ""


func sina_satis_kapaliyken_her_sey_acik() -> String:
	_hazirla()
	Magaza.satis_acik = false
	var kapali: Array[String] = []
	for u: Dictionary in Magaza.urunler():
		var acar: Dictionary = u["acar"]
		for tur: String in acar:
			for id: Variant in (acar[tur] as Array):
				if not Magaza.acik_mi(tur, str(id)):
					kapali.append(str(id))
	Magaza.satis_acik = true
	return "" if kapali.is_empty() else "Satış kapalıyken kilitli kalan: %s" % str(kapali)
