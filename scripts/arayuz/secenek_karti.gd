class_name SecenekKarti
extends Button
## Seçim kartı (STIL.md): bir ızgarada yan yana duran, biri seçili olabilen düğmeler (ör. senaryo,
## harita, tema). Kilitliyse sağında kilit durur; kilitli karta da basılabilir (ne ile açılacağı yazar).

const KILIT_BOYUTU: float = 28.0

var _kilit: TextureRect = null


## `grup` verilirse aynı gruptaki kartlardan yalnızca biri seçili kalır.
func _init(metin: String, boyut: Vector2, grup: ButtonGroup = null) -> void:
	text = metin
	custom_minimum_size = boyut
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_NONE
	toggle_mode = true
	button_group = grup
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	theme_type_variation = ArayuzTemasi.SECENEK
	ArayuzTemasi.yazi_ayarla(self, ArayuzTemasi.YAZI_KUCUK)
	_kilit = Simgeler.dugum("kilit", KILIT_BOYUTU, ArayuzTemasi.SOLUK_YAZI)
	_kilit.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_kilit.offset_left = -KILIT_BOYUTU - 20.0
	_kilit.offset_right = -20.0
	_kilit.offset_top = -KILIT_BOYUTU * 0.5
	_kilit.offset_bottom = KILIT_BOYUTU * 0.5
	_kilit.hide()
	add_child(_kilit)


func kilitle(kilitli: bool) -> void:
	_kilit.visible = kilitli
	theme_type_variation = ArayuzTemasi.SECENEK_KILITLI if kilitli else ArayuzTemasi.SECENEK


## Izgarada 96 pikselden alçak kartların dokunma alanı aradaki boşluğu da kapsar.
func _has_point(nokta: Vector2) -> bool:
	var pay: float = maxf(0.0, (ArayuzTemasi.DOKUNMA - size.y) * 0.5)
	return Rect2(0.0, -pay, size.x, size.y + pay * 2.0).has_point(nokta)
