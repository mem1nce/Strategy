class_name KendiUlkenPaneli
extends PanelContainer
## "Kendi ülken" paneli (TASARIM.md 5f, STIL.md): ad, harita rengi (8 renkten biri) ve bayrak (yatay ya
## da dikey üç şerit; her şerit dokundukça sonraki renge geçer; önizlemeli). Altta "Vazgeç" ve "Tamam".
## Oyun durumuna dokunmaz; seçimi `tamam_basildi` ile bildirir.

signal vazgec_basildi
## `bayrak`: {"yon": "yatay" | "dikey", "renkler": [üç renk metni]}.
signal tamam_basildi(ad: String, renk: Color, bayrak: Dictionary)

const GENISLIK: float = 1300.0
const RENK_BOYUTU: Vector2 = Vector2(104.0, 104.0)
const ONIZLEME_YUKSEKLIGI: float = 168.0
const ALT_DUGME_BOYUTU: Vector2 = Vector2(360.0, 104.0)
const SECILI_KENAR: int = 6

var _ad: LineEdit = null
var _renk_dugmeleri: Array[Button] = []
var _serit_dugmeleri: Array[Button] = []
var _yon: Button = null
var _onizleme: TextureRect = null
## Seçili harita renginin ve şerit renklerinin HaritaDuzeni.renkler() içindeki sırası.
var _renk: int = 0
var _seritler: Array[int] = [0, 0, 0]
var _dikey: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var panel: BaslikliPanel = BaslikliPanel.new("Kendi ülken")
	panel.isaret_ayarla(Simgeler.dugum("baskent", 44.0, ArayuzTemasi.VURGU))
	add_child(panel)
	panel.govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_3)

	var ad_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	panel.govde.add_child(ad_sirasi)
	ad_sirasi.add_child(_etiket("Ad"))
	_ad = LineEdit.new()
	_ad.custom_minimum_size = Vector2(0.0, RENK_BOYUTU.y)
	_ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ad.max_length = int(HaritaDuzeni.ayarlar().get("ad_azami_harf", 24))
	_ad.placeholder_text = str(HaritaDuzeni.ayarlar().get("varsayilan_ad", ""))
	_ad.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_ALT_BASLIK)
	ad_sirasi.add_child(_ad)

	var renk_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	panel.govde.add_child(renk_sirasi)
	renk_sirasi.add_child(_etiket("Harita rengi"))
	for i: int in HaritaDuzeni.renkler().size():
		var dugme: Button = _renk_dugmesi(HaritaDuzeni.renkler()[i])
		dugme.pressed.connect(func() -> void:
			_renk = i
			_yenile())
		renk_sirasi.add_child(dugme)
		_renk_dugmeleri.append(dugme)

	var bayrak_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	panel.govde.add_child(bayrak_sirasi)
	bayrak_sirasi.add_child(_etiket("Bayrak"))
	_onizleme = TextureRect.new()
	_onizleme.custom_minimum_size = Vector2(ONIZLEME_YUKSEKLIGI * 4.0 / 3.0, ONIZLEME_YUKSEKLIGI)
	_onizleme.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_onizleme.stretch_mode = TextureRect.STRETCH_SCALE
	bayrak_sirasi.add_child(_onizleme)
	var bayrak_dugmeleri: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	bayrak_sirasi.add_child(bayrak_dugmeleri)
	_yon = Bilesenler.ikincil_dugme("", "", Vector2(3.0 * RENK_BOYUTU.x + 2.0 * ArayuzTemasi.BOSLUK_2, RENK_BOYUTU.y))
	_yon.pressed.connect(func() -> void:
		_dikey = not _dikey
		_yenile())
	bayrak_dugmeleri.add_child(_yon)
	var seritler: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	bayrak_dugmeleri.add_child(seritler)
	for i: int in 3:
		var dugme: Button = _renk_dugmesi(Color.WHITE)
		dugme.pressed.connect(func() -> void:
			_seritler[i] = (_seritler[i] + 1) % maxi(1, HaritaDuzeni.renkler().size())
			_yenile())
		seritler.add_child(dugme)
		_serit_dugmeleri.append(dugme)
	var ipucu: Label = Bilesenler.ikincil_yazi("Şeride dokundukça rengi değişir.")
	ipucu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bayrak_sirasi.add_child(ipucu)

	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	alt.alignment = BoxContainer.ALIGNMENT_END
	panel.govde.add_child(alt)
	var vazgec: Button = Bilesenler.ikincil_dugme("Vazgeç", "", ALT_DUGME_BOYUTU)
	vazgec.pressed.connect(func() -> void: vazgec_basildi.emit())
	alt.add_child(vazgec)
	var tamam: Button = Bilesenler.birincil_dugme("Tamam", "", ALT_DUGME_BOYUTU)
	tamam.pressed.connect(func() -> void:
		_ad.release_focus()
		tamam_basildi.emit(_ad.text, HaritaDuzeni.renkler()[_renk], bayrak()))
	alt.add_child(tamam)

	var varsayilan: Array = (HaritaDuzeni.ayarlar().get("varsayilan_bayrak", {}) as Dictionary).get("renkler", [0, 0, 0])
	for i: int in mini(3, varsayilan.size()):
		_seritler[i] = int(varsayilan[i])
	_dikey = str((HaritaDuzeni.ayarlar().get("varsayilan_bayrak", {}) as Dictionary).get("yon", "yatay")) == "dikey"
	_renk = int(HaritaDuzeni.ayarlar().get("varsayilan_renk", 0))
	_yenile()


