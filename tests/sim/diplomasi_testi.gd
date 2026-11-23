extends RefCounted
## Diplomasi (bkz. Diplomasi): saldırmazlık paktı, savunma ittifakı ve müttefiklerin savaşa
## girmesi, yakınlık, yapay zekânın kabul kuralları, oyuncuya teklifler ve kayıt.


func _oyun() -> Oyun:
	return Oyun.new(Dunya.yukle())


func sina_pakt_savas_ilanini_engeller() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	if not d.pakt_yap(oyun, "TUR", "GRC", 0):
		return "Pakt yapılabilmeli."
	if oyun.savas_ilan_et("TUR", "GRC", 0) or oyun.savas_ilan_et("GRC", "TUR", 0):
		return "Paktlı ülkeler birbirine savaş ilan edememeli."
	if d.pakt_kalan_gun("TUR", "GRC", 0) != d.pakt_suresi_gun:
		return "Pakt %d gün sürmeli." % d.pakt_suresi_gun
	d.gunu_isle(oyun, d.pakt_suresi_gun * 24)
	if d.pakt_var_mi("TUR", "GRC") or not oyun.savas_ilan_et("TUR", "GRC", d.pakt_suresi_gun * 24):
		return "Süresi dolan pakt kalkmalı, savaş ilan edilebilmeli."
	return ""


func sina_muttefik_savunma_savasina_girer() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	# Bulgaristan'a saldıran Türkiye'ye, Bulgaristan'ın müttefiki Fransa (komşu olmasa da) girer;
	# Türkiye ile paktı olan müttefik Almanya girmez.
	if not d.ittifak_kur(oyun, "BGR", "FRA") or not d.ittifak_kur(oyun, "BGR", "DEU"):
		return "İttifak kurulabilmeli."
	d.pakt_yap(oyun, "DEU", "TUR", 0)
	if not oyun.savas_ilan_et("TUR", "BGR", 0):
		return "Türkiye Bulgaristan'a savaş ilan edebilmeli."
	if not oyun.savasta_mi("FRA", "TUR"):
		return "Müttefik Fransa saldırgana karşı savaşa girmeli."
	if oyun.savasta_mi("DEU", "TUR"):
		return "Saldırganla paktı olan müttefik savaşa girmemeli."
	if oyun.savas_ilan_et("FRA", "BGR", 0):
		return "Müttefikler birbirine savaş ilan edememeli."
	return ""


func sina_muttefik_siniri_ve_cikis() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	var adaylar: Array[String] = ["FRA", "DEU", "ITA", "GBR", "NLD", "BEL"]
	for i: int in d.azami_muttefik:
		if not d.ittifak_kur(oyun, "ESP", adaylar[i]):
			return "İlk %d ittifak kurulabilmeli." % d.azami_muttefik
	if d.ittifak_kur(oyun, "ESP", "PRT"):
		return "Müttefik sınırı (%d) aşılmamalı." % d.azami_muttefik
	if not d.ittifaktan_cik(oyun, "ESP", adaylar[0]) or d.muttefik_mi("ESP", adaylar[0]) \
			or d.muttefikleri("ESP").size() != d.azami_muttefik - 1:
		return "İttifaktan çıkılabilmeli."
	return ""


func sina_yakinlik_gerekceleri() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	var t: Ticaret = oyun.ticaret
	for a: Dictionary in t.ulkenin_anlasmalari("TUR"):
		t._cikar(a)
	var bos: float = d.yakinlik(oyun, "TUR", "GEO", 0)
	t.anlasma_yap(oyun, "TUR", "GEO")
	if not is_equal_approx(d.yakinlik(oyun, "TUR", "GEO", 0) - bos, d.puan_ticaret):
		return "Ticaret anlaşması yakınlığı %+.0f artırmalı." % d.puan_ticaret
	# Ortak düşman: ikisi de Rusya'yla savaşta.
	oyun._savaslar[oyun._savas_anahtari("TUR", "RUS")] = 0
	oyun._savaslar[oyun._savas_anahtari("GEO", "RUS")] = 0
	oyun._savas_dizinini_kur()
	var ortak: float = d.yakinlik(oyun, "TUR", "GEO", 0)
	if ortak < bos + d.puan_ticaret + d.puan_ortak_dusman - 0.01:
		return "Ortak düşman yakınlığı artırmalı (%.0f)." % ortak
	t.ambargo_uygula(oyun, "TUR", "ARM")
	if d.yakinlik(oyun, "ARM", "TUR", 0) > d.puan_ambargo + 30.0:
		return "Ambargo yakınlığı düşürmeli."
	return ""


