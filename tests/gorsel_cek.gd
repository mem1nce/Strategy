extends SceneTree
## Görsel karşılaştırma için ekran görüntüleri alır (docs/gorsel/).
##
## Çalıştırmak için (proje klasöründen, headless OLMADAN):
##   Godot --path . --resolution 1600x900 --script res://tests/gorsel_cek.gd -- <klasör> <önek>
## Örnek: ... -- docs/gorsel/sonra 16x9_
## Oyuncunun gerçek kaydına ve ayarlarına dokunmaz (sınama dosyalarını kullanır).
## Üçüncü argüman "en" ise görüntüler İngilizce alınır: ... -- docs/gorsel/en en_ en

var _klasor: String = ""
var _onek: String = ""
var _ana: Node = null


func _initialize() -> void:
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	_klasor = argumanlar[0] if argumanlar.size() > 0 else "docs/gorsel"
	_onek = argumanlar[1] if argumanlar.size() > 1 else ""
	if not _klasor.is_absolute_path():
		_klasor = ProjectSettings.globalize_path("res://").path_join(_klasor)
	DirAccess.make_dir_recursive_absolute(_klasor)
	KayitYoneticisi.kayit_dosyasi = "user://sinama_kayit.json"
	Ayarlar.ayar_dosyasi = "user://sinama_ayarlar.json"
	Basarimlar.dosya = "user://sinama_basarimlar.json"
	Magaza.dosya = "user://sinama_satin_alimlar.json"
	Mucadele.dosya = "user://sinama_mucadeleler.json"
	# Dil sınama ayar dosyasına yazılır; main.gd açılışta oradan okur.
	Ayarlar.yukle()
	Ayarlar.dil = argumanlar[2] if argumanlar.size() > 2 else "tr"
	Ayarlar.kaydet()
	_calistir.call_deferred()


func _bekle(kare: int) -> void:
	for i: int in kare:
		await process_frame


func _cek(ad: String, bekleme: int = 40) -> void:
	await _bekle(bekleme)
	# JPG (yüksek kalite): PNG'ye göre depoda ~5 kat az yer tutar.
	var yol: String = _klasor.path_join(_onek + ad + ".jpg")
	root.get_texture().get_image().save_jpg(yol, 0.88)
	print("goruntu: ", yol)


func _odaklan(bolge_id: String, boyut: Vector2) -> void:
	var oyun: Oyun = _ana.get("_oyun")
	var merkez: Vector2 = oyun.dunya.bolgeler[bolge_id].etiket
	_ana.get("_kamera").odaklan(Rect2(merkez - boyut * 0.5, boyut))
	await _bekle(70)


## Avrupa'nın ortası (tema görüntüleri için).
func oyun_merkezi() -> Vector2:
	return (_ana.get("_oyun") as Oyun).dunya.bolgeler["DEU_1"].etiket


