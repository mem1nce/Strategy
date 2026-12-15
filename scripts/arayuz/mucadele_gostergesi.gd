class_name MucadeleGostergesi
extends PanelContainer
## Mücadelede üst çubuğun altında duran hedef göstergesi (TASARIM.md 5c): şu anki yıldızlar,
## ölçü ve sıradaki yıldızın eşiği, kalan gün. Dokunulmaz; dokunuş haritaya geçer.

const YILDIZ_BOYUTU: float = 30.0

var _yildizlar: HBoxContainer = null
var _hedef: Label = null
var _kalan: Label = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kutu: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.YUZEY, ArayuzTemasi.KOSE_HAP, ArayuzTemasi.BOSLUK_1)
	kutu.content_margin_left = ArayuzTemasi.BOSLUK_3
	kutu.content_margin_right = ArayuzTemasi.BOSLUK_3
	kutu.border_color = ArayuzTemasi.KENAR
	kutu.set_border_width_all(1)
	add_theme_stylebox_override("panel", kutu)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sira)
	_yildizlar = HBoxContainer.new()
	_yildizlar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sira.add_child(_yildizlar)
	_hedef = Label.new()
	sira.add_child(_hedef)
	var tarih: TextureRect = Simgeler.dugum("tarih", YILDIZ_BOYUTU)
	tarih.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tarih.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(tarih)
	_kalan = Bilesenler.ikincil_yazi()
	sira.add_child(_kalan)
	hide()


## `ozet`: Mucadele.ozet(); boşsa (mücadele değil) gizlenir.
func goster(ozet: Dictionary) -> void:
	if ozet.is_empty():
		hide()
		return
	for cocuk: Node in _yildizlar.get_children():
		cocuk.queue_free()
	var yildizlar: HBoxContainer = MucadelePaneli.yildiz_sirasi(int(ozet["yildiz"]), YILDIZ_BOYUTU)
	yildizlar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_yildizlar.add_child(yildizlar)
	for yildiz: Node in yildizlar.get_children():
		(yildiz as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hedef.text = hedef_metni(ozet)
	var savasa: int = int(ozet.get("savasa_kalan_gun", 0))
	if savasa > 0:
		_hedef.text = Dil.m("Savaşa %d gün") % savasa
	_hedef.add_theme_color_override("font_color", ArayuzTemasi.TEHLIKE if savasa > 0 else ArayuzTemasi.YAZI)
	_kalan.text = Dil.m("Bitti") if bool(ozet["bitti"]) else Dil.m("%d gün") % int(ozet["kalan_gun"])
	show()


## "14 / 18 bölge" (sıradaki yıldızın eşiği) ya da "Kayıp: 1 bölge (en çok 1)" (şu anki yıldızları
## korumak için en çok kaç bölge kaybedilebileceği).
static func hedef_metni(ozet: Dictionary) -> String:
	if Mucadele.cok_iyi_mi(str(ozet["olcu"])):
		return Dil.m("%d / %d bölge") % [int(ozet["deger"]), int(ozet["esik"])]
	return Dil.m("Kayıp: %d bölge (en çok %d)") % [int(ozet["deger"]), int(ozet["esik"])]
