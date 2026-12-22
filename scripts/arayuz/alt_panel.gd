class_name AltPanel
extends PanelContainer
## Ekranın altındaki bilgi sayfasının ortak iskeleti (STIL.md): başlık satırında bayrak ya da simge,
## ad, rozetler, kısa açıklama, isteğe bağlı sekmeler ve kapat düğmesi; altında solda `bilgi`, sağda
## `eylemler`. Bölge, birlik, filo ve geçit panelleri bundan türer. Aynı anda yalnızca biri açıktır.

signal kapat_istendi
## Başlıktaki sekmelerden biri seçildi (bkz. sekmeleri_kur).
signal sekme_istendi(sira: int)

## Geniş ekranda sayfa bundan geniş olmaz; dar ekranda yan sütunların arasına sığar (Arayuz ayarlar).
const AZAMI_GENISLIK: float = 1560.0
const BASLIK_YUKSEKLIGI: float = 64.0
const BAYRAK_YUKSEKLIGI: float = 44.0

var isaret_yeri: HBoxContainer = null
var ad: Label = null
var rozetler: HBoxContainer = null
var alt_yazi: Label = null
var bilgi: VBoxContainer = null
var eylemler: HBoxContainer = null
var _baslik_sirasi: HBoxContainer = null
var _sekmeler: SekmeGrubu = null


func _init() -> void:
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_END
	var kutu: StyleBoxFlat = ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_3)
	kutu.content_margin_top = ArayuzTemasi.BOSLUK_2
	kutu.content_margin_right = ArayuzTemasi.BOSLUK_2
	add_theme_stylebox_override("panel", kutu)
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	add_child(dikey)

	_baslik_sirasi = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	_baslik_sirasi.custom_minimum_size.y = BASLIK_YUKSEKLIGI
	dikey.add_child(_baslik_sirasi)
	isaret_yeri = Bilesenler.sira(0)
	_baslik_sirasi.add_child(isaret_yeri)
	ad = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	_baslik_sirasi.add_child(ad)
	rozetler = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	_baslik_sirasi.add_child(rozetler)
	alt_yazi = Bilesenler.ikincil_yazi()
	alt_yazi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alt_yazi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_baslik_sirasi.add_child(alt_yazi)
	var kapat: Button = GenisDugme.new("", "kapat", Vector2(72.0, 64.0), ArayuzTemasi.SADE_DUGME)
	kapat.pressed.connect(func() -> void: kapat_istendi.emit())
	_baslik_sirasi.add_child(kapat)

	var govde: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	dikey.add_child(govde)
	bilgi = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	bilgi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bilgi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	govde.add_child(bilgi)
	eylemler = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	eylemler.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	govde.add_child(eylemler)
	Gecis.belirmeyi_bagla(self, Gecis.Hareket.ALTTAN)
	hide()


## Başlığa sekmeler koyar; `secili` olan bu panelin kendisidir. Başka sekmeye dokununca
## `sekme_istendi` yayılır.
func sekmeleri_kur(sekmeler: Array, secili: int) -> void:
	_sekmeler = SekmeGrubu.new()
	_sekmeler.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for s: Array in sekmeler:
		var dugme: Button = _sekmeler.ekle(s[0], s[1], Vector2(150.0, 56.0))
		ArayuzTemasi.yazi_ayarla(dugme, ArayuzTemasi.YAZI_KUCUK)
		dugme.add_theme_constant_override("icon_max_width", 28)
	_sekmeler.sec(secili)
	_sekmeler.secildi.connect(func(sira: int) -> void:
		_sekmeler.sec(secili)
		sekme_istendi.emit(sira))
	_baslik_sirasi.add_child(_sekmeler)
	_baslik_sirasi.move_child(_sekmeler, _baslik_sirasi.get_child_count() - 2)


func sekmeleri_goster(gorunur: bool) -> void:
	_sekmeler.visible = gorunur


## Bayrak, ad ve açıklama; rozetler temizlenir (çağıran yenilerini `rozetler`e ekler).
func basligi_yaz(isaret: Control, ad_metni: String, aciklama: String) -> void:
	Bilesenler.bosalt(isaret_yeri)
	isaret_yeri.add_child(isaret)
	ad.text = ad_metni
	alt_yazi.text = aciklama
	Bilesenler.bosalt(rozetler)


## Alt satıra geçen karo sırası.
static func karo_akisi() -> HFlowContainer:
	var akis: HFlowContainer = Bilesenler.akis(ArayuzTemasi.BOSLUK_1)
	akis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return akis
