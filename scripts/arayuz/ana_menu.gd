class_name AnaMenu
extends CanvasLayer
## Ana menü (TASARIM.md 5): solda oyunun adı, kayıt kartı ("Devam et") ve ana düğmeler; sağ altta günün
## mücadelesi, Başarımlar ve Mağaza. Öteki ekranlar (Yeni oyun, Ayarlar, Nasıl oynanır…) tam ekran
## sayfadır (MenuSayfasi); üst üste açılır, geri düğmesi ve telefonun geri tuşu bir öncekine döndürür.
##
## Oyuncu bir seçim yapana kadar haritanın üstünde durur ve dokunuşu yutar.

## Oyuncu yeni oyunu onayladığında (varsa eski kayıt zaten silindikten sonra) seçimleriyle yayılır.
signal yeni_oyun_istendi(savas_sisi: bool, senaryo: String, zorluk: String, kurallar: Dictionary, sefer: String)
## Oyuncu bir mücadeleyi başlattığında (varsa eski kayıt zaten silindikten sonra) yayılır.
signal mucadele_istendi(mucadele_id: String)
## Oyuncu "Devam et"e bastığında yayılır (yalnızca kayıt varken düğme etkindir).
signal devam_istendi
## Seçili kayıt değişti (1-3; TASARIM 11).
signal yuva_degisti(yuva: int)
## Ayarlar sayfasından gelenler (harita ve sesler yenilenir).
signal grafik_degisti
signal modeller_degisti
signal tema_degisti
signal ses_paketi_degisti
signal kare_hizi_degisti

const BASLIK: String = "Yerküre"
const ALT_BASLIK: String = "Gerçek dünya haritasında strateji"
## Sol ve sağ sütunun ekran kenarından uzaklığı ve genişliği.
const YAN_BOSLUK: float = 104.0
const SUTUN_GENISLIGI: float = 560.0
const DUGME_YUKSEKLIGI: float = 100.0
const BAYRAK_YUKSEKLIGI: float = 60.0
const SAYFA_ZEMINI: Color = Color(0.027, 0.045, 0.075, 0.95)

## Mücadele kartlarındaki ülke adı ve bayrağı için (main.gd kur()'dan önce verir).
var dunya: Dunya = null

# Sayfalar ilk istendiklerinde kurulur; açılış hızlı olsun.
var yeni_oyun: YeniOyunPaneli:
	get:
		if _yeni_oyun == null:
			_yeni_oyun = YeniOyunPaneli.new()
			_yeni_oyun.dunya = dunya
			_yeni_oyun.basla_istendi.connect(_basla_basildi)
			_yeni_oyun.magaza_istendi.connect(_magazayi_ac.bind("oynanis"))
			_yeni_oyun.kurallar_istendi.connect(func() -> void: sayfa_ac(kurallar))
			_sayfa_ekle(_yeni_oyun)
		return _yeni_oyun
var kurallar: KurallarPaneli:
	get:
		if _kurallar == null:
			_kurallar = KurallarPaneli.new()
			_kurallar.magaza_istendi.connect(_magazayi_ac.bind("oynanis"))
			_kurallar.degisti.connect(_kural_sayisini_yaz)
			_sayfa_ekle(_kurallar)
		return _kurallar
var ayarlar: AyarlarPaneli:
	get:
		if _ayarlar == null:
			_ayarlar = AyarlarPaneli.new()
			_ayarlar.grafik_degisti.connect(grafik_degisti.emit)
			_ayarlar.modeller_degisti.connect(modeller_degisti.emit)
			_ayarlar.tema_degisti.connect(tema_degisti.emit)
			_ayarlar.ses_paketi_degisti.connect(ses_paketi_degisti.emit)
			_ayarlar.kare_hizi_degisti.connect(kare_hizi_degisti.emit)
			_ayarlar.magaza_istendi.connect(_magazayi_ac.bind("gorunum"))
			_ayarlar.kayit_silme_istendi.connect(func() -> void: _kaydi_sil_onayi.sor("Seçili kayıttaki oyun silinecek. Bu geri alınamaz."))
			_sayfa_ekle(_ayarlar)
		return _ayarlar
