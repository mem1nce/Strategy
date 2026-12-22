class_name MenuSayfasi
extends MarginContainer
## Ana menünün tam ekran sayfası (STIL.md → Menü sayfası): üstte geri düğmesi, başlık ve sağda isteğe
## bağlı öğeler; altında kalan yeri dolduran `govde`. Koyu zemini AnaMenu çizer (sayfa değişirken
## harita parlamasın). Kenarlar telefonun güvenli alanına göre ayarlanır, çok geniş ekranda içerik
## ortada kalır.

## Geri düğmesine basıldı.
signal geri_istendi

const EN_GENIS: float = 1800.0
const YAN_BOSLUK: float = 60.0
const UST_BOSLUK: float = 24.0
const ALT_BOSLUK: float = 36.0

var baslik: Label = null
## Başlık satırının sağı (ör. sayaç, sekmeler).
var sag_alan: HBoxContainer = null
var govde: VBoxContainer = null


func _init(metin: String = "") -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	add_child(dikey)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	dikey.add_child(ust)
	var geri: Button = Bilesenler.simge_dugmesi("ok_sol")
	geri.pressed.connect(func() -> void: geri_istendi.emit())
	ust.add_child(geri)
	baslik = Bilesenler.baslik(metin, ArayuzTemasi.YAZI_BASLIK + 6)
	baslik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	baslik.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ust.add_child(baslik)
	sag_alan = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	ust.add_child(sag_alan)
	govde = Bilesenler.yigin(ArayuzTemasi.BOSLUK_3)
	govde.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dikey.add_child(govde)


func _ready() -> void:
	get_viewport().size_changed.connect(_kenarlari_ayarla)
	_kenarlari_ayarla()


## Sayfanın değişebilen içeriğini yeniler (kilitler, sayılar); her açılışta ve satın alımdan sonra
## çağrılır. Alt sınıflar gerekirse doldurur.
func yenile() -> void:
	pass


## Sayfayı gösterir (içerik sağdan kayarak belirir).
func ac() -> void:
	Gecis.ac(self, Gecis.Hareket.SAGDAN)


func _kenarlari_ayarla() -> void:
	var bosluk: Vector4 = GuvenliAlan.bosluklar(get_viewport())
	var fazlalik: float = maxf(0.0, (get_viewport_rect().size.x - EN_GENIS) * 0.5)
	add_theme_constant_override("margin_left", ceili(maxf(fazlalik, YAN_BOSLUK + bosluk.x)))
	add_theme_constant_override("margin_right", ceili(maxf(fazlalik, YAN_BOSLUK + bosluk.z)))
	add_theme_constant_override("margin_top", ceili(UST_BOSLUK + bosluk.y))
	add_theme_constant_override("margin_bottom", ceili(ALT_BOSLUK + bosluk.w))
