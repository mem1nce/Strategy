class_name ElKitabiPaneli
extends MenuSayfasi
## "Nasıl oynanır" el kitabı (TASARIM.md 5): solda konular, sağda seçili konunun maddeleri kart kart.
## Metinler data/handbook.json'da.

const VERI_DOSYASI: String = "res://data/handbook.json"
const SUTUN: int = 2

var _konular: Array[Dictionary] = []
var _yan_menu: YanMenu = null
var _kaydirma: ScrollContainer = null
var _maddeler: GridContainer = null


func _init() -> void:
	super("Nasıl oynanır")
	for konu: Variant in (VeriOkuyucu.sozluk_oku(VERI_DOSYASI).get("konular", []) as Array):
		_konular.append(konu)
	var sutunlar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	sutunlar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	govde.add_child(sutunlar)
	var konu_kaydirma: ScrollContainer = Bilesenler.kaydirma_alani(0.0)
	sutunlar.add_child(konu_kaydirma)
	_yan_menu = YanMenu.new()
	for konu: Dictionary in _konular:
		_yan_menu.satir_ekle(str(konu["baslik"]), str(konu["simge"]))
	konu_kaydirma.add_child(_yan_menu)
	Bilesenler.kaydirilabilir_yap(_yan_menu)
	_yan_menu.secildi.connect(konuyu_goster)
	_kaydirma = Bilesenler.kaydirma_alani(0.0)
	_kaydirma.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sutunlar.add_child(_kaydirma)
	_maddeler = GridContainer.new()
	_maddeler.columns = SUTUN
	_maddeler.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_maddeler.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	_maddeler.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_2)
	_kaydirma.add_child(_maddeler)
	konuyu_goster(0)


func konuyu_goster(sira: int) -> void:
	_yan_menu.sec(sira)
	_kaydirma.scroll_vertical = 0
	Bilesenler.bosalt(_maddeler)
	if sira < 0 or sira >= _konular.size():
		return
	var zafer: String = Dil.m("%%%d") % roundi(Oyun.ZAFER_ORANI * 100)
	for madde: Dictionary in (_konular[sira]["maddeler"] as Array):
		var kart: PanelContainer = PanelContainer.new()
		kart.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE,
				ArayuzTemasi.BOSLUK_3))
		kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var yazilar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
		kart.add_child(yazilar)
		yazilar.add_child(Bilesenler.baslik(str(madde["baslik"]), ArayuzTemasi.YAZI_GOVDE))
		yazilar.add_child(Bilesenler.aciklama(str(madde["metin"]).replace("{zafer}", zafer)))
		_maddeler.add_child(kart)
	Bilesenler.kaydirilabilir_yap(_maddeler)