var mucadeleler: MucadelePaneli:
	get:
		if _mucadeleler == null:
			_mucadeleler = MucadelePaneli.new(dunya)
			_mucadeleler.magaza_istendi.connect(_magazayi_ac.bind("oynanis"))
			_mucadeleler.basla_istendi.connect(_mucadele_basla_basildi)
			_sayfa_ekle(_mucadeleler)
		return _mucadeleler
var magaza: MagazaPaneli:
	get:
		if _magaza == null:
			_magaza = MagazaPaneli.new()
			_magaza.sahiplik_degisti.connect(_sahiplik_degisti)
			_sayfa_ekle(_magaza)
		return _magaza
var basarimlar: BasarimlarPaneli:
	get:
		if _basarimlar == null:
			_basarimlar = BasarimlarPaneli.new()
			_sayfa_ekle(_basarimlar)
		return _basarimlar
var el_kitabi: ElKitabiPaneli:
	get:
		if _el_kitabi == null:
			_el_kitabi = ElKitabiPaneli.new()
			_sayfa_ekle(_el_kitabi)
		return _el_kitabi

var _yeni_oyun: YeniOyunPaneli = null
var _kurallar: KurallarPaneli = null
var _ayarlar: AyarlarPaneli = null
var _mucadeleler: MucadelePaneli = null
var _magaza: MagazaPaneli = null
var _basarimlar: BasarimlarPaneli = null
var _el_kitabi: ElKitabiPaneli = null
## Şu ana kadar kurulmuş sayfalar.
var _kurulu_sayfalar: Array[MenuSayfasi] = []

var _kok: Control = null
## Menünün ilk ekranı; bir sayfa açıkken gizlenir.
var _ana_ekran: Control = null
var _sol: CenterContainer = null
var _sag: VBoxContainer = null
var _sayfa_zemini: ColorRect = null
## Açık sayfalar, alttan üste; boşsa ilk ekran görünür.
var _sayfalar: Array[MenuSayfasi] = []
var _alt_baslik: Label = null
var _kayit_karti: PanelContainer = null
var _yuvalar: SekmeGrubu = null
## Kayıt kartındaki bayrak ya da simge, ülke adı ve tarih.
var _kayit_isareti: Control = null
var _kayit_satiri: HBoxContainer = null
var _kayit_adi: Label = null
var _kayit_tarihi: Label = null
var _devam: Button = null
var _yeni_oyun_dugmesi: Button = null
var _yeni_oyun_onayi: OnayPenceresi = null
var _kaydi_sil_onayi: OnayPenceresi = null
## Seçili yuvada açılabilir bir kayıt var mı? Silinebilir: eski sürümden kalan da olabilir.
var _kayit_var: bool = false
var _kayit_silinebilir: bool = false
## Onay bekleyen mücadele; boşsa onay penceresi yeni oyun içindir.
var _bekleyen_mucadele: String = ""


func kur() -> void:
	layer = 10
	_kok = Control.new()
	_kok.theme = ArayuzTemasi.olustur()
	_kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_kok)
	_ana_ekrani_kur()
	_sayfa_zemini = ColorRect.new()
	_sayfa_zemini.color = SAYFA_ZEMINI
	_sayfa_zemini.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sayfa_zemini.hide()
	_kok.add_child(_sayfa_zemini)
	_yeni_oyun_onayi = OnayPenceresi.new("Yeni oyun", "Sil ve başla", true)
	_yeni_oyun_onayi.onaylandi.connect(_yeni_oyun_onaylandi)
	_kaydi_sil_onayi = OnayPenceresi.new("Kaydı sil", "Sil", true)
	_kaydi_sil_onayi.onaylandi.connect(_kaydi_silindi)
	add_child(_yeni_oyun_onayi)
	add_child(_kaydi_sil_onayi)
	get_viewport().size_changed.connect(_kenarlari_ayarla)
	_kenarlari_ayarla()
	_kok.hide()


