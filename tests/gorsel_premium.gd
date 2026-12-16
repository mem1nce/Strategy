extends SceneTree
## Premium aşamalarının görüntüleri (TASARIM.md 14a). gorsel_cek.gd gibi çalıştırılır (headless OLMADAN):
##   Godot --path . --resolution 1600x900 --script res://tests/gorsel_premium.gd -- <klasör> <önek> <tr|en> <aşama>
## Aşamalar: kurallar, tekrar, sefer, duzen, gorunum, gorunum2, bayrak, senaryo, bolgesel, tecrube, komutan, kukla, yuva, politika, altyapi, istihbarat, yazi, gunluk. Oyuncunun gerçek kaydına, ayarlarına ve satın alımlarına dokunmaz.

var _klasor: String = ""
var _onek: String = ""
var _asama: String = ""


func _initialize() -> void:
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	_klasor = argumanlar[0] if argumanlar.size() > 0 else "docs/gorsel"
	_onek = argumanlar[1] if argumanlar.size() > 1 else ""
	_asama = argumanlar[3] if argumanlar.size() > 3 else "kurallar"
	if not _klasor.is_absolute_path():
		_klasor = ProjectSettings.globalize_path("res://").path_join(_klasor)
	DirAccess.make_dir_recursive_absolute(_klasor)
	KayitYoneticisi.kayit_dosyasi = "user://sinama_kayit.json"
	Ayarlar.ayar_dosyasi = "user://sinama_ayarlar.json"
	Basarimlar.dosya = "user://sinama_basarimlar.json"
	Magaza.dosya = "user://sinama_satin_alimlar.json"
	Mucadele.dosya = "user://sinama_mucadeleler.json"
	Ayarlar.yukle()
	Ayarlar.dil = argumanlar[2] if argumanlar.size() > 2 else "tr"
	Ayarlar.rehber_adimi = -1
	Ayarlar.yazi_buyuk = _asama == "yazi"
	Ayarlar.kaydet()
	_calistir.call_deferred()


func _bekle(kare: int) -> void:
	for i: int in kare:
		await process_frame


func _cek(ad: String, bekleme: int = 40) -> void:
	await _bekle(bekleme)
	var yol: String = _klasor.path_join(_onek + ad + ".jpg")
	root.get_texture().get_image().save_jpg(yol, 0.88)
	print("goruntu: ", yol)


func _calistir() -> void:
	var ana: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(ana)
	var menu: AnaMenu = ana.get("_ana_menu")
	await _bekle(30)
	Magaza.sahip_olunanlar = {}
	match _asama:
		"kurallar":
			await _kurallar(menu)
		"tekrar":
			await _tekrar(ana, menu)
		"sefer":
			await _sefer(ana, menu)
		"duzen":
			await _duzen(ana, menu)
		"gorunum":
			await _gorunum(ana, menu, "gorunum_paketi", "seyir", ["buzul", "col"], "g")
		"gorunum2":
			await _gorunum(ana, menu, "gorunum_paketi_2", "bozkir", ["gun_batimi", "orman"], "h")
		"bayrak":
			await _bayrak(ana, menu)
		"senaryo":
			await _senaryo(ana, menu)
		"bolgesel":
			await _bolgesel(ana, menu)
		"tecrube":
			await _tecrube(ana, menu)
		"komutan":
			await _komutan(ana, menu)
		"kukla":
			await _kukla(ana, menu)
		"yuva":
			await _yuva(ana)
		"politika":
			await _politika(ana, menu)
		"altyapi":
			await _altyapi(ana, menu)
		"istihbarat":
			await _istihbarat(ana, menu)
		"yazi":
			await _yazi(ana, menu)
		"gunluk":
			await _gunluk(ana, menu)
	Magaza.sahip_olunanlar = {}
	Ayarlar.yazi_buyuk = false
	Ayarlar.kaydet()
	quit(0)


func _kurallar(menu: AnaMenu) -> void:
	menu.call("_sahiplik_degisti")
	menu.call("_yeni_oyun_basildi")
	await _cek("k1_yeni_oyun")
	(menu.get("_kurallar_dugmesi") as Button).pressed.emit()
	await _cek("k2_kurallar_kilitli")
	Magaza.sahip_olunanlar = {"ozel_kurallar": true}
	menu.call("_sahiplik_degisti")
	var panel: KurallarPaneli = menu.get("_kurallar")
	panel.secimler = {"ekonomi_hizi": "hizli", "baris": "yok"}
	panel.yenile()
	panel.degisti.emit()
	await _cek("k3_kurallar_secili")
	panel.kapat_basildi.emit()
	await _cek("k4_yeni_oyun_secili")


