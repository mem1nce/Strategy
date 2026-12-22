class_name HaberDugmesi
extends HBoxContainer
## Haritanın sol kenarındaki "Haberler" düğmesi (TASARIM.md 12a): köşesinde okunmamış haber
## sayısı, sağında yeni haberi birkaç saniye gösteren tek satırlık şerit. Şerit dokunuşu yutmaz.

signal basildi

const DUGME_BOYUTU: Vector2 = Vector2(92.0, 96.0)
## Şerit bundan uzun olmaz; uzun haber "…" ile kesilir (tamamı listede).
const AZAMI_SERIT: float = 640.0
const SERIT_SURESI: float = 5.0
## Hızlı oyunda haberler üst üste gelince şerit en az bu kadar kalır; aradakiler yalnızca listededir.
const ASGARI_SURE: float = 2.0
const AZAMI_SAYI: int = 99

var _rozet: PanelContainer = null
var _serit: PanelContainer = null
var _serit_simgesi: TextureRect = null
var _serit_yazisi: Label = null
var _okunmamis: int = 0
var _serit_suresi: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_1 + 4)
	var cerceve: PanelContainer = PanelContainer.new()
	cerceve.add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(6))
	add_child(cerceve)
	var dugme: Button = Bilesenler.ikincil_dugme("", "haber", DUGME_BOYUTU)
	dugme.theme_type_variation = ArayuzTemasi.SEKME
	dugme.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dugme.pressed.connect(func() -> void: basildi.emit())
	cerceve.add_child(dugme)
	_rozet = Bilesenler.rozet("", ArayuzTemasi.TEHLIKE, true)
	_rozet.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_rozet.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_rozet.hide()
	dugme.add_child(_rozet)

	_serit = PanelContainer.new()
	_serit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_serit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var kutu: StyleBoxFlat = ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_1 + 4, ArayuzTemasi.KOSE_HAP)
	kutu.content_margin_left = ArayuzTemasi.BOSLUK_2
	kutu.content_margin_right = ArayuzTemasi.BOSLUK_3
	_serit.add_theme_stylebox_override("panel", kutu)
	_serit.hide()
	add_child(_serit)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_serit.add_child(sira)
	_serit_simgesi = Simgeler.dugum("haber", 30.0, ArayuzTemasi.VURGU)
	sira.add_child(_serit_simgesi)
	_serit_yazisi = Label.new()
	ArayuzTemasi.yazi_ayarla(_serit_yazisi, ArayuzTemasi.YAZI_KUCUK)
	_serit_yazisi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sira.add_child(_serit_yazisi)
	set_process(false)


## Okunmamış sayısını artırır; `seritte` ise haberi şeritte de gösterir.
func haber_geldi(metin: String, simge: String, renk: Color, seritte: bool) -> void:
	_okunmamis += 1
	_rozeti_yenile()
	if not seritte or (_serit.visible and _serit_suresi > SERIT_SURESI - ASGARI_SURE):
		return
	_serit_yazisi.text = metin
	var genislik: float = _serit_yazisi.get_theme_font("font").get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			_serit_yazisi.get_theme_font_size("font_size")).x
	_serit_yazisi.custom_minimum_size.x = minf(genislik + 2.0, AZAMI_SERIT)
	_serit_simgesi.texture = Simgeler.doku(simge)
	_serit_simgesi.modulate = renk
	_serit_suresi = SERIT_SURESI
	Gecis.ac_gizliyse(_serit, Gecis.Hareket.SOLDAN)
	set_process(true)


func okundu() -> void:
	_okunmamis = 0
	_rozeti_yenile()
	seridi_gizle()


func seridi_gizle() -> void:
	_serit.hide()
	set_process(false)


func _process(delta: float) -> void:
	_serit_suresi -= delta
	if _serit_suresi <= 0.0:
		Gecis.kapat(_serit)
		set_process(false)


func _rozeti_yenile() -> void:
	_rozet.visible = _okunmamis > 0
	(_rozet.get_child(0) as Label).text = str(_okunmamis) if _okunmamis <= AZAMI_SAYI else "%d+" % AZAMI_SAYI
