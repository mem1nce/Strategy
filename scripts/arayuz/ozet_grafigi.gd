class_name OzetGrafigi
extends Control
## Oyun özetindeki çizgi grafik (STIL.md): tek seri, sıfırdan başlayan dikey eksen, en yüksek
## değerin ince çizgisi, altta ilk ve son günün tarihi, çizginin sonunda son değer.

const CIZGI_KALINLIGI: float = 3.0
const ALAN_OPAKLIGI: float = 0.18
const NOKTA_YARICAPI: float = 6.0
const YAZI_PAYI: float = 34.0

var _degerler: PackedFloat32Array = PackedFloat32Array()
var _saatler: PackedInt32Array = PackedInt32Array()
var _ilk_tarih: String = ""
var _son_tarih: String = ""


func ayarla(degerler: PackedFloat32Array, saatler: PackedInt32Array, ilk_tarih: String, son_tarih: String) -> void:
	_degerler = degerler
	_saatler = saatler
	_ilk_tarih = ilk_tarih
	_son_tarih = son_tarih
	queue_redraw()


func _draw() -> void:
	draw_style_box(ArayuzTemasi.kutu(ArayuzTemasi.ZEMIN, ArayuzTemasi.KOSE, 0), Rect2(Vector2.ZERO, size))
	if _degerler.size() < 2:
		_yaz("Grafik birkaç gün sonra dolar.", size * 0.5, HORIZONTAL_ALIGNMENT_CENTER, ArayuzTemasi.SOLUK_YAZI)
		return
	var ic: Rect2 = Rect2(ArayuzTemasi.BOSLUK_2, YAZI_PAYI, size.x - 2.0 * ArayuzTemasi.BOSLUK_2,
			size.y - 2.0 * YAZI_PAYI - 4.0)
	var en_cok: float = 0.001
	for deger: float in _degerler:
		en_cok = maxf(en_cok, deger)
	draw_line(ic.position, Vector2(ic.end.x, ic.position.y), ArayuzTemasi.KENAR, 1.0)
	draw_line(Vector2(ic.position.x, ic.end.y), ic.end, ArayuzTemasi.KENAR, 2.0)
	_yaz(Bicim.kisa(en_cok), Vector2(ic.position.x, ic.position.y - 8.0), HORIZONTAL_ALIGNMENT_LEFT, ArayuzTemasi.IKINCIL_YAZI)
	var alt: float = size.y - 10.0
	_yaz(_ilk_tarih, Vector2(ic.position.x, alt), HORIZONTAL_ALIGNMENT_LEFT, ArayuzTemasi.IKINCIL_YAZI)
	_yaz(_son_tarih, Vector2(ic.end.x, alt), HORIZONTAL_ALIGNMENT_RIGHT, ArayuzTemasi.IKINCIL_YAZI)

	var sure: float = maxf(1.0, float(_saatler[-1] - _saatler[0]))
	var noktalar: PackedVector2Array = PackedVector2Array()
	for i: int in _degerler.size():
		noktalar.append(Vector2(ic.position.x + ic.size.x * float(_saatler[i] - _saatler[0]) / sure,
				ic.end.y - ic.size.y * _degerler[i] / en_cok))
	for i: int in noktalar.size() - 1:
		var a: Vector2 = noktalar[i]
		var b: Vector2 = noktalar[i + 1]
		# Aynı anda alınan ya da sıfırdaki iki nokta alan oluşturmaz (üçgenlenemez).
		if b.x - a.x > 0.5 and maxf(ic.end.y - a.y, ic.end.y - b.y) > 0.5:
			var alan: PackedVector2Array = PackedVector2Array([a, b])
			if ic.end.y - b.y > 0.5:
				alan.append(Vector2(b.x, ic.end.y))
			if ic.end.y - a.y > 0.5:
				alan.append(Vector2(a.x, ic.end.y))
			draw_colored_polygon(alan, Color(ArayuzTemasi.VURGU, ALAN_OPAKLIGI))
		draw_line(a, b, ArayuzTemasi.VURGU, CIZGI_KALINLIGI, true)
	draw_circle(noktalar[-1], NOKTA_YARICAPI, ArayuzTemasi.VURGU)
	_yaz(Bicim.kisa(_degerler[-1]), Vector2(ic.end.x, ic.position.y - 8.0), HORIZONTAL_ALIGNMENT_RIGHT, ArayuzTemasi.VURGU)


func _yaz(metin: String, konum: Vector2, hiza: HorizontalAlignment, renk: Color) -> void:
	var font: Font = ArayuzTemasi.arayuz_fontu(600)
	var genislik: float = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0, ArayuzTemasi.yazi(ArayuzTemasi.YAZI_MINIK)).x
	var kayma: float = 0.0
	if hiza == HORIZONTAL_ALIGNMENT_RIGHT:
		kayma = -genislik
	elif hiza == HORIZONTAL_ALIGNMENT_CENTER:
		kayma = -genislik * 0.5
	draw_string(font, konum + Vector2(kayma, 0.0), metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0, ArayuzTemasi.yazi(ArayuzTemasi.YAZI_MINIK), renk)
