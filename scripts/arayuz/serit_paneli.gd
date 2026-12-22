class_name SeritPaneli
extends Control
## Önemli anlarda (zafer, kaybetme, düşmanın teslimi) ekranın ortasında kısa süre duran şerit: kenarları
## solan koyu bir bant, üstünde ve altında olayın renginde ince çizgi, ortada Cinzel yazı. Dokunuşu
## yutmaz; birkaç saniye sonra kendiliğinden kaybolur. Animasyonlar açıksa ortadan açılır ve solarak
## gider; azaltılmışsa yalnızca görünüp kaybolur.

const YUKSEKLIK: float = 190.0
const CIZGI: float = 3.0
const YAZI_BOYUTU: int = ArayuzTemasi.YAZI_DEV
const GELIS_SURESI: float = 0.4
const KALMA_SURESI: float = 1.8
const GIDIS_SURESI: float = 0.45


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func goster(metin: String, renk: Color) -> void:
	var serit: Control = Control.new()
	serit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	serit.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
	serit.offset_top = -YUKSEKLIK * 0.5
	serit.offset_bottom = YUKSEKLIK * 0.5
	add_child(serit)
	serit.add_child(_bant(ArayuzTemasi.ZEMIN, 0.94, 0.0, YUKSEKLIK))
	serit.add_child(_bant(renk, 1.0, 0.0, CIZGI))
	serit.add_child(_bant(renk, 1.0, YUKSEKLIK - CIZGI, CIZGI))
	var yazi: Label = Bilesenler.gosteris_basligi(metin, YAZI_BOYUTU)
	yazi.add_theme_color_override("font_color", renk)
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	yazi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	serit.add_child(yazi)

	var tween: Tween = serit.create_tween()
	if Ayarlar.animasyonlar_azaltilmis:
		tween.tween_interval(KALMA_SURESI + GELIS_SURESI)
	else:
		serit.modulate.a = 0.0
		serit.offset_transform_enabled = true
		serit.offset_transform_scale = Vector2(0.6, 1.0)
		yazi.offset_transform_enabled = true
		yazi.offset_transform_scale = Vector2(1.25, 0.92)
		tween.set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(serit, "modulate:a", 1.0, GELIS_SURESI * 0.6)
		tween.tween_property(serit, "offset_transform_scale", Vector2.ONE, GELIS_SURESI)
		tween.tween_property(yazi, "offset_transform_scale", Vector2.ONE, GELIS_SURESI * 1.4)
		tween.chain().tween_interval(KALMA_SURESI)
		tween.chain().tween_property(serit, "modulate:a", 0.0, GIDIS_SURESI)
	tween.chain().tween_callback(serit.queue_free)


## İki ucu saydamlaşan yatay bant.
static func _bant(renk: Color, opaklik: float, ust: float, yukseklik: float) -> TextureRect:
	var gecis: Gradient = Gradient.new()
	gecis.offsets = PackedFloat32Array([0.0, 0.28, 0.72, 1.0])
	gecis.colors = PackedColorArray([Color(renk, 0.0), Color(renk, opaklik), Color(renk, opaklik), Color(renk, 0.0)])
	var doku: GradientTexture2D = GradientTexture2D.new()
	doku.gradient = gecis
	doku.width = 512
	doku.height = 4
	var bant: TextureRect = TextureRect.new()
	bant.texture = doku
	bant.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bant.stretch_mode = TextureRect.STRETCH_SCALE
	bant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bant.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bant.offset_top = ust
	bant.offset_bottom = ust + yukseklik
	return bant
