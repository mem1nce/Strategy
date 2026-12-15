extends RefCounted
## Oyun tekrarı (TASARIM.md 12b).


func sina_oyuncu_secilmeden_kayit_yok() -> String:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	if oyun.tekrar.var_mi():
		return "Oyuncu seçilmeden tekrar başlamamalı."
	oyun._bolgeyi_devret(oyun.dunya.bolgeler["GRC_1"], "TUR", 0)
	if oyun.tekrar.degisim_sayisi() != 0:
		return "Kayıt başlamadan el değiştirme yazılmamalı."
	return ""


func sina_el_degistirmeler_saatiyle_yazilir() -> String:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	# Başlangıçta bir bölge zaten el değiştirmiş olsun (ör. serbest mod): ilk sahiplikte görünmeli.
	oyun.dunya.bolgeler["SYR_1"].sahip = "TUR"
	oyun.oyuncuyu_sec("TUR")
	if not oyun.tekrar.var_mi() or oyun.tekrar.ilk_sahipler(oyun.dunya)["SYR_1"] != "TUR":
		return "Başlangıç sahipliği yazılmalı."
	oyun.saat_ilerledi(240)
	oyun._bolgeyi_devret(oyun.dunya.bolgeler["GRC_1"], "TUR", 240)
	oyun.saat_ilerledi(480)
	oyun._bolgeyi_devret(oyun.dunya.bolgeler["GRC_1"], "GRC", 480)
	if oyun.tekrar.degisim_sayisi() != 2:
		return "İki el değiştirme yazılmalı, %d." % oyun.tekrar.degisim_sayisi()
	if oyun.tekrar.sahipler_saatte(oyun.dunya, 100)["GRC_1"] != "GRC":
		return "100. saatte GRC_1 Yunanistan'ın olmalı."
	if oyun.tekrar.sahipler_saatte(oyun.dunya, 300)["GRC_1"] != "TUR":
		return "300. saatte GRC_1 Türkiye'nin olmalı."
	if oyun.tekrar.sahipler_saatte(oyun.dunya, 500)["GRC_1"] != "GRC":
		return "500. saatte GRC_1 yeniden Yunanistan'ın olmalı."
	return ""


func sina_teslimde_butun_bolgeler_yazilir() -> String:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.oyuncuyu_sec("TUR")
	var yunan: Ulke = oyun.dunya.ulkeler["GRC"]
	oyun._bolgeyi_devret(oyun.dunya.bolgeler[yunan.baskent_bolgesi], "TUR", 24)
	for bolge_id: String in yunan.baslangic_bolgeleri:
		if oyun.dunya.bolgeler[bolge_id].sahip == "GRC":
			oyun._bolgeyi_devret(oyun.dunya.bolgeler[bolge_id], "TUR", 24)
	var son: Dictionary[String, String] = oyun.tekrar.sahipler_saatte(oyun.dunya, 1000)
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		if son[bolge.id] != bolge.sahip:
			return "Tekrarın son hâli haritayla aynı olmalı: %s." % bolge.id
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.oyuncuyu_sec("TUR")
	oyun._bolgeyi_devret(oyun.dunya.bolgeler["GRC_1"], "TUR", 48)
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if not yeni.tekrar.var_mi() or yeni.tekrar.degisim_sayisi() != 1 or yeni.tekrar.bolgeler[0] != "GRC_1":
		return "Tekrar kayıttan gelmeli."
	var bozuk: Dictionary = veri["tekrar"].duplicate()
	bozuk["sahipler"] = []
	yeni.tekrar.kayittan_yukle(bozuk)
	if yeni.tekrar.var_mi():
		return "Bozuk tekrar verisi yok sayılmalı."
	yeni.tekrar.kayittan_yukle({})
	if yeni.tekrar.var_mi():
		return "Tekrarı olmayan eski kayıtta tekrar olmamalı."
	return ""
