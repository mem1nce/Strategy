class_name BolgePaneli
extends AltPanel
## Alt sayfa: dokunulan bölgenin ve ülkesinin bilgilerini gösterir. Seçim yokken gizlidir.
##
## İki görünümü vardır (STIL.md):
## - Bölge görünümü: bayraklı başlık (bölge adı, başkent / ilişki rozetleri, ülke ve kıta),
##   istatistik karoları, bölgede özgün bina varsa kartı (seninse "Geliştir" düğmesiyle), ülke bonusu ve
##   sağda eylemler. "Komşular" karosu bir düğmedir: ülkenin komşularını haritada vurgular; sayıları
##   haritadaki vurgu renkleriyle yazar.
## - Ülke seçimi (oyuncu henüz ülkesini seçmediyse): bayrak, ülke adı, nüfus / sanayi / ordu
##   çubukları (dünyadaki en büyüğe göre), özgün birim ve bina kartları ve tek ana düğme "Bu ülkeyle oyna".
## Her görünümde en çok bir düğme birincildir (vurgu renginde).

## "Bu ülkeyle oyna" düğmesine basıldığında, gösterilen bölgenin ülkesinin id'siyle yayılır.
signal oyna_basildi(ulke_id: String)
## "Komşular" karosu açılıp kapandığında yayılır.
signal komsular_degisti(acik: bool)
## "Savaş ilan et" onaylandığında, gösterilen bölgenin ülkesinin id'siyle yayılır.
signal savas_istendi(ulke_id: String)
## "Barış teklif et" düğmesine basıldığında, gösterilen bölgenin ülkesinin id'siyle yayılır.
signal baris_istendi(ulke_id: String)
## "Hava görevi" (geri: false) ya da "Kanatları geri çağır" (geri: true) basıldı.
signal hava_istendi(geri: bool)
## "Tümen kur" ("tumen"), "Fabrika" ("fabrika"), "Tahkimat" ("tahkimat"), "Yol" ("yol"), "Liman"
## ("liman") ya da özgün binanın "Geliştir" ("ozgun_bina") düğmesine basıldığında yayılır.
signal insa_istendi(tur: String)
## Yabancı ülkenin "Diplomasi" düğmesi basıldı (ittifak, pakt, ticaret, ambargo orada).
signal diplomasi_istendi(ulke_id: String)

const ANA_DUGME_BOYUTU: Vector2 = Vector2(220.0, 132.0)
const OYNA_DUGMESI_BOYUTU: Vector2 = Vector2(330.0, 104.0)
const BUYUK_BAYRAK_YUKSEKLIGI: float = 60.0
const CUBUK_KAROSU_GENISLIGI: float = 270.0
const KOMSU_KAROSU_BOYUTU: Vector2 = Vector2(300.0, 72.0)
const GELISTIR_BOYUTU: Vector2 = Vector2(150.0, 96.0)

var _ulke_id: String = ""
var _ulke_adi: String = ""

var _karolar: HFlowContainer = null
var _nufus: IstatistikKarosu = null
var _gsyh: IstatistikKarosu = null
var _birlikler: IstatistikKarosu = null
var _tahkimat: IstatistikKarosu = null
var _arazi: IstatistikKarosu = null
var _isyan: IstatistikKarosu = null
var _hava_satiri: IstatistikKarosu = null
## "Komşular" karosu: basılıyken komşular haritada vurgulu.
var _komsular: Button = null
var _kara: Label = null
var _deniz: Label = null

var _cubuk_sirasi: HBoxContainer = null
## Seçim görünümündeki çubuklar: ad -> [ProgressBar, değer Label].
var _cubuklar: Dictionary[String, Array] = {}
var _bonus: Label = null
## Ülke seçiminde birim ve bina, bölge görünümünde yalnızca bina kartı görünür.
var _ozgun_sirasi: HBoxContainer = null
var _ozgun_birim: OzgunKarti = null
var _ozgun_bina: OzgunKarti = null

