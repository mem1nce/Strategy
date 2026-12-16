class_name UstCubuk
extends HBoxContainer
## Üst çubuk (STIL.md): solda oyuncunun ülke kartı (bayrak, ad, simgeli kaynaklar, süren
## inşa), ortada "Ülkeni seç" (seçim yapılana kadar), sağda tarih ve hız denetimi tek bir hapta,
## onun yanında "Ordu YZ", "Sıralama", "Teknoloji" ve "Ticaret" araç düğmeleri.
## Zaman yöneticisini (Zaman) okur ve düğmelerle ona emir verir.

## "Ordu YZ" açılıp kapandığında yayılır.
signal yz_yonetimi_degisti(acik: bool)
## "Sıralama" düğmesi açılıp kapandığında yayılır.
signal siralama_degisti(acik: bool)
signal gorevler_degisti(acik: bool)
## "Teknoloji" düğmesi açılıp kapandığında yayılır.
signal teknoloji_degisti(acik: bool)
## "Ticaret" düğmesi açılıp kapandığında yayılır.
signal ticaret_degisti(acik: bool)
## Ülke kartına (hazine ve kaynaklar) dokunulunca yayılır: Bütçe paneli açılır.
signal butce_istendi
## "Ülkeni seç"in yanındaki "Haritayı düzenle" düğmesine basıldı (TASARIM 5f).
signal duzenle_istendi

const ULKE_KARTI_GENISLIGI: float = 520.0
const BAYRAK_YUKSEKLIGI: float = 40.0
const DURDUR_DUGMESI_BOYUTU: Vector2 = Vector2(96.0, 96.0)
const ARAC_DUGMESI_BOYUTU: Vector2 = Vector2(100.0, 104.0)
const HIZ_DUGMESI_BOYUTU: Vector2 = Vector2(96.0, 96.0)
## Tarih değiştikçe hap genişleyip daralmasın.
const TARIH_GENISLIGI: float = 250.0

var _ulke_karti: PanelContainer = null
var _bayrak_yeri: HBoxContainer = null
var _ulke_adi: Label = null
var _hazine: HBoxContainer = null
## Hazine sayma animasyonu (bkz. _hazineyi_goster).
const SAYMA_SURESI: float = 0.4
const BUYUK_DEGISIM: float = 50.0
const BUYUK_DEGISIM_ORANI: float = 0.1
var _gosterilen_hazine: float = NAN
var _hedef_hazine: float = 0.0
var _sayma: Tween = null
var _vurgu_rengi: Color = Color(0.0, 0.0, 0.0, 0.0)
var _gelir: HBoxContainer = null
var _tumen: HBoxContainer = null
var _bolge: HBoxContainer = null
var _petrol: HBoxContainer = null
var _maden: HBoxContainer = null
var _istikrar: HBoxContainer = null
var _insan_gucu: HBoxContainer = null
var _uretim: HBoxContainer = null
var _secim_yazisi: PanelContainer = null
## "Ülkeni seç" yazısı ve "Haritayı düzenle" düğmesi birlikte; ülke seçilince (mücadelede hemen) gizlenir.
var _secim_sirasi: HBoxContainer = null
var _duzenle: Button = null
var _tarih: Label = null
var _durdur: Button = null
var _hiz_dugmeleri: Array[Button] = []
var _araclar: HBoxContainer = null
var _yz_yonetimi: Button = null
var _siralama: Button = null
var _gorevler: Button = null
var _teknoloji: Button = null
var _ticaret: Button = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_1)
	_ulke_kartini_kur()
	_secim_yazisini_kur()
	_zaman_hapini_kur()
	_araclari_kur()

	Zaman.saat_gecti.connect(_saat_gecti)
	Zaman.durum_degisti.connect(_yenile)
	_yenile()


