class_name SonucPaneli
extends PanelContainer
## Ekranın ortasında zafer ya da kaybetme bildirimi gösterir (bkz. Arayuz.zaferi_goster,
## kaybi_goster, mucadele_sonucunu_goster) ve oyun özetini (OzetGorunumu); mücadelede başlığın
## üstünde yıldızlar da çıkar. Oyunu kilitlemez; "Kapat" ile gizlenir, oyun arka planda sürer.

## "Kapat" düğmesine basıldığında yayılır.
signal kapat_basildi
## Özetteki "Tekrarı izle"ye basıldı; panel kapanır.
signal tekrar_istendi

const DUGME_BOYUTU: Vector2 = Vector2(220.0, 112.0)
const METIN_GENISLIGI: float = 1000.0
const YILDIZ_BOYUTU: float = 88.0

## Mücadele sonucunun yıldızları (yalnızca mücadelede dolu ve görünür).
var _yildizlar: CenterContainer = null
var _baslik: Label = null
var _metin: Label = null
var _ozet: OzetGorunumu = null


func _ready() -> void:
	var dikey: VBoxContainer = VBoxContainer.new()
	dikey.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_3)
	dikey.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(dikey)

	_yildizlar = CenterContainer.new()
	dikey.add_child(_yildizlar)

	_baslik = Bilesenler.baslik("", ArayuzTemasi.YAZI_DEV)
	_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dikey.add_child(_baslik)

	_metin = Bilesenler.ikincil_yazi()
	_metin.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_GOVDE)
	_metin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_metin.custom_minimum_size = Vector2(METIN_GENISLIGI, 0.0)
	dikey.add_child(_metin)

	_ozet = OzetGorunumu.new()
	dikey.add_child(_ozet)
	_ozet.tekrar_istendi.connect(func() -> void:
		Gecis.kapat(self)
		tekrar_istendi.emit())

	var kapat: Button = Bilesenler.birincil_dugme("Kapat", "", DUGME_BOYUTU)
	kapat.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kapat.pressed.connect(func() -> void:
		Gecis.kapat(self)
		kapat_basildi.emit())
	dikey.add_child(kapat)

	hide()


## `yildiz` 0 ya da fazlaysa (mücadele) başlığın üstünde o kadar dolu yıldız gösterilir.
func goster(baslik: String, metin: String, baslik_rengi: Color, ozet: Dictionary, yildiz: int = -1) -> void:
	for cocuk: Node in _yildizlar.get_children():
		cocuk.queue_free()
	_yildizlar.visible = yildiz >= 0
	if yildiz >= 0:
		_yildizlar.add_child(MucadelePaneli.yildiz_sirasi(yildiz, YILDIZ_BOYUTU))
	_ozet.goster(ozet)
	_baslik.text = baslik
	_baslik.add_theme_color_override("font_color", baslik_rengi)
	_metin.text = metin
	show()
