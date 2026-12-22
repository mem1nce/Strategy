extends RefCounted
## Arazi ve ikmal (bkz. TASARIM.md 8c): veri, dağda savunma, nehir cezası, arazinin yürüyüşe
## etkisi, ikmal kuralları ve kayıt.


func _oyun() -> Oyun:
	return Oyun.new(Dunya.yukle())


func _tumen(oyun: Oyun, sahip: String, bolge_id: String, guc: float = 100.0) -> Birlik:
	var birlik: Birlik = Birlik.new()
	birlik.sahip = sahip
	birlik.bolge_id = bolge_id
	birlik.guc = guc
	oyun.birlikler.append(birlik)
	return birlik


func _ilk(dunya: Dunya, tur: String) -> String:
	for bolge_id: String in dunya.arazi:
		if dunya.arazi[bolge_id] == tur:
			return bolge_id
	return ""


func sina_arazi_verisi_yuklenir() -> String:
	var dunya: Dunya = Dunya.yukle()
	if _ilk(dunya, "dag") == "" or _ilk(dunya, "col") == "":
		return "Dağlık ve çöl bölgeler yüklenmeli."
	if dunya.nehirli_sinirlar.is_empty() or dunya.geometri.nehirler.is_empty():
		return "Nehirli sınırlar ve çizim nehirleri yüklenmeli."
	for anahtar: String in dunya.nehirli_sinirlar:
		var cift: PackedStringArray = anahtar.split("|")
		if not dunya.bolgeler[cift[0]].kara_komsulari.has(cift[1]):
			return "Nehirli sınır kara komşuluğu olmalı: %s" % anahtar
	if dunya.arazi_turu("YOK_1") != "duz":
		return "Bilinmeyen bölge düz sayılmalı."
	return ""


func sina_dagda_savunan_guclu() -> String:
	var oyun: Oyun = _oyun()
	var dag: String = _ilk(oyun.dunya, "dag")
	var bolge: Bolge = oyun.dunya.bolgeler[dag]
	var savunan: Array[Birlik] = [_tumen(oyun, bolge.sahip, dag)]
	var saldiran: Array[Birlik] = [_tumen(oyun, "XXX", dag)]
	var dag_hasari: float = oyun._verilen_hasar(savunan, saldiran, false, bolge)
	# Aynı bölge, arazisi düz sayılınca.
	oyun.dunya.arazi.erase(dag)
	var duz_hasari: float = oyun._verilen_hasar(savunan, saldiran, false, bolge)
	if not is_equal_approx(dag_hasari, duz_hasari * oyun._dag_savunma):
		return "Dağda savunan ×%.2f vermeli: %.2f / %.2f" % [oyun._dag_savunma, dag_hasari, duz_hasari]
	return ""


func sina_nehri_gecen_saldirgan_zayif() -> String:
	var oyun: Oyun = _oyun()
	var bolge: Bolge = oyun.dunya.bolgeler["TUR_1"]
	var saldiran: Birlik = _tumen(oyun, "GRC", "TUR_1")
	var savunan: Array[Birlik] = [_tumen(oyun, "TUR", "TUR_1")]
	var normal: float = oyun._verilen_hasar([saldiran], savunan, true, bolge)
	saldiran.son_adim_nehir_mi = true
	var nehirden: float = oyun._verilen_hasar([saldiran], savunan, true, bolge)
	if not is_equal_approx(nehirden, normal * oyun._nehir_cezasi):
		return "Nehri geçen saldırgan ×%.2f vermeli: %.2f / %.2f" % [oyun._nehir_cezasi, nehirden, normal]
	# Yürüyüş emri nehirli sınırda bayrağı koymalı.
	var cift: PackedStringArray = (oyun.dunya.nehirli_sinirlar.keys()[0] as String).split("|")
	var a: String = cift[0]
	var b: String = cift[1]
	var sahip: String = oyun.dunya.bolgeler[a].sahip
	var hedef_sahibi: String = oyun.dunya.bolgeler[b].sahip
	if sahip != hedef_sahibi:
		oyun._savasa_gir(sahip, hedef_sahibi, 0)
	var yuruyen: Birlik = _tumen(oyun, sahip, a)
	if not oyun.birlikleri_yurut([yuruyen], b, 0) or not yuruyen.son_adim_nehir_mi:
		return "Nehirli sınırı geçen yürüyüş nehir bayrağı taşımalı (%s -> %s)." % [a, b]
	return ""