## Oyuncunun ülkesini üst çubuğa yazar ve "Ülkeni seç" yazısını kaldırır.
func oyuncuyu_goster(ulke: Ulke) -> void:
	for cocuk: Node in _bayrak_yeri.get_children():
		cocuk.queue_free()
	_bayrak_yeri.add_child(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	_ulke_adi.text = ulke.ad
	_ulke_karti.show()
	_secim_sirasi.hide()
	_araclar.show()


## Oyuncunun kaynaklarını yazar: hazine (eksiyse borç, kırmızı), günlük net, tümen ve bölge
## sayısı.
func kaynaklari_goster(hazine: float, net: float, tumen: int, bolge: int) -> void:
	_hazineyi_goster(hazine)
	var net_yazisi: Label = _gelir.get_child(1)
	net_yazisi.text = Dil.m("%s%s/gün") % ["+" if net >= 0.0 else "", Bicim.tutar(net)]
	net_yazisi.add_theme_color_override("font_color", ArayuzTemasi.BASARI if net >= 0.0 else ArayuzTemasi.TEHLIKE)
	(_tumen.get_child(1) as Label).text = str(tumen)
	(_bolge.get_child(1) as Label).text = str(bolge)


## Hazine yeni değerine `SAYMA_SURESI` saniyede sayarak gelir; büyük değişimde yazı kısa bir an
## büyür ve artışta yeşil, azalışta kırmızı yanar (TASARIM 10d). Animasyonlar azaltılmışsa doğrudan yazar.
func _hazineyi_goster(hazine: float) -> void:
	var yazi: Label = _hazine.get_child(1)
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
		yazi.pivot_offset = yazi.size * 0.5
		_vurgu_rengi = ArayuzTemasi.BASARI if hazine > eski else ArayuzTemasi.TEHLIKE
		var buyume: Tween = create_tween()
		buyume.tween_property(yazi, "scale", Vector2.ONE * 1.18, 0.12)
		buyume.tween_property(yazi, "scale", Vector2.ONE, 0.3)
		buyume.tween_callback(func() -> void:
			_vurgu_rengi = Color(0.0, 0.0, 0.0, 0.0)
			_hazine_yazisini_yaz(_hedef_hazine)).set_delay(0.4)


func _hazine_yazisini_yaz(deger: float) -> void:
	_gosterilen_hazine = deger
	var yazi: Label = _hazine.get_child(1)
	yazi.text = Bicim.tutar(deger)
	var renk: Color = ArayuzTemasi.VURGU if deger >= 0.0 else ArayuzTemasi.TEHLIKE
	if _vurgu_rengi.a > 0.0:
		renk = _vurgu_rengi
	yazi.add_theme_color_override("font_color", renk)


## Petrol ve maden dengesi (üretim − tüketim): artı yeşil, eksi kırmızı.
func kaynak_dengesini_goster(petrol: float, maden: float) -> void:
	for oge: Array in [[_petrol, petrol], [_maden, maden]]:
		var yazi: Label = (oge[0] as HBoxContainer).get_child(1)
		var deger: float = oge[1]
		yazi.text = "%s%s" % ["+" if deger > 0.05 else "", Bicim.tutar(deger)]
		var renk: Color = ArayuzTemasi.IKINCIL_YAZI
		if deger > 0.05:
			renk = ArayuzTemasi.BASARI
		elif deger < -0.05:
			renk = ArayuzTemasi.TEHLIKE
		yazi.add_theme_color_override("font_color", renk)


## Ülkenin istikrarı (0-100): `iyi` ve üstü yeşil, `kotu` altı kırmızı, arası altın.
func istikrari_goster(deger: float, iyi: float, kotu: float) -> void:
	var yazi: Label = _istikrar.get_child(1)
	yazi.text = Dil.m("İstikrar %d") % roundi(deger)
	var renk: Color = ArayuzTemasi.VURGU
	if deger >= iyi:
		renk = ArayuzTemasi.BASARI
	elif deger < kotu:
		renk = ArayuzTemasi.TEHLIKE
	yazi.add_theme_color_override("font_color", renk)


## Kullanılabilir asker (insan gücü havuzu); bir tümene yetmiyorsa kırmızı.
func insan_gucunu_goster(havuz: float, tumen_insan: float) -> void:
	var yazi: Label = _insan_gucu.get_child(1)
	yazi.text = Bicim.kisa(havuz)
	yazi.add_theme_color_override("font_color", ArayuzTemasi.YAZI if havuz >= tumen_insan else ArayuzTemasi.TEHLIKE)


## Oyuncunun inşa kuyruğunun önündeki işi gösterir. `is_` null ise (kuyruk boş) gösterge
## kalkar. `kuyrukta_baska`, öndeki dahil kuyruktaki toplam iş sayısıdır.
func uretimi_goster(is_: InsaIsi, kuyrukta_baska: int) -> void:
	if is_ == null:
		_uretim.hide()
		return
	var tur_adi: String = "Fabrika"
	match is_.tur:
		InsaIsi.Tur.TUMEN:
			tur_adi = BirlikTurleri.ad(is_.birlik_turu)
		InsaIsi.Tur.TAHKIMAT:
			tur_adi = "Tahkimat"
		InsaIsi.Tur.LIMAN:
			tur_adi = "Liman"
		InsaIsi.Tur.FILO:
			tur_adi = "Filo"
		InsaIsi.Tur.KANAT:
			tur_adi = "Hava kanadı"
		InsaIsi.Tur.ALTYAPI:
			tur_adi = "Yol"
	var metin: String = Dil.m("%s · %d sa") % [tur_adi, is_.kalan_saat]
	if kuyrukta_baska > 1:
		metin += Dil.m("  +%d sırada") % (kuyrukta_baska - 1)
	(_uretim.get_child(1) as Label).text = metin
	_uretim.show()


func _ulke_kartini_kur() -> void:
	_ulke_karti = PanelContainer.new()
	_ulke_karti.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_ulke_karti.custom_minimum_size = Vector2(ULKE_KARTI_GENISLIGI, 0.0)
	add_child(_ulke_karti)
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	_ulke_karti.add_child(dikey)

	var baslik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	dikey.add_child(baslik)
	_bayrak_yeri = Bilesenler.sira(0)
	baslik.add_child(_bayrak_yeri)
	_ulke_adi = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	_ulke_adi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Uzun ülke adları kartı genişletmesin, "…" ile kesilsin.
	_ulke_adi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	baslik.add_child(_ulke_adi)

	var kaynaklar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	dikey.add_child(kaynaklar)
	_hazine = Bilesenler.simgeli_deger("para", ArayuzTemasi.VURGU)
	_gelir = Bilesenler.simgeli_deger("gelir", ArayuzTemasi.BASARI)
	_tumen = Bilesenler.simgeli_deger("ordu")
	_bolge = Bilesenler.simgeli_deger("alan")
	for deger: HBoxContainer in [_hazine, _gelir, _tumen, _bolge]:
		kaynaklar.add_child(deger)
	var stratejik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	dikey.add_child(stratejik)
	_petrol = Bilesenler.simgeli_deger("petrol")
	_maden = Bilesenler.simgeli_deger("maden")
	stratejik.add_child(_petrol)
	stratejik.add_child(_maden)
	_istikrar = Bilesenler.simgeli_deger("siyasi")
	stratejik.add_child(_istikrar)
	_insan_gucu = Bilesenler.simgeli_deger("nufus")
	stratejik.add_child(_insan_gucu)

	_uretim = Bilesenler.simgeli_deger("uretim", ArayuzTemasi.IKINCIL_YAZI)
	dikey.add_child(_uretim)
	_uretim.hide()
	# Kartın tamamı görünmez bir düğmedir: dokununca Bütçe paneli açılır.
	var dokunma: Button = Button.new()
	dokunma.flat = true
	dokunma.focus_mode = Control.FOCUS_NONE
	dokunma.pressed.connect(func() -> void: butce_istendi.emit())
	_ulke_karti.add_child(dokunma)
	_ulke_karti.hide()


## Ortadaki boşluğu doldurur. Dokunuşu haritaya geçirir.
func _secim_yazisini_kur() -> void:
	var ortalayici: CenterContainer = CenterContainer.new()
	ortalayici.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ortalayici.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ortalayici)

	_secim_sirasi = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	_secim_sirasi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ortalayici.add_child(_secim_sirasi)
	_secim_yazisi = PanelContainer.new()
	_secim_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_secim_yazisi.add_theme_stylebox_override("panel", _hap_kutusu())
	_secim_sirasi.add_child(_secim_yazisi)
	_duzenle = Bilesenler.ikincil_dugme("Haritayı düzenle", "siyasi", Vector2(0.0, DURDUR_DUGMESI_BOYUTU.y))
	_duzenle.add_theme_constant_override("icon_max_width", int(Bilesenler.SIMGE_BOYUTU))
	_duzenle.pressed.connect(func() -> void: duzenle_istendi.emit())
	_secim_sirasi.add_child(_duzenle)
	var yazi: Label = Bilesenler.baslik("Ülkeni seç", ArayuzTemasi.YAZI_BASLIK)
	yazi.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	yazi.custom_minimum_size = Vector2(380.0, DURDUR_DUGMESI_BOYUTU.y - 16.0)
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_secim_yazisi.add_child(yazi)


