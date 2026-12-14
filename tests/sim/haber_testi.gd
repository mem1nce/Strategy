extends RefCounted
## Dünya haberleri (TASARIM.md 12a) ve oyun özeti (12).


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun._rng.seed = 4
	oyun.oyuncuyu_sec("TUR")
	return oyun


## Ülkenin bütün bölgelerini (başkenti en son) `galip`e devreder.
func _isgal_et(oyun: Oyun, ulke_id: String, galip: String, saat: int) -> void:
	var baskent: String = oyun.dunya.ulkeler[ulke_id].baskent_bolgesi
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id).duplicate():
		if bolge.id != baskent and bolge.sahip == ulke_id:
			oyun._bolgeyi_devret(bolge, galip, saat)
	if oyun.dunya.bolgeler[baskent].sahip == ulke_id:
		oyun._bolgeyi_devret(oyun.dunya.bolgeler[baskent], galip, saat)


func _turler(oyun: Oyun) -> Array[String]:
	var sonuc: Array[String] = []
	for haber: Dictionary in oyun.haberler.liste:
		sonuc.append(str(haber["tur"]))
	return sonuc


func sina_savas_baris_ve_teslim_haber_olur() -> String:
	var oyun: Oyun = _oyun()
	var gelen: Array[Dictionary] = []
	oyun.haber_eklendi.connect(func(haber: Dictionary) -> void: gelen.append(haber))
	oyun.savas_ilan_et("FRA", "ITA", 100)
	if not _turler(oyun).has(Haberler.SAVAS) or not str(gelen[0]["metin"]).contains("İtalya"):
		return "Savaş ilanı haber olmalı."
	oyun._barisi_uygula("FRA", "ITA", 200)
	if oyun.haberler.liste[0]["tur"] != Haberler.BARIS or int(oyun.haberler.liste[0]["saat"]) != 200:
		return "Barış en üstte, kendi saatiyle durmalı."
	oyun._savasa_gir("DEU", "CHE", 300)
	_isgal_et(oyun, "CHE", "DEU", 400)
	if not _turler(oyun).has(Haberler.TESLIM):
		return "Teslim haber olmalı."
	if gelen.size() != oyun.haberler.liste.size():
		return "Her haber bir kez yayılmalı."
	return ""


func sina_liste_sinirlidir() -> String:
	var oyun: Oyun = _oyun()
	for i: int in Haberler.AZAMI + 20:
		oyun.haberler.ekle(oyun, Haberler.OLAY, "Haber %d" % i, "", [], i)
	if oyun.haberler.liste.size() != Haberler.AZAMI:
		return "En çok %d haber tutulmalı." % Haberler.AZAMI
	return "" if oyun.haberler.liste[0]["saat"] == Haberler.AZAMI + 19 else "En yeni haber en başta olmalı."


func sina_cevre_ve_serit() -> String:
	var oyun: Oyun = _oyun()
	var komsu: Dictionary = {"tur": Haberler.SAVAS, "ulkeler": ["GRC", "BGR"]}
	var uzak: Dictionary = {"tur": Haberler.SAVAS, "ulkeler": ["ARG", "URY"]}
	var uzak_teslim: Dictionary = {"tur": Haberler.TESLIM, "ulkeler": ["ARG", "URY"]}
	var kendi: Dictionary = {"tur": Haberler.SAVAS, "ulkeler": ["GRC", "TUR"]}
	if not Haberler.yakin_mi(oyun, komsu) or Haberler.yakin_mi(oyun, uzak):
		return "Komşu yakın, Arjantin uzak olmalı."
	if not Haberler.seritte_mi(oyun, komsu) or Haberler.seritte_mi(oyun, uzak):
		return "Komşunun savaşı şeritte görünmeli, uzaktaki savaş görünmemeli."
	if not Haberler.seritte_mi(oyun, uzak_teslim):
		return "Uzaktaki teslim şeritte görünmeli."
	return "" if not Haberler.seritte_mi(oyun, kendi) else "Kendi olayların şeritte yinelenmemeli."


## Teslim olan ülkenin savaşları biter (galip sonsuza dek savaş bakımı ödemesin).
func sina_teslim_olanla_savas_biter() -> String:
	var oyun: Oyun = _oyun()
	oyun._savasa_gir("TUR", "GEO", 0)
	_isgal_et(oyun, "GEO", "TUR", 100)
	if oyun.savasta_mi("TUR", "GEO") or oyun._ulkenin_savasta_mi("TUR"):
		return "Teslim olan ülkeyle savaş bitmeli."
	if int(oyun.sayaclar.get("savas", 0)) != 1 or int(oyun.sayaclar.get("savas_kazanilan", 0)) != 1:
		return "Bir savaş ve bir galibiyet sayılmalı: %s" % str(oyun.sayaclar)
	return ""


func sina_baris_sonucu_sayilir() -> String:
	var oyun: Oyun = _oyun()
	oyun._savasa_gir("TUR", "GRC", 0)
	oyun.savas_kayiplari["GRC>TUR"] = 3
	oyun.savas_kayiplari["TUR>GRC"] = 1
	oyun._barisi_uygula("GRC", "TUR", 100)
	oyun._savasa_gir("TUR", "BGR", 0)
	oyun.savas_kayiplari["TUR>BGR"] = 1
	oyun._barisi_uygula("TUR", "BGR", 100)
	oyun._savasa_gir("TUR", "IRN", 0)
	oyun._barisi_uygula("TUR", "IRN", 100)
	if int(oyun.sayaclar.get("savas_kazanilan", 0)) != 1 or int(oyun.sayaclar.get("savas_kaybedilen", 0)) != 1 \
			or int(oyun.sayaclar.get("savas", 0)) != 3:
		return "3 savaş, 1 kazanılan, 1 kaybedilen olmalı: %s" % str(oyun.sayaclar)
	return ""


func sina_tarihce_seyrelir() -> String:
	var oyun: Oyun = _oyun()
	if oyun.tarihce.noktalar.size() != 1:
		return "Ülke seçilince ilk nokta alınmalı."
	for i: int in Tarihce.AZAMI_NOKTA:
		oyun.tarihce.kaydet(oyun, (i + 1) * 24 * 15)
	if oyun.tarihce.noktalar.size() > Tarihce.AZAMI_NOKTA or oyun.tarihce.aralik_gun != Tarihce.ILK_ARALIK_GUN * 2:
		return "Sınırı geçince noktalar seyrelmeli, aralık iki katına çıkmalı."
	return "" if int(oyun.tarihce.noktalar[0]["saat"]) == 0 else "İlk nokta silinmemeli."


func sina_ozet_ve_kayit() -> String:
	var oyun: Oyun = _oyun()
	oyun.savas_ilan_et("TUR", "GEO", 24)
	_isgal_et(oyun, "GEO", "TUR", 48)
	oyun.simdiki_saat = 48
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.haberler.liste.size() != oyun.haberler.liste.size() or yeni.simdiki_saat != 48:
		return "Haberler ve saat kayıttan gelmeli."
	var ozet: Dictionary = yeni.tarihce.ozet(yeni, 72)
	if int(ozet["son"]["bolge"]) <= int(ozet["ilk"]["bolge"]) or (ozet["noktalar"] as Array).size() != 2:
		return "Özet büyümeyi göstermeli."
	_isgal_et(yeni, "TUR", "GRC", 100)
	var son: Dictionary = Tarihce.durum(yeni, 120)
	return "" if int(son["bolge"]) == 0 and int(son["sira"]) == 0 else "Teslim olan oyuncunun durumu sıfır olmalı."
