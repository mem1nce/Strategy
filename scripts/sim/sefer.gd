class_name Sefer
extends RefCounted
## Kıta seferleri (TASARIM.md 5e): yalnızca bir kıtada ya da bölgede (ülke listesi) geçen oyun. Tanımlar data/campaigns.json'da;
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


## Seferin kıtası (world.json'daki adıyla); sefer yoksa ya da bölgesel seferse boş.
static func kitasi(sefer_id: String) -> String:
	return str(tanim(sefer_id).get("kita", ""))


## Seferin ülkeleri (id -> true): bölgesel seferde `ulkeler` listesindekiler (haritada olanlar),
## değilse kıtanın ülkeleri. Sefer yoksa boş.
static func ulkeleri(dunya: Dunya, sefer_id: String) -> Dictionary:
	var t: Dictionary = tanim(sefer_id)
	var sonuc: Dictionary = {}
	if t.is_empty():
		return sonuc
	if t.has("ulkeler"):
		for ulke_id: Variant in (t["ulkeler"] as Array):
			if dunya.ulkeler.has(str(ulke_id)):
				sonuc[str(ulke_id)] = true
		return sonuc
	var kita: String = str(t.get("kita", ""))
	for ulke: Ulke in dunya.ulke_listesi:
		if ulke.kita == kita:
			sonuc[ulke.id] = true
	return sonuc


## Seferde kıtadaki bölgelerin ne kadarı alınınca kazanılır.
static func zafer_orani() -> float:
	tanimlar()
	return float(_veri.get("zafer_orani", 0.5))


## Seferin ülke sayısı.
static func ulke_sayisi(dunya: Dunya, sefer_id: String) -> int:
	return ulkeleri(dunya, sefer_id).size()


## Seferin ülkelerinin anakaralarını kapsayan kutu (kamera buraya odaklanır).
static func kutusu(dunya: Dunya, sefer_id: String) -> Rect2:
	var ulkeler: Dictionary = ulkeleri(dunya, sefer_id)
	var kutu: Rect2 = Rect2()
	var ilk: bool = true
	for ulke: Ulke in dunya.ulke_listesi:
		if not ulkeler.has(ulke.id):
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
