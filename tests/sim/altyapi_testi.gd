extends RefCounted
## Altyapıyı (yolları) sınar: kuruluş, bedel, yürüyüş hızı, ikmal menzili, YZ ve kayıt (TASARIM 8n).


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	oyun.oyuncuyu_sec("TUR")
	return oyun


func _tumen(oyun: Oyun, sahip: String, bolge_id: String) -> Birlik:
	var birlik: Birlik = Birlik.new()
	birlik.sahip = sahip
	birlik.guc = 100.0
	birlik.bolge_id = bolge_id
	oyun.birlikler.append(birlik)
	return birlik


func sina_yol_kurulur_ve_azami_seviyede_durur() -> String:
	var oyun: Oyun = _oyun()
	oyun.hazineler["TUR"] = 10000.0
	var azami: int = oyun.altyapi_azami_seviye()
	for i: int in azami:
		var once: float = oyun.hazineler["TUR"]
		if not oyun.altyapi_sirala("TUR", "TUR_1"):
			return "%d. seviye sıralanabilmeli." % (i + 1)
		if not is_equal_approx(once - oyun.hazineler["TUR"], oyun.altyapi_maliyeti(i + 1)):
			return "%d. seviyenin bedeli hazineden düşmeli." % (i + 1)
	if oyun.altyapi_sirala("TUR", "TUR_1"):
		return "Kuyruktakilerle birlikte azami seviye aşılmamalı."
	if oyun.altyapi_sirala("TUR", "GRC_1"):
		return "Başkasının bölgesine yol yapılmamalı."
	for saat: int in azami * oyun._altyapi_suresi_saat:
		oyun._insa_islerini_isle()
	if oyun.dunya.bolgeler["TUR_1"].altyapi != azami:
		return "İşler bitince altyapı %d olmalı (%d)." % [azami, oyun.dunya.bolgeler["TUR_1"].altyapi]
	return ""


func sina_yol_yuruyusu_hizlandirir() -> String:
	var oyun: Oyun = _oyun()
	var a: Bolge = oyun.dunya.bolgeler["TUR_1"]
	var b_id: String = ""
	for komsu_id: String in a.kara_komsulari:
		if oyun.dunya.bolgeler[komsu_id].sahip == "TUR":
			b_id = komsu_id
			break
	if b_id == "":
		return "TUR_1'in Türk komşusu bulunamadı."
	var yol: Array[String] = [a.id, b_id]
	var sureler: Array[int] = []
	for seviye: int in [0, 2]:
		a.altyapi = seviye
		oyun.dunya.bolgeler[b_id].altyapi = seviye
		var tumen: Birlik = _tumen(oyun, "TUR", a.id)
		oyun._yola_cikar([tumen], yol, 0)
		sureler.append(tumen.varis_saati)
	if sureler[1] >= sureler[0]:
		return "Yollu sınırda yürüyüş kısalmalı (%d -> %d saat)." % [sureler[0], sureler[1]]
	# Yalnızca bir yanında yol olan sınır hızlanmaz.
	oyun.dunya.bolgeler[b_id].altyapi = 0
	if not is_equal_approx(oyun.altyapi_hiz_carpani(a.id, b_id), 1.0):
		return "İki yandan küçüğü sayılmalı."
	return ""


func sina_yol_ikmali_bir_bolge_oteye_tasir() -> String:
	var oyun: Oyun = _oyun()
	# Türk toprağına komşu olmayan, ama iki adım ötesinde Türk bölgesi olan yabancı bölge.
	var hedef: String = ""
	var yollu: String = ""
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		if bolge.sahip == "TUR":
			continue
		var komsu_dost: bool = false
		for k: String in bolge.kara_komsulari:
			if oyun.dunya.bolgeler[k].sahip == "TUR":
				komsu_dost = true
		if komsu_dost:
			continue
		for k: String in bolge.kara_komsulari:
			for ote: String in oyun.dunya.bolgeler[k].kara_komsulari:
				if oyun.dunya.bolgeler[ote].sahip == "TUR":
					yollu = ote
		if yollu != "":
			hedef = bolge.id
			break
	if hedef == "":
		return "Uygun bölge bulunamadı."
	var tumen: Birlik = _tumen(oyun, "TUR", hedef)
	if oyun.ikmalli_mi(tumen):
		return "Yolsuzken iki adım ötedeki tümen ikmalsiz olmalı."
	oyun.dunya.bolgeler[yollu].altyapi = 1
	if not oyun.ikmalli_mi(tumen):
		return "Yollu bölgeye iki adım uzaklıktaki tümen ikmalli olmalı."
	return ""


func sina_yz_sinira_yol_yapar() -> String:
	var oyun: Oyun = _oyun()
	oyun._yz_altyapi_olasiligi = 1.0
	oyun.hazineler["GRC"] = 100.0
	oyun._yz_altyapi_dusun("GRC")
	if not (oyun.insa_kuyruklari.get("GRC", []) as Array).is_empty():
		return "Hazinesi yetmeyen YZ yol yapmamalı."
	oyun.hazineler["GRC"] = 10000.0
	oyun._yz_altyapi_dusun("GRC")
	var kuyruk: Array = oyun.insa_kuyruklari.get("GRC", [])
	if kuyruk.size() != 1 or (kuyruk[0] as InsaIsi).tur != InsaIsi.Tur.ALTYAPI:
		return "Zengin YZ bir yol işi sıralamalı."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	oyun.dunya.bolgeler["TUR_1"].altyapi = 2
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.dunya.bolgeler["TUR_1"].altyapi != 2:
		return "Altyapı kayıttan geri gelmeli (%d)." % yeni.dunya.bolgeler["TUR_1"].altyapi
	return ""