## Kıta seferleri 2 (TASARIM 5e): Güneydoğu Asya ve Okyanusya (kilitli), Akdeniz'de başlangıç, sefer
## dışı bölge ve 60 gün sonrası (yapay zekâ Türkiye'yi yönetir), İpek Yolu başlangıcı.
func _bolgesel(ana: Node, menu: AnaMenu) -> void:
	var sira: Callable = func(id: String) -> int:
		return Sefer.tanimlar().map(func(t: Dictionary) -> String: return str(t["id"])).find(id) + 1
	menu.call("_sahiplik_degisti")
	menu.call("_yeni_oyun_basildi")
	menu.set("_sefer_sirasi", sira.call("pasifik"))
	menu.call("_senaryo_yazisini_yenile")
	await _cek("r1_pasifik_kilitli")
	Magaza.sahip_olunanlar = {"kita_seferleri_2": true}
	menu.call("_sahiplik_degisti")
	menu.set("_sefer_sirasi", sira.call("akdeniz"))
	menu.call("_senaryo_yazisini_yenile")
	await _cek("r2_akdeniz_acik")
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _cek("r3_akdeniz_baslangic", 90)
	ana.call("_bolgeyi_sec", "DEU_1")
	await _cek("r4_sefer_disi")
	var oyun: Oyun = ana.get("_oyun")
	var zaman: Node = root.get_node("Zaman")
	oyun.kararlar.gunluk_olasilik = 0.0
	oyun.oyuncuyu_sec("TUR")
	oyun.yz_oyuncuyu_yonetsin = true
	oyun._yz_savas_ilani_olasiligi = 0.3
	zaman.durdur()
	for saat: int in 24 * 60:
		zaman.bir_saat_ilerle()
	ana.call("_bolgeyi_sec", "")
	(ana.get("_kamera") as Node).call("odaklan", Sefer.kutusu(oyun.dunya, "akdeniz"))
	await _cek("r5_akdeniz_60_gun", 60)


