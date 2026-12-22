class_name AltCubuk
extends CanvasLayer
## Haritanın altında, güvenli alanın içinde ortalanmış kart (STIL.md): harita düzenleme (DuzenleyiciCubugu)
## ve oyun tekrarı (TekrarCubugu) denetimleri. İçerik `icerik`e eklenir; `mesaj_goster` kartın üstünde
## birkaç saniye görünen kısa bir yazı çıkarır.

const KENAR_BOSLUGU: int = 24
const MESAJ_SURESI: float = 4.0

var kart: PanelContainer = null
var icerik: VBoxContainer = null
var _kenar: MarginContainer = null
var _mesaj: PanelContainer = null
var _mesaj_yazisi: Label = null
var _mesaj_zamanlayici: Timer = null


func _init(genislik: float) -> void:
	layer = 5
	_kenar = MarginContainer.new()
	_kenar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kenar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.theme = ArayuzTemasi.olustur()
	add_child(_kenar)
	var alt: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	alt.alignment = BoxContainer.ALIGNMENT_END
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.add_child(alt)
	_mesaj = PanelContainer.new()
	_mesaj.add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_2, ArayuzTemasi.KOSE))
	_mesaj.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_mesaj.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mesaj_yazisi = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_KUCUK, ArayuzTemasi.VURGU)
	_mesaj.add_child(_mesaj_yazisi)
	_mesaj.hide()
	alt.add_child(_mesaj)
	kart = PanelContainer.new()
	kart.add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_2 + 4))
	kart.custom_minimum_size.x = genislik
	kart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	alt.add_child(kart)
	icerik = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	kart.add_child(icerik)
	_mesaj_zamanlayici = Timer.new()
	_mesaj_zamanlayici.one_shot = true
	_mesaj_zamanlayici.timeout.connect(func() -> void: Gecis.kapat(_mesaj))
	add_child(_mesaj_zamanlayici)
	hide()


func _ready() -> void:
	get_viewport().size_changed.connect(_guvenli_alani_uygula)
	_guvenli_alani_uygula()


## Kartın üstünde birkaç saniye görünen kısa yazı.
func mesaj_goster(metin: String) -> void:
	_mesaj_yazisi.text = metin
	Gecis.ac_gizliyse(_mesaj, Gecis.Hareket.ALTTAN)
	_mesaj_zamanlayici.start(MESAJ_SURESI)


func mesaji_gizle() -> void:
	_mesaj_zamanlayici.stop()
	_mesaj.hide()


func _guvenli_alani_uygula() -> void:
	var bosluk: Vector4 = GuvenliAlan.bosluklar(get_viewport())
	_kenar.add_theme_constant_override("margin_left", KENAR_BOSLUGU + ceili(bosluk.x))
	_kenar.add_theme_constant_override("margin_top", KENAR_BOSLUGU + ceili(bosluk.y))
	_kenar.add_theme_constant_override("margin_right", KENAR_BOSLUGU + ceili(bosluk.z))
	_kenar.add_theme_constant_override("margin_bottom", KENAR_BOSLUGU + ceili(bosluk.w))
