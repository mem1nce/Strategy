extends RefCounted
## Ülke politikaları (TASARIM.md 8m).


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	return oyun


func sina_varsayilanlar_etkisiz() -> String:
	var oyun: Oyun = _oyun()
	var p: Politikalar = oyun.politikalar
	if p.secili("TUR", Politikalar.ASKERLIK) != "zorunlu" or p.secili("TUR", Politikalar.EKONOMI) != "karma":
		return "Başlangıçta olağan politikalar seçili olmalı."
	if not is_equal_approx(p.deger("TUR", "asker"), 1.0) or p.deger("TUR", "gelir") != 0.0:
		return "Olağan politikaların etkisi olmamalı."
	return ""


func sina_degistirme_bedeli_ve_bekleme() -> String:
	var oyun: Oyun = _oyun()
	var p: Politikalar = oyun.politikalar
	oyun.hazineler["TUR"] = 50.0
	if p.degistir(oyun, "TUR", Politikalar.ASKERLIK, "seferberlik", 0):
		return "Hazine yetmezken değiştirilememeli."
	oyun.hazineler["TUR"] = 500.0
	if not p.degistir(oyun, "TUR", Politikalar.ASKERLIK, "seferberlik", 0):
		return "Hazine yeterken değiştirilebilmeli."
	if not is_equal_approx(oyun.hazineler["TUR"], 500.0 - Politikalar.bedel()):
		return "Bedel hazineden düşmeli."
	if p.degistir(oyun, "TUR", Politikalar.ASKERLIK, "gonullu", 24):
		return "Bekleme süresinde değiştirilememeli."
	if p.kalan_gun("TUR", Politikalar.ASKERLIK, 24) != Politikalar.bekleme_gun() - 1:
		return "Kalan gün doğru sayılmalı."
	if not p.degistir(oyun, "TUR", Politikalar.EKONOMI, "savas", 24):
		return "Öteki grup ayrı beklemeli."
	if not p.degistir(oyun, "TUR", Politikalar.ASKERLIK, "zorunlu", Politikalar.bekleme_gun() * 24):
		return "Bekleme bitince değiştirilebilmeli."
	return ""


func sina_etkiler_uygulanir() -> String:
	var oyun: Oyun = _oyun()
	var p: Politikalar = oyun.politikalar
	oyun.hazineler["TUR"] = 1000.0
	var sinir_once: float = oyun.insan_gucu.sinir(oyun, "TUR")
	var maliyet_once: float = oyun.tumen_maliyeti("piyade", "TUR")
	var gelir_once: float = oyun._gelir_carpani("TUR")
	var istikrar_once: float = float(oyun.istikrar.hedef_ayrintisi(oyun, "TUR")["hedef"])
	p.degistir(oyun, "TUR", Politikalar.ASKERLIK, "seferberlik", 0)
	p.degistir(oyun, "TUR", Politikalar.EKONOMI, "savas", 0)
	if not is_equal_approx(oyun.insan_gucu.sinir(oyun, "TUR"), sinir_once * 1.5):
		return "Seferberlik asker sınırını ×1,5 yapmalı (%.0f → %.0f)." % [sinir_once, oyun.insan_gucu.sinir(oyun, "TUR")]
	if not is_equal_approx(oyun.tumen_maliyeti("piyade", "TUR"), maliyet_once * 0.85):
		return "Savaş ekonomisi tümen maliyetini %15 düşürmeli."
	if not is_equal_approx(oyun._gelir_carpani("TUR"), gelir_once * 0.8):
		return "İki politika geliri toplam %20 düşürmeli."
	if float(oyun.istikrar.hedef_ayrintisi(oyun, "TUR")["hedef"]) >= istikrar_once:
		return "Seferberlik istikrar hedefini düşürmeli."
	var bolge_id: String = oyun.dunya.ulkeler["TUR"].baskent_bolgesi
	oyun.tumen_sirala("TUR", bolge_id, "piyade")
	var is_: InsaIsi = (oyun.insa_kuyruklari["TUR"] as Array).back()
	if is_.kalan_saat != roundi(BirlikTurleri.sure_saat("piyade") * 0.8):
		return "Savaş ekonomisi tümen süresini %%20 kısaltmalı (%d)." % is_.kalan_saat
	return ""


func sina_yz_savasta_seferber_olur() -> String:
	var oyun: Oyun = _oyun()
	var p: Politikalar = oyun.politikalar
	oyun.hazineler["IRN"] = 1000.0
	p.yz_dusun(oyun, "IRN", true, 0)
	if p.secili("IRN", Politikalar.ASKERLIK) != "seferberlik" or p.secili("IRN", Politikalar.EKONOMI) != "karma":
		return "Savaştaki YZ seferberliğe geçmeli, ekonomiyi değiştirmemeli."
	p.yz_dusun(oyun, "IRN", false, 24 * 10)
	if p.secili("IRN", Politikalar.ASKERLIK) != "seferberlik":
		return "Barışa yeni geçen YZ hemen dönmemeli."
	p.yz_dusun(oyun, "IRN", false, 24 * 70)
	if p.secili("IRN", Politikalar.ASKERLIK) != "zorunlu":
		return "Uzun süre barışta kalan YZ olağana dönmeli."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	oyun.hazineler["TUR"] = 1000.0
	oyun.politikalar.degistir(oyun, "TUR", Politikalar.ASKERLIK, "gonullu", 48)
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.politikalar.kayit_verisi()))
	var yeni: Politikalar = Politikalar.new()
	yeni.kayittan_yukle(veri)
	if yeni.secili("TUR", Politikalar.ASKERLIK) != "gonullu" or yeni.kalan_gun("TUR", Politikalar.ASKERLIK, 48) != Politikalar.bekleme_gun():
		return "Politikalar ve bekleme kayıttan geri gelmeli."
	return ""