## Birlik tecrübesi (TASARIM 8j): Türkiye'nin başkentindeki tümenler Usta, sonra Seçkin.
func _tecrube(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("TUR")
	var baskent: String = oyun.dunya.ulkeler["TUR"].baskent_bolgesi
	for birlik: Birlik in oyun.birlikler:
		if birlik.bolge_id == baskent:
			birlik.tecrube = 65.0
	(ana.get("_kamera") as Node).call("odaklan", oyun.dunya.ulkeler["TUR"].anakara_kutusu.grow(200.0))
	ana.call("_bolgeyi_sec", baskent)
	await _cek("t1_usta", 60)
	for birlik: Birlik in oyun.birlikler:
		if birlik.bolge_id == baskent:
			birlik.tecrube = 89.0
	oyun._tecrube_ekle(oyun.birlikler.filter(func(b: Birlik) -> bool: return b.bolge_id == baskent)[0], 2.0)
	ana.call("_bolgeyi_sec", baskent)
	await _cek("t2_seckin_bildirim", 30)


## Komutanlar (TASARIM 8k): başkentte "Komutan ata" düğmesi, atanmış komutan ve yükselme bildirimi.
func _komutan(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("TUR")
	if not oyun.komutanlar.dagitildi:
		oyun.komutanlar.baslangicta_dagit(oyun)
	var baskent: String = oyun.dunya.ulkeler["TUR"].baskent_bolgesi
	(ana.get("_kamera") as Node).call("odaklan", oyun.dunya.ulkeler["TUR"].anakara_kutusu.grow(200.0))
	ana.call("_bolgeyi_sec", baskent)
	await _cek("c1_komutan_ata", 60)
	ana.call("_komutan_istendi", "ata")
	await _cek("c2_komutan_atandi", 30)
	var secili: Array[Birlik] = oyun.bolgedeki_birlikler(baskent)
	for i: int in int((Komutanlar.ayarlar()["zafer_esikleri"] as Array)[0]):
		oyun._komutan_zaferi(secili)
	ana.call("_bolgeyi_sec", baskent)
	await _cek("c3_komutan_yukseldi", 30)


## Kukla devlet (TASARIM 8l): barış panelinde "Kukla" şartı, kabulden sonra diplomasi paneli ve bütçe.
func _kukla(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("TUR")
	oyun._savasa_gir("TUR", "GRC", 0)
	oyun.savas_kayiplari["GRC>TUR"] = 5
	(ana.get("_kamera") as Node).call("odaklan", oyun.dunya.ulkeler["GRC"].anakara_kutusu.grow(600.0))
	ana.call("_baris_istendi", "GRC")
	ana.set("_baris_sarti", Vector2i(BarisPaneli.KUKLA_TAZMINATI, 0))
	(ana.get("_arayuz") as Node).call("barisi_goster", ana.call("_baris_ozeti", "GRC"))
	await _cek("p1_baris_kukla", 40)
	ana.call("_baris_teklifi_istendi", "GRC", BarisPaneli.KUKLA_TAZMINATI, 0)
	oyun.diplomasi.kuklalar["GRC"]["bagimsizlik"] = 12.0
	(ana.get("_arayuz") as Node).call("diplomasiyi_goster", ana.call("_diplomasi_ozeti", "GRC"))
	await _cek("p2_diplomasi_kukla", 40)
	(ana.get("_arayuz") as Node).call("acik_paneli_kapat")
	oyun.ekonomi.gunu_isle(oyun, 24)
	(ana.get("_arayuz") as Node).call("butceyi_goster", ana.call("_butce_ozeti"))
	await _cek("p3_butce_kukla", 40)


## Kayıt yuvaları (TASARIM 11): 2. yuvaya bir kayıt yazılır; menü 2. (dolu) ve 3. (boş) yuvada.
## Sınama kayıt dosyasından türeyen yuvalar kullanılır ve sonunda silinir.
func _yuva(ana: Node) -> void:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.oyuncuyu_sec("BRA")
	KayitYoneticisi.yuvayi_sec(2)
	KayitYoneticisi.kaydet(oyun, {"toplam_saat": 24 * 73})
	ana.call("_yuva_degisti", 2)
	await _cek("y1_yuva_dolu", 30)
	ana.call("_yuva_degisti", 3)
	await _cek("y2_yuva_bos", 30)
	for yuva: int in [2, 3, 1]:
		KayitYoneticisi.yuvayi_sec(yuva)
		KayitYoneticisi.sil()
	Ayarlar.kayit_yuvasi = 1
	Ayarlar.kaydet()


## Ülke politikaları (TASARIM 8m): bütçe panelindeki düğme, politika paneli, seferberlikten sonra.
func _politika(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("TUR")
	var arayuz: Node = ana.get("_arayuz")
	arayuz.call("butceyi_goster", ana.call("_butce_ozeti"))
	await _cek("o1_butce_dugmesi", 40)
	arayuz.call("politikalari_goster", ana.call("_politika_ozeti"))
	await _cek("o2_politikalar", 40)
	ana.call("_politika_secildi", Politikalar.ASKERLIK, "seferberlik")
	await _cek("o3_seferberlik", 40)


## Altyapı (TASARIM 8n): tümensiz bölgenin panelinde "Yol" düğmesi, sonra tümenli panelde yol sıralanmış.
func _altyapi(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("TUR")
	oyun.hazineler["TUR"] = 2000.0
	(ana.get("_kamera") as Node).call("odaklan", oyun.dunya.ulkeler["TUR"].anakara_kutusu.grow(200.0))
	var bos: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if oyun.bolgedeki_birlikler(bolge.id).is_empty():
			bos = bolge.id
			break
	ana.call("_bolgeyi_sec", bos)
	await _cek("y1_bolge_yol", 60)
	ana.call("_insa_istendi", "yol")
	await _cek("y2_yol_siralandi", 30)
	var baskent: String = oyun.dunya.ulkeler["TUR"].baskent_bolgesi
	oyun.dunya.bolgeler[baskent].altyapi = 2
	ana.call("_bolgeyi_sec", baskent)
	await _cek("y3_tumenli_tam", 30)


## İstihbarat (TASARIM 8o): Yunanistan'ın Diplomasi panelinde "Casus ağı kur", kuruluyor, sonra
## dolmuş ağla sisin içi görünür.
func _istihbarat(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("TUR")
	oyun.savas_sisi = true
	oyun.hazineler["TUR"] = 1000.0
	(ana.get("_kamera") as Node).call("odaklan", oyun.dunya.ulkeler["ESP"].anakara_kutusu.grow(900.0))
	var arayuz: Node = ana.get("_arayuz")
	arayuz.call("diplomasiyi_goster", ana.call("_diplomasi_ozeti", "ESP"))
	await _cek("i1_casus_kur", 60)
	ana.call("_diplomasi_eylemi", "ESP", "casus")
	await _cek("i2_kuruluyor", 30)
	oyun.istihbarat.aglar["TUR"]["ESP"] = 1.0
	oyun._oyuncu_gorunurlugunu_guncelle()
	arayuz.call("acik_paneli_kapat")
	await _cek("i3_sis_acildi", 40)


## Yazı boyutu (TASARIM 10h): "Büyük" yazıyla ayarlar, bölge/tümen paneli ve diplomasi paneli.
func _yazi(ana: Node, menu: AnaMenu) -> void:
	menu.call("_alt_paneli_ac", menu.get("_ayarlar_paneli"))
	await _cek("z1_ayarlar", 40)
	menu.call("_alt_paneli_kapat", menu.get("_ayarlar_paneli"))
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("TUR")
	(ana.get("_kamera") as Node).call("odaklan", oyun.dunya.ulkeler["TUR"].anakara_kutusu.grow(200.0))
	ana.call("_bolgeyi_sec", oyun.dunya.ulkeler["TUR"].baskent_bolgesi)
	await _cek("z2_tumen_paneli", 60)
	var bos: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if oyun.bolgedeki_birlikler(bolge.id).is_empty():
			bos = bolge.id
			break
	ana.call("_bolgeyi_sec", bos)
	await _cek("z3_bolge_paneli", 30)
	var arayuz: Node = ana.get("_arayuz")
	arayuz.call("diplomasiyi_goster", ana.call("_diplomasi_ozeti", "GRC"))
	await _cek("z4_diplomasi", 40)
	arayuz.call("butceyi_goster", ana.call("_butce_ozeti"))
	await _cek("z5_butce", 40)


## Günün mücadelesi (TASARIM 5c-1): mücadeleler ekranının başında günlük kart, sonra oyundaki gösterge.
func _gunluk(ana: Node, menu: AnaMenu) -> void:
	menu.call("_alt_paneli_ac", menu.get("_mucadele_paneli"))
	await _cek("g1_mucadeleler", 40)
	menu.call("_alt_paneli_kapat", menu.get("_mucadele_paneli"))
	menu.call("_mucadele_basla_basildi", Mucadele.bugunku_gunluk_id())
	await _bekle(90)
	await _cek("g2_gosterge", 40)


## Senaryo paketi 2 (TASARIM 5a): yeni oyun panelinde Devler çağı (kilitli), sonra alınmış paketle
## Devler çağı ve Kırılgan barışta oyunun 30. günü.
func _senaryo(ana: Node, menu: AnaMenu) -> void:
	menu.call("_sahiplik_degisti")
	menu.call("_yeni_oyun_basildi")
	var idler: Array = Senaryo.tanimlar().map(func(t: Dictionary) -> String: return str(t["id"]))
	menu.set("_senaryo_sirasi", idler.find("devler"))
	menu.call("_senaryo_yazisini_yenile")
	await _cek("s1_devler_kilitli")
	Magaza.sahip_olunanlar = {"senaryo_paketi_2": true}
	menu.call("_sahiplik_degisti")
	menu.call("_senaryo_yazisini_yenile")
	await _cek("s2_devler_acik")
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	var oyun: Oyun = ana.get("_oyun")
	oyun.oyuncuyu_sec("POL")
	var zaman: Node = root.get_node("Zaman")
	zaman.durdur()
	for saat: int in range(1, 24 * 30 + 1):
		zaman.bir_saat_ilerle()
	(ana.get("_kamera") as Node).call("odaklan", oyun.dunya.ulkeler["POL"].anakara_kutusu.grow(900.0))
	await _cek("s3_devler_30_gun", 90)


## Yeni oyun panelinde Avrupa seferi (kilitli), sonra Güney Amerika seferi: başlangıç, sefer dışı bir
## bölge ve ülke seçildikten 60 gün sonrası.
func _sefer(ana: Node, menu: AnaMenu) -> void:
	menu.call("_sahiplik_degisti")
	menu.call("_yeni_oyun_basildi")
	menu.set("_sefer_sirasi", 1)
	menu.call("_senaryo_yazisini_yenile")
	await _cek("s1_avrupa_kilitli")
	menu.set("_sefer_sirasi", 5)
	menu.call("_senaryo_yazisini_yenile")
	await _cek("s2_guney_amerika")
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _cek("s3_baslangic", 90)
	ana.call("_bolgeyi_sec", "USA_1")
	await _cek("s4_sefer_disi")
	ana.call("_bolgeyi_sec", "BRA_1")
	await _cek("s5_ulke_secimi")
	var oyun: Oyun = ana.get("_oyun")
	var zaman: Node = root.get_node("Zaman")
	oyun.kararlar.gunluk_olasilik = 0.0
	oyun.oyuncuyu_sec("BRA")
	oyun.yz_oyuncuyu_yonetsin = true
	oyun._yz_savas_ilani_olasiligi = 0.3
	zaman.durdur()
	for saat: int in 24 * 60:
		zaman.bir_saat_ilerle()
	ana.call("_bolgeyi_sec", "")
	await _cek("s6_altmis_gun", 60)


## Serbest mod ve kendi ülken (TASARIM 5f): düzenleme çubuğu, kendi ülken paneli, boyanmış harita,
## ücretsiz sınır uyarısı, serbest modda başka fırça, ülke seçimi ve oyun içi.
func _duzen(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _cek("d0_ulke_sec", 90)
	ana.call("_duzenlemeyi_ac")
	await _cek("d1_cubuk")
	var cubuk: Node = ana.get("_duzenleyici")
	cubuk.call("_paneli_ac")
	var panel: Node = cubuk.get("_panel")
	(panel.get("_ad") as LineEdit).text = "Anadolu Birliği"
	panel.set("_renk", 6)
	panel.set("_desen", "dikey")
	panel.call("yenile")
	await _cek("d2_panel")
	panel.emit_signal("tamam_basildi", "Anadolu Birliği", HaritaDuzeni.renkler()[6], panel.call("bayrak"))
	var oyun: Oyun = ana.get("_oyun")
	var tur: Ulke = oyun.dunya.ulkeler["TUR"]
	for i: int in 9:
		ana.call("_duzenlenen_bolgeye_dokunuldu", tur.baslangic_bolgeleri[i])
	var kamera: Node = ana.get("_kamera")
	kamera.call("odaklan", tur.anakara_kutusu.grow(150.0))
	await _cek("d3_sinir_uyarisi", 90)
	Magaza.sahip_olunanlar = {"serbest_mod": true}
	ana.call("_firca_sec_basildi")
	ana.call("_duzenlenen_bolgeye_dokunuldu", "GRC_1")
	for i: int in range(9, mini(13, tur.baslangic_bolgeleri.size())):
		ana.call("_duzenlenen_bolgeye_dokunuldu", tur.baslangic_bolgeleri[i])
	ana.call("_duzenleyici_cubugunu_guncelle")
	await _cek("d4_serbest_firca", 60)
	ana.call("_duzenlemeyi_kapat")
	ana.call("_bolgeyi_sec", tur.baslangic_bolgeleri[0])
	await _cek("d5_ulke_secimi", 60)
	oyun.oyuncuyu_sec(HaritaDuzeni.ID)
	await _cek("d6_oyunda", 90)


## Bayrak atölyesi (TASARIM 5f): atölyesiz panel (kilit ipucu), atölyeyle her desen, sonra oyunda.
func _bayrak(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	await _bekle(60)
	ana.call("_duzenlemeyi_ac")
	var cubuk: Node = ana.get("_duzenleyici")
	cubuk.call("_paneli_ac")
	var panel: Node = cubuk.get("_panel")
	await _cek("b1_kilitli")
	panel.call("_sonraki_desen")
	panel.call("_sonraki_desen")
	await _cek("b2_kilitli_dongu")
	cubuk.call("_paneli_kapat")
	Magaza.sahip_olunanlar = {"bayrak_atolyesi": true}
	cubuk.call("_paneli_ac")
	panel = cubuk.get("_panel")
	(panel.get("_ad") as LineEdit).text = "Yıldız Cumhuriyeti"
	await _bekle(30)
	var renkler: Dictionary = {"hac": [6, 7, 2], "capraz": [9, 2, 0], "ucgen": [7, 11, 1], "yildiz": [4, 7, 0], "daire": [14, 2, 0]}
	for desen: String in renkler:
		panel.set("_desen", desen)
		panel.set("_seritler", Array(renkler[desen], TYPE_INT, "", null))
		panel.call("yenile")
		await _cek("b3_" + desen, 10)
	panel.emit_signal("tamam_basildi", "Yıldız Cumhuriyeti", HaritaDuzeni.renkler()[0], panel.call("bayrak"))
	var oyun: Oyun = ana.get("_oyun")
	var tur: Ulke = oyun.dunya.ulkeler["TUR"]
	for i: int in 6:
		ana.call("_duzenlenen_bolgeye_dokunuldu", tur.baslangic_bolgeleri[i])
	ana.call("_duzenlemeyi_kapat")
	oyun.oyuncuyu_sec(HaritaDuzeni.ID)
	await _cek("b4_oyunda", 90)


## Görünüm paketi (TASARIM 10e-3): mağaza kartı, ayarlarda ses paketi, Buzul ve Çöl temalarıyla harita.
func _gorunum(ana: Node, menu: AnaMenu, urun: String, ses_paketi: String, temalar: Array[String], onek: String) -> void:
	menu.call("_sahiplik_degisti")
	menu.call("_magazayi_ac", null)
	var kaydirma: ScrollContainer = _ilk_kaydirma(menu)
	if kaydirma != null:
		await _bekle(10)
		kaydirma.scroll_vertical = int(kaydirma.get_v_scroll_bar().max_value)
	await _cek(onek + "1_magaza")
	menu.call("_magazayi_kapat")
	Magaza.sahip_olunanlar = {urun: true}
	Ayarlar.ses_paketi = ses_paketi
	menu.call("_sahiplik_degisti")
	menu.call("_alt_paneli_ac", menu.get("_ayarlar_paneli"))
	await _cek(onek + "2_ayarlar")
	menu.call("_alt_paneli_kapat", menu.get("_ayarlar_paneli"))
	var muzik: Node = ana.get("_muzik")
	print("müzik parçası: ", muzik.call("calan_parca"), " · ", SesPaketleri.yol("muzik", "menu.wav"))
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	var oyun: Oyun = ana.get("_oyun")
	var harita: Node = ana.get("_harita")
	var kamera: Node = ana.get("_kamera")
	for tema: String in temalar:
		Ayarlar.harita_temasi = tema
		harita.call("temayi_uygula")
		kamera.call("odaklan", oyun.dunya.ulkeler["DEU"].anakara_kutusu.grow(600.0))
		await _cek(onek + "3_" + tema, 90)
	Ayarlar.harita_temasi = "standart"
	Ayarlar.ses_paketi = "standart"


func _ilk_kaydirma(dugum: Node) -> ScrollContainer:
	for cocuk: Node in dugum.get_children():
		if cocuk is ScrollContainer and (cocuk as Control).is_visible_in_tree():
			return cocuk
		var bulunan: ScrollContainer = _ilk_kaydirma(cocuk)
		if bulunan != null:
			return bulunan
	return null


## Bir yıllık hızlı oyun (oyuncunun ülkesini yapay zekâ yönetir), sonra Sıralama → Ülkem →
## "Tekrarı izle": ortası, sonu ve kaydedilen görüntü.
func _tekrar(ana: Node, menu: AnaMenu) -> void:
	menu.set("_bekleyen_mucadele", "")
	menu.call("_yeni_oyun_onaylandi")
	var oyun: Oyun = ana.get("_oyun")
	var zaman: Node = root.get_node("Zaman")
	oyun.kararlar.gunluk_olasilik = 0.0
	oyun.oyuncuyu_sec("DEU")
	oyun.yz_oyuncuyu_yonetsin = true
	oyun._yz_savas_ilani_olasiligi = 0.2
	zaman.durdur()
	for saat: int in 24 * 365:
		zaman.bir_saat_ilerle()
	print("el değiştirme: ", oyun.tekrar.degisim_sayisi())
	ana.call("_tekrar_istendi")
	var oynatici: Node = ana.get("_tekrar")
	oynatici.set("klasor", OS.get_user_data_dir().path_join("sinama_goruntuler"))
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir().path_join("sinama_goruntuler"))
	await _bekle(10)
	oynatici.set("_hiz_sirasi", 2)
	await _bekle(240)
	await _cek("t1_tekrar_ortasi", 1)
	oynatici.set("_saat", float(oynatici.get("_son_saat")))
	await _cek("t2_tekrar_sonu", 30)
	oynatici.call("goruntuyu_kaydet")
	await _cek("t3_kaydedildi", 30)
	oynatici.call("kapat")
	await _cek("t4_kapandi", 30)
