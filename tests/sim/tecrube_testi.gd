extends RefCounted
## Birlik tecrübesi (TASARIM.md 8j).


func _oyun() -> Oyun:
	return Oyun.new(Dunya.yukle())


func sina_seviyeler_ve_carpan() -> String:
	if Tecrube.seviye(0.0) != 0 or Tecrube.seviye(25.0) != 1 or Tecrube.seviye(60.0) != 2 or Tecrube.seviye(100.0) != 3:
		return "Seviyeler 0 / 25 / 60 / 90 eşiklerine göre olmalı."
	if not is_equal_approx(Tecrube.carpan(0.0), 1.0) or Tecrube.carpan(95.0) <= Tecrube.carpan(30.0):
		return "Acemi ×1, tecrübe arttıkça çarpan artmalı."
	if Tecrube.ad(2) == "" or Tecrube.seviye_sayisi() != 4:
		return "Dört adlı seviye olmalı."
	if not is_equal_approx(Tecrube.takviye_sonrasi(80.0, 50.0, 100.0), 40.0):
		return "Takviye tecrübeyi eski/yeni güç oranıyla sulandırmalı."
	return ""


func sina_muharebe_tecrube_verir_ve_tecrube_hasari_artirir() -> String:
	var oyun: Oyun = _oyun()
	oyun.savas_ilan_et("FIN", "SWE", 0)
	var bolge: Bolge = oyun.dunya.bolgeler[oyun.dunya.ulkeler["SWE"].baslangic_bolgeleri[0]]
	var savunan: Birlik = Birlik.new()
	savunan.sahip = "SWE"
	savunan.bolge_id = bolge.id
	savunan.guc = 100.0
	var saldiran: Birlik = Birlik.new()
	saldiran.sahip = "FIN"
	saldiran.bolge_id = bolge.id
	saldiran.guc = 100.0
	var katilanlar: Array[Birlik] = [savunan, saldiran]
	oyun.birlikler.append_array(katilanlar)
	oyun._muharebeyi_coz(bolge, katilanlar, 1)
	if not is_equal_approx(saldiran.tecrube, Tecrube.saatlik()) or not is_equal_approx(savunan.tecrube, Tecrube.saatlik()):
		return "Muharebedeki iki taraf da saatlik tecrübe kazanmalı (%.2f, %.2f)." % [saldiran.tecrube, savunan.tecrube]
	saldiran.tecrube = 0.0
	var acemi_hasar: float = oyun._verilen_hasar([saldiran] as Array[Birlik], [savunan] as Array[Birlik], true, bolge)
	saldiran.tecrube = 95.0
	var seckin_hasar: float = oyun._verilen_hasar([saldiran] as Array[Birlik], [savunan] as Array[Birlik], true, bolge)
	if not is_equal_approx(seckin_hasar / acemi_hasar, Tecrube.carpan(95.0) / Tecrube.carpan(0.0)):
		return "Seçkin tümen acemiden çarpanı kadar çok hasar vermeli (%.3f)." % (seckin_hasar / acemi_hasar)
	return ""


func sina_zafer_tecrubesi() -> String:
	var oyun: Oyun = _oyun()
	oyun.savas_ilan_et("FIN", "SWE", 0)
	var bolge: Bolge = oyun.dunya.bolgeler[oyun.dunya.ulkeler["SWE"].baslangic_bolgeleri[0]]
	var savunan: Birlik = Birlik.new()
	savunan.sahip = "SWE"
	savunan.bolge_id = bolge.id
	savunan.guc = 1.5
	var saldiran: Birlik = Birlik.new()
	saldiran.sahip = "FIN"
	saldiran.bolge_id = bolge.id
	saldiran.guc = 100.0
	var katilanlar: Array[Birlik] = [savunan, saldiran]
	oyun.birlikler.append_array(katilanlar)
	oyun._muharebeyi_coz(bolge, katilanlar, 1)
	if bolge.sahip != "FIN":
		return "Zayıf savunan yenilmeli."
	if saldiran.tecrube < Tecrube.zafer():
		return "Bölgeyi alan saldırgan zafer tecrübesi kazanmalı (%.2f)." % saldiran.tecrube
	return ""


func sina_takviye_sulandirir_ve_kayitta_kalir() -> String:
	var oyun: Oyun = _oyun()
	var birlik: Birlik = null
	for b: Birlik in oyun.birlikler:
		if b.sahip == "TUR":
			birlik = b
			break
	birlik.guc = 50.0
	birlik.tecrube = 80.0
	oyun.insan_gucu.gunu_isle(oyun)
	if birlik.guc <= 50.0 or birlik.tecrube >= 80.0:
		return "Takviye gücü artırıp tecrübeyi azaltmalı (güç %.1f, tecrübe %.1f)." % [birlik.guc, birlik.tecrube]
	var beklenen: float = 80.0 * 50.0 / birlik.guc
	if not is_equal_approx(birlik.tecrube, beklenen):
		return "Tecrübe eski/yeni güç oranıyla çarpılmalı (%.2f, beklenen %.2f)." % [birlik.tecrube, beklenen]
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	var en_cok: float = 0.0
	for b: Birlik in yeni.birlikler:
		en_cok = maxf(en_cok, b.tecrube)
	if not is_equal_approx(en_cok, birlik.tecrube):
		return "Tecrübe kayıttan gelmeli."
	return ""
