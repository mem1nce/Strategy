class_name KendiUlkenPaneli
extends BaslikliPanel
## "Kendi ülken" penceresi (TASARIM.md 5f, STIL.md): solda önizleme (harita renginde zemin, bayrak ve ad),
## sağda ad, harita rengi, bayrak deseni ve bayrak renkleri. Bayrak renginde önce hangi şerit, sonra
## renk seçilir. Kilitli desenlerin üstünde kilit durur. Altta "Vazgeç" ve "Tamam". Oyun durumuna
## dokunmaz; seçimi `tamam_basildi` ile bildirir.

signal vazgec_basildi
## `bayrak`: {"desen", "renkler": [renk metinleri]}.
signal tamam_basildi(ad: String, renk: Color, bayrak: Dictionary)

const GENISLIK: float = 1560.0
const ONIZLEME_GENISLIGI: float = 420.0
const BAYRAK_YUKSEKLIGI: float = 190.0
const RENK_BOYUTU: Vector2 = Vector2(72.0, 68.0)
const SERIT_BOYUTU: Vector2 = Vector2(96.0, 68.0)
const DESEN_YUKSEKLIGI: float = 72.0
const DESEN_PIKSELI: Vector2i = Vector2i(64, 48)
const ARALIK: int = 16
const PALET_SUTUNU: int = 8

var _onizleme_zemini: StyleBoxFlat = null
var _onizleme: TextureRect = null
var _onizleme_adi: Label = null
var _ad: LineEdit = null
var _renk_dugmeleri: Array[Button] = []
var _desen_dugmeleri: Array[Button] = []
var _serit_dugmeleri: Array[Button] = []
var _palet: GridContainer = null
var _kilit_ipucu: Label = null
## Seçili harita renginin HaritaDuzeni.renkler() içindeki, bayrak renklerinin
## HaritaDuzeni.bayrak_renkleri() içindeki sırası.
var _renk: int = 0
var _seritler: Array[int] = [0, 0, 0]
var _desen: String = "yatay"
## Paletten seçilen rengin verileceği şerit.
var _secili_serit: int = 0


func _init() -> void:
	super("Kendi ülken")
	simge_ayarla("baskent")
	kapat_dugmesi_ekle()
	kapat_istendi.connect(func() -> void: vazgec_basildi.emit())
	custom_minimum_size.x = GENISLIK
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_3)
	var sutunlar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	govde.add_child(sutunlar)
	sutunlar.add_child(_onizlemeyi_kur())
	var ayarlar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	ayarlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sutunlar.add_child(ayarlar)
	_adi_kur(_bolum(ayarlar, "Ad"))
	_harita_rengini_kur(_bolum(ayarlar, "Harita rengi"))
	_desenleri_kur(_bolum(ayarlar, "Bayrak deseni"))
	_bayrak_renklerini_kur(_bolum(ayarlar, "Bayrak renkleri"))

	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	govde.add_child(alt)
	_kilit_ipucu = Bilesenler.aciklama("Daha çok desen ve renk: Ana menü → Mağaza → Bayrak atölyesi")
	_kilit_ipucu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	alt.add_child(_kilit_ipucu)
	alt.add_child(Bilesenler.esnek_bosluk())
	var vazgec: Button = Bilesenler.ikincil_dugme("Vazgeç", "", Vector2(240.0, ArayuzTemasi.DOKUNMA))
	vazgec.pressed.connect(func() -> void: vazgec_basildi.emit())
	alt.add_child(vazgec)
	var tamam: Button = Bilesenler.birincil_dugme("Tamam", "", Vector2(320.0, ArayuzTemasi.DOKUNMA))
	tamam.pressed.connect(func() -> void:
		_ad.release_focus()
		tamam_basildi.emit(_ad.text, HaritaDuzeni.renkler()[_renk], bayrak()))
	alt.add_child(tamam)

	var varsayilan: Dictionary = HaritaDuzeni.ayarlar().get("varsayilan_bayrak", {})
	var varsayilan_renkler: Array = varsayilan.get("renkler", [0, 0, 0])
	for i: int in mini(3, varsayilan_renkler.size()):
		_seritler[i] = int(varsayilan_renkler[i])
	_desen = HaritaDuzeni.bayrak_deseni(varsayilan)
	_renk = int(HaritaDuzeni.ayarlar().get("varsayilan_renk", 0))
	yenile()