var _oyna: Button = null
## Gösterilen bölge kıta seferinin dışında mı (TASARIM 5e): "Sefer dışı" rozeti, diplomasi yok.
var _sefer_disi: bool = false
var _savas: EylemDugmesi = null
var _savas_onayi: OnayPenceresi = null
var _baris: EylemDugmesi = null
var _diplomasi: EylemDugmesi = null
var _hava: EylemDugmesi = null
var _hava_geri: bool = false
## Kendi bölgendeki inşa düğmeleri: tür -> düğme.
var _insa: Dictionary[String, EylemDugmesi] = {}


func _ready() -> void:
	sekmeleri_kur([["Ordu", "ordu"], ["Bölge", "alan"]], 1)
	_karolari_kur()
	_cubuklari_kur()
	_ozgun_kartlarini_kur()
	_bonus = _bonus_satiri()
	_eylemleri_kur()


func _karolari_kur() -> void:
	_karolar = karo_akisi()
	bilgi.add_child(_karolar)
	_nufus = IstatistikKarosu.new("nufus", "Nüfus")
	_gsyh = IstatistikKarosu.new("para", "Ülke GSYH")
	_birlikler = IstatistikKarosu.new("ordu", "Birlikler", 212.0)
	_arazi = IstatistikKarosu.new("dag", "Arazi")
	_tahkimat = IstatistikKarosu.new("tahkimat", "Tahkimat")
	_isyan = IstatistikKarosu.new("savas", "İsyan")
	_hava_satiri = IstatistikKarosu.new("ucak", "Hava")
	for karo: IstatistikKarosu in [_nufus, _gsyh, _birlikler, _arazi, _tahkimat, _isyan, _hava_satiri]:
		_karolar.add_child(karo)
	_komsu_karosunu_kur()


## Düğme olarak çalışan karo: "Komşu ülkeler / 6 kara · 2 deniz" ve sağında göz simgesi.
func _komsu_karosunu_kur() -> void:
	_komsular = GenisDugme.new("", "", KOMSU_KAROSU_BOYUTU)
	_komsular.toggle_mode = true
	_komsular.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_komsular.size_flags_vertical = Control.SIZE_FILL
	_komsular.toggled.connect(func(acik: bool) -> void: komsular_degisti.emit(acik))
	_karolar.add_child(_komsular)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	sira.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sira.offset_left = ArayuzTemasi.BOSLUK_2
	sira.offset_right = -ArayuzTemasi.BOSLUK_2
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_komsular.add_child(sira)
	sira.add_child(Simgeler.dugum("diplomasi", 32.0))
	var yazilar: VBoxContainer = Bilesenler.yigin(-2)
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sira.add_child(yazilar)
	var etiket: Label = Label.new()
	etiket.text = "Komşu ülkeler"
	etiket.theme_type_variation = ArayuzTemasi.MINIK_YAZI_TURU
	etiket.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI)
	yazilar.add_child(etiket)
	var sayilar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sayilar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yazilar.add_child(sayilar)
	_kara = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_KUCUK, HaritaGorunumu.KARA_KOMSUSU_RENGI)
	sayilar.add_child(_kara)
	_deniz = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_KUCUK, HaritaGorunumu.DENIZ_GECISI_RENGI)
	sayilar.add_child(_deniz)
	sira.add_child(Simgeler.dugum("goz", 30.0))


func _cubuklari_kur() -> void:
	_cubuk_sirasi = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	bilgi.add_child(_cubuk_sirasi)
	for tanim: Array in [["nufus", "Nüfus", ArayuzTemasi.BILGI], ["sanayi", "Sanayi", ArayuzTemasi.VURGU],
			["ordu", "Ordu", ArayuzTemasi.BASARI]]:
		var kart: PanelContainer = Bilesenler.kart()
		kart.custom_minimum_size.x = CUBUK_KAROSU_GENISLIGI
		kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cubuk_sirasi.add_child(kart)
		var yigin: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1 + 4)
		kart.add_child(yigin)
		var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
		yigin.add_child(ust)
		ust.add_child(Simgeler.dugum(tanim[0], 28.0))
		var etiket: Label = Bilesenler.ikincil_yazi(tanim[1])
		etiket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ust.add_child(etiket)
		var deger: Label = Bilesenler.deger_yazisi()
		ust.add_child(deger)
		var cubuk: ProgressBar = Bilesenler.ilerleme_cubugu(tanim[2])
		yigin.add_child(cubuk)
		_cubuklar[tanim[0]] = [cubuk, deger]


