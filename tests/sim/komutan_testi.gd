extends RefCounted
## Komutanlar (TASARIM.md 8k).


func _oyun() -> Oyun:
	return Oyun.new(Dunya.yukle())


func _birlik(sahip: String, bolge_id: String, guc: float = 100.0) -> Birlik:
	var b: Birlik = Birlik.new()
	b.sahip = sahip
	b.bolge_id = bolge_id
	b.guc = guc
	return b


func sina_baslangicta_dagitilir_ve_ad_kurgusal() -> String:
	var oyun: Oyun = _oyun()
	oyun.komutanlar.baslangicta_dagit(oyun)
	var tur: Array[Dictionary] = oyun.komutanlar.ulkenin("TUR")
	if tur.is_empty() or tur.size() > 4:
		return "Her ülkeye 1-4 komutan verilmeli (TUR: %d)." % tur.size()
	var k: Dictionary = tur[0]
	if Komutanlar.ad(k).split(" ").size() != 2 or Komutanlar.yetenek(str(k["yetenek"])).is_empty() or int(k["seviye"]) != 1:
		return "Komutanın iki sözcüklü adı, geçerli yeteneği ve 1. seviyesi olmalı."
	return ""


func sina_ata_tut_ve_sinir() -> String:
	var oyun: Oyun = _oyun()
	var bolge_id: String = oyun.dunya.ulkeler["FIN"].baslangic_bolgeleri[0]
	oyun.birlikler = [_birlik("FIN", bolge_id)] as Array[Birlik]
	oyun.hazineler["FIN"] = 1000.0
	oyun.oyuncu_ulkesi = "FIN"
	if oyun.komutan_durumu(oyun.birlikler).get("eylem", "") != "tut":
		return "Komutanı olmayan ülke komutan tutabilmeli."
	if oyun.komutanlar.tut(oyun, "FIN") <= 0 or not is_equal_approx(oyun.hazineler["FIN"], 1000.0 - Komutanlar.tutma_bedeli()):
		return "Komutan tutmak hazineden bedelini düşmeli."
	if oyun.komutanlar.tut(oyun, "FIN") != 0:
		return "Tek tümenli ülkenin komutan sınırı 1 olmalı."
	if oyun.komutan_durumu(oyun.birlikler).get("eylem", "") != "ata":
		return "Boştaki komutan varken eylem 'ata' olmalı."
	var id: int = oyun.komutanlar.ata(oyun, "FIN", bolge_id)
	if id <= 0 or oyun.birlikler[0].komutan_id != id or not oyun.komutan_durumu(oyun.birlikler).has("komutan"):
		return "Komutan bölgedeki tümene atanmalı."
	if not oyun.komutanlar.bostakiler(oyun, "FIN").is_empty():
		return "Atanan komutan boşta sayılmamalı."
	oyun.birlikler = [] as Array[Birlik]
	if oyun.komutanlar.bostakiler(oyun, "FIN").size() != 1:
		return "Tümeni yok olan komutan boşta kalmalı."
	return ""


func sina_yetenek_hasari_ve_yukselme() -> String:
	var oyun: Oyun = _oyun()
	oyun.savas_ilan_et("FIN", "SWE", 0)
	var bolge: Bolge = oyun.dunya.bolgeler[oyun.dunya.ulkeler["SWE"].baslangic_bolgeleri[0]]
	var savunan: Birlik = _birlik("SWE", bolge.id)
	var saldiran: Birlik = _birlik("FIN", bolge.id)
	var once: float = oyun._verilen_hasar([saldiran] as Array[Birlik], [savunan] as Array[Birlik], true, bolge)
	var id: int = oyun.komutanlar.yeni(oyun, "FIN")
	oyun.komutanlar.liste[id]["yetenek"] = "saldirgan"
	saldiran.komutan_id = id
	var sonra: float = oyun._verilen_hasar([saldiran] as Array[Birlik], [savunan] as Array[Birlik], true, bolge)
	var etki: float = float(Komutanlar.yetenek("saldirgan")["etki"])
	if not is_equal_approx(sonra / once, 1.0 + etki):
		return "Saldırgan komutan saldırırken hasarı +%%%d artırmalı (%.3f)." % [roundi(etki * 100.0), sonra / once]
	var savunma_once: float = oyun._verilen_hasar([saldiran] as Array[Birlik], [savunan] as Array[Birlik], false, bolge)
	saldiran.komutan_id = 0
	if not is_equal_approx(savunma_once, oyun._verilen_hasar([saldiran] as Array[Birlik], [savunan] as Array[Birlik], false, bolge)):
		return "Saldırgan komutan savunmada etkisiz olmalı."
	saldiran.komutan_id = id
	var esikler: Array = Komutanlar.ayarlar()["zafer_esikleri"]
	var atlayan: Array[int] = []
	for i: int in int(esikler[0]):
		atlayan = oyun.komutanlar.zafer_kazandi([saldiran] as Array[Birlik])
	if atlayan != [id] or int(oyun.komutanlar.komutan(id)["seviye"]) != 2:
		return "%d zaferde komutan 2. seviyeye çıkmalı." % int(esikler[0])
	var iki: float = oyun._verilen_hasar([saldiran] as Array[Birlik], [savunan] as Array[Birlik], true, bolge)
	if not is_equal_approx(iki / once, 1.0 + etki * 2.0):
		return "2. seviyede etki iki katı olmalı."
	return ""


