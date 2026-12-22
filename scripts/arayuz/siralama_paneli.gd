class_name SiralamaPaneli
extends PanelContainer
## Araç sütunundaki "Sıralama" düğmesiyle açılan başlıklı panel; üç sekmesi vardır:
## - Güç: ilk 10 ülke (sıra, bayrak, ad, güç çubuğu ve değeri).
## - Ekonomi: günlük gelirine göre ilk 10 ülke (gelir çubuğu ve değeri, yanında günlük ticaret geliri).
## - Ülkem: oyun özeti (bkz. OzetGorunumu).
## Oyuncunun ülkesi ilk 10'da değilse ayrıca altta gösterilir; oyuncunun satırı vurgulu bir kartla çizilir.

## "Ülkem" sekmesindeki "Tekrarı izle"ye basıldı.
signal tekrar_istendi
signal kapat_basildi

const GENISLIK: float = 1100.0
const BAYRAK_YUKSEKLIGI: float = 32.0
const CUBUK_GENISLIGI: float = 240.0
const SATIR_YUKSEKLIGI: float = 62.0
const SEKMELER: Array[String] = ["Güç", "Ekonomi", "Ülkem"]

var _liste: VBoxContainer = null
var _panel: BaslikliPanel = null
var _sekme: int = 0
var _guc: Array[Dictionary] = []
var _ekonomi: Array[Dictionary] = []
var _dunya: Dunya = null
var _oyuncu: String = ""
var _ozet: Dictionary = {}


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	# Başlıklı panel kendi zeminini çizer; bu düğüm yalnızca kap.
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_panel = BaslikliPanel.new("Sıralama")
	_panel.simge_ayarla("siralama")
	add_child(_panel)
	var sekmeler: SekmeGrubu = SekmeGrubu.new()
	for ad: String in SEKMELER:
		sekmeler.ekle(ad, "", Vector2(150.0, 60.0))
	sekmeler.secildi.connect(func(sira: int) -> void:
		_sekme = sira
		_listeyi_kur())
	# Sekmeler başlığın sağında durur (panel kısa kalsın, ekrana sığsın).
	_panel.sag_alan.add_child(sekmeler)
	_panel.kapat_dugmesi_ekle()
	_panel.kapat_istendi.connect(func() -> void: kapat_basildi.emit())
	_liste = Bilesenler.yigin(4)
	_panel.govde.add_child(_liste)
	hide()


## `siralama`, Oyun.guc_siralamasi()'nin; `ekonomi`, Ekonomi.ekonomi_siralamasi()'nın
## döndürdüğü listedir (büyükten küçüğe sıralı).
func goster(siralama: Array[Dictionary], dunya: Dunya, oyuncu_ulkesi: String,
		ekonomi: Array[Dictionary] = [], ozet: Dictionary = {}) -> void:
	_ozet = ozet
	_guc = siralama
	_ekonomi = ekonomi
	_dunya = dunya
	_oyuncu = oyuncu_ulkesi
	_listeyi_kur()
	Gecis.ac_gizliyse(self)


func _listeyi_kur() -> void:
	Bilesenler.bosalt(_liste)
	if _sekme == 2:
		if not _ozet.is_empty():
			var gorunum: OzetGorunumu = OzetGorunumu.new()
			gorunum.tekrar_istendi.connect(func() -> void: tekrar_istendi.emit())
			_liste.add_child(gorunum)
			gorunum.goster(_ozet)
		return
	var ekonomi: bool = _sekme == 1
	var liste: Array[Dictionary] = _ekonomi if ekonomi else _guc
	var alan: String = "gelir" if ekonomi else "guc"
	var en_buyuk: float = maxf(float(liste[0][alan]) if not liste.is_empty() else 1.0, 0.001)
	var oyuncu_sirasi: int = -1
	var sinir: int = mini(10, liste.size())
	for i: int in sinir:
		if liste[i]["ulke_id"] == _oyuncu:
			oyuncu_sirasi = i
		_satir_ekle(i + 1, liste[i], liste[i]["ulke_id"] == _oyuncu, en_buyuk, ekonomi)
	if _oyuncu != "" and oyuncu_sirasi == -1:
		for i: int in range(sinir, liste.size()):
			if liste[i]["ulke_id"] == _oyuncu:
				_satir_ekle(i + 1, liste[i], true, en_buyuk, ekonomi)
				break


func _satir_ekle(sira: int, oge: Dictionary, vurgulu: bool, en_buyuk: float, ekonomi: bool) -> void:
	var ulke: Ulke = _dunya.ulkeler.get(oge["ulke_id"])
	if ulke == null:
		return
	var kap: PanelContainer = PanelContainer.new()
	var zemin: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.hafif(ArayuzTemasi.VURGU) if vurgulu
			else (ArayuzTemasi.YUKSEK_YUZEY if sira % 2 == 1 else Color(ArayuzTemasi.YUKSEK_YUZEY, 0.45)), ArayuzTemasi.KOSE_KUCUK, 0)
	zemin.content_margin_left = ArayuzTemasi.BOSLUK_2
	zemin.content_margin_right = ArayuzTemasi.BOSLUK_3
	if vurgulu:
		zemin.border_color = Color(ArayuzTemasi.VURGU, 0.42)
		zemin.set_border_width_all(2)
	kap.add_theme_stylebox_override("panel", zemin)
	kap.custom_minimum_size.y = SATIR_YUKSEKLIGI
	_liste.add_child(kap)
	var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	kap.add_child(satir)

	var sira_etiketi: Label = Bilesenler.deger_yazisi("%d" % sira, ArayuzTemasi.YAZI_KUCUK,
			ArayuzTemasi.VURGU if sira <= 3 else ArayuzTemasi.IKINCIL_YAZI)
	sira_etiketi.custom_minimum_size.x = 46.0
	sira_etiketi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	satir.add_child(sira_etiketi)
	satir.add_child(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	var ad: Label = Label.new()
	ad.text = ulke.ad
	ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ad.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ArayuzTemasi.yazi_ayarla(ad, ArayuzTemasi.YAZI_KUCUK + 1)
	if vurgulu:
		ad.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(650))
	satir.add_child(ad)

	var deger: float = float(oge["gelir" if ekonomi else "guc"])
	var cubuk: ProgressBar = Bilesenler.ilerleme_cubugu(ArayuzTemasi.VURGU if vurgulu else ArayuzTemasi.IKINCIL_YAZI)
	cubuk.custom_minimum_size.x = CUBUK_GENISLIGI
	cubuk.value = deger / en_buyuk
	satir.add_child(cubuk)
	var deger_yazisi: Label = Bilesenler.deger_yazisi("+%s" % Bicim.tutar(deger) if ekonomi else Bicim.kisa(deger))
	deger_yazisi.custom_minimum_size.x = 96.0
	deger_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	satir.add_child(deger_yazisi)
	if ekonomi:
		# Günlük ticaret geliri, simgesiyle.
		var ticaret: HBoxContainer = Bilesenler.simgeli_deger("ticaret", ArayuzTemasi.IKINCIL_YAZI)
		ticaret.custom_minimum_size.x = 110.0
		(ticaret.get_child(1) as Label).text = Bicim.tutar(float(oge.get("ticaret", 0.0)))
		satir.add_child(ticaret)