# --- İlk ekran ----------------------------------------------------------------

func _ana_ekrani_kur() -> void:
	_ana_ekran = Control.new()
	_ana_ekran.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ana_ekran.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kok.add_child(_ana_ekran)
	# Arkada harita yavaşça kayar (bkz. HaritaKamerasi.menu_gezintisi); üstündeki örtü solda koyudur ki
	# başlık ve düğmeler okunaklı kalsın. Örtü dokunuşu yutar: menü açıkken harita kımıldamaz.
	var ortu: TextureRect = TextureRect.new()
	ortu.texture = _ortu_dokusu()
	ortu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ortu.stretch_mode = TextureRect.STRETCH_SCALE
	ortu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ortu.mouse_filter = Control.MOUSE_FILTER_STOP
	_ana_ekran.add_child(ortu)
	_sol = CenterContainer.new()
	_sol.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	_sol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ana_ekran.add_child(_sol)
	_sol.add_child(_sol_sutunu_kur())
	_sag = _sag_sutunu_kur()
	_ana_ekran.add_child(_sag)


func _sol_sutunu_kur() -> VBoxContainer:
	var sutun: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	sutun.custom_minimum_size.x = SUTUN_GENISLIGI
	# Oyunun adı düğme sütununun genişliğine oturur.
	var ad: String = Bicim.buyuk_harf(BASLIK)
	var genislik: float = ArayuzTemasi.baslik_fontu().get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x
	var baslik: Label = Bilesenler.gosteris_basligi(ad)
	baslik.add_theme_font_size_override("font_size", floori(100.0 * SUTUN_GENISLIGI / maxf(1.0, genislik)))
	baslik.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	baslik.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	baslik.clip_text = true
	sutun.add_child(baslik)
	_alt_baslik = Bilesenler.ikincil_yazi(ALT_BASLIK)
	ArayuzTemasi.yazi_ayarla(_alt_baslik, ArayuzTemasi.YAZI_GOVDE)
	sutun.add_child(_alt_baslik)
	var ara: Control = Control.new()
	ara.custom_minimum_size.y = ArayuzTemasi.BOSLUK_2
	sutun.add_child(ara)
	_kayit_karti = _kayit_kartini_kur()
	sutun.add_child(_kayit_karti)
	_yeni_oyun_dugmesi = _menu_dugmesi("Yeni oyun", "arti", _yeni_oyun_basildi)
	sutun.add_child(_yeni_oyun_dugmesi)
	sutun.add_child(_menu_dugmesi("Mücadeleler", "mucadele", func() -> void: sayfa_ac(mucadeleler)))
	var ikili: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sutun.add_child(ikili)
	ikili.add_child(_menu_dugmesi("Nasıl oynanır", "kitap", func() -> void: sayfa_ac(el_kitabi)))
	ikili.add_child(_menu_dugmesi("Ayarlar", "ayarlar", func() -> void:
		ayarlar.kayit_var_ayarla(_kayit_silinebilir)
		sayfa_ac(ayarlar)))
	return sutun


## Üstte üç kayıt sekmesi, ortada seçili kaydın ülkesi ve tarihi, altta "Devam et".
func _kayit_kartini_kur() -> PanelContainer:
	var kart: PanelContainer = PanelContainer.new()
	kart.add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(20))
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	kart.add_child(dikey)
	_yuvalar = SekmeGrubu.new()
	for yuva: int in range(1, KayitYoneticisi.YUVA_SAYISI + 1):
		_yuvalar.ekle(Dil.m("Kayıt %d") % yuva, "", Vector2(0.0, 60.0), true)
	_yuvalar.secildi.connect(func(sira: int) -> void: yuva_degisti.emit(sira + 1))
	dikey.add_child(_yuvalar)
	_kayit_satiri = Bilesenler.sira(ArayuzTemasi.BOSLUK_2 + 4)
	_kayit_satiri.custom_minimum_size.y = BAYRAK_YUKSEKLIGI + 12.0
	dikey.add_child(_kayit_satiri)
	var yazilar: VBoxContainer = Bilesenler.yigin(0)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	_kayit_satiri.add_child(yazilar)
	_kayit_adi = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	_kayit_adi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(_kayit_adi)
	_kayit_tarihi = Bilesenler.ikincil_yazi()
	_kayit_tarihi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(_kayit_tarihi)
	_devam = _menu_dugmesi("Devam et", "oynat", func() -> void:
		_kok.hide()
		devam_istendi.emit())
	_devam.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME
	dikey.add_child(_devam)
	return kart


