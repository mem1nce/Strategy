extends RefCounted
## Özel kurallar (TASARIM.md 5d).


func _oyun(kurallar: Dictionary) -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	OzelKurallar.uygula(oyun, kurallar)
	return oyun


func sina_veri_dosyasi_gecerli() -> String:
	var tanimlar: Array[Dictionary] = OzelKurallar.tanimlar()
	if tanimlar.size() < 4:
		return "En az dört kural olmalı."
	for t: Dictionary in tanimlar:
		var id: String = str(t.get("id", ""))
		var varsayilan_var: bool = false
		for s: Dictionary in (t.get("secenekler", []) as Array):
			for alan: String in ["id", "ad", "aciklama", "deger"]:
				if not s.has(alan):
					return "%s: seçenekte %s yok." % [id, alan]
			varsayilan_var = varsayilan_var or s["id"] == t.get("varsayilan", "")
		if not varsayilan_var:
			return "%s: varsayılan seçenek yok." % id
		if not FileAccess.file_exists("res://art/icons/%s.svg" % str(t.get("simge", ""))):
			return "%s: simge yok." % id
	return ""


func sina_temizle_varsayilani_ve_bilinmeyeni_atar() -> String:
	var sonuc: Dictionary[String, String] = OzelKurallar.temizle({"ekonomi_hizi": "normal", "savas_sikligi": "cok",
		"yok_boyle": "x", "baris": "bilinmeyen"})
	if sonuc != {"savas_sikligi": "cok"}:
		return "Yalnızca varsayılandan farklı ve geçerli seçim kalmalı: %s" % sonuc
	return ""


func sina_varsayilan_oyunda_ozel_kural_yok() -> String:
	var oyun: Oyun = _oyun({})
	if oyun.ozel_kurallar_var_mi():
		return "Varsayılan oyunda özel kural olmamalı."
	for id: String in ["ekonomi_hizi", "savas_sikligi", "baris"]:
		if not is_equal_approx(oyun.kural_degeri(id), 1.0):
			return "%s varsayılanı 1 olmalı." % id
	if oyun.kural_degeri("esit_baslangic") != 0.0:
		return "Eşit başlangıç varsayılanda kapalı olmalı."
	return ""


func sina_ekonomi_hizi_geliri_carpar() -> String:
	var normal: Oyun = _oyun({})
	var hizli: Oyun = _oyun({"ekonomi_hizi": "hizli"})
	var yavas: Oyun = _oyun({"ekonomi_hizi": "yavas"})
	var g: float = normal.ulkenin_geliri("DEU", 0)
	if not is_equal_approx(hizli.ulkenin_geliri("DEU", 0), g * 2.0):
		return "Hızlı ekonomide gelir iki kat olmalı."
	if not is_equal_approx(yavas.ulkenin_geliri("DEU", 0), g * 0.5):
		return "Yavaş ekonomide gelir yarı olmalı."
	return ""


func sina_esit_baslangic() -> String:
	var oyun: Oyun = _oyun({"esit_baslangic": "acik"})
	var sayilar: Dictionary[String, int] = {}
	for birlik: Birlik in oyun.birlikler:
		sayilar[birlik.sahip] = sayilar.get(birlik.sahip, 0) + 1
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if oyun.dunya.ulkenin_bolge_sayisi(ulke.id) > 0 and sayilar.get(ulke.id, 0) != 3:
			return "%s: 3 tümen olmalı, %d." % [ulke.id, sayilar.get(ulke.id, 0)]
	var hazine: float = float(oyun.hazineler["USA"])
	for ulke_id: String in oyun.hazineler:
		if not is_equal_approx(float(oyun.hazineler[ulke_id]), hazine):
			return "Bütün hazineler eşit olmalı."
	if not oyun.donanma.filolar.is_empty() or not oyun.hava.kanatlar.is_empty():
		return "Filo ve hava kanadı kalmamalı."
	return ""


func sina_barissiz_dunyada_baris_olmaz() -> String:
	var oyun: Oyun = _oyun({"baris": "yok"})
	oyun.oyuncuyu_sec("TUR")
	oyun.savas_ilan_et("TUR", "GRC", 0)
	var sart: Dictionary = oyun.baris.sart_ozeti(oyun, "TUR", "GRC", 0, 0, 24 * 400)
	if bool(sart["kabul"]) or str(sart["engel"]) == "":
		return "Barış reddedilmeli ve nedeni yazmalı."
	if oyun.baris_teklif_et("TUR", "GRC", 24 * 400):
		return "Oyuncu barış yapamamalı."
	# Uzak iki YZ ülkesi olağan kuralda bir süre sonra kendiliğinden barışır; burada barışmamalı.
	oyun._savasa_gir("ARG", "NOR", 0)
	oyun._yz_baris_dusun("ARG", 24 * 2000)
	if not oyun.savasta_mi("ARG", "NOR"):
		return "Yapay zekâ da barış yapmamalı."
	var olagan: Oyun = _oyun({})
	olagan._savasa_gir("ARG", "NOR", 0)
	olagan._yz_baris_dusun("ARG", 24 * 2000)
	if olagan.savasta_mi("ARG", "NOR"):
		return "Olağan kuralda uzak savaş barışla bitmeli (sınamanın dayanağı)."
	return ""


func sina_ozel_kuralla_basarim_acilmaz() -> String:
	Basarimlar.acilanlar = {}
	var oyun: Oyun = _oyun({"savas_sikligi": "az"})
	oyun.oyuncuyu_sec("TUR")
	oyun.sayaclar["ele_gecirilen"] = 100
	if not Basarimlar.denetle(oyun).is_empty():
		Basarimlar.acilanlar = {}
		return "Özel kurallı oyunda başarım açılmamalı."
	var olagan: Oyun = _oyun({})
	olagan.oyuncuyu_sec("TUR")
	olagan.sayaclar["ele_gecirilen"] = 100
	var acilan: int = Basarimlar.denetle(olagan).size()
	Basarimlar.acilanlar = {}
	if acilan == 0:
		return "Olağan oyunda başarım açılmalı (sınamanın dayanağı)."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun({"ekonomi_hizi": "hizli", "baris": "yok"})
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.kurallar != {"ekonomi_hizi": "hizli", "baris": "yok"}:
		return "Kurallar kayıttan gelmeli: %s" % yeni.kurallar
	if not is_equal_approx(yeni.ulkenin_geliri("DEU", 0), oyun.ulkenin_geliri("DEU", 0)):
		return "Yüklenen oyunda ekonomi hızı uygulanmalı."
	return ""


func sina_kilitler() -> String:
	Magaza.sahip_olunanlar = {}
	if not Magaza.acik_mi("kural", "ekonomi_hizi"):
		return "Ekonomi hızı ücretsiz olmalı."
	if Magaza.acik_mi("kural", "baris"):
		return "Barış kuralı kilitli olmalı."
	var hata: String = ""
	for urun: String in ["ozel_kurallar", "tam_surum"]:
		Magaza.sahip_olunanlar = {urun: true}
		for id: String in ["savas_sikligi", "esit_baslangic", "baris"]:
			if not Magaza.acik_mi("kural", id):
				hata = "%s, %s kuralını açmalı." % [urun, id]
	Magaza.sahip_olunanlar = {}
	return hata
