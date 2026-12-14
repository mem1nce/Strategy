extends RefCounted
## Hava kuvvetleri (TASARIM.md 8f-1): kurma, görev ve menzil, destek, üstünlük, hava muharebesi,
## bombardıman, gün başı, yapay zekâ, kayıt.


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


## Türkiye'ye komşu bir Yunan bölgesi.
func _sinir(oyun: Oyun) -> String:
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		for k: String in bolge.kara_komsulari:
			if oyun.dunya.bolgeler[k].sahip == "TUR":
				return bolge.id
	return ""


func sina_kanat_kurulur() -> String:
	var oyun: Oyun = _oyun()
	oyun.hazineler["TUR"] = 10000.0
	if not oyun.kanat_sirala("TUR", "TUR_1"):
		return "Hava kanadı sıralanabilmeli."
	var is_: InsaIsi = oyun.insa_kuyruklari["TUR"][0]
	if is_.tur != InsaIsi.Tur.KANAT or is_.kalan_saat != oyun.hava.sure_saat:
		return "İş hava kanadı olmalı ve %d saat sürmeli." % oyun.hava.sure_saat
	oyun.insa_kuyruklari["TUR"].clear()
	oyun._insayi_tamamla(is_)
	if oyun.hava.ulkenin_kanatlari("TUR").size() != 1:
		return "Biten iş bir kanat doğurmalı."
	return ""


func sina_gorev_ve_menzil() -> String:
	var oyun: Oyun = _oyun()
	var hava: HavaKuvvetleri = oyun.hava
	hava.kanat_ekle("TUR")
	var sinir: String = _sinir(oyun)
	if hava.gorev_ver(oyun, "TUR", sinir):
		return "Barıştaki ülkenin bölgesine görev verilmemeli."
	oyun._savasa_gir("TUR", "GRC", 0)
	if not hava.gorev_ver(oyun, "TUR", sinir):
		return "Savaşılan komşu bölgeye görev verilebilmeli."
	if hava.bostaki_kanatlar("TUR").size() != 0:
		return "Görevdeki kanat boşta sayılmamalı."
	if hava.geri_cagir(oyun, "TUR", sinir) != 1 or hava.bostaki_kanatlar("TUR").size() != 1:
		return "Geri çağrılan kanat boşa dönmeli."
	oyun._savasa_gir("TUR", "BRA", 0)
	if hava.gorev_ver(oyun, "TUR", "BRA_1"):
		return "Menzil dışındaki bölgeye görev verilmemeli."
	return ""


func sina_destek_ve_ustunluk() -> String:
	var oyun: Oyun = _oyun()
	var hava: HavaKuvvetleri = oyun.hava
	oyun._savasa_gir("TUR", "GRC", 0)
	var sinir: String = _sinir(oyun)
	var bolge: Bolge = oyun.dunya.bolgeler[sinir]
	var saldiran: Array[Birlik] = [_tumen(oyun, "TUR", sinir)]
	var savunan: Array[Birlik] = [_tumen(oyun, "GRC", sinir)]
	var once: float = oyun._verilen_hasar(saldiran, savunan, true, bolge)
	hava.kanat_ekle("TUR")
	hava.gorev_ver(oyun, "TUR", sinir)
	var destekli: float = oyun._verilen_hasar(saldiran, savunan, true, bolge)
	if not is_equal_approx(destekli, once * (1.0 + hava.destek_orani)):
		return "Bir kanat %%%d destek vermeli: %.2f / %.2f" % [roundi(hava.destek_orani * 100), destekli, once]
	# Düşmanın kanadı da gelince hava üstünlüğü kalmaz.
	var dusman: Kanat = hava.kanat_ekle("GRC")
	dusman.gorev_bolge_id = sinir
	hava._dizin_gecerli = false
	if not is_equal_approx(oyun._verilen_hasar(saldiran, savunan, true, bolge), once):
		return "Düşman kanadı varken destek olmamalı."
	return ""


func sina_bostaki_kanat_kendi_topragini_savunur() -> String:
	var oyun: Oyun = _oyun()
	var hava: HavaKuvvetleri = oyun.hava
	var bolge: Bolge = oyun.dunya.bolgeler["TUR_1"]
	var savunan: Array[Birlik] = [_tumen(oyun, "TUR", "TUR_1")]
	var saldiran: Array[Birlik] = [_tumen(oyun, "GRC", "TUR_1")]
	var once: float = oyun._verilen_hasar(savunan, saldiran, false, bolge)
	hava.kanat_ekle("TUR")
	hava.kanat_ekle("TUR")
	hava.kanat_ekle("TUR")
	hava._dizin_gecerli = false
	var sonra: float = oyun._verilen_hasar(savunan, saldiran, false, bolge)
	if not is_equal_approx(sonra, once * (1.0 + hava.destek_orani * hava.azami_destek)):
		return "Boştaki kanatlar kendi toprağında en çok %d kanat kadar destek vermeli." % roundi(hava.azami_destek)
	return ""