func _menu_dugmesi(metin: String, simge: String, basilinca: Callable) -> Button:
	var dugme: Button = Bilesenler.ikincil_dugme(metin, simge, Vector2(0.0, DUGME_YUKSEKLIGI))
	dugme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dugme.alignment = HORIZONTAL_ALIGNMENT_LEFT
	dugme.add_theme_constant_override("icon_max_width", 36)
	dugme.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	dugme.pressed.connect(basilinca)
	return dugme


## Sağ altta günün mücadelesi, altında Başarımlar ve (satış açıksa) Mağaza.
func _sag_sutunu_kur() -> VBoxContainer:
	var sutun: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	sutun.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	sutun.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	sutun.grow_vertical = Control.GROW_DIRECTION_BEGIN
	sutun.custom_minimum_size.x = SUTUN_GENISLIGI
	var gunluk: Dictionary = Mucadele.tanim(Mucadele.bugunku_gunluk_id())
	if not gunluk.is_empty():
		sutun.add_child(_gunluk_karti(gunluk))
	var ikili: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sutun.add_child(ikili)
	ikili.add_child(_menu_dugmesi("Başarımlar", "basarim", func() -> void: sayfa_ac(basarimlar)))
	if Magaza.satis_acik:
		ikili.add_child(_menu_dugmesi("Mağaza", "magaza", _magazayi_ac.bind("one_cikan")))
	return sutun


## Günün mücadelesi kartı (TASARIM 5c-1): ülke, hedef, en iyi yıldızlar ve "Oyna".
func _gunluk_karti(tanim: Dictionary) -> PanelContainer:
	var id: String = str(tanim["id"])
	var kart: PanelContainer = PanelContainer.new()
	kart.add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(20))
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	kart.add_child(sira)
	var yazilar: VBoxContainer = Bilesenler.yigin(4)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_child(yazilar)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	yazilar.add_child(ust)
	ust.add_child(Bilesenler.deger_yazisi("Günün mücadelesi", ArayuzTemasi.YAZI_MINIK + 1, ArayuzTemasi.VURGU))
	ust.add_child(Bilesenler.yildizlar(Mucadele.en_iyi(id), 24.0))
	var ulke: Ulke = dunya.ulkeler.get(str(tanim["ulke"])) if dunya != null else null
	var ulke_satiri: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	yazilar.add_child(ulke_satiri)
	if ulke != null:
		ulke_satiri.add_child(Bayraklar.dugum(ulke, 27.0))
	var ad: Label = Bilesenler.baslik(ulke.ad if ulke != null else str(tanim["ad"]), ArayuzTemasi.YAZI_GOVDE)
	ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ad.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ulke_satiri.add_child(ad)
	yazilar.add_child(Bilesenler.aciklama(MucadelePaneli.kisa_hedef(tanim), ArayuzTemasi.YAZI_MINIK + 1))
	var oyna: Button = Bilesenler.ikincil_dugme("Oyna", "", Vector2(140.0, ArayuzTemasi.DOKUNMA))
	oyna.pressed.connect(_mucadele_basla_basildi.bind(id))
	sira.add_child(oyna)
	return kart


