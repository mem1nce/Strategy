extends RefCounted
## Barış şartları (TASARIM.md 8d) ile istikrar ve isyan (8e).


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	return oyun


func _tumen(oyun: Oyun, sahip: String, bolge_id: String, guc: float = 100.0) -> Birlik:
	var birlik: Birlik = Birlik.new()
	birlik.sahip = sahip
	birlik.bolge_id = bolge_id
	birlik.guc = guc
	oyun.birlikler.append(birlik)
	return birlik


func _savas(oyun: Oyun, a: String, b: String) -> void:
	oyun._savasa_gir(a, b, 0)


func sina_savas_puani_bolge_ve_gucle_artar() -> String:
	var oyun: Oyun = _oyun()
	_savas(oyun, "TUR", "GRC")
	var once: float = oyun.baris.savas_puani(oyun, "TUR", "GRC", 0)
	if not is_equal_approx(once, -oyun.baris.savas_puani(oyun, "GRC", "TUR", 0)):
		return "Puan iki yönde eşit ve ters olmalı."
	oyun.savas_kayiplari["GRC>TUR"] = 2
	var bolgeli: float = oyun.baris.savas_puani(oyun, "TUR", "GRC", 0)
	if not is_equal_approx(bolgeli, clampf(once + 2.0 * oyun.baris.bolge_puani, -100.0, 100.0)):
		return "Ele geçirilen her bölge puana %d katmalı: %.1f -> %.1f" % [roundi(oyun.baris.bolge_puani), once, bolgeli]
	var yorgun: float = oyun.baris.savas_puani(oyun, "TUR", "GRC", oyun.baris.uzun_savas_gun * 24)
	if not is_equal_approx(yorgun, clampf(bolgeli + oyun.baris.uzun_savas_indirimi, -100.0, 100.0)):
		return "Uzun savaşta yorgunluk payı eklenmeli."
	return ""


func sina_bolge_ve_tazminat_istenir() -> String:
	var oyun: Oyun = _oyun()
	_savas(oyun, "TUR", "GRC")
	_tumen(oyun, "TUR", "TUR_1", 100000.0)
	oyun.savas_kayiplari["GRC>TUR"] = 1
	var grc_once: int = oyun.dunya.ulkenin_bolge_sayisi("GRC")
	var sart: Dictionary = oyun.baris.sart_ozeti(oyun, "TUR", "GRC", 10, 1, 0)
	if (sart["bolgeler"] as Array).size() != 1 or not bool(sart["kabul"]):
		return "Çok güçlü Türkiye'nin 1 bölge + %%10 şartı kabul edilmeli: %s" % str(sart)
	var istenen: String = sart["bolgeler"][0]
	var grc_tumeni: Birlik = _tumen(oyun, "GRC", istenen)
	if not oyun.baris_teklif_et("TUR", "GRC", 0, 10, 1):
		return "Teklif kabul edilmeli."
	if oyun.dunya.bolgeler[istenen].sahip != "TUR" or oyun.dunya.ulkenin_bolge_sayisi("GRC") != grc_once - 1:
		return "İstenen bölge Türkiye'ye geçmeli."
	if grc_tumeni.bolge_id == istenen and oyun.birlikler.has(grc_tumeni):
		return "Devredilen bölgedeki Yunan tümeni çekilmeli."
	if oyun.savasta_mi("TUR", "GRC") or oyun.ekonomi.tazminatlar.size() != 1 \
			or oyun.ekonomi.tazminatlar[0]["oduyen"] != "GRC" or not is_equal_approx(float(oyun.ekonomi.tazminatlar[0]["oran"]), 0.1):
		return "Savaş bitmeli ve Yunanistan %%10 tazminat ödemeli: %s" % str(oyun.ekonomi.tazminatlar)
	if oyun.savas_kayiplari.has("GRC>TUR"):
		return "Barışta devredilen bölge savaş kaybı sayılmamalı."
	if oyun.diplomasi.pakt_var_mi("TUR", "GRC") or oyun.savas_ilan_et("TUR", "GRC", 1):
		return "Barıştan sonra ateşkes sürmeli (pakt kurulmadan); hemen yeni savaş ilan edilememeli."
	if not oyun.diplomasi.savas_ilan_edilebilir_mi("TUR", "GRC", oyun.diplomasi.ateskes_gun * 24):
		return "Ateşkes bitince savaş ilan edilebilmeli."
	return ""


