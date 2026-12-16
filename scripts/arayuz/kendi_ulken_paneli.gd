class_name KendiUlkenPaneli
extends PanelContainer
## "Kendi ülken" paneli (TASARIM.md 5f, STIL.md): ad, harita rengi (8 renkten biri) ve bayrak (desen ve
## desenin 2-3 rengi; her renk düğmesi dokundukça sonraki renge geçer; önizlemeli). Altta "Vazgeç" ve "Tamam".
## Oyun durumuna dokunmaz; seçimi `tamam_basildi` ile bildirir.

signal vazgec_basildi
## `bayrak`: {"desen", "renkler": [renk metinleri]}.
signal tamam_basildi(ad: String, renk: Color, bayrak: Dictionary)

const GENISLIK: float = 1300.0
const RENK_BOYUTU: Vector2 = Vector2(104.0, 104.0)
const ONIZLEME_YUKSEKLIGI: float = 168.0
const ALT_DUGME_BOYUTU: Vector2 = Vector2(360.0, 104.0)
const SECILI_KENAR: int = 6

var _ad: LineEdit = null
var _renk_dugmeleri: Array[Button] = []
var _serit_dugmeleri: Array[Button] = []
var _desen_dugmesi: Button = null
var _onizleme: TextureRect = null
var _kilit_ipucu: Label = null
## Seçili harita renginin HaritaDuzeni.renkler() içindeki, bayrak renklerinin
## HaritaDuzeni.bayrak_renkleri() içindeki sırası.
var _renk: int = 0
var _seritler: Array[int] = [0, 0, 0]
var _desen: String = "yatay"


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
			yenile())
		renk_sirasi.add_child(dugme)
		_renk_dugmeleri.append(dugme)

	var bayrak_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	panel.govde.add_child(bayrak_sirasi)
	bayrak_sirasi.add_child(_etiket("Bayrak"))
	_onizleme = TextureRect.new()
	_onizleme.custom_minimum_size = Vector2(ONIZLEME_YUKSEKLIGI * 4.0 / 3.0, ONIZLEME_YUKSEKLIGI)
	_onizleme.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_onizleme.stretch_mode = TextureRect.STRETCH_SCALE
	_onizleme.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bayrak_sirasi.add_child(_onizleme)
	var bayrak_dugmeleri: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	bayrak_sirasi.add_child(bayrak_dugmeleri)
	_desen_dugmesi = Bilesenler.ikincil_dugme("", "", Vector2(3.0 * RENK_BOYUTU.x + 2.0 * ArayuzTemasi.BOSLUK_2, RENK_BOYUTU.y))
	_desen_dugmesi.pressed.connect(_sonraki_desen)
	bayrak_dugmeleri.add_child(_desen_dugmesi)
	var seritler: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	bayrak_dugmeleri.add_child(seritler)
	for i: int in 3:
		var dugme: Button = _renk_dugmesi(Color.WHITE)
		dugme.pressed.connect(func() -> void:
			_seritler[i] = (_seritler[i] + 1) % maxi(1, HaritaDuzeni.bayrak_renkleri().size())
			yenile())
		seritler.add_child(dugme)
		_serit_dugmeleri.append(dugme)
	var ipuclari: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	ipuclari.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ipuclari.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bayrak_sirasi.add_child(ipuclari)
	var ipucu: Label = Bilesenler.ikincil_yazi("Renge dokundukça değişir.")
	ipucu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ipuclari.add_child(ipucu)
	_kilit_ipucu = Bilesenler.ikincil_yazi("Daha çok desen ve renk: Mağaza → Bayrak atölyesi")
	_kilit_ipucu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kilit_ipucu.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	ipuclari.add_child(_kilit_ipucu)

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
	_desen = HaritaDuzeni.bayrak_deseni(HaritaDuzeni.ayarlar().get("varsayilan_bayrak", {}))
	_renk = int(HaritaDuzeni.ayarlar().get("varsayilan_renk", 0))
	yenile()


## Var olan tanımla açar (kendi ülken yeniden düzenlenirken); `ozel` boşsa varsayılanlar kalır.
func doldur(ozel: Dictionary) -> void:
	if ozel.is_empty():
		return
	_ad.text = str(ozel.get("ad", ""))
	var renkler: Array[Color] = HaritaDuzeni.renkler()
	_renk = maxi(0, _renk_sirasi(Color(str(ozel.get("renk", "")))))
	var bayrak_verisi: Dictionary = ozel.get("bayrak", {})
	_desen = HaritaDuzeni.bayrak_deseni(bayrak_verisi)
	var serit_renkleri: Array = bayrak_verisi.get("renkler", [])
	for i: int in mini(3, serit_renkleri.size()):
		_seritler[i] = maxi(0, _bayrak_renk_sirasi(Color(str(serit_renkleri[i]))))
	if renkler.is_empty():
		return
	yenile()


## Seçili bayrak: {"desen", "renkler"} (desenin kullanmadığı renkler de yazılır; zararsız).
func bayrak() -> Dictionary:
	var renkler: Array[Color] = HaritaDuzeni.bayrak_renkleri()
	var metinler: Array = []
	for sira: int in _seritler:
		metinler.append(renkler[sira % renkler.size()].to_html(false) if not renkler.is_empty() else "ffffff")
	return {"desen": _desen, "renkler": metinler}


## Açık desenler arasında sıradakine geçer.
func _sonraki_desen() -> void:
	var acik: Array[String] = []
	for d: Dictionary in HaritaDuzeni.desenler():
		if HaritaDuzeni.desen_acik_mi(str(d.get("id", ""))):
			acik.append(str(d.get("id", "")))
	if acik.is_empty():
		return
	_desen = acik[(acik.find(_desen) + 1) % acik.size()]
	yenile()


func _bayrak_renk_sirasi(renk: Color) -> int:
	var renkler: Array[Color] = HaritaDuzeni.bayrak_renkleri()
	for i: int in renkler.size():
		if renkler[i].is_equal_approx(renk):
			return i
	return -1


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


## Düz renkli kare düğme; seçiliyken vurgu renginde kalın kenar (bkz. yenile).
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


## Düğmeleri, önizlemeyi ve kilit ipucunu günceller (satın alma sonrası açılışta da çağrılır).
func yenile() -> void:
	var renkler: Array[Color] = HaritaDuzeni.renkler()
	for i: int in _renk_dugmeleri.size():
		_renk_kutusu_ver(_renk_dugmeleri[i], renkler[i], i == _renk)
	var bayrak_renkleri: Array[Color] = HaritaDuzeni.bayrak_renkleri()
	var desen: Dictionary = HaritaDuzeni.desen(_desen)
	var renk_sayisi: int = int(desen.get("renk_sayisi", 3))
	for i: int in _serit_dugmeleri.size():
		_renk_kutusu_ver(_serit_dugmeleri[i], bayrak_renkleri[_seritler[i] % bayrak_renkleri.size()], false)
		_serit_dugmeleri[i].visible = i < renk_sayisi
	_desen_dugmesi.text = Dil.m("Desen: %s") % tr(str(desen.get("ad", _desen)))
	_onizleme.texture = Bayraklar.ozel(bayrak())
	_kilit_ipucu.visible = not HaritaDuzeni.desenler().all(func(d: Dictionary) -> bool:
		return HaritaDuzeni.desen_acik_mi(str(d.get("id", ""))))
