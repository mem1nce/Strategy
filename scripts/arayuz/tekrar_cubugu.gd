class_name TekrarCubugu
extends AltCubuk
## Oyun tekrarının denetimleri (TASARIM.md 12b, STIL.md): haritanın altında, üstünde ilerleme çubuğu olan
## tek satır. Solda başlık ve tarih; sağda baştan, oynat/duraklat, hız, görüntüyü kaydet ve kapat. Oyun
## durumuna dokunmaz; yalnızca sinyal yayar.

signal bastan_basildi
signal oynat_basildi
signal hiz_basildi
signal kaydet_basildi
signal kapat_basildi

const GENISLIK: float = 1240.0

var _baslik: Label = null
var _tarih: Label = null
var _ilerleme: ProgressBar = null
var _dugmeler: HBoxContainer = null
var _oynat: Button = null
var _hiz: Button = null


func _init() -> void:
	super(GENISLIK)
	_ilerleme = Bilesenler.ilerleme_cubugu()
	icerik.add_child(_ilerleme)
	var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	icerik.add_child(satir)
	var yazilar: VBoxContainer = Bilesenler.yigin(0)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	satir.add_child(yazilar)
	_tarih = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	yazilar.add_child(_tarih)
	_baslik = Bilesenler.ikincil_yazi()
	_baslik.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(_baslik)
	_dugmeler = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	satir.add_child(_dugmeler)
	_simge_ekle("bastan", bastan_basildi)
	_oynat = _simge_ekle("oynat", oynat_basildi, ArayuzTemasi.BIRINCIL_DUGME)
	_oynat.custom_minimum_size.x = 128.0
	_hiz = Bilesenler.ikincil_dugme("", "", Vector2(112.0, ArayuzTemasi.DOKUNMA))
	_hiz.pressed.connect(func() -> void: hiz_basildi.emit())
	_dugmeler.add_child(_hiz)
	var kaydet: Button = Bilesenler.ikincil_dugme("Görüntüyü kaydet", "kamera")
	kaydet.add_theme_constant_override("icon_max_width", 34)
	kaydet.pressed.connect(func() -> void: kaydet_basildi.emit())
	_dugmeler.add_child(kaydet)
	_simge_ekle("kapat", kapat_basildi, ArayuzTemasi.SADE_DUGME)


func _simge_ekle(simge: String, sinyal: Signal, tur: StringName = &"") -> Button:
	var dugme: Button = Bilesenler.simge_dugmesi(simge, tur)
	dugme.pressed.connect(func() -> void: sinyal.emit())
	_dugmeler.add_child(dugme)
	return dugme


## `baslik`: ör. "Türkiye · Tekrar"; `oran`: 0-1 arası ilerleme; `hiz`: 1, 2, 4.
func guncelle(baslik: String, tarih: String, oran: float, oynuyor: bool, hiz: int) -> void:
	_baslik.text = baslik
	_tarih.text = tarih
	_ilerleme.value = clampf(oran, 0.0, 1.0)
	_oynat.icon = Simgeler.doku("duraklat" if oynuyor else "oynat")
	_hiz.text = "%d×" % hiz


## Görüntü kaydedilirken düğmeler gizlenir; başlık, tarih ve çubuk kalır.
func goruntu_modu(acik: bool) -> void:
	_dugmeler.visible = not acik
	if acik:
		mesaji_gizle()
