class_name Surgu
extends HSlider
## Ayar sürgüsü (STIL.md): kalın yuvarlak ray, vurgu dolgusu, büyük beyaz düğme. Dokunma alanı
## 96 piksel yüksekliktedir.

const RAY_KALINLIGI: float = 14.0
const DUGME_CAPI: int = 44

static var _dugme_dokusu: GradientTexture2D = null


func _init(en_az: float = 0.0, en_cok: float = 1.0, adim: float = 0.05) -> void:
	min_value = en_az
	max_value = en_cok
	step = adim
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(280.0, ArayuzTemasi.DOKUNMA)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_theme_stylebox_override("slider", _ray(Anahtar.KAPALI_RENK))
	add_theme_stylebox_override("grabber_area", _ray(ArayuzTemasi.VURGU))
	add_theme_stylebox_override("grabber_area_highlight", _ray(ArayuzTemasi.VURGU))
	for durum: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		add_theme_icon_override(durum, _dugme())


static func _ray(renk: Color) -> StyleBoxFlat:
	var kutu: StyleBoxFlat = ArayuzTemasi.kutu(renk, ArayuzTemasi.KOSE_HAP, 0)
	kutu.content_margin_top = RAY_KALINLIGI * 0.5
	kutu.content_margin_bottom = RAY_KALINLIGI * 0.5
	return kutu


## Kenarı yumuşatılmış beyaz daire.
static func _dugme() -> GradientTexture2D:
	if _dugme_dokusu == null:
		var gecis: Gradient = Gradient.new()
		gecis.offsets = PackedFloat32Array([0.0, 0.94, 1.0])
		gecis.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1.0, 1.0, 1.0, 0.0)])
		_dugme_dokusu = GradientTexture2D.new()
		_dugme_dokusu.gradient = gecis
		_dugme_dokusu.fill = GradientTexture2D.FILL_RADIAL
		_dugme_dokusu.fill_from = Vector2(0.5, 0.5)
		_dugme_dokusu.fill_to = Vector2(1.0, 0.5)
		_dugme_dokusu.width = DUGME_CAPI
		_dugme_dokusu.height = DUGME_CAPI
	return _dugme_dokusu
