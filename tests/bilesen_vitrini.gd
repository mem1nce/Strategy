extends SceneTree
## Ortak bileşenlerin (STIL.md) hepsini tek ekranda gösterip görüntüsünü alır.
##
## Çalıştırmak için (proje klasöründen, headless OLMADAN):
##   Godot --path . --resolution 1600x900 --script res://tests/bilesen_vitrini.gd -- docs/gorsel/stil_vitrini.jpg

const SUTUN_GENISLIGI: float = 590.0


func _initialize() -> void:
	_calistir.call_deferred()


func _calistir() -> void:
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	var yol: String = argumanlar[0] if argumanlar.size() > 0 else "docs/gorsel/stil_vitrini.jpg"
	if not yol.is_absolute_path():
		yol = ProjectSettings.globalize_path("res://").path_join(yol)
	RenderingServer.set_default_clear_color(ArayuzTemasi.ZEMIN)

	var kok: Control = Control.new()
	kok.theme = ArayuzTemasi.olustur()
	kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(kok)
	var kenar: MarginContainer = MarginContainer.new()
	kenar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for taraf: String in ["left", "top", "right", "bottom"]:
		kenar.add_theme_constant_override("margin_" + taraf, ArayuzTemasi.BOSLUK_4)
	kok.add_child(kenar)
	var sutunlar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	kenar.add_child(sutunlar)
	_renkler_ve_yazilar(_sutun(sutunlar))
	_dugmeler(_sutun(sutunlar))
	_paneller(_sutun(sutunlar))

	for i: int in 30:
		await process_frame
	root.get_texture().get_image().save_jpg(yol, 0.9)
	print("goruntu: ", yol)
	quit(0)


func _sutun(ebeveyn: Control) -> VBoxContainer:
	var sutun: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	sutun.custom_minimum_size.x = SUTUN_GENISLIGI
	sutun.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ebeveyn.add_child(sutun)
	return sutun


func _renkler_ve_yazilar(sutun: VBoxContainer) -> void:
	sutun.add_child(Bilesenler.gosteris_basligi("YERKÜRE", ArayuzTemasi.YAZI_DEV))
	sutun.add_child(Bilesenler.baslik("Panel başlığı (38)"))
	var govde: Label = Label.new()
	govde.text = "Gövde yazısı (28): ğüşıöç ĞÜŞİÖÇ"
	sutun.add_child(govde)
	sutun.add_child(Bilesenler.ikincil_yazi("İkincil yazı (25): 83,4 Mn · 761 Mr $ · 1,25 B"))
	sutun.add_child(Bilesenler.bolum_basligi("Bölüm başlığı (21)"))
	var renkler: HFlowContainer = Bilesenler.akis(ArayuzTemasi.BOSLUK_1)
	sutun.add_child(renkler)
	for renk: Color in [ArayuzTemasi.ZEMIN, Color(ArayuzTemasi.YUZEY, 1.0), ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.BASILI_YUZEY,
			ArayuzTemasi.KENAR, ArayuzTemasi.YAZI, ArayuzTemasi.IKINCIL_YAZI, ArayuzTemasi.SOLUK_YAZI, ArayuzTemasi.VURGU,
			ArayuzTemasi.BASARI, ArayuzTemasi.TEHLIKE, ArayuzTemasi.BILGI]:
		var kare: PanelContainer = PanelContainer.new()
		var kutu: StyleBoxFlat = ArayuzTemasi.kutu(renk, ArayuzTemasi.KOSE_KUCUK, 0)
		kutu.border_color = ArayuzTemasi.CIZGI
		kutu.set_border_width_all(2)
		kare.add_theme_stylebox_override("panel", kutu)
		kare.custom_minimum_size = Vector2(84.0, 48.0)
		renkler.add_child(kare)
	var rozetler: HFlowContainer = Bilesenler.akis(ArayuzTemasi.BOSLUK_1)
	sutun.add_child(rozetler)
	rozetler.add_child(Bilesenler.rozet("Başkent", ArayuzTemasi.VURGU))
	rozetler.add_child(Bilesenler.rozet("Savaşta", ArayuzTemasi.TEHLIKE))
	rozetler.add_child(Bilesenler.rozet("Barış", ArayuzTemasi.BASARI))
	rozetler.add_child(Bilesenler.rozet("Tarafsız"))
	rozetler.add_child(Bilesenler.rozet("3", ArayuzTemasi.TEHLIKE, true))
	var simgeler: HFlowContainer = Bilesenler.akis(ArayuzTemasi.BOSLUK_2)
	sutun.add_child(simgeler)
	for dosya: String in DirAccess.get_files_at("res://art/icons"):
		if dosya.ends_with(".svg"):
			simgeler.add_child(Simgeler.dugum(dosya.get_basename(), 34.0, ArayuzTemasi.YAZI))


