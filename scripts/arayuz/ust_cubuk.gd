class_name UstCubuk
extends VBoxContainer
## Üst çubuk (STIL.md): solda oyuncunun ülkesi ve kaynakları (dokununca Bütçe açılır), sağda tarih ve
## hız denetimi. Ülke seçilene kadar solda "Ülkeni seç" yazar, saat gizlidir. Altında, süren inşa için
## küçük bir gösterge belirir. Zaman yöneticisini (Zaman) okur ve düğmelerle ona emir verir.

## Ülke kartına (hazine ve kaynaklar) dokunulunca yayılır: Bütçe paneli açılır.
signal butce_istendi
## "Ülkeni seç"in yanındaki "Haritayı düzenle" düğmesine basıldı (TASARIM 5f).
signal duzenle_istendi

const YUKSEKLIK: float = 96.0
const BAYRAK_YUKSEKLIGI: float = 48.0
const DENETIM_BOYUTU: Vector2 = Vector2(96.0, 72.0)
## Tarih değiştikçe çubuk genişleyip daralmasın.
const TARIH_GENISLIGI: float = 168.0
## Uzun ülke adı bundan sonra "…" ile kesilir (kaynaklar ekrandan taşmasın).
const AZAMI_AD_GENISLIGI: float = 250.0
## Hazine sayma animasyonu (bkz. _hazineyi_goster).
const SAYMA_SURESI: float = 0.4
const BUYUK_DEGISIM: float = 50.0
const BUYUK_DEGISIM_ORANI: float = 0.1

var _ulke_karti: PanelContainer = null
var _bayrak_yeri: HBoxContainer = null
var _ulke_adi: Label = null
## "15 bölge · 5 tümen"
var _ulke_alti: Label = null
## Kaynak göstergeleri: ad -> [değer Label, etiket Label].
var _gostergeler: Dictionary[String, Array] = {}
var _gosterilen_hazine: float = NAN
var _hedef_hazine: float = 0.0
var _sayma: Tween = null
var _vurgu_rengi: Color = Color(0.0, 0.0, 0.0, 0.0)
## Süren inşa göstergesi (bkz. uretimi_goster).
var _uretim: PanelContainer = null
var _uretim_simgesi: TextureRect = null
var _uretim_yazisi: Label = null
var _uretim_sirasi: Label = null
## "Ülkeni seç" yazısı ve "Haritayı düzenle" düğmesi; ülke seçilince (mücadelede hemen) gizlenir.
var _secim_sirasi: HBoxContainer = null
var _zaman_hapi: PanelContainer = null
var _tarih: Label = null
var _saat: Label = null
var _durdur: Button = null
var _hiz_dugmeleri: Array[Button] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_1 + 4)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sira)
	_ulke_kartini_kur(sira)
	_secim_yazisini_kur(sira)
	sira.add_child(Bilesenler.esnek_bosluk())
	_zaman_hapini_kur(sira)
	_uretimi_kur()

	Zaman.saat_gecti.connect(_saat_gecti)
	Zaman.durum_degisti.connect(_yenile)
	_yenile()