func _onizlemeyi_kur() -> PanelContainer:
	var kart: PanelContainer = PanelContainer.new()
	_onizleme_zemini = ArayuzTemasi.kutu(Color.WHITE, ArayuzTemasi.KOSE_BUYUK, ArayuzTemasi.BOSLUK_3)
	kart.add_theme_stylebox_override("panel", _onizleme_zemini)
	kart.custom_minimum_size.x = ONIZLEME_GENISLIGI
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_3)
	dikey.alignment = BoxContainer.ALIGNMENT_CENTER
	kart.add_child(dikey)
	_onizleme = Bayraklar.dokulu_dugum(null, BAYRAK_YUKSEKLIGI)
	_onizleme.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	dikey.add_child(_onizleme)
	_onizleme_adi = Bilesenler.gosteris_basligi("", ArayuzTemasi.YAZI_BASLIK)
	_onizleme_adi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_onizleme_adi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_onizleme_adi.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	dikey.add_child(_onizleme_adi)
	return kart


func _adi_kur(bolum: VBoxContainer) -> void:
	_ad = LineEdit.new()
	_ad.custom_minimum_size.y = 80.0
	_ad.max_length = int(HaritaDuzeni.ayarlar().get("ad_azami_harf", 24))
	_ad.placeholder_text = str(HaritaDuzeni.ayarlar().get("varsayilan_ad", ""))
	ArayuzTemasi.yazi_ayarla(_ad, ArayuzTemasi.YAZI_GOVDE)
	_ad.text_changed.connect(func(_metin: String) -> void: _onizlemeyi_yenile())
	bolum.add_child(_ad)


func _harita_rengini_kur(bolum: VBoxContainer) -> void:
	var sira: HBoxContainer = Bilesenler.sira(ARALIK)
	bolum.add_child(sira)
	for i: int in HaritaDuzeni.renkler().size():
		var dugme: Button = _renk_dugmesi(HaritaDuzeni.renkler()[i], RENK_BOYUTU)
		dugme.pressed.connect(func() -> void:
			_renk = i
			yenile())
		sira.add_child(dugme)
		_renk_dugmeleri.append(dugme)


func _desenleri_kur(bolum: VBoxContainer) -> void:
	var sira: HBoxContainer = Bilesenler.sira(ARALIK)
	bolum.add_child(sira)
	for d: Dictionary in HaritaDuzeni.desenler():
		var id: String = str(d.get("id", ""))
		var dugme: Button = GenisDugme.new("", "", Vector2(DESEN_YUKSEKLIGI * 4.0 / 3.0 + 16.0, DESEN_YUKSEKLIGI + 16.0))
		dugme.toggle_mode = true
		var resim: TextureRect = Bayraklar.dokulu_dugum(null, DESEN_YUKSEKLIGI)
		resim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		dugme.add_child(resim)
		var kilit: PanelContainer = Bilesenler.simge_karosu("kilit", ArayuzTemasi.YAZI, 40.0)
		kilit.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(Color(ArayuzTemasi.ZEMIN, 0.8), ArayuzTemasi.KOSE_HAP, 0))
		kilit.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
		dugme.add_child(kilit)
		dugme.pressed.connect(func() -> void: _desen_secildi(id))
		sira.add_child(dugme)
		_desen_dugmeleri.append(dugme)


func _bayrak_renklerini_kur(bolum: VBoxContainer) -> void:
	var sira: HBoxContainer = Bilesenler.sira(ARALIK)
	bolum.add_child(sira)
	for i: int in 3:
		var dugme: Button = _renk_dugmesi(Color.WHITE, SERIT_BOYUTU)
		dugme.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		dugme.pressed.connect(func() -> void:
			_secili_serit = i
			yenile())
		sira.add_child(dugme)
		_serit_dugmeleri.append(dugme)
	var ayrac: VSeparator = VSeparator.new()
	sira.add_child(ayrac)
	_palet = GridContainer.new()
	_palet.columns = PALET_SUTUNU
	_palet.add_theme_constant_override("h_separation", 10)
	_palet.add_theme_constant_override("v_separation", 10)
	sira.add_child(_palet)


## Var olan tanımla açar (kendi ülken yeniden düzenlenirken); `ozel` boşsa varsayılanlar kalır.
func doldur(ozel: Dictionary) -> void:
	if ozel.is_empty():
		return
	_ad.text = str(ozel.get("ad", ""))
	_renk = maxi(0, _renk_sirasi(HaritaDuzeni.renkler(), Color(str(ozel.get("renk", "")))))
	var bayrak_verisi: Dictionary = ozel.get("bayrak", {})
	_desen = HaritaDuzeni.bayrak_deseni(bayrak_verisi)
	var serit_renkleri: Array = bayrak_verisi.get("renkler", [])
	for i: int in mini(3, serit_renkleri.size()):
		_seritler[i] = maxi(0, _renk_sirasi(HaritaDuzeni.bayrak_renkleri(), Color(str(serit_renkleri[i]))))
	yenile()


## Seçili bayrak: {"desen", "renkler"} (desenin kullanmadığı renkler de yazılır; zararsız).
func bayrak() -> Dictionary:
	var renkler: Array[Color] = HaritaDuzeni.bayrak_renkleri()
	var metinler: Array = []
	for sira: int in _seritler:
		metinler.append(renkler[sira % renkler.size()].to_html(false) if not renkler.is_empty() else "ffffff")
	return {"desen": _desen, "renkler": metinler}


