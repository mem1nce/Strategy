class_name GorevPaneli
extends BaslikliPanel
## Görevler paneli (TASARIM.md 8g, STIL.md): her görev bir kart: ad, açıklama, ödül, ilerleme çubuğu
## ("7 / 12"); başlıkta bu oyunda tamamlanan görev sayısı. Yalnızca gösterir; veriyi main.gd hazırlar
## (bkz. main.gd, _gorev_ozeti).

signal kapat_basildi

const GENISLIK: float = 960.0

var _kartlar: VBoxContainer = null
var _tamamlanan: Label = null


func _init() -> void:
	super("Görevler")
	custom_minimum_size.x = GENISLIK
	simge_ayarla("gorev")
	kapat_dugmesi_ekle()
	kapat_istendi.connect(func() -> void: kapat_basildi.emit())


func _ready() -> void:
	_tamamlanan = Bilesenler.ikincil_yazi()
	sag_alan.add_child(_tamamlanan)
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1 + 4)
	govde.add_child(_kartlar)
	hide()


## `ozet`: {"gorevler": [{"ad", "aciklama", "simdi": String, "hedef": String, "oran": float,
## "odul": String}], "tamamlanan": int}.
func goster(ozet: Dictionary) -> void:
	Bilesenler.bosalt(_kartlar)
	var gorevler: Array = ozet.get("gorevler", [])
	if gorevler.is_empty():
		_kartlar.add_child(Bilesenler.ikincil_yazi("Şu an görev yok."))
	for g: Dictionary in gorevler:
		_kartlar.add_child(_kart(g))
	_tamamlanan.text = Dil.m("Bu oyunda tamamlanan görev: %d") % int(ozet.get("tamamlanan", 0))
	Gecis.ac_gizliyse(self)


func _kart(g: Dictionary) -> PanelContainer:
	var kart: PanelContainer = Bilesenler.kart()
	var ic: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	kart.add_child(ic)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	ic.add_child(ust)
	var yazilar: VBoxContainer = Bilesenler.yigin(2)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(str(g["ad"]), ArayuzTemasi.YAZI_GOVDE))
	yazilar.add_child(Bilesenler.aciklama(str(g["aciklama"])))
	ust.add_child(Bilesenler.rozet(Dil.m("Ödül: %s") % g["odul"], ArayuzTemasi.VURGU))
	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	ic.add_child(alt)
	var cubuk: ProgressBar = Bilesenler.ilerleme_cubugu(ArayuzTemasi.BASARI, 12.0)
	cubuk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cubuk.value = clampf(float(g["oran"]), 0.0, 1.0)
	alt.add_child(cubuk)
	alt.add_child(Bilesenler.deger_yazisi(Dil.m("%s / %s") % [g["simdi"], g["hedef"]]))
	return kart
