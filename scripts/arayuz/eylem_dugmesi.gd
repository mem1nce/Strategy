class_name EylemDugmesi
extends Button
## Alt sayfadaki eylem düğmesi (STIL.md): üstte simge (boş bırakılırsa yok), altında ad ve isteğe bağlı
## küçük alt satır (seviye, fiyat). Fiyat verilince önünde para simgesi çıkar.

const BOYUT: Vector2 = Vector2(144.0, 132.0)
const YAZI_BOYUTU: int = 23
const IC_BOSLUK: float = 6.0

var _simge: TextureRect = null
var _ad: Label = null
var _alt_sira: HBoxContainer = null
var _alt_on: Label = null
var _para: TextureRect = null
var _alt: Label = null
var _birincil: bool = false
var _tehlikeli: bool = false


func _init(ad: String, simge: String, tur: StringName = &"", boyut: Vector2 = BOYUT) -> void:
	theme_type_variation = tur
	_birincil = tur == ArayuzTemasi.BIRINCIL_DUGME
	_tehlikeli = tur == ArayuzTemasi.TEHLIKE_DUGME or tur == ArayuzTemasi.TEHLIKE_ANA_DUGME
	custom_minimum_size = boyut
	focus_mode = Control.FOCUS_NONE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var yigin: VBoxContainer = Bilesenler.yigin(4)
	yigin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	yigin.offset_left = IC_BOSLUK
	yigin.offset_right = -IC_BOSLUK
	yigin.alignment = BoxContainer.ALIGNMENT_CENTER
	yigin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(yigin)
	if simge != "":
		_simge = Simgeler.dugum(simge, 38.0)
		_simge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		yigin.add_child(_simge)
	_ad = Label.new()
	_ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ad.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	_ad.add_theme_constant_override("line_spacing", -4)
	_ad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yigin.add_child(_ad)
	adi_yaz(ad)
	_alt_sira = Bilesenler.sira(4)
	_alt_sira.alignment = BoxContainer.ALIGNMENT_CENTER
	_alt_sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yigin.add_child(_alt_sira)
	_alt_on = _alt_yazi()
	_para = Simgeler.dugum("para", 22.0, ArayuzTemasi.VURGU)
	_alt_sira.add_child(_para)
	_alt = _alt_yazi()
	alt_satiri_yaz("")
	_renkleri_yenile()


func _alt_yazi() -> Label:
	var yazi: Label = Label.new()
	yazi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(500))
	yazi.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_MINIK)
	yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alt_sira.add_child(yazi)
	return yazi


func adi_yaz(ad: String) -> void:
	_ad.text = ad
	_ad.add_theme_font_size_override("font_size", YAZI_BOYUTU)
	Bilesenler.sigdir(_ad, custom_minimum_size.x - IC_BOSLUK * 2.0)


## `on`: seviye gibi kısa yazı ("1/3"); `fiyat` boş değilse para simgesiyle yanına yazılır.
func alt_satiri_yaz(on: String, fiyat: String = "") -> void:
	_alt_on.text = on
	_alt_on.visible = on != ""
	_alt.text = fiyat
	_alt.visible = fiyat != ""
	_para.visible = fiyat != ""
	_alt_sira.visible = on != "" or fiyat != ""


func kapali_ayarla(kapali: bool) -> void:
	disabled = kapali
	_renkleri_yenile()


func _renkleri_yenile() -> void:
	var yazi: Color = ArayuzTemasi.YAZI
	var alt: Color = ArayuzTemasi.IKINCIL_YAZI
	var fiyat: Color = ArayuzTemasi.VURGU
	if disabled:
		yazi = ArayuzTemasi.SOLUK_YAZI
		alt = ArayuzTemasi.SOLUK_YAZI
		fiyat = ArayuzTemasi.SOLUK_YAZI
	elif _birincil:
		yazi = ArayuzTemasi.VURGU_USTU
		alt = Color(ArayuzTemasi.VURGU_USTU, 0.75)
		fiyat = ArayuzTemasi.VURGU_USTU
	elif _tehlikeli:
		yazi = ArayuzTemasi.TEHLIKE_YAZISI if theme_type_variation == ArayuzTemasi.TEHLIKE_DUGME else Color.WHITE
		alt = Color(yazi, 0.8)
	if _simge != null:
		_simge.modulate = yazi if _birincil or _tehlikeli or disabled else ArayuzTemasi.IKINCIL_YAZI
	_ad.add_theme_color_override("font_color", yazi)
	_alt_on.add_theme_color_override("font_color", alt)
	_alt.add_theme_color_override("font_color", fiyat)
	_para.modulate = fiyat