## Tarih ve hız denetimi tek hapta: [tarih | durdur/devam | 1× 2× 3×].
func _zaman_hapini_kur() -> void:
	var hap: PanelContainer = PanelContainer.new()
	hap.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hap.add_theme_stylebox_override("panel", _hap_kutusu())
	add_child(hap)
	var sira: HBoxContainer = Bilesenler.sira(4)
	hap.add_child(sira)

	var tarih: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	tarih.custom_minimum_size = Vector2(TARIH_GENISLIGI, 0.0)
	tarih.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tarih.add_child(Simgeler.dugum("tarih", 30.0))
	_tarih = Label.new()
	_tarih.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	ArayuzTemasi.yazi_ayarla(_tarih, ArayuzTemasi.YAZI_KUCUK)
	tarih.add_child(_tarih)
	sira.add_child(tarih)

	_durdur = Bilesenler.ikincil_dugme("", "duraklat", DURDUR_DUGMESI_BOYUTU)
	_durdur.toggle_mode = true
	_durdur.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_durdur.pressed.connect(_durdur_basildi)
	sira.add_child(_durdur)

	for i: int in Zaman.hiz_sayisi():
		var dugme: Button = Bilesenler.ikincil_dugme("%d×" % (i + 1), "", HIZ_DUGMESI_BOYUTU)
		dugme.theme_type_variation = ArayuzTemasi.SEKME
		dugme.toggle_mode = true
		dugme.pressed.connect(_hiz_basildi.bind(i + 1))
		sira.add_child(dugme)
		_hiz_dugmeleri.append(dugme)


