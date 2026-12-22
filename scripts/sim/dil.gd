class_name Dil
extends RefCounted
## Oyunun dili (TASARIM.md 10g). Kaynak metinler Türkçedir; İngilizce karşılıklar
## data/translation_en.json'dadır ("Türkçe" -> "English"). Godot'nun çeviri sunucusuna bir
## Translation olarak yüklenir: düz arayüz metinleri kendiliğinden, biçimli metinler `m()` ile çevrilir.

const CEVIRI_DOSYASI: String = "res://data/translation_en.json"
const DILLER: Array[String] = ["tr", "en"]

## Seçili dil: "tr" ya da "en" (Ayarlar saklar).
static var kod: String = "tr"
## İngilizce kalıpta sayıdan sonraki çoğul sözcük (bkz. adet).
static var _cogul: RegEx = null
static var _ceviri: Translation = null


## Çeviri dosyasını bir kez yükler ve seçili dili uygular. İngilizce çeviri yalnızca İngilizce
## seçiliyken çeviri sunucusundadır: Godot, seçili dilde çeviri bulamayınca yedek dile (varsayılanı
## "en") bakar; çeviri hep yüklü olsaydı Türkçede de düz metinler İngilizce görünürdü.
static func uygula(yeni_kod: String) -> void:
	kod = yeni_kod if DILLER.has(yeni_kod) else "tr"
	if _ceviri == null:
		_ceviri = Translation.new()
		_ceviri.locale = "en"
		var metinler: Dictionary = VeriOkuyucu.sozluk_oku(CEVIRI_DOSYASI).get("metinler", {})
		for kaynak: String in metinler:
			var karsilik: String = str(metinler[kaynak])
			if karsilik != "":
				_ceviri.add_message(kaynak, karsilik)
	if kod == "en":
		TranslationServer.add_translation(_ceviri)
	else:
		TranslationServer.remove_translation(_ceviri)
	TranslationServer.set_locale(kod)


## Telefonun diline göre ilk açılıştaki dil.
static func varsayilan() -> String:
	return "tr" if OS.get_locale_language() == "tr" else "en"


static func ingilizce_mi() -> bool:
	return kod == "en"


## Metnin seçili dildeki karşılığı (Türkçe seçiliyse ya da karşılığı yoksa kendisi).
static func m(metin: String) -> String:
	if kod == "tr" or metin == "":
		return metin
	return String(TranslationServer.translate(metin))


## İçinde tek sayı olan metin ("%d tümen", "Savaşa %d gün"). İngilizcede sayı 1 ise sayıdan sonraki
## sözcüğün çoğul eki düşer ("1 division", "War in 1 day").
static func adet(metin: String, sayi: int) -> String:
	var kalip: String = m(metin)
	if kod == "en" and sayi == 1:
		if _cogul == null:
			_cogul = RegEx.create_from_string("%d (\\w+?)s\\b")  # metin-degil
		kalip = _cogul.sub(kalip, "%d $1")
	return kalip % sayi


## Veri dosyalarındaki adlar: İngilizce seçiliyse `ad_en` (varsa), yoksa `ad`.
static func veri_adi(veri: Dictionary, yedek: String) -> String:
	var ad: String = str(veri.get("ad", yedek))
	if kod == "en":
		return str(veri.get("ad_en", ad))
	return ad
