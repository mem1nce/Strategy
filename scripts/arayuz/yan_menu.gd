class_name YanMenu
extends SekmeGrubu
## Menü sayfasının solundaki bölüm listesi (Ayarlar, Nasıl oynanır): alt alta simgeli satırlar, biri
## seçili. Seçim değişince `secildi(sira)` yayılır.

const SATIR_BOYUTU: Vector2 = Vector2(330.0, 80.0)


func _init() -> void:
	super(true)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN


func satir_ekle(metin: String, simge: String) -> Button:
	var satir: Button = ekle(metin, simge, SATIR_BOYUTU)
	satir.alignment = HORIZONTAL_ALIGNMENT_LEFT
	satir.add_theme_constant_override("icon_max_width", 34)
	satir.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	return satir