func sina_baristan_sonra_muharebe_durur_tumen_eve_doner() -> String:
	var oyun: Oyun = _oyun()
	oyun.birlikler.clear()
	_savas(oyun, "TUR", "GRC")
	var saldiran: Birlik = _tumen(oyun, "TUR", "GRC_1")
	var savunan: Birlik = _tumen(oyun, "GRC", "GRC_1")
	oyun._muharebeleri_isle(1)
	if savunan.guc >= 100.0:
		return "Savaşta muharebe olmalı."
	oyun._barisi_uygula("TUR", "GRC", 1)
	var guc: float = savunan.guc
	oyun._muharebeleri_isle(2)
	if savunan.guc != guc or saldiran.guc <= 0.0:
		return "Barıştan sonra muharebe durmalı."
	oyun._yabanci_topraktakileri_isle(24)
	if saldiran.hedef_bolge_id == "" or oyun.dunya.bolgeler[saldiran.hedef_bolge_id].sahip != "TUR":
		return "Barıştan sonra yabancı topraktaki tümen eve yürümeli (%s)." % saldiran.hedef_bolge_id
	if savunan.hedef_bolge_id != "":
		return "Kendi toprağındaki tümen yerinde kalmalı."
	return ""


func sina_savunmasiz_dusman_bolgesindeki_tumen_orayi_alir() -> String:
	var oyun: Oyun = _oyun()
	oyun.birlikler.clear()
	_savas(oyun, "TUR", "GRC")
	_tumen(oyun, "TUR", "GRC_2")
	oyun._yabanci_topraktakileri_isle(24)
	if oyun.dunya.bolgeler["GRC_2"].sahip != "TUR":
		return "Savunmasız düşman bölgesinde duran tümen orayı almalı."
	return ""


func sina_puan_yetmezse_reddedilir_odeyerek_kabul() -> String:
	var oyun: Oyun = _oyun()
	_savas(oyun, "TUR", "GRC")
	_tumen(oyun, "GRC", "GRC_1", 100000.0)
	if oyun.baris_teklif_et("TUR", "GRC", 0, 0, 0):
		return "Çok geride olanın beyaz barışı reddedilmeli."
	if oyun.baris_teklif_et("TUR", "GRC", 0, 30, 0):
		return "Geride olanın tazminat istemesi reddedilmeli."
	# Geride olan Türkiye bölge verip tazminat öderse (puanı karşılarsa) kabul edilir.
	var sart: Dictionary = oyun.baris.yz_teklifi(oyun, "TUR", "GRC", 0)
	if sart.is_empty():
		return "Karşılanabilir bir teklif bulunmalı (puan %.1f)." % oyun.baris.savas_puani(oyun, "TUR", "GRC", 0)
	if int(sart["tazminat"]) >= 0 or int(sart["bolge"]) > 0 or not bool(sart["kabul"]):
		return "YZ teklifi ödeme/verme içermeli: %s" % str(sart)
	var verilen: Array = sart["bolgeler"]
	if not oyun.baris_teklif_et("TUR", "GRC", 0, int(sart["tazminat"]), int(sart["bolge"])):
		return "YZ'nin bulduğu teklif kabul edilmeli."
	for bolge_id: String in verilen:
		if oyun.dunya.bolgeler[bolge_id].sahip != "GRC":
			return "Verilen bölge Yunanistan'a geçmeli."
	return ""


