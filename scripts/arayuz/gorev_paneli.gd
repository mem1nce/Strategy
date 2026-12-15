class_name GorevPaneli
extends PanelContainer
## Görevler paneli (TASARIM.md 8g, STIL.md): her görev bir kart: ad, açıklama, ilerleme çubuğu
## ("7 / 12") ve ödül; altta bu oyunda tamamlanan görev sayısı. Yalnızca gösterir; veriyi
## main.gd hazırlar (bkz. main.gd, _gorev_ozeti).

signal kapat_basildi

const GENISLIK: float = 860.0

var _panel: BaslikliPanel = null
var _kartlar: VBoxContainer = null
var _tamamlanan: Label = null


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_panel = BaslikliPanel.new("Görevler")
	_panel.isaret_ayarla(Simgeler.dugum("gorev", 40.0, ArayuzTemasi.VURGU))
	add_child(_panel)
	var kapat: Button = Bilesenler.ikincil_dugme("", "kapat", Vector2(96.0, 96.0))
	kapat.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kapat.pressed.connect(func() -> void: kapat_basildi.emit())
	_panel.sag_alan.add_child(kapat)
	_panel.govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_panel.govde.add_child(_kartlar)
	_tamamlanan = Bilesenler.ikincil_yazi()
	_panel.govde.add_child(_tamamlanan)
	hide()


## `ozet`: {"gorevler": [{"ad", "aciklama", "simdi": String, "hedef": String, "oran": float,
## "odul": String}], "tamamlanan": int}.
func goster(ozet: Dictionary) -> void:
	for cocuk: Node in _kartlar.get_children():
		cocuk.queue_free()
	var gorevler: Array = ozet.get("gorevler", [])
	if gorevler.is_empty():
		_kartlar.add_child(Bilesenler.ikincil_yazi("Şu an görev yok."))
	for g: Dictionary in gorevler:
		_kartlar.add_child(_kart(g))
	_tamamlanan.text = Dil.m("Bu oyunda tamamlanan görev: %d") % int(ozet.get("tamamlanan", 0))
	show()


func _kart(g: Dictionary) -> PanelContainer:
	var kart: PanelContainer = Bilesenler.kart()
	var ic: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	kart.add_child(ic)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	ic.add_child(ust)
	ust.add_child(Simgeler.dugum("gorev", 30.0, ArayuzTemasi.VURGU))
	var ad: Label = Bilesenler.baslik(str(g["ad"]), ArayuzTemasi.YAZI_GOVDE)
	ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(ad)
	var ilerleme: Label = Label.new()
	ilerleme.text = Dil.m("%s / %s") % [g["simdi"], g["hedef"]]
	ilerleme.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	ust.add_child(ilerleme)
	ic.add_child(Bilesenler.ikincil_yazi(str(g["aciklama"])))
	var cubuk: ProgressBar = Bilesenler.ilerleme_cubugu(ArayuzTemasi.BASARI, 12.0)
	cubuk.value = clampf(float(g["oran"]), 0.0, 1.0)
	ic.add_child(cubuk)
	var odul: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	ic.add_child(odul)
	odul.add_child(Simgeler.dugum("basarim", 24.0, ArayuzTemasi.VURGU))
	odul.add_child(Bilesenler.ikincil_yazi(Dil.m("Ödül: %s") % g["odul"]))
	return kart
