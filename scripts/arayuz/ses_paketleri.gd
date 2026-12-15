class_name SesPaketleri
extends RefCounted
## Ses paketleri (TASARIM.md 10e-3): müzik ve efekt dosyalarının klasörleri. Tanımlar
## data/sound_packs.json'da; seçim Ayarlar.ses_paketi'nde. Kilitli ya da bilinmeyen paket seçiliyse
## standart paket kullanılır.

const TANIM_DOSYASI: String = "res://data/sound_packs.json"
const VARSAYILAN: String = "standart"

static var _tanimlar: Array[Dictionary] = []


static func tanimlar() -> Array[Dictionary]:
	if _tanimlar.is_empty():
		for t: Dictionary in (VeriOkuyucu.sozluk_oku(TANIM_DOSYASI).get("paketler", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


## Şu an kullanılan paket (seçili ve açıksa o, değilse standart).
static func secili() -> Dictionary:
	var standart: Dictionary = {}
	for t: Dictionary in tanimlar():
		if t["id"] == Ayarlar.ses_paketi and Magaza.acik_mi("ses", str(t["id"])):
			return t
		if t["id"] == VARSAYILAN:
			standart = t
	return standart


## Seçili paketteki dosyanın yolu; `tur`: "muzik" ya da "ses", `dosya`: ör. "menu.wav".
static func yol(tur: String, dosya: String) -> String:
	var klasor: String = str(secili().get(tur, "res://music" if tur == "muzik" else "res://sounds"))
	return klasor.path_join(dosya)


## Açık paketler arasında bir sonrakinin id'si (kilitliler atlanır).
static func sonraki() -> String:
	var acik: Array[String] = []
	for t: Dictionary in tanimlar():
		if Magaza.acik_mi("ses", str(t["id"])):
			acik.append(str(t["id"]))
	if acik.is_empty():
		return VARSAYILAN
	return acik[(acik.find(str(secili().get("id", VARSAYILAN))) + 1) % acik.size()]