## Oyuncunun ülkesini üst çubuğa yazar ve "Ülkeni seç" yazısını kaldırır.
func oyuncuyu_goster(ulke: Ulke) -> void:
	Bilesenler.bosalt(_bayrak_yeri)
	_bayrak_yeri.add_child(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	_ulke_adi.text = ulke.ad
	var genislik: float = _ulke_adi.get_theme_font("font").get_string_size(tr(ulke.ad), HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			_ulke_adi.get_theme_font_size("font_size")).x
	_ulke_adi.custom_minimum_size.x = minf(genislik + 2.0, AZAMI_AD_GENISLIGI)
	_ulke_karti.show()
	_secim_sirasi.hide()


# --- Kaynaklar ---------------------------------------------------------------------

## Oyuncunun kaynaklarını yazar: hazine (eksiyse borç, kırmızı), günlük net, tümen ve bölge
## sayısı.
func kaynaklari_goster(hazine: float, net: float, tumen: int, bolge: int) -> void:
	_hazineyi_goster(hazine)
	var net_yazisi: Label = _gostergeler["hazine"][1]
	net_yazisi.text = Dil.m("%s%s/gün") % ["+" if net >= 0.0 else "", Bicim.tutar(net)]
	net_yazisi.add_theme_color_override("font_color", ArayuzTemasi.BASARI if net >= 0.0 else ArayuzTemasi.TEHLIKE_YAZISI)
	_ulke_alti.text = "%s · %s" % [Dil.adet("%d bölge", bolge), Dil.adet("%d tümen", tumen)]


## Hazine yeni değerine `SAYMA_SURESI` saniyede sayarak gelir; büyük değişimde yazı kısa bir an
## büyür ve artışta yeşil, azalışta kırmızı yanar (TASARIM 10d). Animasyonlar azaltılmışsa doğrudan yazar.
func _hazineyi_goster(hazine: float) -> void:
	var yazi: Label = _gostergeler["hazine"][0]
	var eski: float = _gosterilen_hazine
	_hedef_hazine = hazine
	if _sayma != null:
		_sayma.kill()
		_sayma = null
	if is_nan(eski) or Ayarlar.animasyonlar_azaltilmis or not is_visible_in_tree() or is_equal_approx(eski, hazine):
		_hazine_yazisini_yaz(hazine)
		return
	_sayma = create_tween()
	_sayma.tween_method(_hazine_yazisini_yaz, eski, hazine, SAYMA_SURESI)
	if absf(hazine - eski) >= maxf(BUYUK_DEGISIM, absf(eski) * BUYUK_DEGISIM_ORANI):
		_vurgu_rengi = ArayuzTemasi.BASARI if hazine > eski else ArayuzTemasi.TEHLIKE
		yazi.offset_transform_enabled = true
		var buyume: Tween = create_tween()
		buyume.tween_property(yazi, "offset_transform_scale", Vector2.ONE * 1.18, 0.12)
		buyume.tween_property(yazi, "offset_transform_scale", Vector2.ONE, 0.3)
		buyume.tween_callback(func() -> void:
			_vurgu_rengi = Color(0.0, 0.0, 0.0, 0.0)
			_hazine_yazisini_yaz(_hedef_hazine)).set_delay(0.4)


func _hazine_yazisini_yaz(deger: float) -> void:
	_gosterilen_hazine = deger
	var renk: Color = ArayuzTemasi.VURGU if deger >= 0.0 else ArayuzTemasi.TEHLIKE
	if _vurgu_rengi.a > 0.0:
		renk = _vurgu_rengi
	_gostergeyi_yaz("hazine", Bicim.tutar(deger), renk)


## Petrol ve maden dengesi (üretim − tüketim): artı yeşil, eksi kırmızı.
func kaynak_dengesini_goster(petrol: float, maden: float) -> void:
	for oge: Array in [["petrol", petrol], ["maden", maden]]:
		var deger: float = oge[1]
		var renk: Color = ArayuzTemasi.YAZI
		if deger > 0.05:
			renk = ArayuzTemasi.BASARI
		elif deger < -0.05:
			renk = ArayuzTemasi.TEHLIKE
		_gostergeyi_yaz(oge[0], "%s%s" % ["+" if deger > 0.05 else "", Bicim.tutar(deger)], renk)


## Ülkenin istikrarı (0-100): `iyi` ve üstü yeşil, `kotu` altı kırmızı, arası altın.
func istikrari_goster(deger: float, iyi: float, kotu: float) -> void:
	var renk: Color = ArayuzTemasi.VURGU
	if deger >= iyi:
		renk = ArayuzTemasi.BASARI
	elif deger < kotu:
		renk = ArayuzTemasi.TEHLIKE
	_gostergeyi_yaz("istikrar", "%%%d" % roundi(deger) if not Dil.ingilizce_mi() else "%d%%" % roundi(deger), renk)


## Kullanılabilir asker (insan gücü havuzu); bir tümene yetmiyorsa kırmızı.
func insan_gucunu_goster(havuz: float, tumen_insan: float) -> void:
	_gostergeyi_yaz("asker", Bicim.kisa(havuz), ArayuzTemasi.YAZI if havuz >= tumen_insan else ArayuzTemasi.TEHLIKE)


func _gostergeyi_yaz(ad: String, metin: String, renk: Color) -> void:
	var yazi: Label = _gostergeler[ad][0]
	yazi.text = metin
	yazi.add_theme_color_override("font_color", renk)


## Oyuncunun inşa kuyruğunun önündeki işi gösterir. `is_` null ise (kuyruk boş) gösterge
## kalkar. `kuyrukta_baska`, öndeki dahil kuyruktaki toplam iş sayısıdır.
func uretimi_goster(is_: InsaIsi, kuyrukta_baska: int) -> void:
	if is_ == null:
		Gecis.kapat(_uretim)
		return
	var tur_adi: String = "Fabrika"
	var simge: String = "fabrika"
	match is_.tur:
		InsaIsi.Tur.TUMEN:
			tur_adi = Ozgun.birim_adi(is_.sahip) if is_.ozgun else BirlikTurleri.ad(is_.birlik_turu)
			simge = "yildiz_dolu" if is_.ozgun else is_.birlik_turu
		InsaIsi.Tur.TAHKIMAT:
			tur_adi = "Tahkimat"
			simge = "tahkimat"
		InsaIsi.Tur.LIMAN:
			tur_adi = "Liman"
			simge = "liman"
		InsaIsi.Tur.FILO:
			tur_adi = "Filo"
			simge = "gemi"
		InsaIsi.Tur.KANAT:
			tur_adi = "Hava kanadı"
			simge = "ucak"
		InsaIsi.Tur.ALTYAPI:
			tur_adi = "Yol"
			simge = "kamyon"
		InsaIsi.Tur.OZGUN_BINA:
			tur_adi = "Özgün bina"
			simge = "anit"
	_uretim_simgesi.texture = Simgeler.doku(simge)
	_uretim_yazisi.text = Dil.m("%s · %s") % [Dil.m(tur_adi), _kalan_sure(is_.kalan_saat)]
	_uretim_sirasi.text = Dil.m("+%d sırada") % (kuyrukta_baska - 1)
	_uretim_sirasi.visible = kuyrukta_baska > 1
	if not _uretim.visible:
		Gecis.ac(_uretim, Gecis.Hareket.USTTEN)


## 90 saat -> "4 gün", 14 saat -> "14 saat".
static func _kalan_sure(saat: int) -> String:
	return Dil.adet("%d saat", saat) if saat < 24 else Dil.adet("%d gün", ceili(saat / 24.0))


# --- Kuruluş -----------------------------------------------------------------------

func _ulke_kartini_kur(ust: Container) -> void:
	_ulke_karti = PanelContainer.new()
	_ulke_karti.theme_type_variation = ArayuzTemasi.CUBUK
	_ulke_karti.custom_minimum_size.y = YUKSEKLIK
	ust.add_child(_ulke_karti)
	# Kartın tamamı görünmez bir düğmedir: dokununca Bütçe paneli açılır.
	var dokunma: Button = Button.new()
	dokunma.theme_type_variation = ArayuzTemasi.SADE_DUGME
	dokunma.focus_mode = Control.FOCUS_NONE
	dokunma.pressed.connect(func() -> void: butce_istendi.emit())
	_ulke_karti.add_child(dokunma)
	var bosluk: MarginContainer = MarginContainer.new()
	bosluk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bosluk.add_theme_constant_override("margin_left", ArayuzTemasi.BOSLUK_2)
	bosluk.add_theme_constant_override("margin_right", ArayuzTemasi.BOSLUK_3)
	_ulke_karti.add_child(bosluk)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bosluk.add_child(sira)

	var ulke: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	ulke.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sira.add_child(ulke)
	_bayrak_yeri = Bilesenler.sira(0)
	_bayrak_yeri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ulke.add_child(_bayrak_yeri)
	var yazilar: VBoxContainer = _iki_satir()
	ulke.add_child(yazilar)
	_ulke_adi = Bilesenler.baslik("", ArayuzTemasi.YAZI_GOVDE)
	# Uzun ülke adları kartı genişletmesin, "…" ile kesilsin.
	_ulke_adi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(_ulke_adi)
	_ulke_alti = _alt_yazi("")
	yazilar.add_child(_ulke_alti)

	var ayrac: VSeparator = VSeparator.new()
	ayrac.add_theme_constant_override("separation", 0)
	ayrac.custom_minimum_size.y = 52.0
	ayrac.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ayrac.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sira.add_child(ayrac)
	for bilgi: Array in [["hazine", "para", ""], ["petrol", "petrol", "Petrol"], ["maden", "maden", "Maden"],
			["istikrar", "siyasi", "İstikrar"], ["asker", "nufus", "Asker"]]:
		sira.add_child(_gosterge_kur(bilgi[0], bilgi[1], bilgi[2]))
	_ulke_karti.hide()


## Simge ve yanında alt alta değer ile küçük etiket.
func _gosterge_kur(ad: String, simge: String, etiket: String) -> HBoxContainer:
	var sonuc: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 2)
	sonuc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sonuc.add_child(Simgeler.dugum(simge, 32.0, ArayuzTemasi.VURGU if ad == "hazine" else ArayuzTemasi.IKINCIL_YAZI))
	var yazilar: VBoxContainer = _iki_satir()
	sonuc.add_child(yazilar)
	var deger: Label = Bilesenler.deger_yazisi("", 27)
	yazilar.add_child(deger)
	var alt: Label = _alt_yazi(etiket)
	yazilar.add_child(alt)
	_gostergeler[ad] = [deger, alt]
	return sonuc