func sina_hava_muharebesi_ve_cekilme() -> String:
	var oyun: Oyun = _oyun()
	var hava: HavaKuvvetleri = oyun.hava
	oyun._savasa_gir("TUR", "GRC", 0)
	var sinir: String = _sinir(oyun)
	var guclu: Array[Kanat] = [hava.kanat_ekle("TUR"), hava.kanat_ekle("TUR")]
	for k: Kanat in guclu:
		k.gorev_bolge_id = sinir
	var zayif: Kanat = hava.kanat_ekle("GRC", 40.0)
	zayif.gorev_bolge_id = sinir
	hava._dizin_gecerli = false
	hava.saati_isle(oyun, 1)
	if guclu[0].guc >= 100.0 or hava.muharebe_sayisi != 1:
		return "Aynı bölgedeki düşman kanatları çarpışmalı."
	var saat: int = 2
	while hava.kanatlar.has(zayif) and not zayif.bosta_mi() and saat < 200:
		hava.saati_isle(oyun, saat)
		saat += 1
	if hava.kanatlar.has(zayif) and not zayif.bosta_mi():
		return "Zayıf düşen kanat çekilmeli ya da düşmeli."
	return ""


func sina_bombardiman_uretimi_dusurur() -> String:
	var oyun: Oyun = _oyun()
	var hava: HavaKuvvetleri = oyun.hava
	oyun._savasa_gir("TUR", "GRC", 0)
	var bolge: Bolge = oyun.dunya.bolgeler[_sinir(oyun)]
	var once: float = oyun.bolge_sanayisi(bolge, 0)
	hava.kanat_ekle("TUR")
	hava.gorev_ver(oyun, "TUR", bolge.id)
	if not is_equal_approx(oyun.bolge_sanayisi(bolge, 0), once * hava.bombardiman):
		return "Bombalanan bölge ×%.2f üretmeli." % hava.bombardiman
	var savunan: Kanat = hava.kanat_ekle("GRC")
	savunan.gorev_bolge_id = bolge.id
	hava._dizin_gecerli = false
	if not is_equal_approx(oyun.bolge_sanayisi(bolge, 0), once):
		return "Sahibinin kanadı varken bombardıman olmamalı."
	return ""


func sina_gun_basi_takviye_ve_baris() -> String:
	var oyun: Oyun = _oyun()
	var hava: HavaKuvvetleri = oyun.hava
	oyun._savasa_gir("TUR", "GRC", 0)
	var bosta: Kanat = hava.kanat_ekle("TUR", 50.0)
	var gorevde: Kanat = hava.kanat_ekle("TUR")
	gorevde.gorev_bolge_id = _sinir(oyun)
	hava.gunu_isle(oyun)
	if not is_equal_approx(bosta.guc, 50.0 + hava.takviye) or gorevde.bosta_mi():
		return "Boştaki kanat güç toplamalı, geçerli görev sürmeli."
	oyun._barisi_uygula("TUR", "GRC", 24)
	hava.gunu_isle(oyun)
	if not gorevde.bosta_mi():
		return "Barıştan sonra görev bitmeli."
	return ""


func sina_yz_kanadini_gorevlendirir() -> String:
	var oyun: Oyun = _oyun()
	var hava: HavaKuvvetleri = oyun.hava
	oyun._savasa_gir("TUR", "GRC", 0)
	var k: Kanat = hava.kanat_ekle("TUR")
	hava.yz_dusun(oyun, "TUR", 1.0)
	if k.bosta_mi() or oyun.dunya.bolgeler[k.gorev_bolge_id].sahip != "GRC":
		return "Savaştaki YZ kanadını düşmana göndermeli: %s" % k.gorev_bolge_id
	oyun._barisi_uygula("TUR", "GRC", 0)
	hava.yz_dusun(oyun, "TUR", 1.0)
	if not k.bosta_mi():
		return "Barıştaki YZ görevleri bitirmeli."
	return ""


func sina_kanat_kayitta_ve_teslimde() -> String:
	var oyun: Oyun = _oyun()
	oyun._savasa_gir("TUR", "GRC", 0)
	var k: Kanat = oyun.hava.kanat_ekle("TUR", 70.0)
	k.gorev_bolge_id = _sinir(oyun)
	oyun.hava.kanat_ekle("GRC")
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	var tur: Array[Kanat] = yeni.hava.ulkenin_kanatlari("TUR")
	if tur.size() != 1 or not is_equal_approx(tur[0].guc, 70.0) or tur[0].gorev_bolge_id != k.gorev_bolge_id:
		return "Kanatlar kayıtta korunmalı."
	yeni.hava.ulke_yok_oldu(yeni, "GRC")
	if not yeni.hava.ulkenin_kanatlari("GRC").is_empty():
		return "Teslim olan ülkenin kanatları silinmeli."
	return ""
