class_name TekrarCubugu
extends CanvasLayer
## Oyun tekrarının denetimleri (TASARIM.md 12b, STIL.md): ekranın altında, güvenli alanın içinde bir
## kart. Üstte başlık ve tarih, ortada ilerleme çubuğu, altta "Baştan", oynat/duraklat, hız,
## "Görüntüyü kaydet" ve "Kapat". Oyun durumuna dokunmaz; yalnızca sinyal yayar.

signal bastan_basildi
signal oynat_basildi
signal hiz_basildi
signal kaydet_basildi
signal kapat_basildi

const KENAR_BOSLUGU: int = 20
const GENISLIK: float = 1240.0
const DUGME_BOYUTU: Vector2 = Vector2(200.0, 104.0)
const GENIS_DUGME_BOYUTU: Vector2 = Vector2(330.0, 104.0)
const MESAJ_SURESI: float = 5.0

var _kenar: MarginContainer = null
var _baslik: Label = null
var _tarih: Label = null
var _ilerleme: ProgressBar = null
var _mesaj: Label = null
var _mesaj_zamanlayici: Timer = null
var _dugmeler: HBoxContainer = null
var _oynat: Button = null
var _hiz: Button = null


func _ready() -> void:
	layer = 5
	_kenar = MarginContainer.new()
	_kenar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kenar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.theme = ArayuzTemasi.olustur()
	add_child(_kenar)
	var alt: VBoxContainer = VBoxContainer.new()
	alt.alignment = BoxContainer.ALIGNMENT_END
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.add_child(alt)
	var ortala: CenterContainer = CenterContainer.new()
	ortala.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(ortala)

	var kart: PanelContainer = Bilesenler.kart()
	kart.custom_minimum_size = Vector2(GENISLIK, 0.0)
	ortala.add_child(kart)
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	kart.add_child(dikey)

	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	dikey.add_child(ust)
	_baslik = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	_baslik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(_baslik)
	ust.add_child(Simgeler.dugum("tarih", 32.0, ArayuzTemasi.IKINCIL_YAZI))
	_tarih = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	ust.add_child(_tarih)

	_mesaj = Bilesenler.ikincil_yazi()
	_mesaj.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	_mesaj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mesaj.hide()
	dikey.add_child(_mesaj)
	_mesaj_zamanlayici = Timer.new()
	_mesaj_zamanlayici.one_shot = true
	_mesaj_zamanlayici.wait_time = MESAJ_SURESI
	_mesaj_zamanlayici.timeout.connect(_mesaj.hide)
	add_child(_mesaj_zamanlayici)

	_ilerleme = Bilesenler.ilerleme_cubugu()
	_ilerleme.max_value = 1.0
	_ilerleme.step = 0.0
	_ilerleme.show_percentage = false
	dikey.add_child(_ilerleme)

	_dugmeler = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	_dugmeler.alignment = BoxContainer.ALIGNMENT_CENTER
	dikey.add_child(_dugmeler)
	var bastan: Button = Bilesenler.ikincil_dugme("Baştan", "bastan", DUGME_BOYUTU)
	bastan.pressed.connect(func() -> void: bastan_basildi.emit())
	_dugmeler.add_child(bastan)
	_oynat = Bilesenler.birincil_dugme("", "oynat", DUGME_BOYUTU)
	_oynat.pressed.connect(func() -> void: oynat_basildi.emit())
	_dugmeler.add_child(_oynat)
	_hiz = Bilesenler.ikincil_dugme("", "hiz", DUGME_BOYUTU)
	_hiz.pressed.connect(func() -> void: hiz_basildi.emit())
	_dugmeler.add_child(_hiz)
	var kaydet: Button = Bilesenler.ikincil_dugme("Görüntüyü kaydet", "kamera", GENIS_DUGME_BOYUTU)
	kaydet.pressed.connect(func() -> void: kaydet_basildi.emit())
	_dugmeler.add_child(kaydet)
	var kapat: Button = Bilesenler.ikincil_dugme("Kapat", "kapat", DUGME_BOYUTU)
	kapat.pressed.connect(func() -> void: kapat_basildi.emit())
	_dugmeler.add_child(kapat)

	for dugme: Node in _dugmeler.get_children():
		(dugme as Button).add_theme_constant_override("icon_max_width", int(Bilesenler.SIMGE_BOYUTU))

	get_viewport().size_changed.connect(_guvenli_alani_uygula)
	_guvenli_alani_uygula()
	hide()


## `baslik`: ör. "Türkiye · Tekrar"; `oran`: 0-1 arası ilerleme; `hiz`: 1, 2, 4.
func guncelle(baslik: String, tarih: String, oran: float, oynuyor: bool, hiz: int) -> void:
	_baslik.text = baslik
	_tarih.text = tarih
	_ilerleme.value = clampf(oran, 0.0, 1.0)
	_oynat.text = "Duraklat" if oynuyor else "Oynat"
	_oynat.icon = Simgeler.doku("duraklat" if oynuyor else "oynat")
	_hiz.text = Dil.m("Hız %d×") % hiz


## Kartın içinde birkaç saniye görünen kısa yazı (ör. "Görüntü kaydedildi: …").
func mesaj_goster(metin: String) -> void:
	_mesaj.text = metin
	_mesaj.show()
	_mesaj_zamanlayici.start()


## Görüntü kaydedilirken düğmeler gizlenir; başlık, tarih ve çubuk kalır.
func goruntu_modu(acik: bool) -> void:
	_dugmeler.visible = not acik
	if acik:
		_mesaj.hide()


func _guvenli_alani_uygula() -> void:
	var bosluk: Vector4 = Arayuz.guvenli_bosluklar(get_viewport())
	_kenar.add_theme_constant_override("margin_left", KENAR_BOSLUGU + int(ceilf(bosluk.x)))
	_kenar.add_theme_constant_override("margin_top", KENAR_BOSLUGU + int(ceilf(bosluk.y)))
	_kenar.add_theme_constant_override("margin_right", KENAR_BOSLUGU + int(ceilf(bosluk.z)))
	_kenar.add_theme_constant_override("margin_bottom", KENAR_BOSLUGU + int(ceilf(bosluk.w)))