static func _iki_satir() -> VBoxContainer:
	var yazilar: VBoxContainer = Bilesenler.yigin(-4)
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	yazilar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return yazilar


static func _alt_yazi(metin: String) -> Label:
	var yazi: Label = Label.new()
	yazi.text = metin
	yazi.theme_type_variation = ArayuzTemasi.MINIK_YAZI_TURU
	yazi.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI)
	return yazi


func _secim_yazisini_kur(ust: Container) -> void:
	_secim_sirasi = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	_secim_sirasi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(_secim_sirasi)
	var kart: PanelContainer = PanelContainer.new()
	kart.theme_type_variation = ArayuzTemasi.CUBUK
	kart.custom_minimum_size.y = YUKSEKLIK
	kart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_secim_sirasi.add_child(kart)
	var bosluk: MarginContainer = MarginContainer.new()
	bosluk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bosluk.add_theme_constant_override("margin_left", ArayuzTemasi.BOSLUK_1)
	bosluk.add_theme_constant_override("margin_right", ArayuzTemasi.BOSLUK_4)
	kart.add_child(bosluk)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bosluk.add_child(sira)
	sira.add_child(Bilesenler.simge_karosu("dunya", ArayuzTemasi.VURGU, 64.0))
	var yazilar: VBoxContainer = _iki_satir()
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.gosteris_basligi("Ülkeni seç", ArayuzTemasi.YAZI_ALT_BASLIK))
	yazilar.add_child(_alt_yazi("Haritada bir bölgeye dokun"))
	var duzenle: Button = Bilesenler.ikincil_dugme("Haritayı düzenle", "kural", Vector2(0.0, YUKSEKLIK))
	duzenle.pressed.connect(func() -> void: duzenle_istendi.emit())
	_secim_sirasi.add_child(duzenle)