## Soldan sağa koyudan yarı saydama giden örtü dokusu.
static func _ortu_dokusu() -> GradientTexture2D:
	var gecis: Gradient = Gradient.new()
	gecis.colors = PackedColorArray([Color(ArayuzTemasi.ZEMIN, 0.94), Color(ArayuzTemasi.ZEMIN, 0.7),
			Color(ArayuzTemasi.ZEMIN, 0.12), Color(ArayuzTemasi.ZEMIN, 0.3)])
	gecis.offsets = PackedFloat32Array([0.0, 0.32, 0.62, 1.0])
	var doku: GradientTexture2D = GradientTexture2D.new()
	doku.gradient = gecis
	doku.fill_from = Vector2(0.0, 0.5)
	doku.fill_to = Vector2(1.0, 0.5)
	doku.width = 512
	doku.height = 4
	return doku


## Sütunlar telefonun güvenli alanının içinde kalır.
func _kenarlari_ayarla() -> void:
	var bosluk: Vector4 = GuvenliAlan.bosluklar(get_viewport())
	_sol.offset_left = YAN_BOSLUK + bosluk.x
	_sol.offset_right = _sol.offset_left + SUTUN_GENISLIGI
	_sag.offset_right = -YAN_BOSLUK - bosluk.z
	_sag.offset_left = _sag.offset_right - SUTUN_GENISLIGI
	_sag.offset_bottom = -ArayuzTemasi.BOSLUK_6 - bosluk.w
	_sag.offset_top = _sag.offset_bottom


# --- Menüyü gösterme ve geri tuşu ---------------------------------------------

## Menüyü seçili kayıtla gösterir. `ozet`: {"bos", "eski", "ad", "tarih", "bayrak" (Texture2D ya da null)}
## (bkz. main.gd, _yuva_ozeti). Eski sürüm kaydı açılamaz; "Yeni oyun" onu onay sormadan siler.
func goster(yuva: int, ozet: Dictionary) -> void:
	_kayit_var = not bool(ozet["bos"]) and not bool(ozet["eski"])
	_yuvalar.sec(yuva - 1)
	_kayit_karti.visible = KayitYoneticisi.hic_kayit_var_mi()
	if _kayit_isareti != null:
		_kayit_isareti.queue_free()
	var bayrak: Texture2D = ozet.get("bayrak")
	if bayrak != null:
		_kayit_isareti = Bayraklar.dokulu_dugum(bayrak, BAYRAK_YUKSEKLIGI)
	else:
		_kayit_isareti = Bilesenler.simge_karosu("kayit", ArayuzTemasi.IKINCIL_YAZI, BAYRAK_YUKSEKLIGI)
	_kayit_satiri.add_child(_kayit_isareti)
	_kayit_satiri.move_child(_kayit_isareti, 0)
	_kayit_adi.text = str(ozet["ad"])
	_kayit_tarihi.text = str(ozet["tarih"])
	_kayit_tarihi.add_theme_color_override("font_color",
			ArayuzTemasi.TEHLIKE_YAZISI if bool(ozet["eski"]) else ArayuzTemasi.IKINCIL_YAZI)
	_devam.disabled = not _kayit_var
	# Ekrandaki tek ana eylem: kayıt varsa "Devam et", yoksa "Yeni oyun".
	_yeni_oyun_dugmesi.theme_type_variation = &"" if _kayit_var else ArayuzTemasi.BIRINCIL_DUGME
	_kayit_silinebilir = not bool(ozet["bos"])
	_alt_basligi_yaz()
	_kok.show()


## Menü ekranda mı?
func gorunur_mu() -> bool:
	return _kok.visible


## Android geri tuşu: açık onay penceresini ya da üstteki sayfayı kapatır ve true döner; menünün ilk
## ekranındaysa false döner (main.gd uygulamadan çıkar).
func geri_basildi() -> bool:
	if OnayPenceresi.aciktakini_kapat():
		return true
	if _sayfalar.is_empty():
		return false
	sayfa_kapat()
	return true


# --- Sayfalar -----------------------------------------------------------------

