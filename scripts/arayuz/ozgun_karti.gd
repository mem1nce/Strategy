class_name OzgunKarti
extends PanelContainer
## Özgün birim ya da özgün bina kartı (STIL.md): altın kenarlı; solda 3B resmi, yanında küçük üst yazı,
## adı ve ne kattığı. İstenirse `sira`nın sonuna bir düğme eklenir (ör. "Geliştir").

const RESIM_BOYUTU: Vector2 = Vector2(136.0, 96.0)

var sira: HBoxContainer = null
var _resim: ModelResmi = null
var _ust: Label = null
var _ad: Label = null
var _alt: Label = null
var _model: ArrayMesh = null


func _init() -> void:
	add_theme_stylebox_override("panel", kutu())
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sira)
	_resim = ModelResmi.new()
	add_child(_resim)
	var goruntu: TextureRect = TextureRect.new()
	goruntu.texture = _resim.get_texture()
	goruntu.custom_minimum_size = RESIM_BOYUTU
	goruntu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	goruntu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	goruntu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sira.add_child(goruntu)
	var yazilar: VBoxContainer = Bilesenler.yigin(-2)
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sira.add_child(yazilar)
	_ust = Label.new()
	_ust.theme_type_variation = ArayuzTemasi.MINIK_YAZI_TURU
	_ust.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	yazilar.add_child(_ust)
	_ad = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_KUCUK)
	yazilar.add_child(_ad)
	_alt = Label.new()
	_alt.theme_type_variation = ArayuzTemasi.MINIK_YAZI_TURU
	_alt.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI)
	yazilar.add_child(_alt)
	for yazi: Label in [_ust, _ad, _alt]:
		yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE


## `model` değişmediyse resim yeniden çizilmez.
func goster(model: ArrayMesh, ust: String, ad: String, alt: String) -> void:
	_ust.text = ust
	_ad.text = ad
	_alt.text = alt
	if model != _model:
		_model = model
		_resim.agi_goster(model)


## Özgün içeriğin zemini: vurgu renginin hafif tonu ve altın kenar.
static func kutu(opaklik: float = 1.0) -> StyleBoxFlat:
	var sonuc: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY.lerp(ArayuzTemasi.VURGU, 0.07),
			ArayuzTemasi.KOSE,
			ArayuzTemasi.BOSLUK_1)
	sonuc.border_color = Color(ArayuzTemasi.VURGU, 0.5 * opaklik)
	sonuc.set_border_width_all(2)
	return sonuc
