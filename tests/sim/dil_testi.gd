extends RefCounted
## Dil (TASARIM.md 10g): çeviri dosyası, yer tutucular, dil değiştirme, veri adları.

const YER_TUTUCU: String = "%[-+ 0#]*[0-9]*(\\.[0-9]+)?[sdfixXc]"


func _yer_tutucular(metin: String) -> Array[String]:
	var ifade: RegEx = RegEx.create_from_string(YER_TUTUCU)
	var sonuc: Array[String] = []
	for eslesme: RegExMatch in ifade.search_all(metin.replace("%%", "")):
		sonuc.append(eslesme.get_string())
	return sonuc


func sina_her_metnin_karsiligi_var_ve_yer_tutucular_ayni() -> String:
	var metinler: Dictionary = VeriOkuyucu.sozluk_oku(Dil.CEVIRI_DOSYASI).get("metinler", {})
	if metinler.size() < 300:
		return "Çeviri dosyasında en az 300 metin olmalı (%d)." % metinler.size()
	for kaynak: String in metinler:
		var karsilik: String = str(metinler[kaynak])
		if karsilik == "":
			return "Karşılığı boş: %s (python tools/metinleri_topla.py --eksik)" % kaynak
		var beklenen: Array[String] = _yer_tutucular(kaynak)
		if beklenen.is_empty() and not kaynak.contains("%%"):
			continue
		if beklenen != _yer_tutucular(karsilik) or kaynak.count("%%") != karsilik.count("%%"):
			return "Yer tutucular farklı: \"%s\" -> \"%s\"" % [kaynak, karsilik]
	return ""


func sina_dil_degisince_metinler_cevrilir() -> String:
	Dil.uygula("en")
	var ingilizce: String = Dil.m("Kapat")
	var bicimli: String = Dil.m("%s bölgesini ele geçirdin.") % "Gyumri"
	var bilinmeyen: String = Dil.m("böyle bir metin yok")
	Dil.uygula("tr")
	if ingilizce != "Close":
		return "İngilizcede 'Kapat' -> 'Close' olmalı: %s" % ingilizce
	if bicimli != "You captured Gyumri.":
		return "Biçimli metin çevrilip doldurulmalı: %s" % bicimli
	if bilinmeyen != "böyle bir metin yok":
		return "Karşılığı olmayan metin olduğu gibi kalmalı."
	if Dil.m("Kapat") != "Kapat" or TranslationServer.get_locale() != "tr":
		return "Türkçeye dönünce metinler Türkçe olmalı."
	# Düğme ve başlıklar çeviri sunucusundan kendiliğinden çevrilir; Türkçede yedek dile (en)
	# düşmemeli.
	if String(TranslationServer.translate("Kapat")) != "Kapat":
		return "Türkçede arayüz metinleri İngilizceye düşmemeli: %s" % TranslationServer.translate("Kapat")
	return ""


func sina_ingilizcede_tekil() -> String:
	Dil.uygula("en")
	var bir: String = Dil.adet("%d tümen", 1)
	var iki: String = Dil.adet("%d tümen", 2)
	var cumle: String = Dil.adet("%d tümen terhis edildi.", 1)
	Dil.uygula("tr")
	if bir != "1 division" or iki != "2 divisions":
		return "İngilizcede 1 tekil, ötekiler çoğul olmalı: %s, %s" % [bir, iki]
	if cumle != "1 division disbanded.":
		return "Cümle içinde de tekil olmalı: %s" % cumle
	return "" if Dil.adet("%d tümen", 1) == "1 tümen" else "Türkçede sayılı metin değişmemeli."


func sina_veri_ve_dunya_adlari_cevrilir() -> String:
	Dil.uygula("en")
	var kararlar: Kararlar = Kararlar.new()
	var dunya: Dunya = Dunya.yukle()
	Dil.uygula("tr")
	if str(kararlar.tanimlar["hasat"]["baslik"]) != "Bountiful harvest":
		return "Veri dosyalarındaki başlıklar okunurken çevrilmeli: %s" % kararlar.tanimlar["hasat"]["baslik"]
	if dunya.ulkeler["TUR"].ad != "Turkey" or dunya.ulkeler["GRC"].ad != "Greece":
		return "Ülke adları İngilizce olmalı: %s, %s" % [dunya.ulkeler["TUR"].ad, dunya.ulkeler["GRC"].ad]
	var atina: String = dunya.ulkeler["GRC"].baskent_bolgesi
	if dunya.bolgeler[atina].ad != "Athens":
		return "Şehir adları İngilizce olmalı: %s" % dunya.bolgeler[atina].ad
	if Dunya.yukle().ulkeler["TUR"].ad != "Türkiye":
		return "Türkçede ülke adı Türkçe kalmalı."
	return ""


func sina_ayar_dili_saklanir() -> String:
	Ayarlar.dil = "en"
	Ayarlar.kaydet()
	Ayarlar.dil = ""
	Ayarlar.yukle()
	var okunan: String = Ayarlar.dil
	Ayarlar.dil = ""
	Ayarlar.kaydet()
	if okunan != "en":
		return "Dil ayarı kaydedilip geri okunmalı: %s" % okunan
	return ""