func _araclari_kur() -> void:
	_araclar = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	_araclar.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(_araclar)
	_yz_yonetimi = Bilesenler.arac_dugmesi("Ordu YZ", "ordu", ARAC_DUGMESI_BOYUTU)
	_yz_yonetimi.pressed.connect(func() -> void: yz_yonetimi_degisti.emit(_yz_yonetimi.button_pressed))
	_araclar.add_child(_yz_yonetimi)
	_siralama = Bilesenler.arac_dugmesi("Sıralama", "siralama", ARAC_DUGMESI_BOYUTU)
	_siralama.pressed.connect(func() -> void: siralama_degisti.emit(_siralama.button_pressed))
	_araclar.add_child(_siralama)
	_gorevler = Bilesenler.arac_dugmesi("Görevler", "gorev", ARAC_DUGMESI_BOYUTU)
	_gorevler.pressed.connect(func() -> void: gorevler_degisti.emit(_gorevler.button_pressed))
	_araclar.add_child(_gorevler)
	_teknoloji = Bilesenler.arac_dugmesi("Teknoloji", "teknoloji", ARAC_DUGMESI_BOYUTU)
	_teknoloji.pressed.connect(func() -> void: teknoloji_degisti.emit(_teknoloji.button_pressed))
	_araclar.add_child(_teknoloji)
	_ticaret = Bilesenler.arac_dugmesi("Ticaret", "ticaret", ARAC_DUGMESI_BOYUTU)
	_ticaret.pressed.connect(func() -> void: ticaret_degisti.emit(_ticaret.button_pressed))
	_araclar.add_child(_ticaret)
	# Ülke seçilene kadar bu düğmelerin işlevi yok; gizli kalırlar.
	_araclar.hide()