func sayfa_ac(sayfa: MenuSayfasi) -> void:
	if _sayfalar.has(sayfa):
		return
	if _sayfalar.is_empty():
		_ana_ekran.hide()
		Gecis.ac(_sayfa_zemini, Gecis.Hareket.YOK)
	else:
		(_sayfalar.back() as MenuSayfasi).hide()
	_sayfalar.append(sayfa)
	sayfa.yenile()
	sayfa.ac()


## Üstteki sayfayı kapatır; altında sayfa varsa o, yoksa ilk ekran görünür.
func sayfa_kapat() -> void:
	if _sayfalar.is_empty():
		return
	(_sayfalar.pop_back() as MenuSayfasi).hide()
	if _sayfalar.is_empty():
		_sayfa_zemini.hide()
		Gecis.ac(_ana_ekran, Gecis.Hareket.YOK)
	else:
		(_sayfalar.back() as MenuSayfasi).ac()


func _sayfa_ekle(sayfa: MenuSayfasi) -> void:
	sayfa.hide()
	sayfa.geri_istendi.connect(sayfa_kapat)
	_kok.add_child(sayfa)
	_kurulu_sayfalar.append(sayfa)


## Satın alımdan sonra kilitler, tema, ses paketi ve destekçi yazısı yenilenir.
func _sahiplik_degisti() -> void:
	for sayfa: MenuSayfasi in _kurulu_sayfalar:
		if sayfa != _magaza:
			sayfa.yenile()
	_kural_sayisini_yaz()
	_alt_basligi_yaz()
	tema_degisti.emit()
	modeller_degisti.emit()
	ses_paketi_degisti.emit()


## Oyunun adının altı: Premium ya da destek sahibine kısa bir selam.
func _alt_basligi_yaz() -> void:
	_alt_baslik.text = ALT_BASLIK
	if Magaza.premium_mu():
		_alt_baslik.text = "Premium"
	elif Magaza.sahip_mi("destek"):
		_alt_baslik.text = "Desteğin için teşekkürler!"
	_alt_baslik.add_theme_color_override("font_color",
			ArayuzTemasi.VURGU if Magaza.premium_mu() else ArayuzTemasi.IKINCIL_YAZI)


## Mağazayı kilitli içeriği açan paketin sekmesinde açar.
func _magazayi_ac(grup: String) -> void:
	magaza.sekme_ac(grup)
	sayfa_ac(magaza)


func _kural_sayisini_yaz() -> void:
	yeni_oyun.kural_sayisini_yaz(kurallar.acik_secimler().size())


# --- Oyunu başlatma -------------------------------------------------------------

func _yeni_oyun_basildi() -> void:
	sayfa_ac(yeni_oyun)


func _basla_basildi() -> void:
	_bekleyen_mucadele = ""
	_onaylat()


func _mucadele_basla_basildi(mucadele_id: String) -> void:
	_bekleyen_mucadele = mucadele_id
	_onaylat()


## Seçili yuvada kayıt varsa silineceğini sorar.
func _onaylat() -> void:
	if _kayit_var:
		_yeni_oyun_onayi.sor("Seçili kayıttaki oyun silinip yeni bir oyuna başlanacak. Eski oyunun kalsın istersen ana menüde boş bir kayıt seç.")
	else:
		_yeni_oyun_onaylandi()


func _yeni_oyun_onaylandi() -> void:
	KayitYoneticisi.sil()
	while not _sayfalar.is_empty():
		sayfa_kapat()
	_kok.hide()
	if _bekleyen_mucadele != "":
		mucadele_istendi.emit(_bekleyen_mucadele)
		return
	yeni_oyun_istendi.emit(yeni_oyun.savas_sisi(), yeni_oyun.secili_senaryo(), yeni_oyun.secili_zorluk(),
			kurallar.acik_secimler(), yeni_oyun.secili_sefer())


func _kaydi_silindi() -> void:
	KayitYoneticisi.sil()
	ayarlar.kayit_var_ayarla(false)
	yuva_degisti.emit(Ayarlar.kayit_yuvasi)
