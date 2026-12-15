class_name FiloPaneli
extends PanelContainer
## Alt panel: haritada oyuncunun filo kartına dokununca açılır (TASARIM.md 8b, STIL.md). Bayraklı
## başlık (kıyı bölgesinin adı, filo sayısı rozeti, ipucu), ortalama güç çubuğu, "Yarısını ayır"
## ve "Terhis et" (onaylı). Kart açıkken bir kıyı bölgesine dokunmak gitme emridir (bkz. main.gd).

signal yarisini_ayir_basildi
signal terhis_onaylandi

const DUGME_BOYUTU: Vector2 = Vector2(170.0, 112.0)
const BAYRAK_YUKSEKLIGI: float = 40.0

var _bayrak_yeri: HBoxContainer = null
var _ad: Label = null
var _sayi_yeri: HBoxContainer = null
var _guc: ProgressBar = null
var _guc_yazisi: Label = null
var _durum: Label = null
var _terhis_onayi: ConfirmationDialog = null
var _gosterilen_sayi: int = 0


func _ready() -> void:
	var yatay: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	add_child(yatay)
	var bilgi: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	bilgi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yatay.add_child(bilgi)

	var baslik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	bilgi.add_child(baslik)
	_bayrak_yeri = Bilesenler.sira(0)
	baslik.add_child(_bayrak_yeri)
	baslik.add_child(Simgeler.dugum("gemi", 34.0, ArayuzTemasi.VURGU))
	_ad = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	baslik.add_child(_ad)
	_sayi_yeri = Bilesenler.sira(0)
	baslik.add_child(_sayi_yeri)
	var ipucu: Label = Bilesenler.ikincil_yazi("Gitmek için bir kıyı bölgesine dokun")
	ipucu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ipucu.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ipucu.custom_minimum_size.x = 120.0
	baslik.add_child(ipucu)

	var guc_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	bilgi.add_child(guc_sirasi)
	guc_sirasi.add_child(Simgeler.dugum("gemi", 28.0))
	guc_sirasi.add_child(Bilesenler.ikincil_yazi("Güç"))
	_guc = Bilesenler.ilerleme_cubugu(ArayuzTemasi.BASARI, 14.0)
	_guc.custom_minimum_size.x = 220.0
	guc_sirasi.add_child(_guc)
	_guc_yazisi = Label.new()
	_guc_yazisi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	_guc_yazisi.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	guc_sirasi.add_child(_guc_yazisi)
	_durum = Bilesenler.ikincil_yazi()
	bilgi.add_child(_durum)

	var ayir: Button = Bilesenler.ikincil_dugme("Yarısını\nayır", "", DUGME_BOYUTU)
	ayir.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	ayir.pressed.connect(func() -> void: yarisini_ayir_basildi.emit())
	yatay.add_child(ayir)
	var terhis: Button = Bilesenler.ikincil_dugme("Terhis\net", "", DUGME_BOYUTU)
	terhis.theme_type_variation = ArayuzTemasi.TEHLIKE_DUGME
	terhis.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	terhis.pressed.connect(func() -> void:
		_terhis_onayi.dialog_text = Dil.m("%d filo terhis edilsin mi?\nBakımları biter, harcanan para geri gelmez.") % _gosterilen_sayi
		_terhis_onayi.popup_centered())
	yatay.add_child(terhis)
	_terhis_onayi = ArayuzTemasi.onay_penceresi_olustur()
	_terhis_onayi.confirmed.connect(func() -> void: terhis_onaylandi.emit())
	add_child(_terhis_onayi)
	hide()


## `durum`: alt satırda yazacak kısa bilgi (ör. "Deniz muharebesi sürüyor", "Abluka: Yunanistan").
func goster(bolge: Bolge, filolar: Array[Filo], ulke: Ulke, durum: String) -> void:
	for cocuk: Node in _bayrak_yeri.get_children():
		cocuk.queue_free()
	_bayrak_yeri.add_child(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	_ad.text = Dil.m("%s açıkları") % bolge.ad
	for cocuk: Node in _sayi_yeri.get_children():
		cocuk.queue_free()
	_sayi_yeri.add_child(Bilesenler.rozet(Dil.m("%d filo") % filolar.size(), ArayuzTemasi.VURGU, ArayuzTemasi.VURGU_USTU))
	_gosterilen_sayi = filolar.size()
	var toplam: float = 0.0
	for filo: Filo in filolar:
		toplam += filo.guc
	_guc.value = clampf(toplam / maxf(filolar.size() * 100.0, 1.0), 0.0, 1.0)
	_guc_yazisi.text = "%d" % roundi(toplam)
	_durum.text = durum
	_durum.visible = durum != ""
	show()
