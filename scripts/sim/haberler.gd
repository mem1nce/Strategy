class_name Haberler
extends RefCounted
## Dünya haberleri (TASARIM.md 12a): savaş, barış, teslim, başkentin düşmesi, iflas, ittifak,
## isyanla kopan bölge ve ekonomik olaylar. Son `AZAMI` haberi tutar. Oyunu etkilemez; yalnızca
## olan biteni anlatır.

## Tutulan haber sayısı; fazlası en eskiden silinir.
const AZAMI: int = 80
const SAVAS: String = "savas"
const BARIS: String = "baris"
const TESLIM: String = "teslim"
const BASKENT: String = "baskent"
const IFLAS: String = "iflas"
const ITTIFAK: String = "ittifak"
const ISYAN: String = "isyan"
const OLAY: String = "olay"
## Oyuncuyu doğrudan ilgilendirmese de öne çıkan türler.
const ONEMLI_TURLER: Array[String] = [TESLIM, BASKENT, IFLAS]

## Yeniden eskiye: {"saat": int, "tur": String, "metin": String, "bolge": String, "ulkeler": Array}.
var liste: Array[Dictionary] = []


## Yeni bir haber ekler ve `Oyun.haber_eklendi` yayar. `ulkeler`, haberin ilgili olduğu ülkeler;
## `bolge_id`, habere dokununca gidilecek bölge (boş olabilir).
func ekle(oyun: Oyun, tur: String, metin: String, bolge_id: String, ulkeler: Array, su_anki_saat: int) -> void:
	var haber: Dictionary = {"saat": su_anki_saat, "tur": tur, "metin": metin, "bolge": bolge_id, "ulkeler": ulkeler}
	liste.push_front(haber)
	if liste.size() > AZAMI:
		liste.resize(AZAMI)
	oyun.haber_eklendi.emit(haber)


## Haber oyuncunun çevresinden mi: kendisi, komşuları, müttefikleri, savaştığı ülkeler ya da
## ticaret ortakları. Ülkesi olmayan haber (dünya ekonomisi) herkesi ilgilendirir.
static func yakin_mi(oyun: Oyun, haber: Dictionary) -> bool:
	var ulkeler: Array = haber.get("ulkeler", [])
	if ulkeler.is_empty():
		return true
	var cevre: Dictionary[String, bool] = cevre_ulkeleri(oyun)
	for ulke_id: Variant in ulkeler:
		if cevre.has(str(ulke_id)):
			return true
	return false


## Oyuncunun çevresindeki ülkeler (kendisi dahil); bkz. yakin_mi.
static func cevre_ulkeleri(oyun: Oyun) -> Dictionary[String, bool]:
	var sonuc: Dictionary[String, bool] = {}
	var ben: String = oyun.oyuncu_ulkesi
	if ben == "":
		return sonuc
	sonuc[ben] = true
	var komsular: Dictionary[String, Array] = oyun.dunya.komsu_ulkeler(ben)
	for tur: String in komsular:
		for ulke_id: Variant in komsular[tur]:
			sonuc[str(ulke_id)] = true
	for ulke_id: Variant in oyun.diplomasi.muttefikleri(ben):
		sonuc[str(ulke_id)] = true
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if oyun.savasta_mi(ben, ulke.id) or not oyun.ticaret.anlasma(ben, ulke.id).is_empty():
			sonuc[ulke.id] = true
	return sonuc


## Haber ekranda kısa bir şeritle de gösterilsin mi: oyuncunun kendi olayları zaten bildirim
## kartıdır, gösterilmez; çevresindekiler ve önemli türler gösterilir.
static func seritte_mi(oyun: Oyun, haber: Dictionary) -> bool:
	var ulkeler: Array = haber.get("ulkeler", [])
	if oyun.oyuncu_ulkesi == "" or ulkeler.is_empty() or ulkeler.has(oyun.oyuncu_ulkesi):
		return false
	return str(haber["tur"]) in ONEMLI_TURLER or yakin_mi(oyun, haber)


func kayit_verisi() -> Array:
	return liste.duplicate()


func kayittan_yukle(veri: Array) -> void:
	liste = []
	for h: Dictionary in veri:
		liste.append({"saat": int(h.get("saat", 0)), "tur": str(h.get("tur", "")), "metin": str(h.get("metin", "")),
			"bolge": str(h.get("bolge", "")), "ulkeler": h.get("ulkeler", [])})
