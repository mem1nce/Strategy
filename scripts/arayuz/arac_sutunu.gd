class_name AracSutunu
extends PanelContainer
## Sağ kenardaki araç sütunu (STIL.md): Görevler, Sıralama, Teknoloji, Ticaret panellerini açar;
## ayraçla ayrılan en alttaki "Ordu YZ" orduyu yapay zekâya bırakır. Telefonu iki elle tutarken sağ
## başparmağın eriştiği yerdedir. Ülke seçilene kadar gizlidir.

## "Ordu YZ" açılıp kapandığında yayılır.
signal yz_yonetimi_degisti(acik: bool)
signal siralama_degisti(acik: bool)
signal gorevler_degisti(acik: bool)
signal teknoloji_degisti(acik: bool)
signal ticaret_degisti(acik: bool)

var _yz_yonetimi: Button = null
var _siralama: Button = null
var _gorevler: Button = null
var _teknoloji: Button = null
var _ticaret: Button = null


func _init() -> void:
	add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(6))
	var sutun: VBoxContainer = Bilesenler.yigin(2)
	add_child(sutun)
	_gorevler = _ekle(sutun, "Görevler", "gorev", gorevler_degisti)
	_siralama = _ekle(sutun, "Sıralama", "siralama", siralama_degisti)
	_teknoloji = _ekle(sutun, "Teknoloji", "teknoloji", teknoloji_degisti)
	_ticaret = _ekle(sutun, "Ticaret", "ticaret", ticaret_degisti)
	var ayrac: HSeparator = HSeparator.new()
	ayrac.add_theme_constant_override("separation", 6)
	sutun.add_child(ayrac)
	_yz_yonetimi = _ekle(sutun, "Ordu YZ", "ordu", yz_yonetimi_degisti)
	hide()


func _ekle(sutun: Container, metin: String, simge: String, sinyal: Signal) -> Button:
	var dugme: Button = Bilesenler.arac_dugmesi(metin, simge)
	dugme.pressed.connect(func() -> void: sinyal.emit(dugme.button_pressed))
	sutun.add_child(dugme)
	return dugme


## Panel düğmelerini sinyal yaymadan söndürür (panel başka yoldan kapandığında).
func panel_dugmelerini_kapat() -> void:
	for dugme: Button in [_gorevler, _siralama, _teknoloji, _ticaret]:
		dugme.set_pressed_no_signal(false)


## "Ordu YZ" düğmesinin durumunu, sinyal yaymadan ayarlar (kayıttan yüklerken kullanılır).
func yz_yonetimini_goster(acik: bool) -> void:
	_yz_yonetimi.set_pressed_no_signal(acik)