func _ozgun_kartlarini_kur() -> void:
	_ozgun_sirasi = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	bilgi.add_child(_ozgun_sirasi)
	_ozgun_birim = OzgunKarti.new()
	_ozgun_sirasi.add_child(_ozgun_birim)
	_ozgun_bina = OzgunKarti.new()
	_ozgun_sirasi.add_child(_ozgun_bina)
	_insa["ozgun_bina"] = InsaDugmeleri.dugme_olustur("ozgun_bina", insa_istendi, false, GELISTIR_BOYUTU)
	_ozgun_bina.sira.add_child(_insa["ozgun_bina"])


## Özgün binanın kartı; `ust` boşsa "Özgün bina · 1/3" yazar.
func _binayi_goster(ulke_id: String, seviye: int, ust: String = "") -> void:
	_ozgun_bina.goster(OzgunModeller.bina(ulke_id, seviye),
			ust if ust != "" else Dil.m("Özgün bina · %d/%d") % [seviye, Ozgun.bina_azami_seviye()],
			Ozgun.bina_adi(ulke_id), Ozgun.etki_metni(Ozgun.bina_etkisi(ulke_id), seviye))


func _bonus_satiri() -> Label:
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	sira.add_child(Simgeler.dugum("yildiz_dolu", 24.0, ArayuzTemasi.VURGU))
	var yazi: Label = Bilesenler.aciklama()
	sira.add_child(yazi)
	bilgi.add_child(sira)
	return yazi


func _eylemleri_kur() -> void:
	_hava = EylemDugmesi.new("", "ucak")
	_hava.pressed.connect(func() -> void: hava_istendi.emit(_hava_geri))
	_hava.hide()
	eylemler.add_child(_hava)
	_diplomasi = EylemDugmesi.new("Diplomasi", "ittifak", &"", ANA_DUGME_BOYUTU)
	_diplomasi.pressed.connect(func() -> void: diplomasi_istendi.emit(_ulke_id))
	eylemler.add_child(_diplomasi)
	_savas = EylemDugmesi.new("Savaş ilan et", "savas", ArayuzTemasi.TEHLIKE_ANA_DUGME, ANA_DUGME_BOYUTU)
	_savas.pressed.connect(_savas_basildi)
	eylemler.add_child(_savas)
	_savas_onayi = OnayPenceresi.new("Savaş ilanı", "Savaş ilan et", true)
	_savas_onayi.onaylandi.connect(func() -> void: savas_istendi.emit(_ulke_id))
	add_child(_savas_onayi)
	_baris = EylemDugmesi.new("Barış teklif et", "baris", ArayuzTemasi.BIRINCIL_DUGME, ANA_DUGME_BOYUTU)
	_baris.pressed.connect(func() -> void: baris_istendi.emit(_ulke_id))
	eylemler.add_child(_baris)
	for tur: String in ["liman", "yol", "tahkimat", "fabrika", "tumen"]:
		_insa[tur] = InsaDugmeleri.dugme_olustur(tur, insa_istendi, tur == "tumen")
		eylemler.add_child(_insa[tur])
	_oyna = Bilesenler.birincil_dugme("Bu ülkeyle oyna", "oynat", OYNA_DUGMESI_BOYUTU)
	_oyna.pressed.connect(func() -> void: oyna_basildi.emit(_ulke_id))
	eylemler.add_child(_oyna)


