class_name BirlikPaneli
extends AltPanel
## Alt sayfa: dokunulan bölgedeki, oyuncuya ait tümenleri gösterir ("Ordu" sekmesi). Seçim yokken
## gizlidir.
##
## Yalnızca oyuncunun kendi tümenlerinin olduğu bir bölgeye dokununca açılır (bkz. main.gd). Açıkken
## başka bir bölgeye dokunmak yürüyüş emridir; "Bölge" sekmesine geçince bölgenin bilgileri ve inşa
## düğmeleri görünür. Karolar: özgün birim (altta gücünün açıklaması; TASARIM 8p) ve tür başına tümen
## sayısı, güç, ortalama tecrübe (TASARIM 8j), komutan (TASARIM 8k). "Yarısını ayır" gösterilen
## tümenlerin yarısını ayırır; sonraki hedef seçimi yalnızca ayrılan yarıyı yürütür. "Terhis et" (onaylı)
## gösterilen tümenleri dağıtır: bakımları biter.

## "Yarısını ayır" düğmesine basıldığında yayılır.
signal yarisini_ayir_basildi
## "Tümen kur" düğmesine basıldığında ("tumen" ile) yayılır.
signal insa_istendi(tur: String)
## "Terhis et" onaylandığında yayılır.
signal terhis_onaylandi
## "Komutan ata" ("ata") ya da "Komutan tut" ("tut") düğmesine basıldığında yayılır.
signal komutan_istendi(eylem: String)

var _karolar: HFlowContainer = null
## Tür karoları (her gösterimde yeniden kurulur; akışın başında dururlar).
var _tur_karolari: Array[IstatistikKarosu] = []
var _guc_yazisi: Label = null
var _guc: ProgressBar = null
var _tecrube_yildizlari: HBoxContainer = null
var _tecrube_yazisi: Label = null
var _komutan: IstatistikKarosu = null
var _komutan_dugmesi: EylemDugmesi = null
var _komutan_eylemi: String = ""
var _terhis_onayi: OnayPenceresi = null
var _gosterilen_sayi: int = 0
## Özgün tümen varsa altta tek satır açıklaması.
var _ozgun_satiri: HBoxContainer = null
var _ozgun_yazisi: Label = null


func _ready() -> void:
	sekmeleri_kur([["Ordu", "ordu"], ["Bölge", "alan"]], 0)
	_karolar = karo_akisi()
	bilgi.add_child(_karolar)
	_guc_karosunu_kur(_karolar)
	_tecrube_karosunu_kur(_karolar)
	_komutan = IstatistikKarosu.new("komutan", "Komutan", 300.0)
	_karolar.add_child(_komutan)
	_ozgun_satiri = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	_ozgun_satiri.add_child(Simgeler.dugum("yildiz_dolu", 24.0, ArayuzTemasi.VURGU))
	_ozgun_yazisi = Bilesenler.aciklama()
	_ozgun_satiri.add_child(_ozgun_yazisi)
	bilgi.add_child(_ozgun_satiri)

	_komutan_dugmesi = EylemDugmesi.new("Komutan ata", "komutan")
	_komutan_dugmesi.pressed.connect(func() -> void: komutan_istendi.emit(_komutan_eylemi))
	eylemler.add_child(_komutan_dugmesi)
	var ayir: EylemDugmesi = EylemDugmesi.new("Yarısını ayır", "ayir")
	ayir.pressed.connect(func() -> void: yarisini_ayir_basildi.emit())
	eylemler.add_child(ayir)
	var terhis: EylemDugmesi = EylemDugmesi.new("Terhis et", "terhis", ArayuzTemasi.TEHLIKE_DUGME)
	terhis.pressed.connect(func() -> void:
		_terhis_onayi.sor(Dil.adet("%d tümen terhis edilsin mi?\nBakımları biter, harcanan para geri gelmez.", _gosterilen_sayi)))
	eylemler.add_child(terhis)
	_terhis_onayi = OnayPenceresi.new("Terhis", "Terhis et", true)
	_terhis_onayi.onaylandi.connect(func() -> void: terhis_onaylandi.emit())
	add_child(_terhis_onayi)
	eylemler.add_child(InsaDugmeleri.dugme_olustur("tumen", insa_istendi, true))


## "Güç" karosu: sayının altında ortalama güç çubuğu.
func _guc_karosunu_kur(yer: Container) -> void:
	var karo: IstatistikKarosu = IstatistikKarosu.new("muharebe", "Toplam güç", 230.0)
	_guc_yazisi = karo.deger
	yer.add_child(karo)
	_guc = Bilesenler.ilerleme_cubugu(ArayuzTemasi.BASARI, 8.0)
	karo.deger.get_parent().add_child(_guc)