func sina_yz_kazanan_yeterince_alinca_baris_ister() -> String:
	var oyun: Oyun = _oyun()
	oyun.diplomasi.kukla_yz_olasilik = 0.0  # Kukla isteği kukla_testi'nde.
	_savas(oyun, "IRN", "IRQ")
	_tumen(oyun, "IRN", "IRN_1", 100000.0)
	var gereken: int = maxi(1, ceili(oyun.dunya.ulkeler["IRQ"].baslangic_bolgeleri.size() * oyun.baris.yz_doyma_orani))
	oyun.savas_kayiplari["IRQ>IRN"] = gereken - 1
	oyun._yz_baris_dusun("IRN", oyun.baris.yz_asgari_gun * 24)
	if not oyun.savasta_mi("IRN", "IRQ"):
		return "Yeterince toprak almadan kazanan barış istememeli."
	oyun.savas_kayiplari["IRQ>IRN"] = gereken
	var irak_once: int = oyun.dunya.ulkenin_bolge_sayisi("IRQ")
	oyun._yz_baris_dusun("IRN", oyun.baris.yz_asgari_gun * 24)
	if oyun.savasta_mi("IRN", "IRQ"):
		return "Yeterince toprak alan kazanan barış istemeli."
	if oyun.dunya.ulkenin_bolge_sayisi("IRQ") >= irak_once:
		return "Çok önde olan kazanan barışta bölge de almalı."
	return ""


func sina_devredilecek_bolgeler_baskenti_icermez() -> String:
	var oyun: Oyun = _oyun()
	var bolgeler: Array[String] = oyun.baris.devredilecek_bolgeler(oyun, "GRC", "TUR", 3, 0)
	var baskent: String = oyun.dunya.ulkeler["GRC"].baskent_bolgesi
	if bolgeler.is_empty() or bolgeler.has(baskent):
		return "Sınır bölgeleri verilmeli, başkent verilmemeli: %s" % str(bolgeler)
	for bolge_id: String in bolgeler:
		var komsu_mu: bool = false
		for k: String in oyun.dunya.bolgeler[bolge_id].kara_komsulari:
			if oyun.dunya.bolgeler[k].sahip == "TUR":
				komsu_mu = true
		if not komsu_mu:
			return "%s Türkiye'ye komşu değil." % bolge_id
	return ""


func sina_yz_kaybeden_baris_ister() -> String:
	var oyun: Oyun = _oyun()
	_savas(oyun, "IRN", "IRQ")
	_tumen(oyun, "IRN", "IRN_1", 100000.0)
	oyun.savas_kayiplari["IRQ>IRN"] = 2
	oyun._yz_baris_dusun("IRQ", (oyun.baris.yz_asgari_gun - 1) * 24)
	if not oyun.savasta_mi("IRN", "IRQ"):
		return "En az %d gün dolmadan YZ barış istememeli." % oyun.baris.yz_asgari_gun
	oyun._yz_baris_dusun("IRQ", oyun.baris.yz_asgari_gun * 24)
	if oyun.savasta_mi("IRN", "IRQ"):
		return "Çok geride kalan Irak barış istemeli ve İran kabul etmeli."
	return ""