## Bölgenin ve ülkesinin bilgilerini gösterir. Bölge null ise paneli gizler.
## `insa_dugmeleri_gorunur`, bölge oyuncunun kendi bölgesiyse true verilir. `ulke_ozeti`
## yalnızca ülke seçiminde verilir (bkz. main.gd, _ulke_ozeti). `ordulu`: bölgede oyuncunun tümenleri
## var, başlıkta "Ordu" sekmesine dönülebilir.
func goster(bolge: Bolge, dunya: Dunya, oyna_dugmesi_gorunur: bool,
		savas_dugmesi_gorunur: bool = false, baris_dugmesi_gorunur: bool = false,
		insa_dugmeleri_gorunur: bool = false, ulke_ozeti: Dictionary = {}, sefer_disi: bool = false,
		ordulu: bool = false) -> void:
	_sefer_disi = sefer_disi
	if bolge == null:
		_ulke_id = ""
		Gecis.kapat(self)
		return
	var ulke: Ulke = dunya.bolgenin_sahibi(bolge.id)
	_ulke_id = ulke.id
	_ulke_adi = ulke.ad
	var secim: bool = oyna_dugmesi_gorunur
	sekmeleri_goster(ordulu)
	_karolar.visible = not secim
	_cubuk_sirasi.visible = secim
	ad.theme_type_variation = ArayuzTemasi.GOSTERIS_YAZISI if secim else ArayuzTemasi.BASLIK_YAZISI
	ArayuzTemasi.yazi_ayarla(ad, 40 if secim else ArayuzTemasi.YAZI_ALT_BASLIK)
	if secim:
		_secimi_doldur(ulke, bolge, ulke_ozeti)
	else:
		_bolgeyi_doldur(ulke, bolge, insa_dugmeleri_gorunur, savas_dugmesi_gorunur or baris_dugmesi_gorunur,
				baris_dugmesi_gorunur)
		# Ülkenin komşu ülke sayıları; renkleri haritadaki vurgunun renkleridir.
		var komsular: Dictionary[String, Array] = dunya.komsu_ulkeler(ulke.id)
		_kara.text = Dil.m("%d kara") % komsular["kara"].size()
		_deniz.text = Dil.m("%d deniz") % komsular["deniz"].size()
		_arazi.deger_ayarla(_arazi_metni(dunya.arazi_turu(bolge.id)))
		_isyan.deger_ayarla(Dil.m("%%%d") % ceili(bolge.isyan), ArayuzTemasi.TEHLIKE)
		_isyan.visible = bolge.isyan > 0.0
		_ozgun_birim.hide()
		_ozgun_bina.visible = bolge.ozgun_bina != ""
		if bolge.ozgun_bina != "":
			_binayi_goster(bolge.ozgun_bina, bolge.ozgun_seviye)
	_ozgun_sirasi.visible = _ozgun_birim.visible or _ozgun_bina.visible
	_bonus.text = UlkeBonuslari.metin(ulke.id)
	(_bonus.get_parent() as Control).visible = _bonus.text != ""
	_oyna.visible = oyna_dugmesi_gorunur
	_savas.visible = savas_dugmesi_gorunur
	_baris.visible = baris_dugmesi_gorunur
	for tur: String in _insa:
		_insa[tur].visible = insa_dugmeleri_gorunur and (tur != "liman" or InsaDugmeleri.liman_kurulabilir)
	# Diplomasi düğmesi, oyun içinde yabancı bir ülkenin bölgesinde görünür.
	_diplomasi.visible = not oyna_dugmesi_gorunur and not insa_dugmeleri_gorunur and not sefer_disi
	_hava.visible = false
	Gecis.ac_gizliyse(self, Gecis.Hareket.ALTTAN)


func _bolgeyi_doldur(ulke: Ulke, bolge: Bolge, kendi: bool, yabanci_oyunda: bool, savasta: bool) -> void:
	basligi_yaz(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI), bolge.ad, Dil.m("%s · %s") % [ulke.ad, Dil.m(ulke.kita)])
	if bolge.baskent:
		rozetler.add_child(Bilesenler.rozet("Başkent", ArayuzTemasi.VURGU))
	if _sefer_disi:
		rozetler.add_child(Bilesenler.rozet("Sefer dışı"))
	elif kendi:
		rozetler.add_child(Bilesenler.rozet("Senin", ArayuzTemasi.BASARI))
	elif savasta:
		rozetler.add_child(Bilesenler.rozet("Savaşta", ArayuzTemasi.TEHLIKE))
	elif yabanci_oyunda:
		rozetler.add_child(Bilesenler.rozet("Tarafsız"))
	_nufus.deger_ayarla(Bicim.nufus(bolge.nufus))
	_gsyh.deger_ayarla(Bicim.para(ulke.gsyh_milyon_dolar))
	# Kendi bölgende tahkimat seviyesi zaten inşa düğmesinde yazar.
	_tahkimat.deger_ayarla("%d/%d" % [bolge.tahkimat, InsaDugmeleri.tahkimat_azami])
	_tahkimat.visible = bolge.tahkimat > 0 and not kendi