func sina_muharebe_zaferi_komutani_yukseltir() -> String:
	var oyun: Oyun = _oyun()
	oyun.savas_ilan_et("FIN", "SWE", 0)
	var bolge: Bolge = oyun.dunya.bolgeler[oyun.dunya.ulkeler["SWE"].baslangic_bolgeleri[0]]
	var savunan: Birlik = _birlik("SWE", bolge.id, 1.5)
	var saldiran: Birlik = _birlik("FIN", bolge.id)
	saldiran.komutan_id = oyun.komutanlar.yeni(oyun, "FIN")
	var katilanlar: Array[Birlik] = [savunan, saldiran]
	oyun.birlikler.append_array(katilanlar)
	oyun._muharebeyi_coz(bolge, katilanlar, 1)
	if bolge.sahip != "FIN" or int(oyun.komutanlar.komutan(saldiran.komutan_id)["zafer"]) != 1:
		return "Bölgeyi alan tarafın komutanı bir zafer kazanmalı."
	return ""


func sina_lojistikci_ikmal_kaybini_azaltir() -> String:
	var oyun: Oyun = _oyun()
	var id: int = oyun.komutanlar.yeni(oyun, "FIN")
	oyun.komutanlar.liste[id]["yetenek"] = "lojistik"
	var b: Birlik = _birlik("FIN", "x")
	b.komutan_id = id
	oyun.birlikler = [b] as Array[Birlik]
	var carpanlar: Dictionary = oyun.komutanlar.ikmal_carpanlari(oyun)
	if not is_equal_approx(float(carpanlar.get("FIN|x", 1.0)), 1.0 - float(Komutanlar.yetenek("lojistik")["etki"])):
		return "Lojistikçi bölgesindeki ikmalsiz kaybı azaltmalı."
	return ""


func sina_teslimde_silinir_ve_yz_atar() -> String:
	var oyun: Oyun = _oyun()
	oyun.komutanlar.baslangicta_dagit(oyun)
	oyun.komutanlar.ulkeyi_sil("TUR")
	if not oyun.komutanlar.ulkenin("TUR").is_empty():
		return "Teslim olan ülkenin komutanları silinmeli."
	oyun.komutanlar.yz_gunu_isle(oyun, {"DEU": true})
	var atanan: int = 0
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "DEU" and birlik.komutan_id > 0:
			atanan += 1
	if atanan == 0 or atanan != oyun.komutanlar.ulkenin("DEU").size():
		return "Yapay zekâ boştaki komutanlarını tümenlerine atamalı (%d / %d)." % [atanan, oyun.komutanlar.ulkenin("DEU").size()]
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	oyun.oyuncuyu_sec("FIN")
	oyun.komutanlar.baslangicta_dagit(oyun)
	var ilk: Birlik = null
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "FIN":
			ilk = birlik
			break
	oyun.komutanlar.ata(oyun, "FIN", ilk.bolge_id)
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	if yeni.komutanlar.liste.size() != oyun.komutanlar.liste.size() or not yeni.komutanlar.dagitildi:
		return "Komutanlar kayıttan geri gelmeli."
	var atanan: int = 0
	for birlik: Birlik in yeni.birlikler:
		if birlik.komutan_id > 0:
			atanan += 1
	if atanan != 1:
		return "Atama kayıttan geri gelmeli (%d)." % atanan
	return ""