func sina_istikrar_hedefi_ve_gelir() -> String:
	var oyun: Oyun = _oyun()
	var ist: Istikrar = oyun.istikrar
	var baris: float = float(ist.hedef_ayrintisi(oyun, "TUR")["hedef"])
	if not is_equal_approx(baris, ist.taban + ist.baris_bonusu):
		return "Barıştaki borçsuz ülkenin hedefi %.0f olmalı (%.1f)." % [ist.taban + ist.baris_bonusu, baris]
	_savas(oyun, "TUR", "GRC")
	oyun.hazineler["TUR"] = -100.0
	var kotu: float = float(ist.hedef_ayrintisi(oyun, "TUR")["hedef"])
	if not is_equal_approx(kotu, ist.taban - ist.savas_cezasi - ist.borc_cezasi):
		return "Savaşta ve borçlu ülkenin hedefi düşmeli (%.1f)." % kotu
	var once: float = ist.deger("TUR")
	oyun.gun_basladi(24)
	if not is_equal_approx(ist.deger("TUR"), once - ist.gunluk_degisim):
		return "İstikrar günde %.0f yaklaşmalı: %.1f -> %.1f" % [ist.gunluk_degisim, once, ist.deger("TUR")]
	ist.degerler["TUR"] = 100.0
	if not is_equal_approx(ist.gelir_carpani("TUR"), 1.0 + ist.gelir_etkisi * (100.0 - ist.taban) / 100.0):
		return "İstikrar geliri artırmalı."
	ist.degerler["TUR"] = ist.taban
	if not is_equal_approx(ist.gelir_carpani("TUR"), 1.0):
		return "Taban istikrarda gelir değişmemeli."
	return ""


func sina_isyan_cikar_bastirilir_ve_koparir() -> String:
	var oyun: Oyun = _oyun()
	var bolge: Bolge = null
	for b: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		if b.id != oyun.dunya.ulkeler["GRC"].baskent_bolgesi:
			bolge = b
			break
	oyun._bolgeyi_devret(bolge, "TUR", 0)
	for birlik: Birlik in oyun.bolgedeki_birlikler(bolge.id):
		oyun.birlikler.erase(birlik)
	# Zar hep 0: tümensiz yabancı bölgede isyan çıkar.
	oyun.istikrar.gunu_isle(oyun, 24, func() -> float: return 0.0)
	if bolge.isyan <= 0.0:
		return "Tümensiz yabancı bölgede isyan çıkmalı."
	if oyun.bolge_sanayisi(bolge, 24) != 0.0:
		return "İsyandaki bölge üretmemeli."
	var asker: Birlik = _tumen(oyun, "TUR", bolge.id)
	var gun: int = 2
	while bolge.isyan > 0.0 and gun < 50:
		oyun.istikrar.gunu_isle(oyun, gun * 24, func() -> float: return 1.0)
		gun += 1
	if bolge.isyan > 0.0:
		return "Tümen isyanı bastırmalı."
	oyun.birlikler.erase(asker)
	bolge.isyan = 99.0
	oyun.istikrar.gunu_isle(oyun, gun * 24, func() -> float: return 1.0)
	if bolge.sahip != "GRC" or bolge.isyan != 0.0:
		return "100'e varan isyan bölgeyi ev sahibine geri vermeli (sahip %s)." % bolge.sahip
	return ""


func sina_yz_isyana_tumen_gonderir() -> String:
	var oyun: Oyun = _oyun()
	var bolge: Bolge = null
	var komsu: String = ""
	for b: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		for k: String in b.kara_komsulari:
			if oyun.dunya.bolgeler[k].sahip == "TUR":
				bolge = b
				komsu = k
		if bolge != null:
			break
	oyun._bolgeyi_devret(bolge, "TUR", 0)
	for birlik: Birlik in oyun.bolgedeki_birlikler(bolge.id):
		oyun.birlikler.erase(birlik)
	_tumen(oyun, "TUR", komsu)
	bolge.isyan = 10.0
	oyun._yz_isyan_dusun("TUR", 0)
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "TUR" and birlik.hedef_bolge_id == bolge.id:
			return ""
	return "YZ komşu bölgedeki bir tümenini isyana göndermeli."


func sina_istikrar_ve_isyan_kayitta_korunur() -> String:
	var oyun: Oyun = _oyun()
	oyun.istikrar.degerler["TUR"] = 42.0
	oyun.dunya.bolgeler["GRC_2"].isyan = 37.0
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	if not is_equal_approx(yeni.istikrar.deger("TUR"), 42.0) or not is_equal_approx(yeni.dunya.bolgeler["GRC_2"].isyan, 37.0):
		return "İstikrar ve isyan kayıtta korunmalı."
	return ""
