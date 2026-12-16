class_name PolitikaPaneli
extends PanelContainer
## Ülke politikaları paneli (TASARIM.md 8m, STIL.md): bütçe panelindeki "Politikalar" düğmesiyle açılır.
## Her politika grubu için başlık, üç seçenekli sekme sırası ve seçilinin açıklaması; değiştirmek
## onay ister. Yalnızca gösterir; değişiklik `politika_secildi` ile main.gd'ye gider, main.gd
## yeni özeti (bkz. main.gd, _politika_ozeti) hazırlayıp goster()'i yeniden çağırır.

signal kapat_basildi
signal politika_secildi(grup_id: String, secenek_id: String)

const GENISLIK: float = 1000.0
const SEKME_BOYUTU: Vector2 = Vector2(300.0, 96.0)

var _bilgi: Label = null
var _gruplar: VBoxContainer = null
var _onay: ConfirmationDialog = null
var _bekleyen: Array[String] = []
var _ozet: Dictionary = {}


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var panel: BaslikliPanel = BaslikliPanel.new("Politikalar")
	panel.isaret_ayarla(Simgeler.dugum("siyasi", 40.0, ArayuzTemasi.VURGU))
	add_child(panel)
	var kapat: Button = Bilesenler.ikincil_dugme("", "kapat", Vector2(96.0, 96.0))
	kapat.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kapat.pressed.connect(func() -> void: kapat_basildi.emit())
	panel.sag_alan.add_child(kapat)

	var govde: VBoxContainer = panel.govde
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	_bilgi = Bilesenler.ikincil_yazi()
	_bilgi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	govde.add_child(_bilgi)
	_gruplar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_3)
	govde.add_child(_gruplar)
	_onay = ArayuzTemasi.onay_penceresi_olustur()
	_onay.confirmed.connect(func() -> void:
		if _bekleyen.size() == 2:
			politika_secildi.emit(_bekleyen[0], _bekleyen[1]))
	_onay.canceled.connect(func() -> void: goster(_ozet))
	add_child(_onay)
	hide()


## `ozet`: {"bedel": int, "bekleme": int, "gruplar": [{"id", "ad", "secili", "kalan_gun",
## "secenekler": [{"id", "ad", "aciklama"}]}]}.
func goster(ozet: Dictionary) -> void:
	_ozet = ozet
	_bilgi.text = Dil.m("Politika değiştirmek %d hazineye mal olur; sonra %d gün yeniden değiştirilemez.") \
			% [int(ozet.get("bedel", 0)), int(ozet.get("bekleme", 0))]
	for cocuk: Node in _gruplar.get_children():
		cocuk.queue_free()
	for g: Variant in (ozet.get("gruplar", []) as Array):
		_grup_ekle(g)
	show()


func _grup_ekle(g: Dictionary) -> void:
	var yigin: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	_gruplar.add_child(yigin)
	var baslik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	yigin.add_child(baslik)
	baslik.add_child(Bilesenler.baslik(str(g["ad"]), ArayuzTemasi.YAZI_GOVDE))
	var kalan: int = int(g.get("kalan_gun", 0))
	if kalan > 0:
		baslik.add_child(Bilesenler.rozet(Dil.m("%d gün kilitli") % kalan))
	var sekmeler: SekmeGrubu = SekmeGrubu.new()
	yigin.add_child(sekmeler)
	var secenekler: Array = g["secenekler"]
	var secili_sira: int = 0
	for i: int in secenekler.size():
		var s: Dictionary = secenekler[i]
		sekmeler.ekle(str(s["ad"]), "", SEKME_BOYUTU)
		if str(s["id"]) == str(g["secili"]):
			secili_sira = i
	sekmeler.sec(secili_sira)
	var aciklama: Label = Bilesenler.ikincil_yazi(str((secenekler[secili_sira] as Dictionary)["aciklama"]))
	yigin.add_child(aciklama)
	var grup_id: String = str(g["id"])
	sekmeler.secildi.connect(func(sira: int) -> void:
		var s: Dictionary = secenekler[sira]
		_bekleyen = [grup_id, str(s["id"])]
		_onay.dialog_text = Dil.m("%s seçilsin mi?\n%s\n%d hazine; %d gün değiştirilemez.") % [str(s["ad"]), str(s["aciklama"]),
				int(_ozet.get("bedel", 0)), int(_ozet.get("bekleme", 0))]
		_onay.popup_centered())