func _dugmeler(sutun: VBoxContainer) -> void:
	var ana: HBoxContainer = _satir(sutun)
	ana.add_child(Bilesenler.birincil_dugme("Bu ülkeyle oyna", "oynat"))
	ana.add_child(Bilesenler.ikincil_dugme("Komşular", "diplomasi"))
	var tehlike: HBoxContainer = _satir(sutun)
	for tur: Array in [["Terhis et", ArayuzTemasi.TEHLIKE_DUGME], ["Savaş ilan et", ArayuzTemasi.TEHLIKE_ANA_DUGME]]:
		var dugme: Button = Bilesenler.ikincil_dugme(tur[0])
		dugme.theme_type_variation = tur[1]
		tehlike.add_child(dugme)
	tehlike.add_child(Bilesenler.simge_dugmesi("onay", ArayuzTemasi.ONAY_DUGMESI))
	tehlike.add_child(Bilesenler.simge_dugmesi("kapat"))
	var eylemler: HBoxContainer = _satir(sutun)
	eylemler.add_child(EylemDugmesi.new("Tümen kur", "ordu", ArayuzTemasi.BIRINCIL_DUGME))
	eylemler.add_child(EylemDugmesi.new("Diplomasi", "ittifak"))
	var kapali: EylemDugmesi = EylemDugmesi.new("Kapalı", "fabrika")
	kapali.disabled = true
	eylemler.add_child(kapali)
	eylemler.add_child(Bilesenler.arac_dugmesi("Ticaret", "ticaret"))
	var sekmeler: SekmeGrubu = SekmeGrubu.new()
	for ad: String in ["Kolay", "Normal", "Zor"]:
		sekmeler.ekle(ad, "", Vector2(0.0, 76.0), true)
	sekmeler.sec(1)
	sutun.add_child(sekmeler)
	var grup: ButtonGroup = ButtonGroup.new()
	var secenekler: HBoxContainer = _satir(sutun)
	var secili: SecenekKarti = SecenekKarti.new("Bütün dünya", Vector2(0.0, 84.0), grup)
	secili.button_pressed = true
	secenekler.add_child(secili)
	var kilitli: SecenekKarti = SecenekKarti.new("Akdeniz", Vector2(0.0, 84.0), grup)
	kilitli.kilitle(true)
	secenekler.add_child(kilitli)
	sutun.add_child(AyarSatiri.new("kup", "3B modeller", "Anahtarlı satır", Anahtar.new(true)))
	var surgu: Surgu = Surgu.new()
	surgu.value = 0.6
	sutun.add_child(AyarSatiri.new("ses", "Ses düzeyi", "", surgu))
	sutun.add_child(AyarSatiri.new("kural", "Özel kurallar", "Başka sayfaya geçiş"))


func _paneller(sutun: VBoxContainer) -> void:
	var dunya: Dunya = Dunya.yukle()
	var panel: BaslikliPanel = BaslikliPanel.new("Türkiye")
	panel.isaret_ayarla(Bayraklar.dugum(dunya.ulkeler["TUR"], 48.0))
	panel.sag_alan.add_child(Bilesenler.rozet("Oyuncu", ArayuzTemasi.VURGU))
	panel.kapat_dugmesi_ekle()
	sutun.add_child(panel)
	for satir: Array in [["nufus", "Nüfus", "83,4 Mn"], ["sanayi", "Sanayi", "12,3 / gün"], ["para", "Hazine", "1,25 B"]]:
		var istatistik: IstatistikSatiri = IstatistikSatiri.new(satir[0], satir[1])
		istatistik.deger_ayarla(satir[2])
		panel.govde.add_child(istatistik)
	var karolar: HBoxContainer = _satir(sutun)
	for karo: Array in [["ordu", "Tümen", "14"], ["muharebe", "Toplam güç", "1.280"]]:
		var istatistik_karosu: IstatistikKarosu = IstatistikKarosu.new(karo[0], karo[1])
		istatistik_karosu.deger_ayarla(karo[2])
		karolar.add_child(istatistik_karosu)
	var ozgun: OzgunKarti = OzgunKarti.new()
	sutun.add_child(ozgun)
	ozgun.goster(OzgunModeller.bina("TUR", 2), "Özgün bina · 2/3", Ozgun.bina_adi("TUR"), Ozgun.etki_metni("gelir", 2))
	var kart: PanelContainer = Bilesenler.kart()
	sutun.add_child(kart)
	var kart_ici: VBoxContainer = Bilesenler.yigin()
	kart.add_child(kart_ici)
	kart_ici.add_child(Bilesenler.aciklama("Kart: panel içindeki ikinci katman."))
	var cubuk: ProgressBar = Bilesenler.ilerleme_cubugu()
	cubuk.value = 0.62
	kart_ici.add_child(cubuk)
	var uyari: PanelContainer = Bilesenler.renkli_kart(ArayuzTemasi.VURGU)
	uyari.add_child(Bilesenler.aciklama("Renkli kart: uyarı ya da öne çıkan satır."))
	sutun.add_child(uyari)
	var isaretler: HBoxContainer = _satir(sutun)
	isaretler.add_child(Bilesenler.simge_karosu("savas", ArayuzTemasi.TEHLIKE))
	isaretler.add_child(Bilesenler.simge_karosu("ticaret", ArayuzTemasi.BASARI))
	isaretler.add_child(Bilesenler.simge_karosu("bilgi", ArayuzTemasi.BILGI))
	isaretler.add_child(Bilesenler.yildizlar(2, 40.0))
	var bayraklar: HBoxContainer = _satir(sutun)
	for ulke_id: String in ["FRA", "DEU", "JPN", "BRA", "CYN", "TWN"]:
		bayraklar.add_child(Bayraklar.dugum(dunya.ulkeler[ulke_id], 48.0))


func _satir(ebeveyn: Control) -> HBoxContainer:
	var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	ebeveyn.add_child(satir)
	return satir
