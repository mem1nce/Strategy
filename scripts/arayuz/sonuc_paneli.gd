class_name SonucPaneli
extends PanelContainer
## Ekranın ortasında zafer ya da kaybetme bildirimi gösterir (bkz. Arayuz.zaferi_goster,
## kaybi_goster) ve oyun özetini (OzetGorunumu). Oyunu kilitlemez; "Kapat" ile gizlenir, oyun arka planda sürer.

## "Kapat" düğmesine basıldığında yayılır.
signal kapat_basildi

const DUGME_BOYUTU: Vector2 = Vector2(220.0, 112.0)
const METIN_GENISLIGI: float = 1000.0

var _baslik: Label = null
var _metin: Label = null
var _ozet: OzetGorunumu = null


func _ready() -> void:
	var dikey: VBoxContainer = VBoxContainer.new()
	dikey.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_3)
	dikey.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(dikey)

	_baslik = Bilesenler.baslik("", ArayuzTemasi.YAZI_DEV)
	_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dikey.add_child(_baslik)

	_metin = Bilesenler.ikincil_yazi()
	_metin.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_GOVDE)
	_metin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_metin.custom_minimum_size = Vector2(METIN_GENISLIGI, 0.0)
	dikey.add_child(_metin)

	_ozet = OzetGorunumu.new()
	dikey.add_child(_ozet)

	var kapat: Button = Bilesenler.birincil_dugme("Kapat", "", DUGME_BOYUTU)
	kapat.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kapat.pressed.connect(func() -> void:
		Gecis.kapat(self)
		kapat_basildi.emit())
	dikey.add_child(kapat)

	hide()


func goster(baslik: String, metin: String, baslik_rengi: Color, ozet: Dictionary) -> void:
	_ozet.goster(ozet)
	_baslik.text = baslik
	_baslik.add_theme_color_override("font_color", baslik_rengi)
	_metin.text = metin
	show()
