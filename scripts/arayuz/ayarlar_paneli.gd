class_name AyarlarPaneli
extends MenuSayfasi
## Ayarlar sayfası (TASARIM.md 5): solda bölümler (Görüntü, Ses, Oyun, Hakkında), sağda ayar satırları.
## Değişen ayar hemen uygulanır ve kaydedilir. Dil ve yazı boyutu değişince sahne yeniden kurulur.

signal grafik_degisti
signal modeller_degisti
signal tema_degisti
signal ses_paketi_degisti
signal kare_hizi_degisti
signal magaza_istendi
signal kayit_silme_istendi

const LISANS_KLASORU: String = "res://lisanslar"
const LISANS_DOSYALARI: Array[String] = ["NaturalEarth.txt", "flag-icons_MIT.txt", "Cinzel_OFL.txt", "Inter_OFL.txt",
		"GodotGooglePlayBilling_MIT.txt"]
## Lisans metninin giriş satırları (her biri ayrı çevrilir).
const LISANS_GIRISI: Array[String] = ["Harita ve kabartma: Natural Earth (kamu malı).",
		"Bayraklar: lipis/flag-icons (MIT).", "Yazı tipleri: Cinzel ve Inter (SIL Open Font License 1.1).",
		"Simgeler bu oyun için çizilmiştir.",
		"Oyun motoru: Godot Engine (MIT)."]
## Gizlilik politikasının oyun içindeki hâli; mağazadaki sayfası docs/play-store/gizlilik.html.
const GIZLILIK_METNI: Array[String] = [
		"Yerküre'nin geliştiricisi hiçbir kişisel verini toplamaz, saklamaz ve kimseyle paylaşmaz.",
		"Oyunda reklam, hesap ve izleme yoktur; oynamak için internet gerekmez.",
		"Satın alımları Google Play yapar: kart bilgini görmeyiz, yalnızca hangi paketlerin sende olduğunu öğreniriz.",
		"Kayıtların ve ayarların yalnızca bu cihazda durur. Oyunu kaldırınca ya da uygulama verilerini silince hepsi silinir.",
		"Titreşim Ayarlar → Ses bölümünden kapatılabilir; internet izni yalnızca Google Play satın alımları içindir.",
		"Soruların için Google Play sayfasındaki geliştirici e-postasına yazabilirsin."]
const TEMA_SUTUNU: int = 4
const ORDU_SUTUNU: int = 3
const ORDU_RESMI: Vector2 = Vector2(136.0, 92.0)
const SEKME_YUKSEKLIGI: float = 68.0
const SATIR_ARALIGI: int = 12
## Ses düzeyi yazısının genişliği (sürgü kayarken yeri oynamasın).
const SES_YAZISI_GENISLIGI: float = 72.0

var _bolumler: Array[Control] = []
var _yan_menu: YanMenu = null
var _tema_izgarasi: GridContainer = null
var _ordu_izgarasi: GridContainer = null
var _ses_yazisi: Label = null
var _ses_paketi: SekmeGrubu = null
var _rehber: Anahtar = null
var _kaydi_sil: Button = null


func _init() -> void:
	super("Ayarlar")
	var sutunlar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	sutunlar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	govde.add_child(sutunlar)
	_yan_menu = YanMenu.new()
	sutunlar.add_child(_yan_menu)
	for bolum: Array in [["Görüntü", "ekran", _goruntu_bolumu()], ["Ses", "ses", _ses_bolumu()],
			["Oyun", "gorev", _oyun_bolumu()], ["Hakkında", "bilgi", _hakkinda_bolumu()]]:
		_yan_menu.satir_ekle(bolum[0], bolum[1])
		var icerik: Control = bolum[2]
		var kaydirma: ScrollContainer = Bilesenler.kaydirma_alani(0.0)
		kaydirma.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kaydirma.add_child(icerik)
		Bilesenler.kaydirilabilir_yap(icerik)
		sutunlar.add_child(kaydirma)
		_bolumler.append(kaydirma)
	_yan_menu.secildi.connect(bolumu_goster)
	bolumu_goster(0)
	yenile()


## Verilen sıradaki bölümü gösterir.
func bolumu_goster(sira: int) -> void:
	_yan_menu.sec(sira)
	for i: int in _bolumler.size():
		_bolumler[i].visible = i == sira