func _calistir() -> void:
	_ana = load("res://scenes/main.tscn").instantiate()
	root.add_child(_ana)
	var menu: Node = _ana.get("_ana_menu")
	var arayuz: Node = _ana.get("_arayuz")
	await _cek("05_ana_menu", 60)
	menu.call("_alt_paneli_ac", menu.get("_ayarlar_paneli"))
	await _cek("12_ayarlar")
	menu.call("_alt_paneli_kapat", menu.get("_ayarlar_paneli"))
	menu.call("_alt_paneli_ac", menu.get("_nasil_oynanir_paneli"))
	await _cek("13_nasil_oynanir")
	menu.call("_alt_paneli_kapat", menu.get("_nasil_oynanir_paneli"))
	# Başarımlar: biri açılmış gibi gösterilir (yalnızca bellekte; dosya sınama dosyasıdır).
	Basarimlar.acilanlar = {"ilk_fetih": "2026-11-30"}
	menu.call("_basarimlari_doldur")
	menu.call("_alt_paneli_ac", menu.get("_basarimlar_paneli"))
	await _cek("39_basarimlar")
	menu.call("_alt_paneli_kapat", menu.get("_basarimlar_paneli"))
	menu.call("_alt_paneli_ac", menu.get("_mucadele_paneli"))
	await _cek("46_mucadeleler")
	menu.call("_alt_paneli_kapat", menu.get("_mucadele_paneli"))
	# Yeni oyun paneli: senaryo seçimi (Ateş çemberi gösterilir, sonra serbest oyuna dönülür).
	menu.set("_senaryo_sirasi", 3)
	menu.call("_senaryo_yazisini_yenile")
	menu.call("_alt_paneli_ac", menu.get("_yeni_oyun_paneli"))
	await _cek("40_yeni_oyun")
	menu.set("_senaryo_sirasi", 0)
	menu.call("_senaryo_yazisini_yenile")
	# Mağaza: alınmadan önce, sonra; ardından ücretli temalarla harita.
	menu.call("_alt_paneli_kapat", menu.get("_yeni_oyun_paneli"))
	(Magaza.odeme as DenemeOdeme).sifirla()
	menu.call("_magazayi_ac", null)
	await _cek("42_magaza")
	Magaza.odeme.satin_al("tam_surum")
	await _cek("43_magaza_alindi")
	menu.call("_magazayi_kapat")
	for tema: String in ["kolay_ayirt", "eski_kagit", "gece"]:
		Ayarlar.harita_temasi = tema
		menu.emit_signal("tema_degisti")
		menu.get("_kok").hide()
		_ana.get("_kamera").dunyayi_goster()
		await _bekle(60)
		_ana.get("_kamera").odaklan(Rect2(oyun_merkezi() - Vector2(260, 130), Vector2(520, 260)))
		await _cek("44_tema_" + tema, 90)
	menu.get("_kok").show()
	Ayarlar.harita_temasi = "standart"
	menu.emit_signal("tema_degisti")
	(Magaza.odeme as DenemeOdeme).sifirla()
	menu.call("_yeni_oyun_onaylandi")
	var oyun: Oyun = _ana.get("_oyun")
	var zaman: Node = root.get_node("Zaman")
	await _cek("01_dunya")
	_ana.call("_bolgeyi_sec", "FRA_1")
	await _cek("06_ulke_secimi")
	_ana.call("_bolgeyi_sec", "")
	# Rehber: ilk adımın kartı bir görüntüde gösterilir, sonra kapatılır (öbür görüntüler temiz kalsın).
	Ayarlar.rehber_adimi = 0
	oyun.oyuncuyu_sec("TUR")
	zaman.durdur()
	await _cek("34_rehber")
	Ayarlar.rehber_adimi = -1
	_ana.call("_rehberi_goster")
	oyun.hazineler["TUR"] = 2500.0
	oyun.hazine_degisti.emit()
	await _odaklan("DEU_1", Vector2(420, 210))
	await _cek("02_avrupa")
	await _odaklan("IRQ_1", Vector2(320, 160))
	await _cek("03_ortadogu")
	await _odaklan("KOR_1", Vector2(360, 180))
	await _cek("04_dogu_asya")
	# Arazi: Türkiye'nin ilk dağlık bölgesi seçili, yakın görünümde nehirler.
	var dagli: String = "TUR_1"
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if oyun.dunya.arazi_turu(bolge.id) == "dag" and oyun.bolgedeki_birlikler(bolge.id).is_empty():
			dagli = bolge.id
			break
	await _odaklan(dagli, Vector2(160, 80))
	_ana.call("_bolgeyi_sec", dagli)
	await _cek("35_arazi")
	_ana.call("_bolgeyi_sec", "")

	# Türkiye ile Yunanistan savaşta: yürüyüş yolu, muharebe ve bildirim.
	await _odaklan("TUR_2", Vector2(200, 100))
	_ana.call("_bolgeyi_sec", "TUR_1")
	await _cek("08_birlik_paneli")
	_ana.call("_bolgeyi_sec", "")
	var bos: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if oyun.bolgedeki_birlikler(bolge.id).is_empty():
			bos = bolge.id
			break
	# Harita simgeleri görünsün diye bu bölgede tahkimat ve fabrika varmış gibi gösterilir.
	oyun.dunya.bolgeler[bos].tahkimat = 2
	oyun.dunya.bolgeler[bos].fabrika_sanayisi = 2.0
	_ana.call("_bolgeyi_sec", bos)
	await _cek("07_bolge_paneli")
	arayuz.get("_bolge_paneli").get("_komsular").button_pressed = true
	await _odaklan(bos, Vector2(420, 210))
	await _cek("45_komsu_ulkeler")
	arayuz.get("_bolge_paneli").get("_komsular").button_pressed = false
	await _odaklan("TUR_2", Vector2(200, 100))
	arayuz.call("_insa_basildi", "tumen")
	await _cek("09_tumen_secimi")
	arayuz.get("_tumen_secim_paneli").hide()
	_ana.call("_bolgeyi_sec", "")
	oyun.teknolojiler["TUR"] = {"sanayi": 2, "silah": 1}
	oyun.arastirma_baslat("TUR", "lojistik")
	arayuz.call("_teknoloji_degisti", true)
	await _cek("10_teknoloji")
	arayuz.call("_siralama_degisti", true)
	await _cek("11_siralama")
	arayuz.call("_siralama_degisti", false)
	arayuz.get("_ust_cubuk").get("_gorevler").button_pressed = true
	arayuz.call("_gorevler_degisti", true)
	await _cek("38_gorevler")
	arayuz.call("_gorev_panelini_kapat")

	oyun.savas_ilan_et("TUR", "GRC", zaman.toplam_saat)
	var kaynak: String = ""
	var hedef: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		for komsu: Bolge in oyun.dunya.bolgenin_kara_komsulari(bolge.id):
			if komsu.sahip == "GRC" and not oyun.bolgedeki_birlikler(bolge.id).is_empty():
				kaynak = bolge.id
				hedef = komsu.id
	var merkez: Vector2 = oyun.dunya.bolgeler[kaynak].etiket.lerp(oyun.dunya.bolgeler[hedef].etiket, 0.5)
	_ana.get("_kamera").odaklan(Rect2(merkez - Vector2(60, 30), Vector2(120, 60)))
	await _bekle(70)
	oyun.birlikleri_yurut(oyun.bolgedeki_birlikler(kaynak), hedef, zaman.toplam_saat)
	var varis: int = oyun.bolgedeki_birlikler(kaynak)[0].varis_saati
	var orta: int = zaman.toplam_saat + (varis - zaman.toplam_saat) / 2
	while zaman.toplam_saat < orta:
		zaman.bir_saat_ilerle()
	await _cek("14_yuruyus")
	while zaman.toplam_saat < varis + 1:
		zaman.bir_saat_ilerle()
	oyun.bildirim_gonder.emit("Yunanistan'la muharebe başladı.", hedef)
	await _cek("15_muharebe_bildirim")

	# Hava: Türkiye'nin bir kanadı muharebe bölgesine destekte; bölge paneli ve uçak işareti.
	oyun.hava.kanat_ekle("TUR")
	oyun.hava.kanat_ekle("TUR")
	oyun.hava.gorev_ver(oyun, "TUR", hedef)
	_ana.call("_bolgeyi_sec", hedef)
	await _cek("41_hava")
	_ana.call("_bolgeyi_sec", "")

	# Barış paneli: 1 bölge ve %10 tazminat istenmiş hâli.
	_ana.call("_baris_istendi", "GRC")
	_ana.set("_baris_sarti", Vector2i(10, 1))
	_ana.call("_baris_panelini_yenile")
	await _cek("36_baris")
	arayuz.call("baris_panelini_kapat")
	# İsyan: ele geçirilmiş bir Yunan bölgesi isyanda.
	var isyanli: Bolge = null
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		if not bolge.baskent and oyun.bolgedeki_birlikler(bolge.id).is_empty():
			isyanli = bolge
			break
	oyun._bolgeyi_devret(isyanli, "TUR", zaman.toplam_saat)
	isyanli.isyan = 42.0
	oyun.isyan_degisti.emit()
	await _odaklan(isyanli.id, Vector2(200, 100))
	_ana.call("_bolgeyi_sec", isyanli.id)
	await _cek("37_isyan")
	_ana.call("_bolgeyi_sec", "")

	# Harita modları (görsel yenilemeyle geldi; "önce" görüntülerinde yoktur).
	await _odaklan("DEU_1", Vector2(700, 350))
	var secici: SekmeGrubu = arayuz.get("_mod_secici").get("_sekmeler")
	(secici.get_child(0).get_child(1) as Button).button_pressed = true
	await _cek("16_diplomasi")
	(secici.get_child(0).get_child(2) as Button).button_pressed = true
	await _cek("17_ekonomi")
	(secici.get_child(0).get_child(0) as Button).button_pressed = true
	# "Grafik: Düşük": dalga, kâğıt dokusu ve kabartma kapalı (kaydedilmez).
	Ayarlar.grafik_dusuk = true
	_ana.get("_harita").grafigi_uygula()
	await _cek("18_grafik_dusuk")
	Ayarlar.grafik_dusuk = false
	_ana.get("_harita").grafigi_uygula()

	# Ekonomi ve ticaret paketi: bütçe paneli (birkaç günlük geçmişle).
	for i: int in 24 * 20:
		zaman.bir_saat_ilerle()
	arayuz.butceyi_goster(_ana.call("_butce_ozeti"))
	await _cek("19_butce")
	arayuz.call("acik_paneli_kapat")

	# Ticaret paneli (bir teklif bekliyorken) ve teklif bildirimi.
	oyun.ticaret.teklif_et(oyun, "JPN", "TUR", zaman.toplam_saat)
	arayuz.call("_ticaret_panelini_kapat")
	arayuz.ticareti_goster(_ana.call("_ticaret_ozeti"))
	await _cek("20_ticaret_teklifler")
	var sekmeler: SekmeGrubu = arayuz.get("_ticaret_paneli").get("_sekmeler")
	(sekmeler.get_child(0).get_child(0) as Button).button_pressed = true
	await _cek("21_ticaret_anlasmalar")
	arayuz.call("acik_paneli_kapat")
	# Yabancı ülke paneli (ticaret ve ambargo düğmeleri) ve kıyı bölgesinde liman düğmesi.
	_ana.call("_bolgeyi_sec", "ITA_1")
	await _cek("22_ulke_ticaret")
	_ana.call("_bolgeyi_sec", "TUR_2")
	await _cek("23_liman")
	_ana.call("_bolgeyi_sec", "")

	# Ticaret modu: dünya görünümü, Akdeniz yakını ve İstanbul Boğazı'na dokununca geçit paneli.
	var modlar: SekmeGrubu = arayuz.get("_mod_secici").get("_sekmeler")
	(modlar.get_child(0).get_child(3) as Button).button_pressed = true
	_ana.get("_kamera").dunyayi_goster()
	await _cek("24_ticaret_dunya", 60)
	await _odaklan("EGY_1", Vector2(700, 350))
	await _cek("25_ticaret_akdeniz")
	var bogaz: Vector2 = oyun.ticaret.gecit_sozlugu["istanbul"]["merkez"]
	_ana.call("_haritaya_dokunuldu", bogaz)
	await _cek("26_gecit")
	_ana.call("_bolgeyi_sec", "")
	(modlar.get_child(0).get_child(0) as Button).button_pressed = true

	# Sıralama panelinin Ekonomi sekmesi.
	arayuz.call("_siralama_degisti", true)
	var siralama_sekmeleri: SekmeGrubu = (arayuz.get("_siralama_paneli").get("_panel") as BaslikliPanel).sag_alan.get_child(0)
	(siralama_sekmeleri.get_child(0).get_child(1) as Button).button_pressed = true
	await _cek("27_siralama_ekonomi")
	arayuz.call("_siralama_degisti", false)

	# Diplomasi: Azerbaycan müttefik, İran'la pakt; İtalya'nın diplomasi paneli ve Diplomasi haritası.
	oyun.diplomasi.ittifak_kur(oyun, "TUR", "AZE")
	oyun.diplomasi.pakt_yap(oyun, "TUR", "IRN", zaman.toplam_saat)
	await _odaklan("TUR_1", Vector2(700, 350))
	_ana.call("_bolgeyi_sec", "ITA_1")
	await _cek("28_diplomasi_dugmesi")
	arayuz.diplomasiyi_goster(_ana.call("_diplomasi_ozeti", "AZE"))
	await _cek("29_diplomasi_paneli")
	arayuz.call("acik_paneli_kapat")
	_ana.call("_bolgeyi_sec", "")
	(modlar.get_child(0).get_child(1) as Button).button_pressed = true
	await _cek("30_diplomasi_harita")
	(modlar.get_child(0).get_child(0) as Button).button_pressed = true

	# Donanma: Ege'de Türk ve Yunan filoları çarpışıyor; Türk filosunun kartı açık.
	var ege: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if (oyun.ticaret.bolge_havzalari.get(bolge.id, []) as Array).has("Akdeniz") and bolge.liman > 0:
			ege = bolge.id
			break
	if ege == "":
		ege = oyun.donanma.en_iyi_us(oyun, "TUR")
	oyun.donanma.filo_ekle("TUR", ege)
	oyun.donanma.filo_ekle("TUR", ege)
	oyun.donanma.filo_ekle("GRC", ege)
	oyun.donanma.saati_isle(oyun, zaman.toplam_saat)
	await _odaklan(ege, Vector2(260, 130))
	_ana.call("_filoyu_sec", ege)
	await _cek("31_filo_karti")
	# Yürüyen filo: biri İtalya'ya gönderilir, yolun ortasında çekilir.
	var giden: Filo = oyun.donanma.filo_ekle("TUR", oyun.donanma.en_iyi_us(oyun, "TUR"))
	var italya: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("ITA"):
		if (oyun.ticaret.bolge_havzalari.get(bolge.id, []) as Array).has("Akdeniz"):
			italya = bolge.id
			break
	_ana.call("_bolgeyi_sec", "")
	oyun.donanma.filolari_yurut(oyun, [giden], italya, zaman.toplam_saat)
	var yari: int = zaman.toplam_saat + (giden.varis_saati - zaman.toplam_saat) / 2
	while zaman.toplam_saat < yari:
		zaman.bir_saat_ilerle()
	await _odaklan("GRC_1", Vector2(700, 350))
	await _cek("32_filo_yuruyus")
	# Limanlı kıyıda "Tümen kur": dördüncü seçenek Filo.
	_ana.call("_bolgeyi_sec", oyun.donanma.en_iyi_us(oyun, "TUR"))
	arayuz.call("_insa_basildi", "tumen")
	await _cek("33_filo_secenegi")
	arayuz.get("_tumen_secim_paneli").hide()
	quit(0)
