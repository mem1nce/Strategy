class_name Zorluk
extends RefCounted
## Zorluk seviyeleri (TASARIM.md 5b). Tanımlar data/difficulty.json'da; çarpanlar yalnızca
## oyuncunun ülkesine uygulanır. Durum tutmaz: seçili seviye Oyun.zorluk'tadır.

const ZORLUK_DOSYASI: String = "res://data/difficulty.json"
const VARSAYILAN: String = "normal"

static var _tanimlar: Array[Dictionary] = []
static var _dil: String = ""


static func tanimlar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _tanimlar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_tanimlar.clear()
		for t: Dictionary in (VeriOkuyucu.sozluk_oku(ZORLUK_DOSYASI).get("zorluklar", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


## Bilinmeyen id için boş sözlük döner.
static func tanim(id: String) -> Dictionary:
	for t: Dictionary in tanimlar():
		if t["id"] == id:
			return t
	return {}


static func ad(id: String) -> String:
	return str(tanim(id).get("ad", "Normal"))