## Sayfa açılırken ve satın alımdan sonra: kilitler, seçili tema, rehber durumu.
func yenile() -> void:
	_temalari_doldur()
	_ordulari_doldur()
	_ses_paketlerini_doldur()
	_rehber.ayarla(Ayarlar.rehber_adimi >= 0)


## Seçili yuvada silinecek bir kayıt var mı?
func kayit_var_ayarla(kayit_var: bool) -> void:
	_kaydi_sil.disabled = not kayit_var


func _goruntu_bolumu() -> Control:
	var bolum: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_3)
	var tema: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	bolum.add_child(tema)
	tema.add_child(Bilesenler.deger_yazisi("Harita teması", ArayuzTemasi.YAZI_KUCUK, ArayuzTemasi.IKINCIL_YAZI))
	_tema_izgarasi = _izgara(TEMA_SUTUNU)
	tema.add_child(_tema_izgarasi)
	var ordu: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	bolum.add_child(ordu)
	ordu.add_child(Bilesenler.deger_yazisi("Ordu görünümü", ArayuzTemasi.YAZI_KUCUK, ArayuzTemasi.IKINCIL_YAZI))
	_ordu_izgarasi = _izgara(ORDU_SUTUNU)
	ordu.add_child(_ordu_izgarasi)
	var satirlar: GridContainer = _izgara(2)
	bolum.add_child(satirlar)
	satirlar.add_child(_secenekli_satir("ekran", "Grafik", "Düşük: zayıf telefonlar için", ["Düşük", "Yüksek"],
			0 if Ayarlar.grafik_dusuk else 1, func(sira: int) -> void:
		Ayarlar.grafik_dusuk = sira == 0
		Ayarlar.kaydet()
		grafik_degisti.emit()))
	var hizlar: Array[String] = []
	for hiz: int in Ayarlar.KARE_HIZLARI:
		hizlar.append(str(hiz) if hiz > 0 else "En yüksek")
	satirlar.add_child(_secenekli_satir("hiz", "Kare hızı", "30: pil dostu", hizlar,
			maxi(0, Ayarlar.KARE_HIZLARI.find(Ayarlar.kare_hizi)), func(sira: int) -> void:
		Ayarlar.kare_hizi = Ayarlar.KARE_HIZLARI[sira]
		Ayarlar.kaydet()
		kare_hizi_degisti.emit()))
	satirlar.add_child(_anahtarli_satir("kup", "3B modeller", "Yakınlaşınca haritada birlik modelleri", Ayarlar.modeller_3b,
			func(acik: bool) -> void:
		Ayarlar.modeller_3b = acik
		Ayarlar.kaydet()
		modeller_degisti.emit()))
	satirlar.add_child(_anahtarli_satir("hareket", "Animasyonlar", "Geçişler, dalgalar, harita gezintisi",
			not Ayarlar.animasyonlar_azaltilmis, func(acik: bool) -> void:
		Ayarlar.animasyonlar_azaltilmis = not acik
		Ayarlar.kaydet()))
	satirlar.add_child(_secenekli_satir("yazi", "Yazı boyutu", "", ["Normal", "Büyük"], 1 if Ayarlar.yazi_buyuk else 0,
			func(sira: int) -> void:
		Ayarlar.yazi_buyuk = sira == 1
		Ayarlar.kaydet()
		_sahneyi_yenile()))
	return bolum