## Var olan tanımla açar (kendi ülken yeniden düzenlenirken); `ozel` boşsa varsayılanlar kalır.
func doldur(ozel: Dictionary) -> void:
	if ozel.is_empty():
		return
	_ad.text = str(ozel.get("ad", ""))
	var renkler: Array[Color] = HaritaDuzeni.renkler()
	_renk = maxi(0, _renk_sirasi(Color(str(ozel.get("renk", "")))))
	var bayrak_verisi: Dictionary = ozel.get("bayrak", {})
	_dikey = str(bayrak_verisi.get("yon", "yatay")) == "dikey"
	var serit_renkleri: Array = bayrak_verisi.get("renkler", [])
	for i: int in mini(3, serit_renkleri.size()):
		_seritler[i] = maxi(0, _renk_sirasi(Color(str(serit_renkleri[i]))))
	if renkler.is_empty():
		return
	_yenile()


## Seçili bayrak: {"yon", "renkler"}.
func bayrak() -> Dictionary:
	var renkler: Array[Color] = HaritaDuzeni.renkler()
	var metinler: Array = []
	for sira: int in _seritler:
		metinler.append(renkler[sira].to_html(false) if sira < renkler.size() else "ffffff")
	return {"yon": "dikey" if _dikey else "yatay", "renkler": metinler}


func _renk_sirasi(renk: Color) -> int:
	var renkler: Array[Color] = HaritaDuzeni.renkler()
	for i: int in renkler.size():
		if renkler[i].is_equal_approx(renk):
			return i
	return -1


func _etiket(metin: String) -> Label:
	var etiket: Label = Bilesenler.baslik(metin, ArayuzTemasi.YAZI_GOVDE)
	etiket.custom_minimum_size = Vector2(240.0, 0.0)
	etiket.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return etiket


## Düz renkli kare düğme; seçiliyken vurgu renginde kalın kenar (bkz. _yenile).
func _renk_dugmesi(renk: Color) -> Button:
	var dugme: Button = Button.new()
	dugme.custom_minimum_size = RENK_BOYUTU
	dugme.focus_mode = Control.FOCUS_NONE
	dugme.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_renk_kutusu_ver(dugme, renk, false)
	return dugme


func _renk_kutusu_ver(dugme: Button, renk: Color, secili: bool) -> void:
	var kutu: StyleBoxFlat = ArayuzTemasi.kutu(renk, ArayuzTemasi.KOSE, 0)
	kutu.border_color = ArayuzTemasi.VURGU if secili else ArayuzTemasi.KENAR
	kutu.set_border_width_all(SECILI_KENAR if secili else 1)
	for durum: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		dugme.add_theme_stylebox_override(durum, kutu)


func _yenile() -> void:
	var renkler: Array[Color] = HaritaDuzeni.renkler()
	for i: int in _renk_dugmeleri.size():
		_renk_kutusu_ver(_renk_dugmeleri[i], renkler[i], i == _renk)
	for i: int in _serit_dugmeleri.size():
		_renk_kutusu_ver(_serit_dugmeleri[i], renkler[_seritler[i] % renkler.size()], false)
	_yon.text = "Şeritler: Dikey" if _dikey else "Şeritler: Yatay"
	_onizleme.texture = Bayraklar.uc_serit(bayrak())