func _secimi_doldur(ulke: Ulke, bolge: Bolge, ozet: Dictionary) -> void:
	basligi_yaz(Bayraklar.dugum(ulke, BUYUK_BAYRAK_YUKSEKLIGI), ulke.ad,
			Dil.m("%s · Dokunulan bölge: %s") % [Dil.m(ulke.kita), bolge.ad])
	_cubugu_ayarla("nufus", float(ozet.get("nufus_orani", 0.0)), Bicim.nufus(ulke.nufus))
	_cubugu_ayarla("sanayi", float(ozet.get("sanayi_orani", 0.0)), Dil.m("+%s/gün") % Bicim.kisa(float(ozet.get("sanayi", 0.0))))
	_cubugu_ayarla("ordu", float(ozet.get("ordu_orani", 0.0)), Dil.adet("%d tümen", int(ozet.get("tumen", 0))))
	_ozgun_birim.visible = Ozgun.birim_var_mi(ulke.id)
	if _ozgun_birim.visible:
		_ozgun_birim.goster(OzgunModeller.birim(ulke.id, HaritaPaleti.ulke_rengi(ulke)),
				Dil.m("Özgün birim · %s") % BirlikTurleri.ad(Ozgun.birim_turu(ulke.id)),
				Ozgun.birim_adi(ulke.id), Ozgun.ozellik_metni(Ozgun.birim_ozelligi(ulke.id)))
	var bina: String = str(ozet.get("bina", ""))
	_ozgun_bina.visible = bina != ""
	if bina != "":
		_binayi_goster(bina, 1, Dil.m("Özgün bina · %s") % str(ozet.get("bina_yeri", "")))


func _cubugu_ayarla(cubuk: String, oran: float, metin: String) -> void:
	(_cubuklar[cubuk][0] as ProgressBar).value = clampf(oran, 0.0, 1.0)
	(_cubuklar[cubuk][1] as Label).text = metin


## Arazinin kısa adı; dağda savunma payı da yazılır (data/balance.json → "arazi"). Ayrıntı "Nasıl
## oynanır"da.
static func _arazi_metni(tur: String) -> String:
	match tur:
		"dag":
			var arazi: Dictionary = VeriOkuyucu.sozluk_oku("res://data/balance.json").get("arazi", {})
			return Dil.m("Dağ +%%%d") % roundi((float(arazi.get("dag_savunma", 1.3)) - 1.0) * 100.0)
		"col":
			return "Çöl"
	return "Düz"


## Hava karosu (boşsa gizli) ve düğmesi (boşsa gizli; `acik` false ise kapalı); `geri` true ise
## düğme kanatları geri çağırır. main.gd bölge her gösterildiğinde çağırır.
func havayi_ayarla(satir: String, dugme: String, acik: bool, geri: bool) -> void:
	_hava_satiri.deger_ayarla(satir)
	_hava_satiri.visible = satir != ""
	_hava.adi_yaz(dugme.replace("\n", " "))
	_hava.visible = dugme != ""
	_hava.kapali_ayarla(not acik)
	_hava_geri = geri


## Bölgedeki tümenlerin bilgisini yazar (bkz. main.gd: savaş sisi altında görünmeyen bölgede
## "bilinmiyor"). `gorunur` false ise yabancı tahkimat da gizlenir.
func birlikleri_yaz(metin: String, gorunur: bool) -> void:
	_birlikler.deger_ayarla(metin)
	if not gorunur:
		_tahkimat.hide()


func _savas_basildi() -> void:
	_savas_onayi.sor(Dil.m("%s ülkesine savaş ilan etmek istiyor musun?") % _ulke_adi)