func _ses_bolumu() -> Control:
	var satirlar: GridContainer = _izgara(2)
	var ses: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	var surgu: Surgu = Surgu.new(0.0, 1.0, 0.05)
	surgu.set_value_no_signal(Ayarlar.ses_duzeyi)
	surgu.value_changed.connect(func(deger: float) -> void:
		Ayarlar.ses_duzeyi = deger
		_ses_duzeyini_yaz())
	surgu.drag_ended.connect(func(_degisti: bool) -> void: Ayarlar.kaydet())
	ses.add_child(surgu)
	_ses_yazisi = Bilesenler.deger_yazisi()
	_ses_yazisi.custom_minimum_size.x = SES_YAZISI_GENISLIGI
	_ses_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ses_yazisi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ses.add_child(_ses_yazisi)
	_ses_duzeyini_yaz()
	satirlar.add_child(AyarSatiri.new("ses", "Ses düzeyi", "", ses))
	_ses_paketi = SekmeGrubu.new()
	for t: Dictionary in SesPaketleri.tanimlar():
		_ses_paketi.ekle(str(t["ad"]), "", Vector2(124.0, SEKME_YUKSEKLIGI))
	_ses_paketi.secildi.connect(_ses_paketi_secildi)
	satirlar.add_child(AyarSatiri.new("muzik", "Ses paketi", "", _ses_paketi))
	satirlar.add_child(_anahtarli_satir("muzik", "Müzik", "", Ayarlar.muzik_acik, func(acik: bool) -> void:
		Ayarlar.muzik_acik = acik
		Ayarlar.kaydet()))
	satirlar.add_child(_anahtarli_satir("titresim", "Titreşim", "Önemli olaylarda kısa titreşim", Ayarlar.titresim,
			func(acik: bool) -> void:
		Ayarlar.titresim = acik
		Ayarlar.kaydet()
		Titresim.titret(Titresim.KISA)))
	satirlar.add_child(_anahtarli_satir("sessiz", "Sessiz", "Bütün sesleri kapatır", Ayarlar.sessiz, func(acik: bool) -> void:
		Ayarlar.sessiz = acik
		Ayarlar.kaydet()))
	return satirlar


func _oyun_bolumu() -> Control:
	var satirlar: GridContainer = _izgara(2)
	# Dil adları kendi dillerinde kalır.
	var dil: SekmeGrubu = SekmeGrubu.new()
	dil.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	for ad: String in ["Türkçe", "English"]:
		dil.ekle(ad, "", Vector2(140.0, SEKME_YUKSEKLIGI))
	dil.sec(0 if Dil.kod == "tr" else 1)
	dil.secildi.connect(func(sira: int) -> void:
		Ayarlar.dil = "tr" if sira == 0 else "en"
		Ayarlar.kaydet()
		Dil.uygula(Ayarlar.dil)
		_sahneyi_yenile())
	satirlar.add_child(AyarSatiri.new("yazi", "Dil", "", dil))
	_rehber = Anahtar.new()
	# Açmak rehberi baştan başlatır; kapatmak bir daha göstermez.
	_rehber.toggled.connect(func(acik: bool) -> void:
		Ayarlar.rehber_adimi = 0 if acik else -1
		Ayarlar.kaydet())
	satirlar.add_child(AyarSatiri.new("rehber", "Rehber", "Oyun içinde adım adım anlatım", _rehber))
	_kaydi_sil = GenisDugme.new("Sil", "cop", Vector2(140.0, SEKME_YUKSEKLIGI), ArayuzTemasi.TEHLIKE_DUGME)
	_kaydi_sil.add_theme_constant_override("icon_max_width", 30)
	_kaydi_sil.pressed.connect(func() -> void: kayit_silme_istendi.emit())
	satirlar.add_child(AyarSatiri.new("kayit", "Kaydı sil", "Ana menüde seçili olan kayıt", _kaydi_sil))
	return satirlar


func _hakkinda_bolumu() -> Control:
	var bolum: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_3)
	bolum.add_child(Bilesenler.ikincil_yazi(Dil.m("Yerküre · Sürüm %s")
			% str(ProjectSettings.get_setting("application/config/version", ""))))
	bolum.add_child(Bilesenler.baslik("Gizlilik", ArayuzTemasi.YAZI_ALT_BASLIK))
	bolum.add_child(Bilesenler.aciklama(_satirlar(GIZLILIK_METNI)))
	bolum.add_child(Bilesenler.baslik("Lisanslar", ArayuzTemasi.YAZI_ALT_BASLIK))
	bolum.add_child(Bilesenler.aciklama(_lisans_metni()))
	bolum.add_child(Bilesenler.aciklama("— Godot Engine —\n" + Engine.get_license_text().strip_edges())) # metin-degil
	# Kütüphane lisansları çok uzundur; yalnızca istenince kurulur.
	var dugme: Button = Bilesenler.ikincil_dugme("Kullanılan kütüphaneler", "bilgi", Vector2(420.0, ArayuzTemasi.DOKUNMA))
	dugme.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	dugme.pressed.connect(func() -> void:
		dugme.queue_free()
		for metin: String in _kutuphane_lisanslari():
			var yazi: Label = Bilesenler.aciklama(metin)
			yazi.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			bolum.add_child(yazi)
		Bilesenler.kaydirilabilir_yap(bolum))
	bolum.add_child(dugme)
	return bolum


