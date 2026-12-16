class_name Tecrube
extends RefCounted
## Birlik tecrübesi (TASARIM.md 8j): seviyeler, hasar çarpanı ve kazanç miktarları.
## Sayılar data/balance.json -> "tecrube"; ilk kullanımda bir kez okunur. Durum tutmaz.

const DENGE_DOSYASI: String = "res://data/balance.json"
const AZAMI: float = 100.0

static var _ayar: Dictionary = {}
static var _dil: String = ""


static func _yukle() -> Dictionary:
	# Dil değişince seviye adları yeniden (çevrilmiş) okunur.
	if _ayar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_ayar = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("tecrube", {})
	return _ayar


## Muharebede bir saatte kazanılan tecrübe.
static func saatlik() -> float:
	return float(_yukle().get("saatlik", 0.25))


## Bölgeyi muharebeyle ele geçiren saldırgan tümenlerin kazancı.
static func zafer() -> float:
	return float(_yukle().get("zafer", 5.0))


## Seviyeler: {"ad", "esik", "carpan"}, eşiğe göre artan sırada.
static func _seviyeler() -> Array:
	var liste: Array = _yukle().get("seviyeler", [])
	return liste if not liste.is_empty() else [{"ad": "", "esik": 0, "carpan": 1.0}]


## Tecrübenin seviyesi: 0 Acemi, 1 Deneyimli, 2 Usta, 3 Seçkin.
static func seviye(tecrube: float) -> int:
	var sonuc: int = 0
	var liste: Array = _seviyeler()
	for i: int in liste.size():
		if tecrube >= float((liste[i] as Dictionary).get("esik", 0)):
			sonuc = i
	return sonuc


static func seviye_sayisi() -> int:
	return _seviyeler().size()


## Seviyenin hasar çarpanı.
static func carpan(tecrube: float) -> float:
	return float((_seviyeler()[seviye(tecrube)] as Dictionary).get("carpan", 1.0))


## Seviyenin adı (ör. "Usta").
static func ad(seviye_no: int) -> String:
	var liste: Array = _seviyeler()
	return str((liste[clampi(seviye_no, 0, liste.size() - 1)] as Dictionary).get("ad", ""))


## Takviye sonrası tecrübe: yeni askerler acemidir, eski gücün yeni güce oranıyla sulanır.
static func takviye_sonrasi(tecrube: float, eski_guc: float, yeni_guc: float) -> float:
	if yeni_guc <= 0.0:
		return tecrube
	return tecrube * clampf(eski_guc / yeni_guc, 0.0, 1.0)