## "Tecrübe" karosu: yıldızlar ve seviyenin adı.
func _tecrube_karosunu_kur(yer: Container) -> void:
	var karo: IstatistikKarosu = IstatistikKarosu.new("basarim", "Tecrübe", 230.0)
	_tecrube_yazisi = karo.deger
	yer.add_child(karo)
	_tecrube_yildizlari = Bilesenler.sira(0)
	_tecrube_yildizlari.mouse_filter = Control.MOUSE_FILTER_IGNORE
	karo.deger.get_parent().get_parent().add_child(_tecrube_yildizlari)


## Bölgedeki tümenleri gösterir. `birlikler` boş olmamalı (main.gd çağırmadan önce denetler).
## `komutan`: {"komutan": komutan sözlüğü} ya da {"eylem": "ata" | "tut" | "", "bedel": tutma bedeli}.
func goster(bolge: Bolge, birlikler: Array[Birlik], ulke: Ulke, komutan: Dictionary = {}) -> void:
	basligi_yaz(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI), bolge.ad, "Yürütmek için haritada hedefe dokun")
	rozetler.add_child(Bilesenler.rozet(Dil.adet("%d tümen", birlikler.size()), ArayuzTemasi.VURGU))
	_gosterilen_sayi = birlikler.size()

	var toplam: float = 0.0
	var tecrube: float = 0.0
	var sayilar: Dictionary[String, int] = {}
	for birlik: Birlik in birlikler:
		toplam += birlik.guc
		tecrube += birlik.tecrube / float(birlikler.size())
		var karo_turu: String = Ozgun.SECIM if birlik.ozgun else birlik.tur
		sayilar[karo_turu] = sayilar.get(karo_turu, 0) + 1
	for karo: IstatistikKarosu in _tur_karolari:
		_karolar.remove_child(karo)
		karo.queue_free()
	_tur_karolari = []
	if sayilar.has(Ozgun.SECIM):
		_tur_karosu_ekle("yildiz_dolu", Ozgun.birim_adi(ulke.id), sayilar[Ozgun.SECIM], ArayuzTemasi.VURGU)
		_ozgun_yazisi.text = Dil.m("%s: gücü +%%%d, %s") % [Ozgun.birim_adi(ulke.id), roundi(Ozgun.guc_payi() * 100.0),
				Ozgun.ozellik_metni(Ozgun.birim_ozelligi(ulke.id))]
	_ozgun_satiri.visible = sayilar.has(Ozgun.SECIM)
	for tur: String in BirlikTurleri.SIRA:
		if sayilar.has(tur):
			_tur_karosu_ekle(tur, BirlikTurleri.ad(tur), sayilar[tur])
	_guc.value = clampf(toplam / maxf(birlikler.size() * 100.0, 1.0), 0.0, 1.0)
	_guc_yazisi.text = "%d" % roundi(toplam)
	var seviye: int = Tecrube.seviye(tecrube)
	Bilesenler.bosalt(_tecrube_yildizlari)
	for i: int in Tecrube.seviye_sayisi() - 1:
		var dolu: bool = i < seviye
		_tecrube_yildizlari.add_child(Simgeler.dugum("yildiz_dolu" if dolu else "yildiz", 24.0,
				ArayuzTemasi.VURGU if dolu else ArayuzTemasi.SOLUK_YAZI))
	_tecrube_yazisi.text = Tecrube.ad(seviye)
	_komutani_yaz(komutan)
	Gecis.ac_gizliyse(self, Gecis.Hareket.ALTTAN)


func _tur_karosu_ekle(simge: String, ad_metni: String, sayi: int, renk: Color = ArayuzTemasi.IKINCIL_YAZI) -> void:
	var karo: IstatistikKarosu = IstatistikKarosu.new(simge, ad_metni, IstatistikKarosu.EN_DAR, renk)
	karo.deger_ayarla(Dil.adet("%d tümen", sayi))
	_karolar.add_child(karo)
	_karolar.move_child(karo, _tur_karolari.size())
	_tur_karolari.append(karo)


func _komutani_yaz(komutan: Dictionary) -> void:
	_komutan_eylemi = str(komutan.get("eylem", ""))
	if komutan.has("komutan"):
		var k: Dictionary = komutan["komutan"]
		_komutan.deger_ayarla(Dil.m("%s · %s · %d. seviye") % [Komutanlar.ad(k),
				str(Komutanlar.yetenek(str(k.get("yetenek", ""))).get("ad", "")), int(k.get("seviye", 1))])
		_komutan_eylemi = ""
	else:
		_komutan.deger_ayarla("Yok", ArayuzTemasi.IKINCIL_YAZI)
	_komutan_dugmesi.visible = _komutan_eylemi != ""
	if _komutan_eylemi == "ata":
		_komutan_dugmesi.adi_yaz("Komutan ata")
		_komutan_dugmesi.alt_satiri_yaz("")
	elif _komutan_eylemi == "tut":
		_komutan_dugmesi.adi_yaz("Komutan tut")
		_komutan_dugmesi.alt_satiri_yaz("", str(int(komutan.get("bedel", 0))))