## Kilitli desene dokunulursa seçim değişmez, ipucu öne çıkar.
func _desen_secildi(desen_id: String) -> void:
	if HaritaDuzeni.desen_acik_mi(desen_id):
		_desen = desen_id
	else:
		_kilit_ipucu.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	yenile()


## Düğmeleri, önizlemeyi ve kilit ipucunu günceller (satın alma sonrası açılışta da çağrılır).
func yenile() -> void:
	var renkler: Array[Color] = HaritaDuzeni.renkler()
	for i: int in _renk_dugmeleri.size():
		_renk_kutusu_ver(_renk_dugmeleri[i], renkler[i], i == _renk)
	var bayrak_renkleri: Array[Color] = HaritaDuzeni.bayrak_renkleri()
	var secili_bayrak: Dictionary = bayrak()
	var kilitli_var: bool = false
	for i: int in _desen_dugmeleri.size():
		var id: String = str(HaritaDuzeni.desenler()[i].get("id", ""))
		var acik: bool = HaritaDuzeni.desen_acik_mi(id)
		kilitli_var = kilitli_var or not acik
		_desen_dugmeleri[i].set_pressed_no_signal(id == _desen)
		var resim: TextureRect = _desen_dugmeleri[i].get_child(0)
		resim.texture = Bayraklar.ozel({"desen": id, "renkler": secili_bayrak["renkler"]}, DESEN_PIKSELI)
		resim.modulate.a = 1.0 if acik else 0.4
		(_desen_dugmeleri[i].get_child(1) as Control).visible = not acik
	_kilit_ipucu.visible = kilitli_var
	var renk_sayisi: int = int(HaritaDuzeni.desen(_desen).get("renk_sayisi", 3))
	_secili_serit = mini(_secili_serit, renk_sayisi - 1)
	for i: int in _serit_dugmeleri.size():
		_renk_kutusu_ver(_serit_dugmeleri[i], bayrak_renkleri[_seritler[i] % bayrak_renkleri.size()], i == _secili_serit)
		_serit_dugmeleri[i].visible = i < renk_sayisi
	if _palet.get_child_count() != bayrak_renkleri.size():
		_paleti_doldur(bayrak_renkleri)
	_onizlemeyi_yenile()


func _paleti_doldur(renkler: Array[Color]) -> void:
	Bilesenler.bosalt(_palet)
	for i: int in renkler.size():
		var dugme: Button = _renk_dugmesi(renkler[i], RENK_BOYUTU)
		dugme.pressed.connect(func() -> void:
			_seritler[_secili_serit] = i
			yenile())
		_palet.add_child(dugme)


func _onizlemeyi_yenile() -> void:
	var zemin: Color = HaritaDuzeni.renkler()[_renk]
	_onizleme_zemini.bg_color = zemin
	_onizleme.texture = Bayraklar.ozel(bayrak())
	_onizleme_adi.text = Bicim.buyuk_harf(_ad.text if _ad.text.strip_edges() != "" else _ad.placeholder_text)
	_onizleme_adi.add_theme_color_override("font_color",
			ArayuzTemasi.ZEMIN if zemin.get_luminance() > 0.42 else ArayuzTemasi.YAZI)


static func _renk_sirasi(renkler: Array[Color], renk: Color) -> int:
	for i: int in renkler.size():
		if renkler[i].is_equal_approx(renk):
			return i
	return -1


## Başlıklı bölüm: üstte küçük ad, altına içerik eklenir.
static func _bolum(ebeveyn: Control, ad: String) -> VBoxContainer:
	var bolum: VBoxContainer = Bilesenler.yigin(6)
	ebeveyn.add_child(bolum)
	bolum.add_child(Bilesenler.deger_yazisi(ad, ArayuzTemasi.YAZI_MINIK + 1, ArayuzTemasi.IKINCIL_YAZI))
	return bolum


static func _renk_dugmesi(renk: Color, boyut: Vector2) -> Button:
	var dugme: Button = GenisDugme.new("", "", boyut)
	_renk_kutusu_ver(dugme, renk, false)
	return dugme


## Düz renkli kutu; seçiliyken dışında boşlukla ayrılmış vurgu halkası.
static func _renk_kutusu_ver(dugme: Button, renk: Color, secili: bool) -> void:
	var kutu: StyleBoxFlat = ArayuzTemasi.kutu(renk, ArayuzTemasi.KOSE, 0)
	kutu.border_color = ArayuzTemasi.VURGU if secili else Color(1.0, 1.0, 1.0, 0.14)
	kutu.set_border_width_all(5 if secili else 2)
	for durum: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		dugme.add_theme_stylebox_override(durum, kutu)
