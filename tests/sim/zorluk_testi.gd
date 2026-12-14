extends RefCounted
## Zorluk seviyeleri (TASARIM.md 5b).


func _oyun(zorluk: String) -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun._rng.seed = 3
	oyun.zorluk = zorluk
	oyun.oyuncuyu_sec("TUR")
	return oyun


func sina_uc_seviye_tanimli() -> String:
	var idler: Array[String] = []
	for t: Dictionary in Zorluk.tanimlar():
		idler.append(str(t["id"]))
	if idler != ["kolay", "normal", "zor"]:
		return "Kolay, normal ve zor sırayla tanımlı olmalı: %s" % str(idler)
	for alan: String in ["gelir", "hazine", "hasar", "yz_savas_esigi"]:
		if not is_equal_approx(float(Zorluk.tanim("normal")[alan]), 1.0):
			return "Normal'de %s çarpanı 1 olmalı." % alan
	return ""


func sina_gelir_ve_hazine_yalnizca_oyuncuda_degisir() -> String:
	var normal: Oyun = _oyun("normal")
	var zor: Oyun = _oyun("zor")
	var t: Dictionary = Zorluk.tanim("zor")
	if not is_equal_approx(zor.ulkenin_geliri("TUR", 0), normal.ulkenin_geliri("TUR", 0) * float(t["gelir"])):
		return "Zor'da oyuncunun geliri düşmeli."
	if not is_equal_approx(zor.hazineler["TUR"], normal.hazineler["TUR"] * float(t["hazine"])):
		return "Zor'da oyuncunun başlangıç hazinesi düşmeli."
	if not is_equal_approx(zor.ulkenin_geliri("GRC", 0), normal.ulkenin_geliri("GRC", 0)) \
			or not is_equal_approx(zor.hazineler["GRC"], normal.hazineler["GRC"]):
		return "Öteki ülkeler zorluktan etkilenmemeli."
	return ""


func sina_hasar_carpani() -> String:
	var normal: Oyun = _oyun("normal")
	var kolay: Oyun = _oyun("kolay")
	var sonuclar: Array[float] = []
	for oyun: Oyun in [normal, kolay]:
		var benim: Array[Birlik] = []
		var onun: Array[Birlik] = []
		for birlik: Birlik in oyun.birlikler:
			if birlik.sahip == "TUR" and benim.is_empty():
				benim.append(birlik)
			elif birlik.sahip == "GRC" and onun.is_empty():
				onun.append(birlik)
		var bolge: Bolge = oyun.dunya.bolgeler["GRC_1"]
		sonuclar.append(oyun._verilen_hasar(benim, onun, true, bolge))
		sonuclar.append(oyun._verilen_hasar(onun, benim, false, bolge))
	if not is_equal_approx(sonuclar[2], sonuclar[0] * float(Zorluk.tanim("kolay")["hasar"])):
		return "Kolay'da oyuncunun tümenleri daha çok hasar vermeli."
	if not is_equal_approx(sonuclar[3], sonuclar[1]):
		return "Düşmanın hasarı değişmemeli."
	return ""


## Yapay zekâ, dokunulmazlık süresi dolmadan oyuncuya savaş açmaz; süre zorluğa bağlıdır.
func sina_dokunulmazlik_suresi() -> String:
	for durum: Array in [["kolay", 120, false], ["normal", 120, true], ["zor", 60, true], ["normal", 60, false]]:
		var oyun: Oyun = _oyun(durum[0])
		oyun.savas_sisi = false
		oyun._yz_savas_ilani_olasiligi = 2.0
		oyun._yz_savas_sandigi_gun = 0.0
		# Yunanistan'ı çok güçlendir, Türkiye'nin ordusunu dağıt; başka hedefi kalmasın.
		var kalan: Array[Birlik] = []
		for birlik: Birlik in oyun.birlikler:
			if birlik.sahip != "TUR":
				kalan.append(birlik)
		oyun.birlikler = kalan
		var tumen: Birlik = Birlik.new()
		tumen.sahip = "TUR"
		tumen.tur = BirlikTurleri.VARSAYILAN
		tumen.bolge_id = oyun.dunya.ulkeler["TUR"].baskent_bolgesi
		tumen.guc = 10.0
		oyun.birlikler.append(tumen)
		for ulke: Ulke in oyun.dunya.ulke_listesi:
			if ulke.id != "TUR" and ulke.id != "GRC":
				oyun.diplomasi.paktlar[Diplomasi.anahtar("GRC", ulke.id)] = 999999
		oyun._dizini_gecersiz_kil()
		# Yunanistan Türkiye'nin sınır bölgesindeki tümeni görsün.
		tumen.bolge_id = _sinir_bolgesi(oyun)
		oyun._ulke_birlik_bolgelerini_hesapla()
		oyun._savas_ilanini_degerlendir("GRC", int(durum[1]) * 24)
		if oyun.savasta_mi("GRC", "TUR") != bool(durum[2]):
			return "%s, %d. gün: savaş %s olmalıydı." % [durum[0], durum[1], "açılmış" if durum[2] else "açılmamış"]
	return ""


func _sinir_bolgesi(oyun: Oyun) -> String:
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		for komsu: Bolge in oyun.dunya.bolgenin_kara_komsulari(bolge.id):
			if komsu.sahip == "GRC":
				return bolge.id
	return "TUR_1"


func sina_kayitta_saklanir() -> String:
	var oyun: Oyun = _oyun("zor")
	var hazine: float = oyun.hazineler["TUR"]
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.zorluk != "zor" or not is_equal_approx(yeni.hazineler["TUR"], hazine):
		return "Zorluk kayıttan geri gelmeli, hazine ikinci kez çarpılmamalı."
	veri.erase("zorluk")
	yeni.kayittan_yukle(veri)
	return "" if yeni.zorluk == "normal" else "Zorluğu olmayan kayıt Normal sayılmalı."
