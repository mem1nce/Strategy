class_name Istikrar
extends RefCounted
## Ülke istikrarı ve isyan (TASARIM.md 8e). Ülkelerin istikrar değerlerini tutar; bölgelerin
## isyan ilerlemesi Bolge.isyan'dadır. İşlevler `oyun` alır (Oyun'u saklamaz).
## Sayılar data/balance.json → "istikrar".

const DENGE_DOSYASI: String = "res://data/balance.json"

var baslangic: float = 70.0
var taban: float = 70.0
var gunluk_degisim: float = 1.0
var savas_cezasi: float = 10.0
var borc_cezasi: float = 20.0
var kayip_cezasi: float = 40.0
var yabanci_cezasi: float = 30.0
var baris_bonusu: float = 10.0
var gelir_etkisi: float = 0.5
var isyan_olasiligi: float = 0.003
var isyan_artisi: float = 3.0
var bastirma: float = 10.0

## Ülke id'si -> istikrar (0-100). Kaydı olmayan ülke `baslangic` değerindedir.
var degerler: Dictionary[String, float] = {}


func _init() -> void:
	var ayar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("istikrar", {})
	baslangic = float(ayar.get("baslangic", baslangic))
	taban = float(ayar.get("taban", taban))
	gunluk_degisim = float(ayar.get("gunluk_degisim", gunluk_degisim))
	savas_cezasi = float(ayar.get("savas_cezasi", savas_cezasi))
	borc_cezasi = float(ayar.get("borc_cezasi", borc_cezasi))
	kayip_cezasi = float(ayar.get("kayip_cezasi", kayip_cezasi))
	yabanci_cezasi = float(ayar.get("yabanci_cezasi", yabanci_cezasi))
	baris_bonusu = float(ayar.get("baris_bonusu", baris_bonusu))
	gelir_etkisi = float(ayar.get("gelir_etkisi", gelir_etkisi))
	isyan_olasiligi = float(ayar.get("isyan_olasiligi", isyan_olasiligi))
	isyan_artisi = float(ayar.get("isyan_artisi", isyan_artisi))
	bastirma = float(ayar.get("bastirma", bastirma))


func deger(ulke_id: String) -> float:
	return degerler.get(ulke_id, baslangic)


## Sanayi gelirinin çarpanı: istikrar `taban`dayken 1, üstünde fazla, altında az (bkz. gelir_etkisi).
func gelir_carpani(ulke_id: String) -> float:
	return 1.0 + gelir_etkisi * (deger(ulke_id) - taban) / 100.0


## Ülkenin istikrarının yöneldiği değer ve gerekçeleri: {"hedef": float, "gerekceler": [[metin, puan]]}.
## `paylar` verilirse (bkz. _bolge_paylari) bölgeler yeniden sayılmaz.
func hedef_ayrintisi(oyun: Oyun, ulke_id: String, paylar: Dictionary = {}) -> Dictionary:
	if paylar.is_empty():
		paylar = _bolge_paylari(oyun)
	var gerekceler: Array = []
	var savasta: bool = oyun._ulkenin_savasta_mi(ulke_id)
	var borclu: bool = float(oyun.hazineler.get(ulke_id, 0.0)) < 0.0
	if savasta:
		gerekceler.append(["Savaşta", -savas_cezasi])
	if borclu:
		gerekceler.append(["Borçlu", -borc_cezasi])
	if not savasta and not borclu:
		gerekceler.append(["Barış ve borçsuzluk", baris_bonusu])
	var pay: Vector2 = paylar.get(ulke_id, Vector2.ZERO)
	if pay.x > 0.0:
		gerekceler.append([Dil.m("Kaybedilen topraklar (%%%d)") % roundi(pay.x * 100.0), -kayip_cezasi * pay.x])
	if pay.y > 0.0:
		gerekceler.append([Dil.m("Yabancı topraklar (%%%d)") % roundi(pay.y * 100.0), -yabanci_cezasi * pay.y])
	var politika: float = oyun.politikalar.deger(ulke_id, "istikrar")
	if politika != 0.0:
		gerekceler.append(["Politikalar", politika])
	var bina: float = oyun.ozgun.deger(ulke_id, "istikrar")
	if bina != 0.0:
		gerekceler.append(["Özgün bina", bina])
	var hedef: float = taban
	for g: Array in gerekceler:
		hedef += float(g[1])
	return {"hedef": clampf(hedef, 0.0, 100.0), "gerekceler": gerekceler}


