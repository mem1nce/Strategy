class_name BirlikPaneli
extends PanelContainer
## Alt panel: dokunulan bölgedeki, oyuncuya ait tümenleri gösterir. Seçim yokken gizlidir.
##
## Yalnızca oyuncunun kendi tümenlerinin olduğu bir bölgeye dokununca açılır (bkz. main.gd).
## Bayraklı başlık, tür başına simgeli satırlar, ortalama güç çubuğu, ortalama tecrübe (TASARIM 8j)
## ve "başka bölgeye dokun" ipucu. "Yarısını ayır" gösterilen tümenlerin yarısını ayırır; sonraki hedef seçimi yalnızca
## ayrılan yarıyı yürütür. "Tümen kur" (ana düğme), "Fabrika kur" ve "Tahkimat kur" bu bölgede
## üretim sıralar. "Terhis et" (onaylı) gösterilen tümenleri dağıtır: bakımları biter.
## "Komutan" satırı bölgedeki komutanı gösterir; yoksa "Komutan ata" ya da "Komutan tut" düğmesi çıkar
## (TASARIM 8k).

## "Yarısını ayır" düğmesine basıldığında yayılır.
signal yarisini_ayir_basildi
## "Tümen kur" ("tumen"), "Fabrika kur" ("fabrika") ya da "Tahkimat kur" ("tahkimat")
## düğmesine basıldığında yayılır.
signal insa_istendi(tur: String)
## "Terhis et" onaylandığında yayılır.
signal terhis_onaylandi
## "Komutan ata" ("ata") ya da "Komutan tut" ("tut") düğmesine basıldığında yayılır.
signal komutan_istendi(eylem: String)

const DUGME_BOYUTU: Vector2 = Vector2(180.0, 112.0)
const BAYRAK_YUKSEKLIGI: float = 40.0

var _bayrak_yeri: HBoxContainer = null
var _ad: Label = null
var _sayi_rozeti: HBoxContainer = null
var _turler: HBoxContainer = null
var _guc: ProgressBar = null
var _guc_yazisi: Label = null
var _tecrube_yildizlari: HBoxContainer = null
var _tecrube_yazisi: Label = null
var _terhis_onayi: ConfirmationDialog = null
var _gosterilen_sayi: int = 0
var _liman_kur: Button = null
var _komutan_yazisi: Label = null
var _komutan_dugmesi: Button = null
var _komutan_eylemi: String = ""


func _ready() -> void:
	var yatay: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	add_child(yatay)

	var bilgi: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	bilgi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yatay.add_child(bilgi)

	var baslik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	bilgi.add_child(baslik)
	_bayrak_yeri = Bilesenler.sira(0)
	baslik.add_child(_bayrak_yeri)
	_ad = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	baslik.add_child(_ad)
	_sayi_rozeti = Bilesenler.sira(0)
	baslik.add_child(_sayi_rozeti)
	var ipucu: Label = Bilesenler.ikincil_yazi("Yürütmek için hedefe dokun")
	ipucu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ipucu.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ipucu.custom_minimum_size.x = 80.0
	baslik.add_child(ipucu)

	_turler = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	bilgi.add_child(_turler)

	var guc_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	bilgi.add_child(guc_sirasi)
	guc_sirasi.add_child(Simgeler.dugum("ordu", 28.0))
	guc_sirasi.add_child(Bilesenler.ikincil_yazi("Güç"))
	_guc = Bilesenler.ilerleme_cubugu(ArayuzTemasi.BASARI, 14.0)
	_guc.custom_minimum_size.x = 220.0
	guc_sirasi.add_child(_guc)
	_guc_yazisi = Label.new()
	_guc_yazisi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	_guc_yazisi.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	guc_sirasi.add_child(_guc_yazisi)

	var tecrube_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	bilgi.add_child(tecrube_sirasi)
	tecrube_sirasi.add_child(Bilesenler.ikincil_yazi("Tecrübe"))
	_tecrube_yildizlari = Bilesenler.sira(0)
	tecrube_sirasi.add_child(_tecrube_yildizlari)
	_tecrube_yazisi = Label.new()
	_tecrube_yazisi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	_tecrube_yazisi.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	tecrube_sirasi.add_child(_tecrube_yazisi)
	var komutan_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	bilgi.add_child(komutan_sirasi)
	komutan_sirasi.add_child(Bilesenler.ikincil_yazi("Komutan"))
	_komutan_yazisi = Label.new()
	_komutan_yazisi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	_komutan_yazisi.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	_komutan_yazisi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_komutan_yazisi.custom_minimum_size.x = 120.0
	_komutan_yazisi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	komutan_sirasi.add_child(_komutan_yazisi)

	_komutan_dugmesi = Bilesenler.ikincil_dugme("", "", Vector2(120.0, DUGME_BOYUTU.y))
	_komutan_dugmesi.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	_komutan_dugmesi.pressed.connect(func() -> void: komutan_istendi.emit(_komutan_eylemi))
	yatay.add_child(_komutan_dugmesi)
	var ayir: Button = Bilesenler.ikincil_dugme("Yarısını\nayır", "", Vector2(130.0, DUGME_BOYUTU.y))
	ayir.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	ayir.pressed.connect(func() -> void: yarisini_ayir_basildi.emit())
	yatay.add_child(ayir)
	var terhis: Button = Bilesenler.ikincil_dugme("Terhis\net", "", Vector2(120.0, DUGME_BOYUTU.y))
	terhis.theme_type_variation = ArayuzTemasi.TEHLIKE_DUGME
	terhis.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	terhis.pressed.connect(func() -> void:
		_terhis_onayi.dialog_text = Dil.m("%d tümen terhis edilsin mi?\nBakımları biter, harcanan para geri gelmez.") % _gosterilen_sayi
		_terhis_onayi.popup_centered())
	yatay.add_child(terhis)
	_terhis_onayi = ArayuzTemasi.onay_penceresi_olustur()
	_terhis_onayi.confirmed.connect(func() -> void: terhis_onaylandi.emit())
	add_child(_terhis_onayi)
	_liman_kur = InsaDugmeleri.dugme_olustur("liman", DUGME_BOYUTU, insa_istendi)
	yatay.add_child(_liman_kur)
	yatay.add_child(InsaDugmeleri.dugme_olustur("fabrika", DUGME_BOYUTU, insa_istendi))
	yatay.add_child(InsaDugmeleri.dugme_olustur("tahkimat", DUGME_BOYUTU, insa_istendi))
	yatay.add_child(InsaDugmeleri.dugme_olustur("tumen", DUGME_BOYUTU, insa_istendi, true))
	hide()