## Açık ve kilitli bütün temalar; kilitliye dokunmak mağazayı açar.
func _temalari_doldur() -> void:
	Bilesenler.bosalt(_tema_izgarasi)
	var grup: ButtonGroup = ButtonGroup.new()
	for t: Dictionary in HaritaPaleti.temalar():
		var id: String = t["id"]
		var acik: bool = Magaza.acik_mi("tema", id)
		var kart: SecenekKarti = SecenekKarti.new("", Vector2(0.0, 100.0), grup)
		kart.kilitle(not acik)
		var icerik: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
		icerik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icerik.alignment = BoxContainer.ALIGNMENT_CENTER
		icerik.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icerik.offset_left = 20.0
		icerik.offset_right = -20.0 if acik else -64.0
		kart.add_child(icerik)
		var ad: Label = Label.new()
		ad.text = str(t["ad"])
		ad.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		ArayuzTemasi.yazi_ayarla(ad, ArayuzTemasi.YAZI_KUCUK)
		ad.add_theme_color_override("font_color", ArayuzTemasi.YAZI if acik else ArayuzTemasi.IKINCIL_YAZI)
		icerik.add_child(ad)
		icerik.add_child(RenkSeridi.new(HaritaPaleti.tema_renkleri(t)))
		kart.set_pressed_no_signal(id == str(HaritaPaleti.tema()["id"]))
		kart.pressed.connect(func() -> void:
			if not Magaza.acik_mi("tema", id):
				yenile()
				magaza_istendi.emit()
				return
			Ayarlar.harita_temasi = id
			Ayarlar.kaydet()
			tema_degisti.emit())
		_tema_izgarasi.add_child(kart)
	Bilesenler.kaydirilabilir_yap(_tema_izgarasi)


## Ordu görünümleri (TASARIM.md 10e-4): boyanmış tank resmi ve ad; kilitliye dokunmak mağazayı açar.
func _ordulari_doldur() -> void:
	Bilesenler.bosalt(_ordu_izgarasi)
	var grup: ButtonGroup = ButtonGroup.new()
	for t: Dictionary in OrduGorunumleri.tanimlar():
		var id: String = t["id"]
		var acik: bool = Magaza.acik_mi("ordu", id)
		var kart: SecenekKarti = SecenekKarti.new("", Vector2(0.0, 108.0), grup)
		kart.kilitle(not acik)
		var icerik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
		icerik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icerik.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icerik.offset_left = 12.0
		icerik.offset_right = -12.0 if acik else -60.0
		kart.add_child(icerik)
		var resim: ModelResmi = ModelResmi.new("zirhli", HaritaPaleti.VITRIN_RENGI, t)
		kart.add_child(resim)
		var goruntu: TextureRect = TextureRect.new()
		goruntu.texture = resim.get_texture()
		goruntu.custom_minimum_size = ORDU_RESMI
		goruntu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		goruntu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		goruntu.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icerik.add_child(goruntu)
		var ad: Label = Bilesenler.deger_yazisi(str(t["ad"]), ArayuzTemasi.YAZI_KUCUK,
				ArayuzTemasi.YAZI if acik else ArayuzTemasi.IKINCIL_YAZI)
		ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ad.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ad.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		icerik.add_child(ad)
		kart.set_pressed_no_signal(id == str(OrduGorunumleri.secili()["id"]))
		kart.pressed.connect(func() -> void:
			if not Magaza.acik_mi("ordu", id):
				yenile()
				magaza_istendi.emit()
				return
			Ayarlar.ordu_gorunumu = id
			Ayarlar.kaydet()
			modeller_degisti.emit())
		_ordu_izgarasi.add_child(kart)
	Bilesenler.kaydirilabilir_yap(_ordu_izgarasi)


