class_name KisaIleti
extends PanelContainer
## Üstte birkaç saniye görünüp kaybolan kısa ileti (STIL.md): oyuncunun kendi eylemine yanıt
## ("Hazine yetmiyor", "Tümen sıraya alındı"). Bütün panellerin üstündedir ve dokunuşu yutmaz; dünyada
## olup bitenler için kart (BildirimKutusu) kullanılır.

const AZAMI_GENISLIK: float = 900.0
const ASGARI_SURE: float = 2.4
const AZAMI_SURE: float = 6.0
const HARF_SURESI: float = 0.05

var _simge: TextureRect = null
var _yazi: Label = null
var _kalan: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kutu: StyleBoxFlat = ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_2, ArayuzTemasi.KOSE_HAP)
	kutu.bg_color = Color(ArayuzTemasi.YUKSEK_YUZEY, 0.98)
	kutu.content_margin_left = ArayuzTemasi.BOSLUK_3
	kutu.content_margin_right = ArayuzTemasi.BOSLUK_4
	add_theme_stylebox_override("panel", kutu)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sira)
	_simge = Simgeler.dugum("bilgi", 36.0, ArayuzTemasi.BILGI)
	sira.add_child(_simge)
	_yazi = Label.new()
	_yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ArayuzTemasi.yazi_ayarla(_yazi, ArayuzTemasi.YAZI_KUCUK)
	_yazi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(500))
	sira.add_child(_yazi)
	hide()
	set_process(false)


func goster(metin: String, simge: String = "bilgi", renk: Color = ArayuzTemasi.BILGI) -> void:
	_yazi.text = metin
	_simge.texture = Simgeler.doku(simge)
	_simge.modulate = renk
	# Uzun ileti ekranı boydan boya kaplamasın: iki satıra bölünür.
	var genislik: float = _yazi.get_theme_font("font").get_string_size(tr(metin), HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			_yazi.get_theme_font_size("font_size")).x
	var uzun: bool = genislik > AZAMI_GENISLIK
	_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if uzun else TextServer.AUTOWRAP_OFF
	_yazi.custom_minimum_size.x = AZAMI_GENISLIK if uzun else 0.0
	reset_size()
	_kalan = clampf(metin.length() * HARF_SURESI + 1.0, ASGARI_SURE, AZAMI_SURE)
	Gecis.ac(self, Gecis.Hareket.USTTEN)
	set_process(true)


func _process(delta: float) -> void:
	_kalan -= delta
	if _kalan <= 0.0:
		set_process(false)
		Gecis.kapat(self)