## Tarih ve hız denetimi: [gün / saat | durdur-devam | 1× 2× 3×].
func _zaman_hapini_kur(ust: Container) -> void:
	_zaman_hapi = PanelContainer.new()
	_zaman_hapi.theme_type_variation = ArayuzTemasi.CUBUK
	_zaman_hapi.custom_minimum_size.y = YUKSEKLIK
	ust.add_child(_zaman_hapi)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	_zaman_hapi.add_child(sira)

	var tarih: VBoxContainer = _iki_satir()
	tarih.custom_minimum_size.x = TARIH_GENISLIGI * ArayuzTemasi.yazi_olcegi() + ArayuzTemasi.BOSLUK_2
	sira.add_child(tarih)
	_tarih = Bilesenler.deger_yazisi()
	_tarih.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tarih.add_child(_tarih)
	_saat = _alt_yazi("")
	_saat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tarih.add_child(_saat)

	_durdur = GenisDugme.new("", "duraklat", DENETIM_BOYUTU)
	_durdur.add_theme_constant_override("icon_max_width", 34)
	_durdur.pressed.connect(_durdur_basildi)
	sira.add_child(_durdur)

	var hizlar: PanelContainer = PanelContainer.new()
	hizlar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hizlar.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUVA, ArayuzTemasi.KOSE, 0))
	sira.add_child(hizlar)
	var hiz_sirasi: HBoxContainer = Bilesenler.sira(0)
	hizlar.add_child(hiz_sirasi)
	for i: int in Zaman.hiz_sayisi():
		var dugme: Button = GenisDugme.new("%d×" % (i + 1), "", DENETIM_BOYUTU, ArayuzTemasi.SEKME)
		dugme.toggle_mode = true
		dugme.pressed.connect(_hiz_basildi.bind(i + 1))
		hiz_sirasi.add_child(dugme)
		_hiz_dugmeleri.append(dugme)


