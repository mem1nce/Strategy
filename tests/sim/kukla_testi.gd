extends RefCounted
## Kukla devlet (TASARIM.md 8l).


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	return oyun


func sina_baris_sarti_kukla_yapar() -> String:
	var oyun: Oyun = _oyun()
	oyun._savasa_gir("TUR", "GRC", 0)
	var d: Diplomasi = oyun.diplomasi
	var sart: Dictionary = oyun.baris.sart_ozeti(oyun, "TUR", "GRC", 20, 0, 0, true)
	if int(sart["tazminat"]) != 0 or not is_equal_approx(float(sart["bedel"]), d.kukla_bedeli):
		return "Kukla şartında tazminat sıfır, bedel kukla bedeli olmalı (%.1f)." % float(sart["bedel"])
	oyun.savas_kayiplari["GRC>TUR"] = 8
	if not oyun.baris_teklif_et("TUR", "GRC", 0, 0, 0, true):
		return "Puanı yeten kukla teklifi kabul edilmeli."
	if d.efendisi("GRC") != "TUR" or not d.muttefik_mi("TUR", "GRC") or oyun.savasta_mi("TUR", "GRC"):
		return "Kaybeden teklif edenin kuklası ve müttefiki olmalı, savaş bitmeli."
	if d.ittifak_sayisi("TUR") != 0:
		return "Kukla ilişkisi ittifak sınırına girmemeli."
	return ""


func sina_kukla_savas_acamaz_efendisine_katilir() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	d.kukla_yap(oyun, "TUR", "GRC")
	if oyun.savas_ilan_et("GRC", "BGR", 0):
		return "Kukla kendi başına savaş ilan edememeli."
	if not oyun.savas_ilan_et("TUR", "SYR", 0) or not oyun.savasta_mi("GRC", "SYR"):
		return "Efendi savaş açınca kukla da savaşa girmeli."
	oyun._barisi_uygula("TUR", "SYR", 24)
	if oyun.savasta_mi("GRC", "SYR"):
		return "Efendi barış yapınca kukla da barış yapmalı."
	if not oyun.savas_ilan_et("BGR", "GRC", 30 * 24) or not oyun.savasta_mi("TUR", "BGR"):
		return "Kuklaya saldırılınca efendi savunmaya girmeli."
	return ""


func sina_kukla_yapilamayan_durumlar() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	d.kukla_yap(oyun, "TUR", "GRC")
	oyun._savasa_gir("BGR", "GRC", 0)
	if str(oyun.baris.sart_ozeti(oyun, "BGR", "GRC", 0, 0, 0, true)["engel"]) == "":
		return "Zaten kukla olan ülke yeniden kukla yapılamamalı."
	oyun._savasa_gir("GRC", "TUR", 0)
	if d.kukla_yap(oyun, "GRC", "TUR") or d.ittifak_kurulabilir_mi(oyun, "GRC", "BGR"):
		return "Kukla kukla edinememeli, ittifak kuramamalı."
	return ""


func sina_gelir_payi_odenir() -> String:
	var oyun: Oyun = _oyun()
	oyun.diplomasi.kukla_yap(oyun, "TUR", "GRC")
	oyun.ekonomi.gunu_isle(oyun, 24)
	var odenen: float = float(oyun.ekonomi.kalemler["GRC"].get("kukla_odeme", 0.0))
	var alinan: float = float(oyun.ekonomi.kalemler["TUR"].get("kukla", 0.0))
	if odenen <= 0.0 or not is_equal_approx(odenen, alinan):
		return "Kukla gelirinin payını efendisine ödemeli (%.2f / %.2f)." % [odenen, alinan]
	var gelir: float = float(oyun.ekonomi.kalemler["GRC"]["sanayi"])
	if odenen > gelir:
		return "Pay gelirden büyük olmamalı."
	return ""


func sina_bagimsizlik_ve_teslim() -> String:
	var oyun: Oyun = _oyun()
	var d: Diplomasi = oyun.diplomasi
	d.kukla_yap(oyun, "TUR", "GRC")
	d.gunu_isle(oyun, 24)
	if d.bagimsizlik("GRC") <= 0.0:
		return "Bağımsızlık isteği her gün artmalı."
	d.kuklalar["GRC"]["bagimsizlik"] = 99.99
	d.gunu_isle(oyun, 48)
	if d.kukla_mi("GRC") or d.muttefik_mi("TUR", "GRC"):
		return "Bağımsızlık 100 olunca kukla ilişkisi ve ittifak bitmeli."
	d.kukla_yap(oyun, "TUR", "GRC")
	d.ulke_yok_oldu(oyun, "TUR")
	if d.kukla_mi("GRC"):
		return "Efendi teslim olunca kukla serbest kalmalı."
	d.kukla_yap(oyun, "BGR", "GRC")
	if not d.ittifaktan_cik(oyun, "BGR", "GRC") or d.kukla_mi("GRC"):
		return "Efendi bağımsızlık verince ilişki bitmeli."
	return ""


func sina_yz_kazanan_kukla_isteyebilir() -> String:
	var oyun: Oyun = _oyun()
	oyun.diplomasi.kukla_yz_olasilik = 1.0
	oyun._savasa_gir("IRN", "IRQ", 0)
	var b: Birlik = Birlik.new()
	b.sahip = "IRN"
	b.bolge_id = "IRN_1"
	b.guc = 100000.0
	oyun.birlikler.append(b)
	oyun.savas_kayiplari["IRQ>IRN"] = maxi(1, ceili(oyun.dunya.ulkeler["IRQ"].baslangic_bolgeleri.size() * oyun.baris.yz_doyma_orani))
	oyun._yz_baris_dusun("IRN", oyun.baris.yz_asgari_gun * 24)
	if oyun.savasta_mi("IRN", "IRQ") or oyun.diplomasi.efendisi("IRQ") != "IRN":
		return "Kukla isteyen kazanan YZ karşısını kukla yapmalı."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	oyun.diplomasi.kukla_yap(oyun, "TUR", "GRC")
	oyun.diplomasi.kuklalar["GRC"]["bagimsizlik"] = 42.0
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.diplomasi.kayit_verisi()))
	var yeni: Diplomasi = Diplomasi.new()
	yeni.kayittan_yukle(veri)
	if yeni.efendisi("GRC") != "TUR" or not is_equal_approx(yeni.bagimsizlik("GRC"), 42.0) or not yeni.muttefik_mi("TUR", "GRC"):
		return "Kukla ilişkisi kayıttan geri gelmeli."
	return ""
