class_name HaberPaneli
extends BaslikliPanel
## Dünya haberleri paneli (TASARIM.md 12a, STIL.md): "Tümü" ve "Çevrem" sekmeleri, altında
## yeniden eskiye haber satırları. Satıra dokununca `habere_dokunuldu` yayılır. Yalnızca gösterir;
## listeyi main.gd hazırlar (bkz. main.gd, _haber_ozeti).

signal kapat_basildi
signal habere_dokunuldu(bolge_id: String)

const GENISLIK: float = 1040.0
const LISTE_YUKSEKLIGI: float = 620.0
const SATIR_YUKSEKLIGI: float = 96.0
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


func _init() -> void:
	super("Haberler")
	custom_minimum_size.x = GENISLIK
	simge_ayarla("haber")
	kapat_dugmesi_ekle()
	kapat_istendi.connect(func() -> void: kapat_basildi.emit())


func _ready() -> void:
	var sekmeler: SekmeGrubu = SekmeGrubu.new()
	for ad: String in SEKMELER:
		sekmeler.ekle(ad, "", Vector2(150.0, 60.0))
	sekmeler.secildi.connect(func(sira: int) -> void:
		_sekme = sira
		_listeyi_kur())
	sag_alan.add_child(sekmeler)
	_kaydirici = Bilesenler.kaydirma_alani(LISTE_YUKSEKLIGI)
	govde.add_child(_kaydirici)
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
	Gecis.ac_gizliyse(self)


func _listeyi_kur() -> void:
	Bilesenler.bosalt(_liste)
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
	sira.add_child(Bilesenler.simge_karosu(tur[0], tur[1]))
	var yazi: Label = Bilesenler.aciklama(str(haber["metin"]))
	yazi.add_theme_color_override("font_color", ArayuzTemasi.YAZI)
	yazi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	yazi.max_lines_visible = 2
	sira.add_child(yazi)
	var tarih: Label = Bilesenler.ikincil_yazi(str(haber["tarih"]))
	ArayuzTemasi.yazi_ayarla(tarih, ArayuzTemasi.YAZI_MINIK)
	tarih.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(tarih)
	if bolge_id != "":
		sira.add_child(Simgeler.dugum("ok_sag", 26.0, ArayuzTemasi.SOLUK_YAZI))
	return dugme
