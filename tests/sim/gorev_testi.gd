extends RefCounted
## Görevler (TASARIM.md 8g) ve başarımlar (8h).


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	oyun.oyuncuyu_sec("TUR")
	return oyun


func _gorev(oyun: Oyun, id: String) -> Dictionary:
	for g: Dictionary in oyun.gorevler.aktif:
		if g["id"] == id:
			return g
	return {}


func sina_oyuncu_secilince_gorevler_gelir() -> String:
	var oyun: Oyun = _oyun()
	var gorevler: Gorevler = oyun.gorevler
	if gorevler.aktif.size() != gorevler.ayni_anda:
		return "Oyuncunun %d görevi olmalı: %d" % [gorevler.ayni_anda, gorevler.aktif.size()]
	var idler: Dictionary = {}
	for g: Dictionary in gorevler.aktif:
		idler[g["id"]] = true
		var sablon: Dictionary = gorevler.sablonlar[g["id"]]
		if float(g["hedef"]) <= Gorevler.olc(oyun, "TUR", sablon["olcu"]):
			return "Görev hedefi şu anki değerden büyük olmalı: %s" % str(g)
	if idler.size() != gorevler.aktif.size():
		return "Aynı şablondan iki görev olmamalı."
	return ""


func sina_tamamlanan_gorev_odul_verir_ve_yenilenir() -> String:
	var oyun: Oyun = _oyun()
	var gorevler: Gorevler = oyun.gorevler
	# Yalnızca bölge görevi (başka rastgele görev aynı gün bitip sayacı bozmasın): 2 bölge daha.
	gorevler.ayni_anda = 1
	gorevler.aktif = [{"id": "genisle", "baslangic": Gorevler.olc(oyun, "TUR", "bolge"),
			"hedef": Gorevler.olc(oyun, "TUR", "bolge") + 2.0}]
	oyun.gun_basladi(24)
	if _gorev(oyun, "genisle").is_empty():
		return "Hedefe ulaşılmadan görev bitmemeli."
	var grc: Array[Bolge] = oyun.dunya.ulkenin_bolgeleri("GRC")
	oyun._bolgeyi_devret(grc[1], "TUR", 24)
	oyun._bolgeyi_devret(grc[2], "TUR", 24)
	var hazine: float = oyun.hazineler["TUR"]
	oyun.gun_basladi(48)
	if not _gorev(oyun, "genisle").is_empty() or gorevler.tamamlanan != 1:
		return "Hedefe ulaşan görev tamamlanmalı."
	if oyun.hazineler["TUR"] <= hazine + oyun.ekonomi.net(oyun, "TUR") + 0.01:
		return "Görev ödülü (günlük gelir) hazineye eklenmeli."
	if gorevler.aktif.size() != gorevler.ayni_anda:
		return "Biten görevin yerine yenisi gelmeli."
	return ""


func sina_ulasilamayan_gorev_verilmez() -> String:
	var oyun: Oyun = _oyun()
	for dal: String in Teknoloji.DALLAR:
		(oyun.teknolojiler.get_or_add("TUR", {}) as Dictionary)[dal] = Teknoloji.azami_seviye()
	oyun.gorevler.aktif = []
	for i: int in 20:
		oyun.gorevler.doldur(oyun, func() -> float: return 0.5)
		if not _gorev(oyun, "bilim").is_empty():
			return "Bütün araştırmaları bitmiş ülkeye araştırma görevi verilmemeli."
		oyun.gorevler.aktif = []
	return ""


func sina_gorev_ve_sayac_kayitta_korunur() -> String:
	var oyun: Oyun = _oyun()
	oyun.gorevler.tamamlanan = 4
	oyun.sayac_artir("ele_gecirilen", 3)
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.gorevler.aktif.size() != oyun.gorevler.aktif.size() or yeni.gorevler.tamamlanan != 4 \
			or int(yeni.sayaclar.get("ele_gecirilen", 0)) != 3:
		return "Görevler ve sayaçlar kayıtta korunmalı."
	return ""


func sina_basarim_acilir_ve_kalici() -> String:
	Basarimlar.acilanlar = {}
	var oyun: Oyun = _oyun()
	if not Basarimlar.denetle(oyun).is_empty():
		return "Oyun başında başarım açılmamalı."
	oyun._savasa_gir("TUR", "GRC", 0)
	oyun._bolgeyi_devret(oyun.dunya.ulkenin_bolgeleri("GRC")[1], "TUR", 0)
	var yeniler: Array[Dictionary] = Basarimlar.denetle(oyun)
	if yeniler.size() != 1 or yeniler[0]["id"] != "ilk_fetih":
		return "İlk bölgeyi alınca 'İlk fetih' açılmalı: %s" % str(yeniler)
	if not Basarimlar.denetle(oyun).is_empty():
		return "Açılan başarım ikinci kez bildirilmemeli."
	Basarimlar.acilanlar = {}
	Basarimlar.yukle()
	if not Basarimlar.acilanlar.has("ilk_fetih"):
		return "Açılan başarım dosyadan geri okunmalı."
	return ""


func sina_sartli_baris_ve_isyan_sayaci() -> String:
	var oyun: Oyun = _oyun()
	oyun._savasa_gir("TUR", "GRC", 0)
	var guclu: Birlik = Birlik.new()
	guclu.sahip = "TUR"
	guclu.bolge_id = "TUR_1"
	guclu.guc = 100000.0
	oyun.birlikler.append(guclu)
	if not oyun.baris_teklif_et("TUR", "GRC", 0, 10, 0) or int(oyun.sayaclar.get("sartli_baris", 0)) != 1:
		return "Tazminatlı barış sayılmalı."
	var bolge: Bolge = oyun.dunya.ulkenin_bolgeleri("GRC")[1]
	oyun._bolgeyi_devret(bolge, "TUR", 0)
	bolge.isyan = 5.0
	var asker: Birlik = Birlik.new()
	asker.sahip = "TUR"
	asker.bolge_id = bolge.id
	asker.guc = 100.0
	oyun.birlikler.append(asker)
	oyun.istikrar.gunu_isle(oyun, 24, func() -> float: return 1.0)
	if int(oyun.sayaclar.get("isyan_bastirilan", 0)) != 1:
		return "Bastırılan isyan sayılmalı."
	return ""