## Hap biçimli üst çubuk zemini (panel rengi, ince kenar, gölge).
static func _hap_kutusu() -> StyleBoxFlat:
	var kutu: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.YUZEY, ArayuzTemasi.KOSE_HAP, ArayuzTemasi.BOSLUK_1)
	kutu.content_margin_left = ArayuzTemasi.BOSLUK_3
	kutu.border_color = ArayuzTemasi.KENAR
	kutu.set_border_width_all(1)
	kutu.shadow_color = ArayuzTemasi.GOLGE_RENGI
	kutu.shadow_size = 10
	kutu.shadow_offset = Vector2(0.0, 4.0)
	return kutu


func _durdur_basildi() -> void:
	Zaman.durdurmayi_degistir()
	_yenile()


func _hiz_basildi(hiz: int) -> void:
	Zaman.hiz_sec(hiz)
	_yenile()


## "Ordu YZ" düğmesinin durumunu, sinyal yaymadan ayarlar (kayıttan yüklerken kullanılır).
func yz_yonetimini_goster(acik: bool) -> void:
	_yz_yonetimi.set_pressed_no_signal(acik)


## "Teknoloji" düğmesini, sinyal yaymadan kapatır (panel başka yoldan kapandığında).
func teknoloji_dugmesini_kapat() -> void:
	_teknoloji.set_pressed_no_signal(false)


## "Ticaret" düğmesini, sinyal yaymadan kapatır.
func ticaret_dugmesini_kapat() -> void:
	_ticaret.set_pressed_no_signal(false)


## "Görevler" düğmesini, sinyal yaymadan kapatır.
func gorevler_dugmesini_kapat() -> void:
	_gorevler.set_pressed_no_signal(false)


## "Sıralama" düğmesini, sinyal yaymadan kapatır.
func siralama_dugmesini_kapat() -> void:
	_siralama.set_pressed_no_signal(false)


func _saat_gecti(_toplam_saat: int) -> void:
	_tarih.text = Zaman.tarih_metni()


## Düğmelerin görünümünü zamanın durumuna uydurur: etkin hız vurgulanır; durmuşken
## durdur düğmesi "oynat" simgesine döner ve vurgulanır (oyun dururken dikkat çeksin).
## Zaman kilitliyken (ülke seçilmeden önce) bütün düğmeler kapalıdır.
func _yenile() -> void:
	_tarih.text = Zaman.tarih_metni()
	_durdur.icon = Simgeler.doku("oynat" if Zaman.durdu else "duraklat")
	_durdur.set_pressed_no_signal(Zaman.durdu and not Zaman.kilitli)
	_durdur.disabled = Zaman.kilitli
	for i: int in _hiz_dugmeleri.size():
		_hiz_dugmeleri[i].set_pressed_no_signal(Zaman.hiz == i + 1 and not Zaman.kilitli)
		_hiz_dugmeleri[i].disabled = Zaman.kilitli
	_yz_yonetimi.disabled = Zaman.kilitli
	_siralama.disabled = Zaman.kilitli
	_gorevler.disabled = Zaman.kilitli
	_teknoloji.disabled = Zaman.kilitli
	_ticaret.disabled = Zaman.kilitli
