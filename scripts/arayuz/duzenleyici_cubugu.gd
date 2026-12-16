class_name DuzenleyiciCubugu
extends CanvasLayer
## Harita düzenleme denetimleri (TASARIM.md 5f, STIL.md): ekranın altında, güvenli alanın içinde bir
## kart. Üstte başlık ve seçili fırça (bayrak, ad, bölge sayısı), altında ipucu ya da kısa uyarı, en
## altta "Kendi ülken", "Fırça seç", "Geri al" ve "Düzenlemeyi bitir". "Kendi ülken" paneli de bu katmandadır.
## Oyun durumuna dokunmaz; yalnızca sinyal yayar.

signal kendi_ulken_tamam(ad: String, renk: Color, bayrak: Dictionary)
signal firca_sec_basildi
signal geri_al_basildi
signal bitti_basildi

const KENAR_BOSLUGU: int = 20
const GENISLIK: float = 1240.0
const DUGME_BOYUTU: Vector2 = Vector2(280.0, 104.0)
const BAYRAK_YUKSEKLIGI: float = 40.0
const MESAJ_SURESI: float = 4.0

var _kenar: MarginContainer = null
var _bayrak_yeri: Control = null
var _firca: Label = null
var _ipucu: Label = null
var _mesaj: Label = null
var _mesaj_zamanlayici: Timer = null
var _firca_sec: Button = null
var _geri_al: Button = null
var _panel_ortalayici: CenterContainer = null
var _panel: KendiUlkenPaneli = null
var _kart: PanelContainer = null


func _ready() -> void:
	layer = 5
	_kenar = MarginContainer.new()
	_kenar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kenar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.theme = ArayuzTemasi.olustur()
	add_child(_kenar)
	var alt: VBoxContainer = VBoxContainer.new()
	alt.alignment = BoxContainer.ALIGNMENT_END
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.add_child(alt)
	var ortala: CenterContainer = CenterContainer.new()
	ortala.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alt.add_child(ortala)

	_kart = Bilesenler.kart()
	_kart.custom_minimum_size = Vector2(GENISLIK, 0.0)
	ortala.add_child(_kart)
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_kart.add_child(dikey)

	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	dikey.add_child(ust)
	var baslik: Label = Bilesenler.baslik("Haritayı düzenle", ArayuzTemasi.YAZI_ALT_BASLIK)
	baslik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(baslik)
	_bayrak_yeri = HBoxContainer.new()
	_bayrak_yeri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bayrak_yeri.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ust.add_child(_bayrak_yeri)
	_firca = Bilesenler.baslik("", ArayuzTemasi.YAZI_GOVDE)
	ust.add_child(_firca)

	_ipucu = Bilesenler.ikincil_yazi("")
	_ipucu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dikey.add_child(_ipucu)
	_mesaj = Bilesenler.ikincil_yazi()
	_mesaj.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	_mesaj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mesaj.hide()
	dikey.add_child(_mesaj)
	_mesaj_zamanlayici = Timer.new()
	_mesaj_zamanlayici.one_shot = true
	_mesaj_zamanlayici.wait_time = MESAJ_SURESI
	_mesaj_zamanlayici.timeout.connect(_mesaj.hide)
	add_child(_mesaj_zamanlayici)

	var dugmeler: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	dugmeler.alignment = BoxContainer.ALIGNMENT_CENTER
	dikey.add_child(dugmeler)
	var kendi: Button = Bilesenler.ikincil_dugme("Kendi ülken", "baskent", DUGME_BOYUTU)
	kendi.pressed.connect(_paneli_ac)
	dugmeler.add_child(kendi)
	_firca_sec = Bilesenler.ikincil_dugme("Fırça seç", "siyasi", DUGME_BOYUTU)
	_firca_sec.pressed.connect(func() -> void: firca_sec_basildi.emit())
	dugmeler.add_child(_firca_sec)
	_geri_al = Bilesenler.ikincil_dugme("Geri al", "bastan", DUGME_BOYUTU)
	_geri_al.pressed.connect(func() -> void: geri_al_basildi.emit())
	dugmeler.add_child(_geri_al)
	var bitti: Button = Bilesenler.birincil_dugme("Düzenlemeyi bitir", "", DUGME_BOYUTU)
	bitti.pressed.connect(func() -> void: bitti_basildi.emit())
	dugmeler.add_child(bitti)
	for dugme: Node in dugmeler.get_children():
		(dugme as Button).add_theme_constant_override("icon_max_width", int(Bilesenler.SIMGE_BOYUTU))

	_panel_ortalayici = CenterContainer.new()
	_panel_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_ortalayici.theme = ArayuzTemasi.olustur()
	add_child(_panel_ortalayici)
	_panel = KendiUlkenPaneli.new()
	_panel_ortalayici.add_child(_panel)
	_panel.vazgec_basildi.connect(_paneli_kapat)
	_panel.tamam_basildi.connect(func(ad: String, renk: Color, bayrak: Dictionary) -> void:
		_paneli_kapat()
		kendi_ulken_tamam.emit(ad, renk, bayrak))
	_panel_ortalayici.hide()

	get_viewport().size_changed.connect(_guvenli_alani_uygula)
	_guvenli_alani_uygula()
	hide()


