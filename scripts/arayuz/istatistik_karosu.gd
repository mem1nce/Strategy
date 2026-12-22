class_name IstatistikKarosu
extends PanelContainer
## Ortak "istatistik karosu" (STIL.md): solda soluk simge, sağında üstte küçük etiket, altta yarı
## kalın değer. Alt sayfada ve özetlerde yan yana dizilir; değer uzunsa karo genişler, yer kalmayınca
## alt satıra geçer.

const EN_DAR: float = 172.0
## Uzun değerde karonun genişleyebileceği sınır; ötesi "…" ile kesilir.
const EN_GENIS: float = 420.0
const SIMGE_BOYUTU: float = 32.0

var etiket: Label = null
var deger: Label = null
var _en_dar: float = EN_DAR


func _init(simge: String, etiket_metni: String, en_dar: float = EN_DAR,
		simge_rengi: Color = ArayuzTemasi.IKINCIL_YAZI) -> void:
	_en_dar = en_dar
	add_theme_stylebox_override("panel", _kutu())
	custom_minimum_size.x = en_dar
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	add_child(sira)
	sira.add_child(Simgeler.dugum(simge, SIMGE_BOYUTU, simge_rengi))
	var yazilar: VBoxContainer = Bilesenler.yigin(-2)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_child(yazilar)
	etiket = Label.new()
	etiket.text = etiket_metni
	etiket.theme_type_variation = ArayuzTemasi.MINIK_YAZI_TURU
	etiket.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI)
	yazilar.add_child(etiket)
	deger = Bilesenler.deger_yazisi()
	deger.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(deger)


func deger_ayarla(metin: String, renk: Color = ArayuzTemasi.YAZI) -> void:
	deger.text = metin
	deger.add_theme_color_override("font_color", renk)
	var yazi: float = deger.get_theme_font("font").get_string_size(tr(metin), HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			deger.get_theme_font_size("font_size")).x
	custom_minimum_size.x = clampf(yazi + SIMGE_BOYUTU + ArayuzTemasi.BOSLUK_1 * 1.5 + ArayuzTemasi.BOSLUK_2 * 2.0 + 2.0,
			_en_dar, maxf(_en_dar, EN_GENIS))


static func _kutu() -> StyleBoxFlat:
	var kutu: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE, 10)
	kutu.content_margin_left = ArayuzTemasi.BOSLUK_2
	kutu.content_margin_right = ArayuzTemasi.BOSLUK_2
	return kutu
