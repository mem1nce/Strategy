class_name OnayPenceresi
extends CanvasLayer
## Onay penceresi (STIL.md): arkası karartılmış ortada başlık, soru, "Vazgeç" ve onay düğmesi. Kendi
## katmanında çizilir; bu yüzden herhangi bir panelin içinde kurulabilir ve hep en üstte görünür.
## Pencerenin dışına dokunmak ya da telefonun geri tuşu vazgeçmektir.

signal onaylandi
signal vazgecildi

const KATMAN: int = 60
const GENISLIK: float = 760.0
const DUGME: Vector2 = Vector2(0.0, 100.0)

## Şu an açık olan pencere (yoksa null; bkz. aciktakini_kapat).
static var _acik: OnayPenceresi = null

var _perde: ColorRect = null
var _kart: PanelContainer = null
var _soru: Label = null


## `tehlikeli` ise onay düğmesi kırmızıdır (savaş ilanı, silme).
func _init(baslik: String, onay_metni: String = "Evet", tehlikeli: bool = false) -> void:
	layer = KATMAN
	visible = false
	var kok: Control = Control.new()
	kok.theme = ArayuzTemasi.olustur()
	kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kok)
	_perde = ColorRect.new()
	_perde.color = ArayuzTemasi.PERDE_RENGI
	_perde.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_perde.gui_input.connect(func(olay: InputEvent) -> void:
		var dokunus: InputEventMouseButton = olay as InputEventMouseButton
		if dokunus != null and dokunus.pressed and dokunus.button_index == MOUSE_BUTTON_LEFT:
			vazgec())
	kok.add_child(_perde)
	var orta: CenterContainer = CenterContainer.new()
	orta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(orta)
	_kart = PanelContainer.new()
	var kutu: StyleBoxFlat = ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_4)
	kutu.bg_color.a = 1.0
	_kart.add_theme_stylebox_override("panel", kutu)
	_kart.custom_minimum_size.x = GENISLIK
	orta.add_child(_kart)
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_kart.add_child(dikey)
	dikey.add_child(Bilesenler.baslik(baslik))
	_soru = Bilesenler.aciklama("", ArayuzTemasi.YAZI_GOVDE)
	dikey.add_child(_soru)
	var ara: Control = Control.new()
	ara.custom_minimum_size.y = ArayuzTemasi.BOSLUK_1
	dikey.add_child(ara)
	var dugmeler: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	dikey.add_child(dugmeler)
	var vazgec_dugmesi: Button = Bilesenler.ikincil_dugme("Vazgeç", "", DUGME)
	vazgec_dugmesi.pressed.connect(vazgec)
	var onay: Button = Bilesenler.birincil_dugme(onay_metni, "", DUGME)
	if tehlikeli:
		onay.theme_type_variation = ArayuzTemasi.TEHLIKE_ANA_DUGME
	onay.pressed.connect(func() -> void:
		_kapat()
		onaylandi.emit())
	for dugme: Button in [vazgec_dugmesi, onay]:
		dugme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dugmeler.add_child(dugme)


## Soruyu gösterir.
func sor(soru: String) -> void:
	_soru.text = soru
	_acik = self
	visible = true
	Gecis.ac(_perde, Gecis.Hareket.YOK)
	Gecis.ac(_kart, Gecis.Hareket.BUYUME)


func vazgec() -> void:
	if visible:
		_kapat()
		vazgecildi.emit()


func _kapat() -> void:
	visible = false
	if _acik == self:
		_acik = null


## Açık bir onay penceresi varsa vazgeçer ve true döner (Android geri tuşu).
static func aciktakini_kapat() -> bool:
	if not is_instance_valid(_acik) or not _acik.visible:
		return false
	_acik.vazgec()
	return true
