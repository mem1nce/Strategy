class_name Sefer
extends RefCounted
## Kıta seferleri (TASARIM.md 5e): yalnızca bir kıtada geçen oyun. Tanımlar data/campaigns.json'da;
## oyunun seferi `Oyun.sefer`de (boşsa bütün dünya). Durum tutmaz.

const TANIM_DOSYASI: String = "res://data/campaigns.json"

static var _veri: Dictionary = {}
static var _tanimlar: Array[Dictionary] = []
static var _dil: String = ""


static func tanimlar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _tanimlar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_tanimlar.clear()
		_veri = VeriOkuyucu.sozluk_oku(TANIM_DOSYASI)
		for t: Dictionary in (_veri.get("seferler", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


static func tanim(sefer_id: String) -> Dictionary:
	for t: Dictionary in tanimlar():
		if t["id"] == sefer_id:
			return t
	return {}


## Seferin kıtası (world.json'daki adıyla); sefer yoksa boş.
static func kitasi(sefer_id: String) -> String:
	return str(tanim(sefer_id).get("kita", ""))


## Seferde kıtadaki bölgelerin ne kadarı alınınca kazanılır.
static func zafer_orani() -> float:
	tanimlar()
	return float(_veri.get("zafer_orani", 0.5))


## Seferin kıtasındaki ülke sayısı.
static func ulke_sayisi(dunya: Dunya, sefer_id: String) -> int:
	var kita: String = kitasi(sefer_id)
	var sayi: int = 0
	for ulke: Ulke in dunya.ulke_listesi:
		if ulke.kita == kita:
			sayi += 1
	return sayi


## Seferin kıtasındaki ülkelerin anakaralarını kapsayan kutu (kamera buraya odaklanır).
static func kutusu(dunya: Dunya, sefer_id: String) -> Rect2:
	var kita: String = kitasi(sefer_id)
	var kutu: Rect2 = Rect2()
	var ilk: bool = true
	for ulke: Ulke in dunya.ulke_listesi:
		if ulke.kita != kita:
			continue
		kutu = ulke.anakara_kutusu if ilk else kutu.merge(ulke.anakara_kutusu)
		ilk = false
	return kutu


## Seferi taze kurulmuş oyuna uygular (senaryodan ÖNCE çağrılır ki senaryonun savaşları ve
## ittifakları yalnızca seferin ülkeleri arasında kurulsun). Bilinmeyen id hiçbir şey yapmaz.
static func uygula(oyun: Oyun, sefer_id: String) -> void:
	if tanim(sefer_id).is_empty():
		return
	oyun.sefer = sefer_id