func sina_yapay_zeka_kabul_kurallari() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	# Ortak düşmanı ve ticareti olan iki ülke ittifak kurar; yakınlığı düşük olan kurmaz.
	oyun._savaslar[oyun._savas_anahtari("POL", "RUS")] = 0
	oyun._savaslar[oyun._savas_anahtari("LTU", "RUS")] = 0
	oyun._savas_dizinini_kur()
	var puan: float = d.yakinlik(oyun, "LTU", "POL", 0)
	var sonuc: String = d.teklif_et(oyun, "POL", "LTU", Diplomasi.ITTIFAK, 0)
	if (puan >= d.ittifak_esigi) != (sonuc == "kabul"):
		return "İttifak kabulü yakınlığa göre olmalı (yakınlık %.0f, sonuç %s)." % [puan, sonuc]
	oyun.ticaret.ambargo_uygula(oyun, "CHL", "ARG")
	if d.teklif_et(oyun, "CHL", "ARG", Diplomasi.ITTIFAK, 0) != "red":
		return "Ambargolu ülkeyle ittifak kurulmamalı."
	if d.teklif_et(oyun, "POL", "RUS", Diplomasi.PAKT, 0) != "red":
		return "Savaştaki ülkeyle pakt yapılmamalı."
	return ""


func sina_oyuncuya_diplomasi_teklifi() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	oyun.oyuncuyu_sec("TUR")
	if d.teklif_et(oyun, "GRC", "TUR", Diplomasi.PAKT, 0) != "teklif" or d.teklifler.size() != 1:
		return "Oyuncuya teklif bekleyen tekliflere girmeli."
	if not d.teklifi_yanitla(oyun, "GRC", Diplomasi.PAKT, true, 0) or not d.pakt_var_mi("GRC", "TUR"):
		return "Kabul edince pakt yapılmalı."
	d.teklif_et(oyun, "BGR", "TUR", Diplomasi.ITTIFAK, 0)
	d.teklifi_yanitla(oyun, "BGR", Diplomasi.ITTIFAK, false, 0)
	if d._oyuncuya_teklif_edilebilir("BGR", 24) or d.muttefik_mi("BGR", "TUR"):
		return "Reddedilen ülke hemen yeniden teklif etmemeli, ittifak kurulmamalı."
	d.teklif_et(oyun, "GEO", "TUR", Diplomasi.PAKT, 0)
	d.teklif_et(oyun, "ARM", "TUR", Diplomasi.PAKT, 0)
	if d._oyuncuya_teklif_edilebilir("IRN", 0):
		return "Oyuncuya en çok %d teklif beklemeli." % d.oyuncuya_azami_teklif
	return ""


## Barışta ordusu en güçlü kara komşusuna (müttefiklerin gücünün yarısı eklenerek) yeten ülke
## tümen kurmaz; müttefikinin gücü onu "yeterli" yapabilir.
func sina_ordu_yeterliyse_tumen_kurulmaz() -> String:
	var oyun: Oyun = _oyun()
	oyun._yz_fabrika_olasiligi = 0.0
	var d: Diplomasi = oyun.diplomasi
	var tehdit: float = 0.0
	for komsu: String in oyun.ticaret._kara_komsulari(oyun, "TUR"):
		tehdit = maxf(tehdit, d.guc(oyun, komsu))
	var kendi: float = d.guc(oyun, "TUR")
	if (kendi >= oyun._yz_baris_ordu_carpani * tehdit) != oyun._yz_ordu_yeterli_mi("TUR"):
		return "Ordu yeterliliği güç karşılaştırmasına göre olmalı."
	# Türkiye'nin gücünü sıfırlayıp çok güçlü bir müttefik verince ordu yeterli sayılmalı.
	d._guc_onbellegi["TUR"] = 0.0
	if oyun._yz_ordu_yeterli_mi("TUR"):
		return "Ordusu olmayan ülke yeterli sayılmamalı."
	d.ittifak_kur(oyun, "TUR", "USA")
	d._guc_onbellegi["USA"] = tehdit * 10.0
	if not oyun._yz_ordu_yeterli_mi("TUR"):
		return "Güçlü müttefik ordu yeterliliğine sayılmalı."
	oyun.hazineler["TUR"] = 10000.0
	oyun._baristaki_ulke_dusun("TUR", 0)
	if oyun.kuyruktaki_is_sayisi("TUR") != 0:
		return "Ordusu yeterli ülke tümen kurmamalı."
	return ""


func sina_teslimde_ve_kayitta_diplomasi() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	d.ittifak_kur(oyun, "TUR", "AZE")
	d.pakt_yap(oyun, "TUR", "IRN", 0)
	d.baris_yapildi("TUR", "GRC", 100)
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	var y: Diplomasi = yeni.diplomasi
	if not y.muttefik_mi("TUR", "AZE") or not y.pakt_var_mi("IRN", "TUR") or int(y.son_savaslar.get("GRC|TUR", -1)) != 100:
		return "Diplomasi kayıtta korunmalı."
	d.ulke_yok_oldu(oyun, "AZE")
	if d.muttefik_mi("TUR", "AZE") or not d.muttefikleri("TUR").is_empty():
		return "Teslim olan ülkenin ittifakları düşmeli."
	return ""
