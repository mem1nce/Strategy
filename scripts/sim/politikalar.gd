class_name Politikalar
extends RefCounted
## Ülke politikaları (TASARIM.md 8m): askerlik ve ekonomi politikası, etkileri, değiştirme bedeli ve
## yapay zekânın seçimi. Ayarlar data/policies.json. Çizim ya da girdi yoktur.

const AYAR_DOSYASI: String = "res://data/policies.json"
const ASKERLIK: String = "askerlik"
const EKONOMI: String = "ekonomi"

static var _ayar: Dictionary = {}
static var _dil: String = ""

## Ülke id -> {grup id -> seçenek id}; olağan seçenekler yazılmaz.
var secimler: Dictionary[String, Dictionary] = {}
## "ülke|grup" -> son değiştirildiği saat.
var son_degisimler: Dictionary[String, int] = {}


static func ayarlar() -> Dictionary:
	if _ayar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_ayar = VeriOkuyucu.sozluk_oku(AYAR_DOSYASI)
	return _ayar


static func gruplar() -> Array:
	return ayarlar().get("gruplar", [])


static func grup(grup_id: String) -> Dictionary:
	for g: Variant in gruplar():
		if str((g as Dictionary).get("id", "")) == grup_id:
			return g
	return {}


static func secenek(grup_id: String, secenek_id: String) -> Dictionary:
	for s: Variant in (grup(grup_id).get("secenekler", []) as Array):
		if str((s as Dictionary).get("id", "")) == secenek_id:
			return s
	return {}


static func varsayilan(grup_id: String) -> String:
	return str(grup(grup_id).get("varsayilan", ""))


static func bedel() -> float:
	return float(ayarlar().get("degistirme_bedeli", 100))


static func bekleme_gun() -> int:
	return int(ayarlar().get("bekleme_gun", 30))


func secili(ulke_id: String, grup_id: String) -> String:
	return str((secimler.get(ulke_id, {}) as Dictionary).get(grup_id, varsayilan(grup_id)))


## Ülkenin iki politikasının etkisinin toplamı (`gelir`, `istikrar`, `tumen_maliyeti`, `tumen_suresi`
## eklenir; `asker` çarpılır).
func deger(ulke_id: String, etki: String) -> float:
	var secim: Dictionary = secimler.get(ulke_id, {})
	if etki == "asker":
		var carpan: float = 1.0
		for grup_id: String in secim:
			carpan *= float(secenek(grup_id, secim[grup_id]).get("asker", 1.0))
		return carpan
	var toplam: float = 0.0
	for grup_id: String in secim:
		toplam += float(secenek(grup_id, secim[grup_id]).get(etki, 0.0))
	return toplam


## Değiştirmeye kalan gün (0: değiştirilebilir).
func kalan_gun(ulke_id: String, grup_id: String, su_anki_saat: int) -> int:
	var son: int = int(son_degisimler.get("%s|%s" % [ulke_id, grup_id], -1))
	if son < 0:
		return 0
	return maxi(0, ceili((son + bekleme_gun() * 24 - su_anki_saat) / 24.0))


## Değiştirilemiyorsa nedeni, değiştirilebiliyorsa boş metin.
func engel(oyun: Oyun, ulke_id: String, grup_id: String, secenek_id: String, su_anki_saat: int) -> String:
	if secenek(grup_id, secenek_id).is_empty():
		return "?"
	if secili(ulke_id, grup_id) == secenek_id:
		return Dil.m("Zaten seçili.")
	var kalan: int = kalan_gun(ulke_id, grup_id, su_anki_saat)
	if kalan > 0:
		return Dil.adet("%d gün sonra değiştirilebilir.", kalan)
	if float(oyun.hazineler.get(ulke_id, 0.0)) < bedel():
		return Dil.m("Değiştirmek için %d hazine gerekir.") % roundi(bedel())
	return ""


## Politikayı değiştirir (bedel hazineden düşülür). Değişirse true.
func degistir(oyun: Oyun, ulke_id: String, grup_id: String, secenek_id: String, su_anki_saat: int) -> bool:
	if engel(oyun, ulke_id, grup_id, secenek_id, su_anki_saat) != "":
		return false
	oyun.hazineler[ulke_id] = float(oyun.hazineler.get(ulke_id, 0.0)) - bedel()
	var secim: Dictionary = secimler.get(ulke_id, {})
	if secenek_id == varsayilan(grup_id):
		secim.erase(grup_id)
	else:
		secim[grup_id] = secenek_id
	if secim.is_empty():
		secimler.erase(ulke_id)
	else:
		secimler[ulke_id] = secim
	son_degisimler["%s|%s" % [ulke_id, grup_id]] = su_anki_saat
	return true


## Yapay zekâ (günde bir): savaştaysa seferberlik, uzun süredir barıştaysa olağan askerlik. Ekonomi
## politikasını değiştirmez (savaş ekonomisi de seçince savaşlar dengeyi bozacak kadar çabuk
## bitiyordu; bkz. tests/uzun_kosu.gd).
func yz_dusun(oyun: Oyun, ulke_id: String, savasta: bool, su_anki_saat: int) -> void:
	var hedefler: Dictionary = {ASKERLIK: "seferberlik" if savasta else varsayilan(ASKERLIK)}
	for grup_id: String in hedefler:
		if secili(ulke_id, grup_id) == hedefler[grup_id]:
			continue
		if savasta and float(oyun.hazineler.get(ulke_id, 0.0)) < bedel() * 2.0:
			continue
		var son: int = int(son_degisimler.get("%s|%s" % [ulke_id, grup_id], -1))
		if not savasta and son >= 0 and su_anki_saat - son < int(ayarlar().get("baris_donus_gun", 60)) * 24:
			continue
		degistir(oyun, ulke_id, grup_id, hedefler[grup_id], su_anki_saat)


func ulkeyi_sil(ulke_id: String) -> void:
	secimler.erase(ulke_id)


func kayit_verisi() -> Dictionary:
	return {"secimler": secimler, "son_degisimler": son_degisimler}


func kayittan_yukle(veri: Dictionary) -> void:
	secimler = {}
	var s: Dictionary = veri.get("secimler", {})
	for ulke_id: String in s:
		var temiz: Dictionary = {}
		var d: Dictionary = s[ulke_id]
		for grup_id: String in d:
			if not secenek(grup_id, str(d[grup_id])).is_empty():
				temiz[grup_id] = str(d[grup_id])
		if not temiz.is_empty():
			secimler[ulke_id] = temiz
	son_degisimler = {}
	var sd: Dictionary = veri.get("son_degisimler", {})
	for k: String in sd:
		son_degisimler[k] = int(sd[k])
