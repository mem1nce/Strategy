class_name Anahtar
extends BaseButton
## Açık / kapalı anahtarı (STIL.md): yuvarlak yuvada kayan düğme. Açıkken yuva vurgu rengindedir.
## Dokunma alanı 96 × 96'dır; `toggled` sinyali her değişimde yayılır.

const YUVA_BOYUTU: Vector2 = Vector2(84.0, 48.0)
const DUGME_YARICAPI: float = 18.0
const SURE: float = 0.14
const KAPALI_RENK: Color = Color("#3A485F")

## 0: kapalı, 1: açık (aradaki değerler kayma sırasında).
var _oran: float = 0.0
var _tween: Tween = null


func _init(acik: bool = false) -> void:
	toggle_mode = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2.ONE * ArayuzTemasi.DOKUNMA
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	set_pressed_no_signal(acik)
	_oran = 1.0 if acik else 0.0
	toggled.connect(_degisti)


## Sinyal yaymadan ve kaymadan ayarlar.
func ayarla(acik: bool) -> void:
	set_pressed_no_signal(acik)
	_oran = 1.0 if acik else 0.0
	queue_redraw()


func _degisti(acik: bool) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var hedef: float = 1.0 if acik else 0.0
	if Ayarlar.animasyonlar_azaltilmis or not is_inside_tree():
		_orani_yaz(hedef)
		return
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_method(_orani_yaz, _oran, hedef, SURE)


func _orani_yaz(oran: float) -> void:
	_oran = oran
	queue_redraw()


func _draw() -> void:
	var yuva: Rect2 = Rect2((size - YUVA_BOYUTU) * 0.5, YUVA_BOYUTU)
	var opaklik: float = 0.4 if disabled else 1.0
	draw_style_box(ArayuzTemasi.kutu(Color(KAPALI_RENK.lerp(ArayuzTemasi.VURGU, _oran), opaklik), ArayuzTemasi.KOSE_HAP, 0), yuva)
	var pay: float = YUVA_BOYUTU.y * 0.5
	var merkez: Vector2 = Vector2(lerpf(yuva.position.x + pay, yuva.end.x - pay, _oran), yuva.get_center().y)
	draw_circle(merkez + Vector2(0.0, 2.0), DUGME_YARICAPI + 1.0, Color(0.0, 0.0, 0.0, 0.25 * opaklik), true, -1.0, true)
	draw_circle(merkez, DUGME_YARICAPI, Color(ArayuzTemasi.IKINCIL_YAZI.lerp(Color.WHITE, 0.4 + 0.6 * _oran), opaklik), true, -1.0, true)