## Süren inşa: üst çubuğun altında, soldaki mod düğmelerinin yanında küçük hap.
func _uretimi_kur() -> void:
	var bosluk: MarginContainer = MarginContainer.new()
	bosluk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bosluk.add_theme_constant_override("margin_left", int(Arayuz.YAN_SUTUN))
	add_child(bosluk)
	_uretim = PanelContainer.new()
	_uretim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_uretim.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var kutu: StyleBoxFlat = ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_1 + 2, ArayuzTemasi.KOSE_HAP)
	kutu.content_margin_left = ArayuzTemasi.BOSLUK_2
	kutu.content_margin_right = ArayuzTemasi.BOSLUK_3
	_uretim.add_theme_stylebox_override("panel", kutu)
	bosluk.add_child(_uretim)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_uretim.add_child(sira)
	_uretim_simgesi = Simgeler.dugum("uretim", 30.0, ArayuzTemasi.VURGU)
	sira.add_child(_uretim_simgesi)
	_uretim_yazisi = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_MINIK + 1)
	sira.add_child(_uretim_yazisi)
	_uretim_sirasi = _alt_yazi("")
	sira.add_child(_uretim_sirasi)
	_uretim.hide()


# --- Zaman -------------------------------------------------------------------------

func _durdur_basildi() -> void:
	Zaman.durdurmayi_degistir()
	_yenile()


func _hiz_basildi(hiz: int) -> void:
	Zaman.hiz_sec(hiz)
	_yenile()


func _saat_gecti(_toplam_saat: int) -> void:
	_tarihi_yaz()


func _tarihi_yaz() -> void:
	_tarih.text = Zaman.gun_metni(Zaman.toplam_saat)
	_saat.text = "%02d:00" % Takvim.saat(Zaman.toplam_saat)


## Düğmelerin görünümünü zamanın durumuna uydurur: etkin hız vurgulanır; durmuşken durdur düğmesi
## altın "oynat" düğmesine döner (oyun dururken dikkat çeksin). Zaman kilitliyken (ülke seçilmeden
## önce) saat hiç görünmez.
func _yenile() -> void:
	_tarihi_yaz()
	_zaman_hapi.visible = not Zaman.kilitli
	_durdur.icon = Simgeler.doku("oynat" if Zaman.durdu else "duraklat")
	_durdur.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME if Zaman.durdu else &""
	for i: int in _hiz_dugmeleri.size():
		_hiz_dugmeleri[i].set_pressed_no_signal(Zaman.hiz == i + 1)