func sina_dag_yuruyusu_yavaslatir() -> String:
	var dunya: Dunya = Dunya.yukle()
	var dag: String = _ilk(dunya, "dag")
	var komsu: String = dunya.bolgeler[dag].kara_komsulari[0]
	var yol: Array[String] = [dag, komsu]
	var dagli: float = dunya.yol_bulucu.yol_suresi(yol)
	# Aynı iki bölge, ikisi de düz sayılınca.
	dunya.arazi.erase(dag)
	dunya.arazi.erase(komsu)
	var duz: float = YolBulucu.kur(dunya).yol_suresi(yol)
	var carpan: float = float((VeriOkuyucu.sozluk_oku("res://data/balance.json").get("arazi", {}) as Dictionary).get("dag_hareket", 1.5))
	if not is_equal_approx(dagli, duz * carpan):
		return "Dağa giriş ×%.1f sürmeli: %.1f / %.1f saat." % [carpan, dagli, duz]
	return ""


func sina_ikmal_kurallari() -> String:
	var oyun: Oyun = _oyun()
	# Kendi bölgesi, kendi bölgesine komşu düşman bölgesi: ikmalli.
	var kendi: Birlik = _tumen(oyun, "TUR", "TUR_1")
	if not oyun.ikmalli_mi(kendi):
		return "Kendi bölgesindeki tümen ikmalli olmalı."
	var sinir: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		for komsu_id: String in bolge.kara_komsulari:
			if oyun.dunya.bolgeler[komsu_id].sahip != "TUR":
				sinir = komsu_id
				break
		if sinir != "":
			break
	if sinir == "" or not oyun.ikmalli_mi(_tumen(oyun, "TUR", sinir)):
		return "Kendi toprağına komşu bölgedeki tümen ikmalli olmalı."
	# Uzak bir düşman bölgesi: ikmalsiz; günde %3 kaybeder (çölde iki kat).
	var uzak: Birlik = _tumen(oyun, "TUR", "BRA_1")
	if oyun.ikmalli_mi(uzak):
		return "Kendi toprağından kopuk tümen ikmalsiz olmalı."
	var col: String = ""
	for bolge_id: String in oyun.dunya.arazi:
		if oyun.dunya.arazi[bolge_id] == "col" and oyun.dunya.bolgeler[bolge_id].sahip != "TUR":
			var komsu_dost: bool = false
			for k: String in oyun.dunya.bolgeler[bolge_id].kara_komsulari:
				if oyun.dunya.bolgeler[k].sahip == "TUR":
					komsu_dost = true
			if not komsu_dost:
				col = bolge_id
				break
	var colde: Birlik = _tumen(oyun, "TUR", col)
	oyun._ikmali_isle()
	if not is_equal_approx(uzak.guc, 100.0 * (1.0 - oyun._ikmal_kaybi)) or kendi.guc != 100.0:
		return "İkmalsiz tümen günde %%%d kaybetmeli (%.1f)." % [roundi(oyun._ikmal_kaybi * 100), uzak.guc]
	if not is_equal_approx(colde.guc, 100.0 * (1.0 - oyun._ikmal_kaybi * oyun._ikmal_col_carpani)):
		return "Çölde ikmalsiz tümen iki kat kaybetmeli (%.1f)." % colde.guc
	# Müttefik toprağı ve kendi filosu ikmal sağlar.
	oyun.diplomasi.ittifak_kur(oyun, "TUR", "BRA")
	if not oyun.ikmalli_mi(uzak):
		return "Müttefik toprağındaki tümen ikmalli olmalı."
	oyun.diplomasi.ittifaktan_cik(oyun, "TUR", "BRA")
	var kiyi: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("JPN"):
		if oyun.ticaret.kiyi_bolgeleri.has(bolge.id):
			kiyi = bolge.id
			break
	var cikarma: Birlik = _tumen(oyun, "TUR", kiyi)
	if oyun.ikmalli_mi(cikarma):
		return "Filosuz uzak kıyıdaki tümen ikmalsiz olmalı."
	oyun.donanma.filo_ekle("TUR", kiyi)
	if not oyun.ikmalli_mi(cikarma):
		return "Kendi filosunun durduğu kıyıdaki tümen ikmalli olmalı."
	return ""


func sina_nehir_bayragi_kayitta_korunur() -> String:
	var oyun: Oyun = _oyun()
	var birlik: Birlik = _tumen(oyun, "TUR", "TUR_1")
	birlik.son_adim_nehir_mi = true
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	for b: Birlik in yeni.birlikler:
		if b.sahip == "TUR" and b.bolge_id == "TUR_1" and b.son_adim_nehir_mi:
			return ""
	return "Nehir bayrağı kayıtta korunmalı."
