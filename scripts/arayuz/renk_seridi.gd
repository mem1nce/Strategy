class_name RenkSeridi
extends Control
## Yan yana renk örnekleri: köşeleri yuvarlak tek şerit (harita teması önizlemesi).

const KOSE: int = 6

var _renkler: Array[Color] = []


func _init(renkler: Array[Color], yukseklik: float = 20.0) -> void:
	_renkler = renkler
	custom_minimum_size.y = yukseklik
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var en: float = size.x / maxi(1, _renkler.size())
	for i: int in _renkler.size():
		var kutu: StyleBoxFlat = ArayuzTemasi.kutu(_renkler[i], 0, 0)
		if i == 0:
			kutu.corner_radius_top_left = KOSE
			kutu.corner_radius_bottom_left = KOSE
		if i == _renkler.size() - 1:
			kutu.corner_radius_top_right = KOSE
			kutu.corner_radius_bottom_right = KOSE
		draw_style_box(kutu, Rect2(i * en, 0.0, en, size.y))
