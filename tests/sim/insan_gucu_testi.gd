extends RefCounted
## İnsan gücü (TASARIM.md 8f): sınır, havuz, tümen kurmanın asker istemesi, takviye, terhis, kayıt.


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


func sina_sinir_nufustan_gelir() -> String:
	var oyun: Oyun = _oyun()
	var ig: InsanGucu = oyun.insan_gucu
	var nufus: float = 0.0
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		nufus += float(bolge.nufus)
	if not is_equal_approx(ig.sinir(oyun, "TUR"), nufus * ig.asker_orani):
		return "Türkiye'nin sınırı nüfusunun %%%.1f'i olmalı: %.0f" % [ig.asker_orani * 100.0, ig.sinir(oyun, "TUR")]
	if ig.sinir(oyun, "CYP") < ig.asgari_tumen * ig.tumen_insan:
		return "Küçük ülkenin sınırı en az %d tümen olmalı." % roundi(ig.asgari_tumen)
	# Ele geçirilen bölge daha az katkı verir.
	var once: float = ig.sinir(oyun, "TUR")
	var bolge: Bolge = oyun.dunya.ulkenin_bolgeleri("GRC")[1]
	oyun._bolgeyi_devret(bolge, "TUR", 0)
	var beklenen: float = once + float(bolge.nufus) * ig.asker_orani * ig.yabanci_orani
	if not is_equal_approx(ig.sinir(oyun, "TUR"), beklenen):
		return "Yabancı bölge %.2f katkı vermeli: %.0f / %.0f" % [ig.yabanci_orani, ig.sinir(oyun, "TUR"), beklenen]
	return ""


func sina_tumen_asker_ister() -> String:
	var oyun: Oyun = _oyun()
	var ig: InsanGucu = oyun.insan_gucu
	oyun.hazineler["TUR"] = 100000.0
	var once: float = ig.havuz(oyun, "TUR")
	if not oyun.tumen_sirala("TUR", "TUR_1"):
		return "Havuzu yeten Türkiye tümen sıralayabilmeli."
	if not is_equal_approx(ig.havuz(oyun, "TUR"), once - ig.tumen_insan):
		return "Sıralanan tümen %d asker düşmeli." % roundi(ig.tumen_insan)
	ig.havuzlar["TUR"] = ig.tumen_insan - 1.0
	var hazine: float = oyun.hazineler["TUR"]
	if oyun.tumen_sirala("TUR", "TUR_1"):
		return "Havuz yetmezse tümen sıralanmamalı."
	if oyun.hazineler["TUR"] != hazine:
		return "Sıralanmayan tümenin parası kesilmemeli."
	return ""


func sina_takviye_havuzdan_guc_verir() -> String:
	var oyun: Oyun = _oyun()
	var ig: InsanGucu = oyun.insan_gucu
	var yarali: Birlik = _tumen(oyun, "TUR", "TUR_1", 50.0)
	var yabanci: Birlik = _tumen(oyun, "TUR", "GRC_1", 50.0)
	ig.havuzlar["TUR"] = 1000.0
	ig.gunu_isle(oyun)
	var beklenen: float = 50.0 + minf(ig.takviye_gucu, 1000.0 / (ig.tumen_insan / 100.0))
	if not is_equal_approx(yarali.guc, beklenen):
		return "Kendi toprağındaki tümen takviye almalı: %.1f / %.1f" % [yarali.guc, beklenen]
	if yabanci.guc != 50.0:
		return "Yabancı topraktaki tümen takviye almamalı."
	# Havuz boşsa takviye olmaz.
	ig.havuzlar["TUR"] = 0.0
	var guc: float = yarali.guc
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "TUR" and birlik != yarali:
			birlik.guc = 100.0
	ig.gunu_isle(oyun)
	if yarali.guc != guc:
		return "Boş havuzdan takviye gelmemeli."
	return ""


func sina_havuz_dolar_ve_tavani_asmaz() -> String:
	var oyun: Oyun = _oyun()
	var ig: InsanGucu = oyun.insan_gucu
	ig.havuzlar["TUR"] = 0.0
	ig.gunu_isle(oyun)
	var sinir: float = ig.sinir(oyun, "TUR")
	if not is_equal_approx(ig.havuzlar["TUR"], minf(sinir / ig.dolma_gun, sinir - float(ig.kullanilanlar(oyun)["TUR"]))):
		return "Havuz günde sınırın 1/%d'i kadar dolmalı (%.0f)." % [roundi(ig.dolma_gun), ig.havuzlar["TUR"]]
	ig.havuzlar["TUR"] = 1e12
	ig.gunu_isle(oyun)
	var tavan: float = sinir - float(ig.kullanilanlar(oyun)["TUR"])
	if ig.havuzlar["TUR"] > tavan + 0.01:
		return "Havuz sınır − kullanılanı geçmemeli: %.0f / %.0f" % [ig.havuzlar["TUR"], tavan]
	return ""


func sina_terhis_askeri_dondurur() -> String:
	var oyun: Oyun = _oyun()
	var ig: InsanGucu = oyun.insan_gucu
	var birlik: Birlik = _tumen(oyun, "TUR", "TUR_1", 60.0)
	var once: float = ig.havuz(oyun, "TUR")
	oyun.terhis_et([birlik])
	if not is_equal_approx(ig.havuz(oyun, "TUR"), once + 0.6 * ig.tumen_insan):
		return "Terhis edilen tümenin askeri havuza dönmeli."
	return ""


func sina_havuz_kayitta_korunur() -> String:
	var oyun: Oyun = _oyun()
	oyun.insan_gucu.havuzlar["TUR"] = 12345.0
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	if not is_equal_approx(yeni.insan_gucu.havuz(yeni, "TUR"), 12345.0):
		return "Havuz kayıtta korunmalı."
	return ""