## Fırçayı gösterir (`ulke` null ise "Fırça: yok"). `bolge_sayisi`: fırçanın bölge sayısı.
func firca_goster(ulke: Ulke, bolge_sayisi: int) -> void:
	for cocuk: Node in _bayrak_yeri.get_children():
		cocuk.queue_free()
	if ulke == null:
		_firca.text = "Fırça: yok"
		_ipucu.text = "Önce \"Kendi ülken\"e bas ya da fırça seç."
		return
	_bayrak_yeri.add_child(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	_firca.text = Dil.m("%s · %d bölge") % [ulke.ad, bolge_sayisi]
	_ipucu.text = Dil.m("Bir bölgeye dokun: %s ülkesine geçer.") % ulke.ad


## Fırça seçilirken ipucu değişir.
func firca_seciliyor() -> void:
	_ipucu.text = "Fırçası olacak ülkenin bir bölgesine dokun."


## `serbest`: serbest mod açık mı (değilse "Fırça seç" kilitli yazılır).
func dugmeleri_ayarla(serbest: bool, geri_alinabilir: bool) -> void:
	_firca_sec.text = "Fırça seç" if serbest else "Fırça seç (kilitli)"
	_geri_al.disabled = not geri_alinabilir


## Kartın içinde birkaç saniye görünen kısa uyarı (ör. "Bir ülkenin son bölgesi alınamaz.").
func mesaj_goster(metin: String) -> void:
	_mesaj.text = metin
	_mesaj.show()
	_mesaj_zamanlayici.start()


## "Kendi ülken" paneli açık mı (geri tuşu önce onu kapatır).
func panel_acik_mi() -> bool:
	return _panel_ortalayici.visible


func paneli_kapat() -> void:
	_paneli_kapat()


## Paneli var olan tanımla açar (bkz. HaritaDuzeni.ozel).
func paneli_doldur(ozel: Dictionary) -> void:
	_panel.doldur(ozel)


func _paneli_ac() -> void:
	_panel.yenile()
	_kart.hide()
	Gecis.ac(_panel_ortalayici)


func _paneli_kapat() -> void:
	_panel_ortalayici.hide()
	_kart.show()


func _guvenli_alani_uygula() -> void:
	var bosluk: Vector4 = Arayuz.guvenli_bosluklar(get_viewport())
	_kenar.add_theme_constant_override("margin_left", KENAR_BOSLUGU + int(ceilf(bosluk.x)))
	_kenar.add_theme_constant_override("margin_top", KENAR_BOSLUGU + int(ceilf(bosluk.y)))
	_kenar.add_theme_constant_override("margin_right", KENAR_BOSLUGU + int(ceilf(bosluk.z)))
	_kenar.add_theme_constant_override("margin_bottom", KENAR_BOSLUGU + int(ceilf(bosluk.w)))