## Ülke id'si -> Vector2(başlangıç bölgelerinden başkasının elindekilerin payı, elindeki
## bölgelerden ev sahibi başka olanların payı).
func _bolge_paylari(oyun: Oyun) -> Dictionary:
	var ev_toplam: Dictionary[String, int] = {}
	var ev_kayip: Dictionary[String, int] = {}
	var elde: Dictionary[String, int] = {}
	var elde_yabanci: Dictionary[String, int] = {}
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		ev_toplam[bolge.ev_sahibi] = ev_toplam.get(bolge.ev_sahibi, 0) + 1
		elde[bolge.sahip] = elde.get(bolge.sahip, 0) + 1
		if bolge.sahip != bolge.ev_sahibi:
			ev_kayip[bolge.ev_sahibi] = ev_kayip.get(bolge.ev_sahibi, 0) + 1
			elde_yabanci[bolge.sahip] = elde_yabanci.get(bolge.sahip, 0) + 1
	var sonuc: Dictionary = {}
	for ulke_id: String in elde:
		sonuc[ulke_id] = Vector2(float(ev_kayip.get(ulke_id, 0)) / float(maxi(1, ev_toplam.get(ulke_id, 0))),
				float(elde_yabanci.get(ulke_id, 0)) / float(elde[ulke_id]))
	return sonuc


## Her gün başında: istikrarlar hedefe yaklaşır, isyanlar ilerler ya da bastırılır, yeni isyanlar
## çıkar. `zar` her bölge için çağrılan rastgele sayı üreteci (oyunun tohumlu üreteci).
func gunu_isle(oyun: Oyun, su_anki_saat: int, zar: Callable) -> void:
	var paylar: Dictionary = _bolge_paylari(oyun)
	for ulke_id: String in paylar:
		var hedef: float = float(hedef_ayrintisi(oyun, ulke_id, paylar)["hedef"])
		degerler[ulke_id] = move_toward(deger(ulke_id), hedef, gunluk_degisim)

	# Bölge id'si -> o bölgede duran tümeni olan ülkeler ve isyanı bastırma çarpanları.
	var duranlar: Dictionary[String, Dictionary] = {}
	for birlik: Birlik in oyun.birlikler:
		if not birlik.yuruyor_mu():
			var ulkeler: Dictionary = duranlar.get(birlik.bolge_id, {})
			ulkeler[birlik.sahip] = maxf(float(ulkeler.get(birlik.sahip, 0.0)),
					Ozgun.ozellik_degeri(birlik, "duzen", 1.0))
			duranlar[birlik.bolge_id] = ulkeler
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		if bolge.sahip == bolge.ev_sahibi:
			bolge.isyan = 0.0
			continue
		var asker: float = float((duranlar.get(bolge.id, {}) as Dictionary).get(bolge.sahip, 0.0))
		if bolge.isyan > 0.0:
			_isyani_ilerlet(oyun, bolge, asker, su_anki_saat)
		elif asker <= 0.0 and float(zar.call()) < isyan_olasiligi * (1.0 - deger(bolge.sahip) / 100.0) * 2.0:
			bolge.isyan = isyan_artisi
			oyun.isyan_basladi.emit(bolge.id)
			if bolge.sahip == oyun.oyuncu_ulkesi:
				oyun.bildirim_gonder.emit(Dil.m("%s bölgesinde isyan çıktı: tümen gönderip bastır.") % bolge.ad, bolge.id)
			oyun.isyan_degisti.emit()


## `asker`: bölgede duran tümenin bastırma çarpanı (tümen yoksa 0).
func _isyani_ilerlet(oyun: Oyun, bolge: Bolge, asker: float, su_anki_saat: int) -> void:
	if asker > 0.0:
		bolge.isyan = maxf(0.0, bolge.isyan - bastirma * asker)
		if bolge.isyan == 0.0:
			if bolge.sahip == oyun.oyuncu_ulkesi:
				oyun.sayac_artir("isyan_bastirilan")
				oyun.bildirim_gonder.emit(Dil.m("%s bölgesindeki isyan bastırıldı.") % bolge.ad, bolge.id)
			oyun.isyan_degisti.emit()
		return
	bolge.isyan = minf(100.0, bolge.isyan + isyan_artisi)
	if bolge.isyan < 100.0 or oyun.dunya.ulkenin_bolge_sayisi(bolge.ev_sahibi) == 0:
		return
	# İsyan kazandı: bölge ev sahibi ülkesine döner.
	var eski_sahip: String = bolge.sahip
	bolge.isyan = 0.0
	if eski_sahip == oyun.oyuncu_ulkesi:
		oyun.bildirim_gonder.emit(Dil.m("%s isyanla elinden çıktı: %s'a katıldı.") % [bolge.ad,
				oyun.dunya.ulkeler[bolge.ev_sahibi].ad], bolge.id)
	oyun.haberler.ekle(oyun, Haberler.ISYAN, Dil.m("%s isyanla %s yönetiminden çıkıp %s ülkesine döndü.") % [bolge.ad,
			oyun.dunya.ulkeler[eski_sahip].ad, oyun.dunya.ulkeler[bolge.ev_sahibi].ad], bolge.id,
			[eski_sahip, bolge.ev_sahibi], su_anki_saat)
	oyun._bolgeyi_devret(bolge, bolge.ev_sahibi, su_anki_saat)
	oyun.isyan_degisti.emit()


func kayit_verisi() -> Dictionary:
	return degerler.duplicate()


func kayittan_yukle(veri: Dictionary) -> void:
	degerler = {}
	for ulke_id: String in veri:
		degerler[ulke_id] = clampf(float(veri[ulke_id]), 0.0, 100.0)