func _ses_paketlerini_doldur() -> void:
	var tanimlar: Array[Dictionary] = SesPaketleri.tanimlar()
	for i: int in tanimlar.size():
		var dugme: Button = _ses_paketi.dugme(i)
		dugme.icon = null if Magaza.acik_mi("ses", str(tanimlar[i]["id"])) else Simgeler.doku("kilit")
		dugme.add_theme_constant_override("icon_max_width", 24)
		if tanimlar[i]["id"] == SesPaketleri.secili().get("id", ""):
			_ses_paketi.sec(i)


func _ses_paketi_secildi(sira: int) -> void:
	var id: String = str(SesPaketleri.tanimlar()[sira]["id"])
	if not Magaza.acik_mi("ses", id):
		_ses_paketlerini_doldur()
		magaza_istendi.emit()
		return
	Ayarlar.ses_paketi = id
	Ayarlar.kaydet()
	ses_paketi_degisti.emit()


func _ses_duzeyini_yaz() -> void:
	_ses_yazisi.text = Dil.m("%%%d") % roundi(Ayarlar.ses_duzeyi * 100.0)


func _izgara(sutun: int) -> GridContainer:
	var izgara: GridContainer = GridContainer.new()
	izgara.columns = sutun
	izgara.add_theme_constant_override("h_separation", SATIR_ARALIGI)
	izgara.add_theme_constant_override("v_separation", SATIR_ARALIGI)
	return izgara


func _anahtarli_satir(simge: String, ad: String, aciklama: String, acik: bool, degisti: Callable) -> AyarSatiri:
	var anahtar: Anahtar = Anahtar.new(acik)
	anahtar.toggled.connect(degisti)
	return AyarSatiri.new(simge, ad, aciklama, anahtar)


func _secenekli_satir(simge: String, ad: String, aciklama: String, secenekler: Array[String], secili: int,
		degisti: Callable) -> AyarSatiri:
	var sekmeler: SekmeGrubu = SekmeGrubu.new()
	for secenek: String in secenekler:
		sekmeler.ekle(secenek, "", Vector2(0.0 if secenek.length() > 6 else 104.0, SEKME_YUKSEKLIGI))
	sekmeler.sec(secili)
	sekmeler.secildi.connect(degisti)
	return AyarSatiri.new(simge, ad, aciklama, sekmeler)


## Dil ve yazı boyutu bütün arayüzü değiştirir: sahne baştan kurulur.
func _sahneyi_yenile() -> void:
	get_tree().reload_current_scene.call_deferred()


## lisanslar/ klasöründeki her metni başlığıyla birlikte tek metinde toplar.
static func _lisans_metni() -> String:
	var parcalar: PackedStringArray = [_satirlar(LISANS_GIRISI)]
	for dosya: String in LISANS_DOSYALARI:
		var metin: String = FileAccess.get_file_as_string(LISANS_KLASORU.path_join(dosya))
		if metin == "":
			metin = Dil.m("(lisans dosyası bulunamadı: %s)") % dosya
		parcalar.append(Dil.m("— %s —\n%s") % [dosya.get_basename().replace("_", " "), metin.strip_edges()])
	return "\n\n".join(parcalar)


static func _satirlar(metinler: Array[String]) -> String:
	return "\n".join(PackedStringArray(metinler.map(func(m: String) -> String: return Dil.m(m))))


## Godot'nun içindeki kütüphanelerin telif satırları ve lisans metinleri (motorun kendi listesinden).
static func _kutuphane_lisanslari() -> PackedStringArray:
	var sonuc: PackedStringArray = []
	for bilesen: Dictionary in Engine.get_copyright_info():
		var satirlar: PackedStringArray = [str(bilesen["name"])]
		for parca: Dictionary in (bilesen["parts"] as Array):
			for telif: String in (parca["copyright"] as PackedStringArray):
				satirlar.append("© " + telif)
			satirlar.append("[%s]" % str(parca["license"]))
		sonuc.append("\n".join(satirlar))
	var lisanslar: Dictionary = Engine.get_license_info()
	for ad: String in lisanslar:
		sonuc.append("— %s —\n%s" % [ad, str(lisanslar[ad]).strip_edges()])
	return sonuc
