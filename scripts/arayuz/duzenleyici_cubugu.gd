class_name DuzenleyiciCubugu
extends AltCubuk
## Harita düzenleme denetimleri (TASARIM.md 5f, STIL.md): haritanın altında tek satır. Solda seçili fırça
## (bayrak, ad, bölge sayısı) ve ne yapılacağı; sağda "Kendi ülken", "Fırça seç", geri al ve "Bitir".
## "Kendi ülken" penceresi de bu katmandadır. Oyun durumuna dokunmaz; yalnızca sinyal yayar.

signal kendi_ulken_tamam(ad: String, renk: Color, bayrak: Dictionary)
signal firca_sec_basildi
signal geri_al_basildi
signal bitti_basildi

const GENISLIK: float = 1480.0
const BAYRAK_YUKSEKLIGI: float = 54.0

var _satir: HBoxContainer = null
var _isaret: Control = null
var _firca: Label = null
var _ipucu: Label = null
var _firca_sec: Button = null
var _geri_al: Button = null
var _pencere_yeri: ModalYeri = null
var _panel: KendiUlkenPaneli = null


func _init() -> void:
	super(GENISLIK)
	_satir = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	icerik.add_child(_satir)
	var yazilar: VBoxContainer = Bilesenler.yigin(0)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	_satir.add_child(yazilar)
	_firca = Bilesenler.baslik("", ArayuzTemasi.YAZI_GOVDE)
	_firca.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(_firca)
	_ipucu = Bilesenler.aciklama("", ArayuzTemasi.YAZI_MINIK + 1)
	yazilar.add_child(_ipucu)

	var kendi: Button = Bilesenler.ikincil_dugme("Kendi ülken", "baskent")
	kendi.pressed.connect(_paneli_ac)
	_satir.add_child(kendi)
	_firca_sec = Bilesenler.ikincil_dugme("Fırça seç", "renk")
	_firca_sec.pressed.connect(func() -> void: firca_sec_basildi.emit())
	_satir.add_child(_firca_sec)
	_geri_al = Bilesenler.simge_dugmesi("geri_al", &"")
	_geri_al.pressed.connect(func() -> void: geri_al_basildi.emit())
	_satir.add_child(_geri_al)
	var bitti: Button = Bilesenler.birincil_dugme("Bitir", "", Vector2(180.0, ArayuzTemasi.DOKUNMA))
	bitti.pressed.connect(func() -> void: bitti_basildi.emit())
	_satir.add_child(bitti)

	_pencere_yeri = ModalYeri.new()
	_pencere_yeri.theme = ArayuzTemasi.olustur()
	add_child(_pencere_yeri)
	_panel = KendiUlkenPaneli.new()
	_panel.hide()
	_pencere_yeri.ekle(_panel)
	_panel.vazgec_basildi.connect(_paneli_kapat)
	_panel.tamam_basildi.connect(func(ad: String, renk: Color, bayrak: Dictionary) -> void:
		_paneli_kapat()
		kendi_ulken_tamam.emit(ad, renk, bayrak))


## Fırçayı gösterir (`ulke` null ise henüz seçilmedi). `bolge_sayisi`: fırçanın bölge sayısı.
func firca_goster(ulke: Ulke, bolge_sayisi: int) -> void:
	if ulke == null:
		_isareti_koy(Bilesenler.simge_karosu("renk", ArayuzTemasi.IKINCIL_YAZI))
		_firca.text = "Haritayı düzenle"
		_ipucu.text = "Önce \"Kendi ülken\"e bas ya da fırça seç."
		return
	_isareti_koy(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	_firca.text = Dil.m("%s · %d bölge") % [ulke.ad, bolge_sayisi]
	_ipucu.text = Dil.m("Bir bölgeye dokun: %s ülkesine geçer.") % ulke.ad


func _isareti_koy(isaret: Control) -> void:
	if _isaret != null:
		_isaret.queue_free()
	_isaret = isaret
	_satir.add_child(isaret)
	_satir.move_child(isaret, 0)


## Fırça seçilirken ipucu değişir.
func firca_seciliyor() -> void:
	_ipucu.text = "Fırçası olacak ülkenin bir bölgesine dokun."


## `serbest`: serbest mod açık mı (değilse "Fırça seç" kilitli görünür).
func dugmeleri_ayarla(serbest: bool, geri_alinabilir: bool) -> void:
	_firca_sec.icon = Simgeler.doku("renk" if serbest else "kilit")
	_geri_al.disabled = not geri_alinabilir


## "Kendi ülken" penceresi açık mı (geri tuşu önce onu kapatır).
func panel_acik_mi() -> bool:
	return Gecis.acik_mi(_panel)


func paneli_kapat() -> void:
	_paneli_kapat()


## Paneli var olan tanımla açar (bkz. HaritaDuzeni.ozel).
func paneli_doldur(ozel: Dictionary) -> void:
	_panel.doldur(ozel)


func _paneli_ac() -> void:
	_panel.yenile()
	kart.hide()
	Gecis.ac(_panel)


func _paneli_kapat() -> void:
	Gecis.kapat(_panel)
	kart.show()
