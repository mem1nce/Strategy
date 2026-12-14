class_name HaberPaneli
extends PanelContainer
## Dünya haberleri paneli (TASARIM.md 12a, STIL.md): "Tümü" ve "Çevrem" sekmeleri, altında
## yeniden eskiye haber satırları. Satıra dokununca `habere_dokunuldu` yayılır. Yalnızca gösterir;
## listeyi main.gd hazırlar (bkz. main.gd, _haber_ozeti).

signal kapat_basildi
signal habere_dokunuldu(bolge_id: String)

const GENISLIK: float = 940.0
const LISTE_YUKSEKLIGI: float = 600.0
const SATIR_YUKSEKLIGI: float = 100.0
const TARIH_GENISLIGI: float = 190.0
const SEKMELER: Array[String] = ["Tümü", "Çevrem"]
## Haber türü -> simge ve renk.
const TUR_GORUNUMU: Dictionary[String, Array] = {
	Haberler.SAVAS: ["savas", ArayuzTemasi.TEHLIKE],
	Haberler.BARIS: ["baris", ArayuzTemasi.BASARI],
	Haberler.TESLIM: ["siyasi", ArayuzTemasi.VURGU],
	Haberler.BASKENT: ["baskent", ArayuzTemasi.VURGU],
	Haberler.IFLAS: ["para", ArayuzTemasi.TEHLIKE],
	Haberler.ITTIFAK: ["ittifak", ArayuzTemasi.BASARI],
	Haberler.ISYAN: ["bildirim", ArayuzTemasi.TEHLIKE],
	Haberler.OLAY: ["ticaret", ArayuzTemasi.VURGU],
}

var _liste: VBoxContainer = null
var _kaydirici: ScrollContainer = null
var _haberler: Array = []
var _sekme: int = 0


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var panel: BaslikliPanel = BaslikliPanel.new("Haberler")
	panel.isaret_ayarla(Simgeler.dugum("haber", 40.0, ArayuzTemasi.VURGU))
	add_child(panel)
	var sekmeler: SekmeGrubu = SekmeGrubu.new()
	for ad: String in SEKMELER:
		sekmeler.ekle(ad, "", Vector2(150.0, 96.0))
	sekmeler.secildi.connect(func(sira: int) -> void:
		_sekme = sira
		_listeyi_kur())
	panel.sag_alan.add_child(sekmeler)
	var kapat: Button = Bilesenler.ikincil_dugme("", "kapat", Vector2(96.0, 96.0))
	kapat.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kapat.pressed.connect(func() -> void: kapat_basildi.emit())
	panel.sag_alan.add_child(kapat)
	_kaydirici = ScrollContainer.new()
	_kaydirici.custom_minimum_size = Vector2(0.0, LISTE_YUKSEKLIGI)
	_kaydirici.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.govde.add_child(_kaydirici)
	_liste = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kaydirici.add_child(_liste)
	hide()


static func gorunum(tur: String) -> Array:
	return TUR_GORUNUMU.get(tur, ["haber", ArayuzTemasi.VURGU])


## `haberler`: yeniden eskiye {"tur", "metin", "bolge", "tarih": String, "yakin": bool}.
func goster(haberler: Array) -> void:
	_haberler = haberler
	_listeyi_kur()
	Gecis.ac(self)


func _listeyi_kur() -> void:
	for cocuk: Node in _liste.get_children():
		_liste.remove_child(cocuk)
		cocuk.queue_free()
	_kaydirici.scroll_vertical = 0
	for haber: Dictionary in _haberler:
		if _sekme == 0 or bool(haber["yakin"]):
			_liste.add_child(_satir(haber))
	if _liste.get_child_count() == 0:
		_liste.add_child(Bilesenler.ikincil_yazi("Henüz haber yok."))


func _satir(haber: Dictionary) -> Button:
	var bolge_id: String = str(haber["bolge"])
	var dugme: Button = Bilesenler.ikincil_dugme("", "", Vector2(0.0, SATIR_YUKSEKLIGI))
	dugme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Parmakla kaydırma satırın üstünden de başlasın.
	dugme.mouse_filter = Control.MOUSE_FILTER_PASS
	if bolge_id != "":
		dugme.pressed.connect(func() -> void: habere_dokunuldu.emit(bolge_id))
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sira.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sira.offset_left = ArayuzTemasi.BOSLUK_2
	sira.offset_right = -ArayuzTemasi.BOSLUK_2
	dugme.add_child(sira)
	var tur: Array = gorunum(str(haber["tur"]))
	sira.add_child(Simgeler.dugum(tur[0], 36.0, tur[1]))
	var yazi: Label = Label.new()
	yazi.text = str(haber["metin"])
	yazi.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	yazi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazi.max_lines_visible = 2
	sira.add_child(yazi)
	var tarih: Label = Bilesenler.ikincil_yazi(str(haber["tarih"]))
	tarih.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_MINIK)
	tarih.custom_minimum_size = Vector2(TARIH_GENISLIGI, 0.0)
	tarih.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tarih.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(tarih)
	return dugme