## Bölgedeki tümenleri gösterir. `birlikler` boş olmamalı (main.gd çağırmadan önce denetler).
## `komutan`: {"komutan": komutan sözlüğü} ya da {"eylem": "ata" | "tut" | "", "bedel": tutma bedeli}.
func goster(bolge: Bolge, birlikler: Array[Birlik], ulke: Ulke, komutan: Dictionary = {}) -> void:
	for cocuk: Node in _bayrak_yeri.get_children():
		cocuk.queue_free()
	_bayrak_yeri.add_child(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	_ad.text = bolge.ad
	for cocuk: Node in _sayi_rozeti.get_children():
		cocuk.queue_free()
	_sayi_rozeti.add_child(Bilesenler.rozet(Dil.m("%d tümen") % birlikler.size(), ArayuzTemasi.VURGU, ArayuzTemasi.VURGU_USTU))
	_gosterilen_sayi = birlikler.size()

	var toplam: float = 0.0
	var tecrube: float = 0.0
	var sayilar: Dictionary[String, int] = {}
	for birlik: Birlik in birlikler:
		toplam += birlik.guc
		tecrube += birlik.tecrube / float(birlikler.size())
		sayilar[birlik.tur] = sayilar.get(birlik.tur, 0) + 1
	for cocuk: Node in _turler.get_children():
		cocuk.queue_free()
	for tur: String in BirlikTurleri.SIRA:
		if sayilar.has(tur):
			var satir: IstatistikSatiri = IstatistikSatiri.new(tur, BirlikTurleri.ad(tur))
			satir.deger_ayarla(str(sayilar[tur]))
			_turler.add_child(satir)
	var oran: float = toplam / maxf(birlikler.size() * 100.0, 1.0)
	_guc.value = clampf(oran, 0.0, 1.0)
	_guc_yazisi.text = "%d" % roundi(toplam)
	var seviye: int = Tecrube.seviye(tecrube)
	for cocuk: Node in _tecrube_yildizlari.get_children():
		cocuk.queue_free()
	for i: int in Tecrube.seviye_sayisi() - 1:
		var dolu: bool = i < seviye
		_tecrube_yildizlari.add_child(Simgeler.dugum("yildiz_dolu" if dolu else "yildiz", 26.0,
				ArayuzTemasi.VURGU if dolu else ArayuzTemasi.SOLUK_YAZI))
	_tecrube_yazisi.text = Tecrube.ad(seviye)
	_komutani_yaz(komutan)
	_liman_kur.visible = InsaDugmeleri.liman_kurulabilir
	show()


func _komutani_yaz(komutan: Dictionary) -> void:
	_komutan_eylemi = str(komutan.get("eylem", ""))
	if komutan.has("komutan"):
		var k: Dictionary = komutan["komutan"]
		_komutan_yazisi.text = Dil.m("%s · %s · %d. seviye") % [Komutanlar.ad(k),
				str(Komutanlar.yetenek(str(k.get("yetenek", ""))).get("ad", "")), int(k.get("seviye", 1))]
		_komutan_eylemi = ""
	else:
		_komutan_yazisi.text = Dil.m("Yok")
	_komutan_dugmesi.visible = _komutan_eylemi != ""
	if _komutan_eylemi == "ata":
		_komutan_dugmesi.text = Dil.m("Komutan\nata")
	elif _komutan_eylemi == "tut":
		_komutan_dugmesi.text = Dil.m("Komutan\ntut (%d)") % int(komutan.get("bedel", 0))
