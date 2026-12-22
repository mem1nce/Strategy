class_name Arayuz
extends CanvasLayer
## Haritanın üstündeki arayüz (STIL.md → Ekranlar). Yerleşim:
##   üstte üst çubuk; solda harita modları ve haberler, sağda araç sütunu; sağ üstte bildirim kartları;
##   altta ortada alt sayfa (bölge, birlik, filo, geçit); ortada açılan paneller (bütçe, ticaret,
##   sıralama…); en üstte arkası karartılmış pencereler (seçim, karar, sonuç) ve kısa ileti.
##
## Paneller ve düğmeler dokunuşu yutar, aralarındaki boşluklar haritaya geçirir. Ortadaki panellerden
## aynı anda yalnızca biri açıktır (bkz. _orta_paneli_hazirla); açıkken alt sayfa gizlenir, bildirim
## kartları daralır.

## Oyuncu "Bu ülkeyle oyna" düğmesine bastığında yayılır.
signal oyna_istendi(ulke_id: String)
## Oyuncu "Komşuları göster" düğmesini açıp kapadığında yayılır.
signal komsular_degisti(acik: bool)
## Oyuncu bölge ya da birlik panelinde "Fabrika kur" / "Tahkimat kur"a bastığında yayılır
## (`tur`: "fabrika" ya da "tahkimat"). "Tümen kur" önce tür seçimini açar.
signal insa_istendi(tur: String)
## Oyuncu tür seçim panelinde bir tümen türü seçtiğinde yayılır.
signal tumen_istendi(birlik_turu: String)
## Oyuncu "Teknoloji" düğmesini açtığında yayılır (güncel veri main.gd'den istenir).
signal teknoloji_istendi
## Oyuncu teknoloji panelinde araştırılabilir bir kutuya dokunduğunda yayılır.
signal arastirma_istendi(dal: String)
## Oyuncu birlik panelinde "Yarısını ayır" düğmesine bastığında yayılır.
signal yarisini_ayir_istendi
## Oyuncu "Savaş ilan et" düğmesini onayladığında, hedef ülkenin id'siyle yayılır.
signal savas_istendi(ulke_id: String)
## Oyuncu "Barış teklif et" düğmesine bastığında, hedef ülkenin id'siyle yayılır.
signal baris_istendi(ulke_id: String)
## Bölge panelinde "Hava görevi" (geri: false) ya da "Kanatları geri çağır" (geri: true).
signal hava_istendi(geri: bool)
## Oyuncu zafer/kaybetme bildirimini kapattığında yayılır.
signal sonuc_kapatildi
## Özetteki (sonuç ekranı ya da Sıralama → Ülkem) "Tekrarı izle"ye basıldı.
signal tekrar_istendi
## Ülke seçiminde "Haritayı düzenle" (TASARIM 5f).
signal duzenle_istendi
## Ülke olayı kartında bir seçenek seçildi (bkz. KararPaneli).
signal karar_secildi(sira: int)
## Oyuncu "Ordu: YZ" düğmesini açıp kapadığında yayılır.
signal yz_yonetimi_degisti(acik: bool)
## Oyuncu "Sıralama" düğmesini açtığında yayılır (güncel veri main.gd'den istenir).
signal siralama_istendi
## "Görevler" açıldı: main.gd özeti hazırlayıp gorevleri_goster() çağırır.
signal gorevler_istendi
## Oyuncu geri tuşundan sonra "Ana menüye dönülsün mü?" sorusunu onayladığında yayılır.
signal menuye_donus_istendi
## Oyuncu bir bildirim kartına dokunduğunda, ilgili bölge id'siyle (yoksa boş) yayılır.
signal bildirime_dokunuldu(bolge_id: String)
## Haritanın sol kenarındaki mod düğmelerinden biri seçildi.
signal harita_modu_degisti(mod: HaritaPaleti.Mod)
## Üst çubuktaki ülke kartına dokunuldu: main.gd bütçe özetini hazırlayıp butceyi_goster() çağırır.
signal butce_istendi
## Bütçe panelinde "Politikalar" (TASARIM 8m).
signal politikalar_istendi
## Politika panelinde bir seçenek onaylandı.
signal politika_secildi(grup_id: String, secenek_id: String)
## Birlik kartındaki "Terhis et" onaylandı.
signal terhis_istendi
## Birlik panelinde "Komutan ata" ("ata") ya da "Komutan tut" ("tut") istendi.
signal komutan_istendi(eylem: String)
## Araç sütunundaki "Ticaret" açıldı: main.gd ticaret özetini hazırlayıp ticareti_goster() çağırır.
signal ticaret_istendi
## Oyuncu bir ülkeye ticaret anlaşması teklif etmek (`teklif` true) ya da onunla anlaşmasını
## bitirmek (false) istedi.
signal ticaret_anlasmasi_istendi(ulke_id: String, teklif: bool)
## Oyuncu gelen bir ticaret teklifini yanıtladı.
signal ticaret_teklifi_yanitlandi(ulke_id: String, kabul: bool)
## Yabancı ülkenin "Diplomasi" düğmesi basıldı: main.gd özeti hazırlayıp diplomasiyi_goster() çağırır.
signal diplomasi_istendi(ulke_id: String)
## Diplomasi panelinde bir düğme basıldı (bkz. DiplomasiPaneli.eylem_istendi).
signal diplomasi_eylemi(ulke_id: String, eylem: String)
## Filo kartında "Yarısını ayır" basıldı / "Terhis et" onaylandı.
signal filo_ayir_istendi
signal filo_terhis_istendi
## Rehber kartında "Anladım" / "Rehberi kapat" basıldı.
signal rehber_anladim
## Haberler düğmesine basıldı; main.gd listeyi hazırlayıp haberleri_goster() çağırır.
signal haberler_istendi
signal rehber_kapat
## Barış panelinde şart değişti ya da "Teklif et" basıldı (bkz. BarisPaneli).
signal baris_sarti_degisti(ulke_id: String, tazminat: int, bolge: int)
signal baris_teklifi_istendi(ulke_id: String, tazminat: int, bolge: int)
## Oyuncu gelen bir pakt ya da ittifak teklifini yanıtladı (`tur`: Diplomasi.PAKT / ITTIFAK).
signal diplomasi_teklifi_yanitlandi(ulke_id: String, tur: String, kabul: bool)
## Oyuncu bir ülkeye ambargo uygulamak (`uygula` true) ya da kaldırmak (false) istedi.
signal ambargo_istendi(ulke_id: String, uygula: bool)
## Alt sayfadaki "Ordu | Bölge" sekmesi değişti (`ordu`: Ordu seçildi).
signal alt_sekme_istendi(ordu: bool)
## Alt sayfanın kapat düğmesine basıldı: seçim kalkar.
signal secim_kapatildi

## Kaybetme başlığının rengi (üzüntü/tehlike).
const KAYBETME_RENGI: Color = ArayuzTemasi.TEHLIKE

## Ekran kenarıyla arayüz arasındaki boşluk (piksel).
const KENAR_BOSLUGU: int = 20
## Kenardaki sütunların (solda modlar, sağda araçlar) arayüz kenarından itibaren kapladığı genişlik;
## alt sayfa ve ortadaki paneller bunların arasında durur.
const YAN_SUTUN: float = 120.0
const SAG_SUTUN: float = 140.0
## Üst çubuğun altından başlayan her şeyin üst kenarı.
const UST_BOSLUK: float = UstCubuk.YUKSEKLIK + 14.0

var _dunya: Dunya = null
var _kenar: MarginContainer = null
## Güvenli alanın içindeki bütün arayüz; öğeler buna çapalanır.
var _alan: Control = null
var _ust_cubuk: UstCubuk = null
var _arac_sutunu: AracSutunu = null
var _alt_yer: VBoxContainer = null
var _orta_yer: CenterContainer = null
var _modal: ModalYeri = null
var _ileti: KisaIleti = null
var _bolge_paneli: BolgePaneli = null
var _birlik_paneli: BirlikPaneli = null
var _gecit_paneli: GecitPaneli = null
var _filo_paneli: FiloPaneli = null
var _sonuc_paneli: SonucPaneli = null
var _karar_paneli: KararPaneli = null
var _siralama_paneli: SiralamaPaneli = null
var _gorev_paneli: GorevPaneli = null
var _haber_paneli: HaberPaneli = null
var _haber_dugmesi: HaberDugmesi = null
var _bildirim_kutusu: BildirimKutusu = null
var _tumen_secim_paneli: TumenSecimPaneli = null
var _teknoloji_paneli: TeknolojiPaneli = null
var _butce_paneli: ButcePaneli = null
var _politika_paneli: PolitikaPaneli = null
var _ticaret_paneli: TicaretPaneli = null
var _diplomasi_paneli: DiplomasiPaneli = null
var _baris_paneli: BarisPaneli = null
var _rehber_karti: RehberKarti = null
var _mucadele_gostergesi: MucadeleGostergesi = null
## Üst ortadaki yığın: mücadele göstergesi ve rehber kartı.
var _ust_orta: VBoxContainer = null
var _serit: SeritPaneli = null
var _mod_secici: HaritaModuSecici = null
## Android geri tuşuyla oyundan ana menüye dönmeden önce sorulan onay.
var _menu_onayi: OnayPenceresi = null


func kur(dunya: Dunya) -> void:
	_dunya = dunya
	var kok: Control = Control.new()
	kok.name = "Kok"
	kok.theme = ArayuzTemasi.olustur()
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(kok)
	_kenar = MarginContainer.new()
	_kenar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kok.add_child(_kenar)
	_alan = Control.new()
	_alan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.add_child(_alan)

	# Çizim sırası: sonra eklenen üsttedir.
	_rehberi_kur()
	_ust_cubugu_kur()
	_yan_sutunlari_kur()
	_alt_sayfayi_kur()
	_bildirimleri_kur()
	_orta_panelleri_kur()
	_pencereleri_kur(kok)
	_serit = SeritPaneli.new()
	kok.add_child(_serit)
	_iletiyi_kur()

	_menu_onayi = OnayPenceresi.new("Ana menü", "Menüye dön")
	_menu_onayi.onaylandi.connect(func() -> void: menuye_donus_istendi.emit())
	kok.add_child(_menu_onayi)

	get_viewport().size_changed.connect(_guvenli_alani_uygula)
	_alan.resized.connect(_alt_genisligi_uygula)
	_guvenli_alani_uygula()
	_alt_genisligi_uygula()


## Rehber kartı ve mücadelenin hedef göstergesi: üst çubuğun altında, ortada (ikisi aynı anda
## görünebilir). Ortadaki paneller onların üstünde açılır.
func _rehberi_kur() -> void:
	var yer: CenterContainer = CenterContainer.new()
	yer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yer.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	yer.offset_top = UST_BOSLUK
	yer.offset_left = YAN_SUTUN
	yer.offset_right = -SAG_SUTUN
	_alan.add_child(yer)
	_ust_orta = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1 + 4)
	_ust_orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yer.add_child(_ust_orta)
	_mucadele_gostergesi = MucadeleGostergesi.new()
	_mucadele_gostergesi.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ust_orta.add_child(_mucadele_gostergesi)
	_rehber_karti = RehberKarti.new()
	_ust_orta.add_child(_rehber_karti)
	_rehber_karti.anladim_basildi.connect(func() -> void: rehber_anladim.emit())
	_rehber_karti.atla_basildi.connect(func() -> void: rehber_kapat.emit())


func _ust_cubugu_kur() -> void:
	_ust_cubuk = UstCubuk.new()
	_ust_cubuk.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_alan.add_child(_ust_cubuk)
	_ust_cubuk.duzenle_istendi.connect(func() -> void: duzenle_istendi.emit())
	_ust_cubuk.butce_istendi.connect(func() -> void:
		if Gecis.acik_mi(_butce_paneli) or Gecis.acik_mi(_politika_paneli):
			_butceyi_kapat()
		else:
			butce_istendi.emit())


## Solda harita modları ve haberler, sağda araçlar (oyuncu ülkesini seçince belirirler).
func _yan_sutunlari_kur() -> void:
	_mod_secici = HaritaModuSecici.new()
	_mod_secici.position.y = UST_BOSLUK
	_mod_secici.hide()
	_alan.add_child(_mod_secici)
	_mod_secici.mod_secildi.connect(func(mod: HaritaPaleti.Mod) -> void: harita_modu_degisti.emit(mod))
	_haber_dugmesi = HaberDugmesi.new()
	_mod_secici.alta_ekle(_haber_dugmesi)
	_haber_dugmesi.basildi.connect(_haber_dugmesine_basildi)

	_arac_sutunu = AracSutunu.new()
	_arac_sutunu.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_arac_sutunu.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_arac_sutunu.offset_top = UST_BOSLUK
	_arac_sutunu.offset_bottom = UST_BOSLUK
	_alan.add_child(_arac_sutunu)
	_arac_sutunu.yz_yonetimi_degisti.connect(func(acik: bool) -> void: yz_yonetimi_degisti.emit(acik))
	_arac_sutunu.siralama_degisti.connect(_siralama_degisti)
	_arac_sutunu.gorevler_degisti.connect(_gorevler_degisti)
	_arac_sutunu.teknoloji_degisti.connect(_teknoloji_degisti)
	_arac_sutunu.ticaret_degisti.connect(func(acik: bool) -> void:
		if acik:
			ticaret_istendi.emit()
		else:
			_ticaret_panelini_kapat())


## Alt sayfa: bölge, birlik, filo ve geçit panelleri aynı yerdedir; biri açılınca ötekiler gizlenir.
func _alt_sayfayi_kur() -> void:
	_alt_yer = Bilesenler.yigin(0)
	_alt_yer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alt_yer.alignment = BoxContainer.ALIGNMENT_END
	_alt_yer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_alan.add_child(_alt_yer)

	_bolge_paneli = BolgePaneli.new()
	_bolge_paneli.oyna_basildi.connect(func(ulke_id: String) -> void: oyna_istendi.emit(ulke_id))
	_bolge_paneli.komsular_degisti.connect(func(acik: bool) -> void: komsular_degisti.emit(acik))
	_bolge_paneli.savas_istendi.connect(func(ulke_id: String) -> void: savas_istendi.emit(ulke_id))
	_bolge_paneli.baris_istendi.connect(func(ulke_id: String) -> void: baris_istendi.emit(ulke_id))
	_bolge_paneli.hava_istendi.connect(func(geri: bool) -> void: hava_istendi.emit(geri))
	_bolge_paneli.insa_istendi.connect(_insa_basildi)
	_bolge_paneli.diplomasi_istendi.connect(func(ulke_id: String) -> void: diplomasi_istendi.emit(ulke_id))

	_birlik_paneli = BirlikPaneli.new()
	_birlik_paneli.yarisini_ayir_basildi.connect(func() -> void: yarisini_ayir_istendi.emit())
	_birlik_paneli.terhis_onaylandi.connect(func() -> void: terhis_istendi.emit())
	_birlik_paneli.komutan_istendi.connect(func(eylem: String) -> void: komutan_istendi.emit(eylem))
	_birlik_paneli.insa_istendi.connect(_insa_basildi)

	_gecit_paneli = GecitPaneli.new()
	_filo_paneli = FiloPaneli.new()
	_filo_paneli.yarisini_ayir_basildi.connect(func() -> void: filo_ayir_istendi.emit())
	_filo_paneli.terhis_onaylandi.connect(func() -> void: filo_terhis_istendi.emit())
	for panel: AltPanel in _alt_paneller():
		_alt_yer.add_child(panel)
		panel.kapat_istendi.connect(func() -> void: secim_kapatildi.emit())
		panel.sekme_istendi.connect(func(sira: int) -> void: alt_sekme_istendi.emit(sira == 0))


func _alt_paneller() -> Array[AltPanel]:
	return [_bolge_paneli, _birlik_paneli, _gecit_paneli, _filo_paneli]


## Alt sayfa yan sütunların arasına sığar; geniş ekranda AltPanel.AZAMI_GENISLIK'ten geniş olmaz.
func _alt_genisligi_uygula() -> void:
	var genislik: float = minf(_alan.size.x - 2.0 * SAG_SUTUN, AltPanel.AZAMI_GENISLIK)
	for panel: AltPanel in _alt_paneller():
		panel.custom_minimum_size.x = genislik


## Bildirim kartları: sağda, araç sütununun solunda.
func _bildirimleri_kur() -> void:
	_bildirim_kutusu = BildirimKutusu.new()
	_bildirim_kutusu.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_bildirim_kutusu.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_bildirim_kutusu.offset_top = UST_BOSLUK
	_bildirim_kutusu.offset_right = -SAG_SUTUN
	_bildirim_kutusu.offset_left = -SAG_SUTUN - BildirimKutusu.GENISLIK
	_alan.add_child(_bildirim_kutusu)
	_bildirim_kutusu.bildirime_dokunuldu.connect(func(bolge_id: String) -> void: bildirime_dokunuldu.emit(bolge_id))
	_bildirim_kutusu.teklif_yanitlandi.connect(func(ulke_id: String, kabul: bool, tur: String) -> void:
		if tur == "ticaret":
			ticaret_teklifi_yanitlandi.emit(ulke_id, kabul)
		else:
			diplomasi_teklifi_yanitlandi.emit(ulke_id, tur, kabul))
	_ust_orta.item_rect_changed.connect(_bildirim_yerini_uygula)


## Bildirimler üst çubuğun altından başlar; mücadele göstergesine ya da rehber kartına (düğmelerine)
## bineceklerse onun altından.
func _bildirim_yerini_uygula() -> void:
	var orta: Rect2 = Rect2((_ust_orta.get_parent() as Control).position + _ust_orta.position, _ust_orta.size)
	var bildirim_solu: float = _alan.size.x - SAG_SUTUN - _bildirim_kutusu.genislik()
	var binerler: bool = orta.has_area() and orta.end.x + ArayuzTemasi.BOSLUK_1 > bildirim_solu
	_bildirim_kutusu.offset_top = orta.end.y + ArayuzTemasi.BOSLUK_1 + 4.0 if binerler else UST_BOSLUK


## Ortadaki paneller: üst çubuğun altında, yan sütunların arasında. Aynı anda yalnızca biri açıktır.
func _orta_panelleri_kur() -> void:
	_orta_yer = CenterContainer.new()
	_orta_yer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_orta_yer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_orta_yer.offset_top = UST_BOSLUK
	_orta_yer.offset_left = SAG_SUTUN
	_orta_yer.offset_right = -SAG_SUTUN
	_alan.add_child(_orta_yer)

	_siralama_paneli = SiralamaPaneli.new()
	_siralama_paneli.tekrar_istendi.connect(func() -> void: tekrar_istendi.emit())
	_siralama_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_gorev_paneli = GorevPaneli.new()
	_gorev_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_haber_paneli = HaberPaneli.new()
	_haber_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_haber_paneli.habere_dokunuldu.connect(func(bolge_id: String) -> void:
		_orta_panelleri_kapat()
		bildirime_dokunuldu.emit(bolge_id))
	_teknoloji_paneli = TeknolojiPaneli.new()
	_teknoloji_paneli.arastirma_istendi.connect(func(dal: String) -> void: arastirma_istendi.emit(dal))
	_teknoloji_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_butce_paneli = ButcePaneli.new()
	_butce_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_butce_paneli.politikalar_basildi.connect(func() -> void: politikalar_istendi.emit())
	_politika_paneli = PolitikaPaneli.new()
	_politika_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_politika_paneli.politika_secildi.connect(func(grup_id: String, secenek_id: String) -> void:
		politika_secildi.emit(grup_id, secenek_id))
	_ticaret_paneli = TicaretPaneli.new()
	_ticaret_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_ticaret_paneli.teklif_istendi.connect(func(ulke_id: String) -> void: ticaret_anlasmasi_istendi.emit(ulke_id, true))
	_ticaret_paneli.bitir_istendi.connect(func(ulke_id: String) -> void: ticaret_anlasmasi_istendi.emit(ulke_id, false))
	_ticaret_paneli.teklif_yanitlandi.connect(func(ulke_id: String, kabul: bool) -> void:
		ticaret_teklifi_yanitlandi.emit(ulke_id, kabul))
	_ticaret_paneli.ambargo_kaldir_istendi.connect(func(ulke_id: String) -> void: ambargo_istendi.emit(ulke_id, false))
	_diplomasi_paneli = DiplomasiPaneli.new()
	_diplomasi_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_diplomasi_paneli.eylem_istendi.connect(func(ulke_id: String, eylem: String) -> void:
		diplomasi_eylemi.emit(ulke_id, eylem))
	_baris_paneli = BarisPaneli.new()
	_baris_paneli.kapat_basildi.connect(_orta_panelleri_kapat)
	_baris_paneli.sart_degisti.connect(func(ulke_id: String, tazminat: int, bolge: int) -> void:
		baris_sarti_degisti.emit(ulke_id, tazminat, bolge))
	_baris_paneli.teklif_istendi.connect(func(ulke_id: String, tazminat: int, bolge: int) -> void:
		baris_teklifi_istendi.emit(ulke_id, tazminat, bolge))
	for panel: Control in _orta_paneller():
		_orta_yer.add_child(panel)
		panel.visibility_changed.connect(_orta_durumu_uygula)


func _orta_paneller() -> Array[Control]:
	return [_siralama_paneli, _gorev_paneli, _haber_paneli, _teknoloji_paneli, _butce_paneli, _politika_paneli,
			_ticaret_paneli, _diplomasi_paneli, _baris_paneli]


## Arkası karartılmış pencereler: tümen türü seçimi, ülke olayı kartı, oyun sonu.
func _pencereleri_kur(kok: Control) -> void:
	_modal = ModalYeri.new()
	kok.add_child(_modal)
	_tumen_secim_paneli = TumenSecimPaneli.new()
	_modal.ekle(_tumen_secim_paneli)
	_tumen_secim_paneli.tur_secildi.connect(func(tur: String) -> void: tumen_istendi.emit(tur))
	_sonuc_paneli = SonucPaneli.new()
	_modal.ekle(_sonuc_paneli)
	_sonuc_paneli.kapat_basildi.connect(func() -> void: sonuc_kapatildi.emit())
	_sonuc_paneli.tekrar_istendi.connect(func() -> void: tekrar_istendi.emit())
	_karar_paneli = KararPaneli.new()
	_modal.ekle(_karar_paneli)
	_karar_paneli.secildi.connect(func(sira: int) -> void: karar_secildi.emit(sira))
	# Yalnızca tür seçimi dışına dokununca kapanır: karar ve sonuç yanıt bekler.
	_modal.disina_dokunuldu.connect(func() -> void: Gecis.kapat(_tumen_secim_paneli))


func _iletiyi_kur() -> void:
	var yer: CenterContainer = CenterContainer.new()
	yer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yer.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	yer.offset_top = UST_BOSLUK
	# Seçim penceresi açıkken de görünsün diye pencerelerin üstündedir.
	_kenar.get_parent().add_child(yer)
	_ileti = KisaIleti.new()
	yer.add_child(_ileti)


# --- Ortadaki panellerin ortak davranışı --------------------------------------------

## Bir orta panel açılmadan önce çağrılır: ötekiler kapanır, araç düğmeleri söner; `dugme` verilirse
## yalnızca o yanar.
func _orta_paneli_hazirla(acilacak: Control, dugme: Button = null) -> void:
	for panel: Control in _orta_paneller():
		if panel != acilacak:
			panel.hide()
	_arac_sutunu.panel_dugmelerini_kapat()
	if dugme != null:
		dugme.set_pressed_no_signal(true)


func _orta_panelleri_kapat() -> void:
	for panel: Control in _orta_paneller():
		Gecis.kapat(panel)
	_arac_sutunu.panel_dugmelerini_kapat()


## Haritaya dokunuldu: açık orta panel varsa kapanır (alt sayfa yeniden görünür).
func orta_panelleri_kapat() -> void:
	_orta_panelleri_kapat()


func orta_panel_acik_mi() -> bool:
	return _orta_paneller().any(func(p: Control) -> bool: return Gecis.acik_mi(p))


## Orta panel açıkken alt sayfa gizlenir ve bildirim kartları daralır; kapanınca geri gelirler.
func _orta_durumu_uygula() -> void:
	var acik: bool = _orta_paneller().any(func(p: Control) -> bool: return p.visible)
	_alt_yer.visible = not acik
	_bildirim_kutusu.daralt(acik)
	_bildirim_yerini_uygula()
	if acik:
		_haber_dugmesi.seridi_gizle()


## Android geri tuşu: üstte açık bir pencere/panel varsa onu kapatır ve true döner.
## Sıra: onay pencereleri, tür seçimi, ortadaki panel, sonuç. Alt sayfa main.gd'de seçim kaldırılarak
## kapanır.
func acik_paneli_kapat() -> bool:
	# Ülke olayı kartı seçim yapılmadan kapanmaz; geri tuşu yutulur.
	if _karar_paneli.bekliyor:
		return true
	if OnayPenceresi.aciktakini_kapat():
		return true
	if Gecis.acik_mi(_tumen_secim_paneli):
		Gecis.kapat(_tumen_secim_paneli)
		return true
	if orta_panel_acik_mi():
		_orta_panelleri_kapat()
		return true
	if Gecis.acik_mi(_sonuc_paneli):
		Gecis.kapat(_sonuc_paneli)
		sonuc_kapatildi.emit()
		return true
	return false


## Sıralama paneli açıksa kapatır (ör. "Tekrarı izle"den önce).
func siralamayi_kapat() -> void:
	if Gecis.acik_mi(_siralama_paneli):
		_orta_panelleri_kapat()


## "Ana menüye dönülsün mü?" onayını gösterir.
func menuye_donus_sor() -> void:
	_menu_onayi.sor("Ana menüye dönülsün mü? Oyun kaydedilecek.")


## Ekranın ortasından geçen kısa, tam genişlikte bir şerit gösterir (bkz. SeritPaneli).
func serit_goster(metin: String, renk: Color) -> void:
	_serit.goster(metin, renk)


## Zafer bildirimini ortada gösterir. Oyun kilitlenmez; "sonrasında oynamaya devam edilebilir".
## `ozet`: main.gd, _oyun_ozeti() (bkz. OzetGorunumu.goster).
## `oran`: zafer için gereken bölge payı (bkz. Oyun.zafer_orani).
## `seferde`: kıta seferinde mi (yazı "Seferdeki bölgelerin…" olur).
func zaferi_goster(ozet: Dictionary, oran: float = Oyun.ZAFER_ORANI, seferde: bool = false) -> void:
	var metin: String = Dil.m("Seferdeki bölgelerin %%%d ya da fazlası artık senin. Oynamaya devam edebilirsin.") if seferde \
			else Dil.m("Kıtandaki bölgelerin %%%d ya da fazlası artık senin. Oynamaya devam edebilirsin.")
	_sonucu_goster("ZAFER", "Zafer!", metin % roundi(oran * 100), ArayuzTemasi.ETKIN_RENK, ozet)


## Önce ekranın ortasından şerit geçer, sonra sonuç penceresi açılır (animasyonlar azaltılmışsa ikisi
## birlikte). `yildiz`: mücadelede kazanılan yıldız, değilse -1.
func _sonucu_goster(serit_metni: String, baslik: String, metin: String, renk: Color, ozet: Dictionary,
		yildiz: int = -1) -> void:
	_orta_panelleri_kapat()
	serit_goster(serit_metni, renk)
	if Ayarlar.animasyonlar_azaltilmis:
		_sonuc_paneli.goster(baslik, metin, renk, ozet, yildiz)
		return
	var bekleme: Tween = create_tween()
	bekleme.tween_interval(SeritPaneli.GELIS_SURESI + SeritPaneli.KALMA_SURESI)
	bekleme.tween_callback(func() -> void: _sonuc_paneli.goster(baslik, metin, renk, ozet, yildiz))


## Mücadelenin hedef göstergesini günceller (`ozet`: Mucadele.ozet(); boşsa gizlenir).
func mucadeleyi_goster(ozet: Dictionary) -> void:
	_mucadele_gostergesi.goster(ozet)


## Mücadele bitti: yıldızlar, başlık ve oyun özeti ortada gösterilir.
func mucadele_sonucunu_goster(yildiz: int, ad: String, teslim: bool, ozet: Dictionary) -> void:
	var basarili: bool = yildiz > 0
	var metin: String
	if teslim:
		metin = Dil.m("%s: ülken teslim oldu.") % ad
	elif basarili:
		metin = Dil.m("%s: %d yıldız. Oynamaya devam edebilirsin.") % [ad, yildiz]
	else:
		metin = Dil.m("%s: hedefe ulaşılamadı. Oynamaya devam edebilirsin.") % ad
	_sonucu_goster("MÜCADELE TAMAMLANDI" if basarili else "MÜCADELE BAŞARISIZ",
			"Mücadele tamamlandı" if basarili else "Mücadele başarısız", metin,
			ArayuzTemasi.ETKIN_RENK if basarili else KAYBETME_RENGI, ozet, yildiz)


## Ülke olayı kartını ortada gösterir (`ozet`: Kararlar.ozet()).
func karari_goster(ozet: Dictionary) -> void:
	_karar_paneli.goster(ozet)


## Kaybetme bildirimini ortada gösterir.
func kaybi_goster(ozet: Dictionary) -> void:
	_sonucu_goster("ÜLKEN TESLİM OLDU", "Kaybettin", "Ülken teslim oldu.", KAYBETME_RENGI, ozet)


## Alt sayfadaki öteki panelleri gizler.
func _alt_paneli_hazirla(acilacak: AltPanel) -> void:
	for panel: AltPanel in _alt_paneller():
		if panel != acilacak:
			panel.hide()


## Alt sayfada verilen bölgeyi ve ülkesini gösterir. Null verilirse sayfa kapanır. `ordulu`: bölgede
## oyuncunun tümenleri var ("Ordu | Bölge" sekmeleri görünür).
func bolgeyi_goster(bolge: Bolge, oyna_dugmesi_gorunur: bool,
		savas_dugmesi_gorunur: bool = false, baris_dugmesi_gorunur: bool = false,
		insa_dugmeleri_gorunur: bool = false, ulke_ozeti: Dictionary = {}, sefer_disi: bool = false,
		ordulu: bool = false) -> void:
	if bolge == null:
		for panel: AltPanel in _alt_paneller():
			Gecis.kapat(panel)
		return
	_alt_paneli_hazirla(_bolge_paneli)
	_bolge_paneli.goster(bolge, _dunya, oyna_dugmesi_gorunur, savas_dugmesi_gorunur, baris_dugmesi_gorunur,
			insa_dugmeleri_gorunur, ulke_ozeti, sefer_disi, ordulu)


## Bölge panelindeki "Birlikler: …" satırını yazar (bkz. BolgePaneli.birlikleri_yaz).
func bolge_birliklerini_yaz(metin: String, gorunur: bool) -> void:
	_bolge_paneli.birlikleri_yaz(metin, gorunur)


## Alt sayfada, verilen bölgedeki oyuncu tümenlerini gösterir ("Ordu" sekmesi).
func birligi_goster(bolge: Bolge, birlikler: Array[Birlik], ulke: Ulke, komutan: Dictionary = {}) -> void:
	_alt_paneli_hazirla(_birlik_paneli)
	_birlik_paneli.goster(bolge, birlikler, ulke, komutan)


## Alt sayfada bir geçidi gösterir (bkz. GecitPaneli.goster).
func gecidi_goster(ozet: Dictionary) -> void:
	_alt_paneli_hazirla(_gecit_paneli)
	_gecit_paneli.goster(ozet)


## Alt sayfada oyuncunun bir kıyıdaki filolarını gösterir (bkz. FiloPaneli.goster).
func filoyu_goster(bolge: Bolge, filolar: Array[Filo], ulke: Ulke, durum: String) -> void:
	_alt_paneli_hazirla(_filo_paneli)
	_filo_paneli.goster(bolge, filolar, ulke, durum)


func filo_paneli_acik_mi() -> bool:
	return Gecis.acik_mi(_filo_paneli)


## Tümen seçim panelindeki "Filo" seçeneği (seçili bölge limanlı kendi kıyın ise).
func filo_secenegini_ayarla(gorunur: bool, maliyet: float, sure_saat: int) -> void:
	_tumen_secim_paneli.filo_secenegini_ayarla(gorunur, maliyet, sure_saat)


## Oyuncunun ülkesini üst çubuğa yazar.
func oyuncuyu_goster(ulke: Ulke) -> void:
	_ust_cubuk.oyuncuyu_goster(ulke)
	_tumen_secim_paneli.ulkeyi_ayarla(ulke)
	_mod_secici.show()
	_arac_sutunu.show()


## Oyuncunun kaynaklarını (hazine, günlük net, tümen ve bölge sayısı) üst çubuğa yazar.
func kaynaklari_goster(hazine: float, net: float, tumen: int, bolge: int) -> void:
	_ust_cubuk.kaynaklari_goster(hazine, net, tumen, bolge)


## Üst çubuktaki ve tümen seçim panelindeki insan gücü.
func insan_gucunu_goster(havuz: float, tumen_insan: float) -> void:
	_ust_cubuk.insan_gucunu_goster(havuz, tumen_insan)
	_tumen_secim_paneli.insan_gucunu_ayarla(havuz, tumen_insan)


## Tümen seçim panelindeki hava kanadı seçeneğinin fiyatı ve süresi.
func kanat_secenegini_ayarla(maliyet: float, sure_saat: int) -> void:
	_tumen_secim_paneli.kanat_secenegini_ayarla(maliyet, sure_saat)


## Bölge panelindeki hava satırı ve düğmesi (bkz. BolgePaneli.havayi_ayarla).
func bolge_havasini_ayarla(satir: String, dugme: String, dugme_acik: bool, geri: bool) -> void:
	_bolge_paneli.havayi_ayarla(satir, dugme, dugme_acik, geri)


## Üst çubuktaki istikrar (bkz. UstCubuk.istikrari_goster).
func istikrari_goster(deger: float, iyi: float, kotu: float) -> void:
	_ust_cubuk.istikrari_goster(deger, iyi, kotu)


## Üst çubuktaki petrol ve maden dengesi (bkz. UstCubuk.kaynak_dengesini_goster).
func kaynak_dengesini_goster(petrol: float, maden: float) -> void:
	_ust_cubuk.kaynak_dengesini_goster(petrol, maden)


## Bütçe panelini açar ya da (açıksa) yeniler (bkz. ButcePaneli.goster).
func butceyi_goster(ozet: Dictionary) -> void:
	if not Gecis.acik_mi(_butce_paneli):
		_orta_paneli_hazirla(_butce_paneli)
	_butce_paneli.goster(ozet)


## Bütçe ve politika panellerini kapatır.
func _butceyi_kapat() -> void:
	Gecis.kapat(_butce_paneli)
	Gecis.kapat(_politika_paneli)


## Politika panelini bütçe panelinin yerinde açar ya da yeniler (bkz. PolitikaPaneli.goster).
func politikalari_goster(ozet: Dictionary) -> void:
	if not Gecis.acik_mi(_politika_paneli):
		_orta_paneli_hazirla(_politika_paneli)
	_politika_paneli.goster(ozet)


func politika_acik_mi() -> bool:
	return Gecis.acik_mi(_politika_paneli)


func butce_acik_mi() -> bool:
	return Gecis.acik_mi(_butce_paneli)


## Ticaret panelini açar ya da (açıksa) yeniler (bkz. TicaretPaneli.goster).
func ticareti_goster(ozet: Dictionary) -> void:
	if not Gecis.acik_mi(_ticaret_paneli):
		_orta_paneli_hazirla(_ticaret_paneli, _arac_sutunu._ticaret)
	_ticaret_paneli.goster(ozet, _dunya)


func ticaret_acik_mi() -> bool:
	return Gecis.acik_mi(_ticaret_paneli)


func _ticaret_panelini_kapat() -> void:
	Gecis.kapat(_ticaret_paneli)
	_arac_sutunu.panel_dugmelerini_kapat()


## Rehber kartını verilen adımla gösterir (bkz. RehberKarti.goster); boş adım kartı gizler.
func rehberi_goster(adim: Dictionary, sira: int, toplam: int) -> void:
	if adim.is_empty():
		Gecis.kapat(_rehber_karti)
	else:
		_rehber_karti.goster(adim, sira, toplam)


## Diplomasi panelini açar ya da (açıksa) yeniler.
func diplomasiyi_goster(ozet: Dictionary) -> void:
	if not Gecis.acik_mi(_diplomasi_paneli):
		_orta_paneli_hazirla(_diplomasi_paneli)
	_diplomasi_paneli.goster(ozet)


## Barış panelini açar ya da (açıksa) yeniler.
func barisi_goster(ozet: Dictionary) -> void:
	if not Gecis.acik_mi(_baris_paneli):
		_orta_paneli_hazirla(_baris_paneli)
	_baris_paneli.goster(ozet)


## Barış paneli açıksa gösterdiği ülkenin id'si; kapalıysa boş.
func baris_ulkesi() -> String:
	return _baris_paneli.ulke_id()


func baris_panelini_kapat() -> void:
	Gecis.kapat(_baris_paneli)


## Diplomasi paneli açıksa gösterdiği ülkenin id'si; kapalıysa boş.
func diplomasi_ulkesi() -> String:
	return _diplomasi_paneli.ulke_id()


## Gelen pakt ya da ittifak teklifini Kabul / Reddet düğmeli bildirim kartı olarak gösterir.
func diplomasi_teklifi_goster(metin: String, ulke_id: String, tur: String) -> void:
	var ulke: Ulke = _dunya.ulkeler.get(ulke_id)
	if ulke != null:
		_bildirim_kutusu.teklif_ekle(metin, ulke, tur)


func diplomasi_teklifini_kaldir(ulke_id: String, tur: String) -> void:
	_bildirim_kutusu.teklifi_kaldir(ulke_id, tur)


## Gelen ticaret teklifini Kabul / Reddet düğmeli bir bildirim kartı olarak gösterir.
func ticaret_teklifi_goster(metin: String, ulke_id: String) -> void:
	var ulke: Ulke = _dunya.ulkeler.get(ulke_id)
	if ulke != null:
		_bildirim_kutusu.teklif_ekle(metin, ulke)


## Yanıtlanan ya da düşen teklifin kartını kaldırır.
func ticaret_teklifini_kaldir(ulke_id: String) -> void:
	_bildirim_kutusu.teklifi_kaldir(ulke_id)


## Oyuncunun inşa kuyruğunun önündeki işi üst çubukta gösterir (bkz. UstCubuk.uretimi_goster).
func uretimi_goster(is_: InsaIsi, kuyrukta_baska: int) -> void:
	_ust_cubuk.uretimi_goster(is_, kuyrukta_baska)


## "Ordu: YZ" düğmesinin durumunu, sinyal yaymadan ayarlar (kayıttan yüklerken kullanılır).
func yz_yonetimini_goster(acik: bool) -> void:
	_arac_sutunu.yz_yonetimini_goster(acik)


## Güç sıralamasını ortada gösterir. `siralama`, Oyun.guc_siralamasi()'nin döndürdüğü listedir.
func siralamayi_goster(siralama: Array[Dictionary], oyuncu_ulkesi: String, ekonomi: Array[Dictionary] = [],
		ozet: Dictionary = {}) -> void:
	_orta_paneli_hazirla(_siralama_paneli, _arac_sutunu._siralama)
	_siralama_paneli.goster(siralama, _dunya, oyuncu_ulkesi, ekonomi, ozet)


## Haberler düğmesi: açıksa kapatır, değilse listeyi ister.
func _haber_dugmesine_basildi() -> void:
	if Gecis.acik_mi(_haber_paneli):
		_orta_panelleri_kapat()
	else:
		haberler_istendi.emit()


## Haber panelini açar; bütün haberler okunmuş sayılır (bkz. HaberPaneli.goster).
func haberleri_goster(haberler: Array) -> void:
	_orta_paneli_hazirla(_haber_paneli)
	_haber_dugmesi.okundu()
	_haber_paneli.goster(haberler)


## Yeni haber: rozet artar, `seritte` ise düğmenin yanında kısa bir şerit belirir.
func haber_geldi(haber: Dictionary, seritte: bool) -> void:
	var gorunum: Array = HaberPaneli.gorunum(str(haber["tur"]))
	_haber_dugmesi.haber_geldi(str(haber["metin"]), gorunum[0], gorunum[1], seritte and not orta_panel_acik_mi())


## Yeni bir bildirim kartı gösterir (bkz. Oyun.bildirim_gonder). Ortada bir panel açıkken kartlar dar
## durduğu için metin ayrıca kısa iletiyle okunur.
func bildirim_goster(metin: String, bolge_id: String) -> void:
	var ulke: Ulke = null
	if _dunya.bolgeler.has(bolge_id):
		ulke = _dunya.bolgenin_sahibi(bolge_id)
	var tur: Array = _bildirim_turu(metin)
	_bildirim_kutusu.ekle(metin, bolge_id, ulke, tur[0], tur[1])
	if orta_panel_acik_mi():
		_ileti.goster(metin, tur[0], tur[1])


## Oyuncunun kendi eylemine kısa yanıt ("Hazine yetmiyor", "Tümen sıraya alındı"): üstte birkaç saniye
## görünür, kart olarak birikmez (bkz. KisaIleti).
func ileti_goster(metin: String) -> void:
	var tur: Array = _bildirim_turu(metin)
	if tur[0] == "bildirim":
		tur = ["bilgi", ArayuzTemasi.BILGI]
	_ileti.goster(metin, tur[0], tur[1])


## Bildirim metninden kartın simgesini ve rengini seçer (simülasyon yalnızca metin gönderir).
static func _bildirim_turu(metin: String) -> Array:
	var kucuk: String = metin.to_lower()
	# Her kural: Türkçe anahtar, İngilizce anahtar (bkz. data/translation_en.json), simge, renk.
	for kural: Array in [
			["başarım açıldı", "achievement unlocked", "basarim", ArayuzTemasi.VURGU],  # metin-degil
			["artık senin:", "is now yours:", "anit", ArayuzTemasi.BASARI],  # metin-degil
			["görev tamamlandı", "mission complete", "gorev", ArayuzTemasi.VURGU],  # metin-degil
			["petrol krizi", "oil crisis", "petrol", ArayuzTemasi.TEHLIKE],  # metin-degil
			["durgunluk", "recession", "ticaret", ArayuzTemasi.TEHLIKE],  # metin-degil
			["ticaret patlaması", "trade boom", "ticaret", ArayuzTemasi.BASARI],  # metin-degil
			["maden bolluğu", "ore boom", "maden", ArayuzTemasi.BASARI],  # metin-degil
			["geçit kazası", "strait accident", "gecit", ArayuzTemasi.TEHLIKE],  # metin-degil
			["tazminat", "reparations", "para", ArayuzTemasi.VURGU],  # metin-degil
			["ticaret anlaşması yapıldı", "trade agreement signed", "ticaret", ArayuzTemasi.BASARI],  # metin-degil
			["ticaret anlaşması bitti", "trade agreement ended", "ticaret", ArayuzTemasi.TEHLIKE],  # metin-degil
			["ambargo", "embargo", "ambargo", ArayuzTemasi.VURGU],  # metin-degil
			["hazinesi", "its treasury", "para", ArayuzTemasi.BASARI],  # metin-degil
			["müttefik", "ally", "ittifak", ArayuzTemasi.TEHLIKE],  # metin-degil
			["ittifak", "alliance", "ittifak", ArayuzTemasi.VURGU],  # metin-degil
			["pakt", "pact", "baris", ArayuzTemasi.VURGU],  # metin-degil
			["deniz muharebesi", "naval battle", "gemi", ArayuzTemasi.TEHLIKE],  # metin-degil
			["filo", "fleet", "gemi", ArayuzTemasi.IKINCIL_YAZI],  # metin-degil
			["savaş ilan", "declared war", "savas", ArayuzTemasi.TEHLIKE],  # metin-degil
			["muharebe", "battle", "muharebe", ArayuzTemasi.TEHLIKE],  # metin-degil
			["kaybett", "you lost", "savas", ArayuzTemasi.TEHLIKE],  # metin-degil
			["teslim", "surrender", "baris", ArayuzTemasi.VURGU],  # metin-degil
			["barış", "peace", "baris", ArayuzTemasi.BASARI],  # metin-degil
			["ele geçir", "captured", "ordu", ArayuzTemasi.BASARI],  # metin-degil
			["araştırma", "research", "teknoloji", ArayuzTemasi.VURGU],  # metin-degil
			["hazine", "treasury", "para", ArayuzTemasi.TEHLIKE],  # metin-degil
			["kuyruğu", "queue is full", "uretim", ArayuzTemasi.TEHLIKE],  # metin-degil
			["sıraya", "queued", "uretim", ArayuzTemasi.IKINCIL_YAZI],  # metin-degil
			["tamamlandı", "completed", "uretim", ArayuzTemasi.BASARI],  # metin-degil
			["hazır", "ready", "uretim", ArayuzTemasi.BASARI]]:  # metin-degil
		if kucuk.contains(kural[0]) or (Dil.ingilizce_mi() and kucuk.contains(kural[1])):
			return [kural[2], kural[3]]
	return ["bildirim", ArayuzTemasi.VURGU]


## Teknoloji panelini oyuncunun güncel durumuyla açar (bkz. TeknolojiPaneli.goster).
func teknolojiyi_goster(seviyeler: Dictionary, suren: Dictionary) -> void:
	if not Gecis.acik_mi(_teknoloji_paneli):
		_orta_paneli_hazirla(_teknoloji_paneli, _arac_sutunu._teknoloji)
	_teknoloji_paneli.goster(seviyeler, suren)


## Oyuncunun ülkesine göre tümen fiyatlarını, sürelerini (bkz. TumenSecimPaneli.tumenleri_ayarla) ve
## araştırma sürelerini panellere yazar.
func oyuncu_fiyatlarini_ayarla(tumenler: Dictionary, arastirma_sure_carpani: float) -> void:
	_tumen_secim_paneli.tumenleri_ayarla(tumenler)
	_teknoloji_paneli.sure_carpani = arastirma_sure_carpani


## Teknoloji paneli açıksa yalnızca ilerleme çubuğunu günceller.
func teknoloji_ilerlemesini_goster(seviyeler: Dictionary, suren: Dictionary) -> void:
	if teknoloji_acik_mi():
		_teknoloji_paneli.ilerlemeyi_goster(seviyeler, suren)


func teknoloji_acik_mi() -> bool:
	return Gecis.acik_mi(_teknoloji_paneli)


## Bölge/birlik panelindeki inşa düğmeleri: "Tümen kur" tür seçimini açar, diğerleri
## doğrudan main.gd'ye iletilir.
func _insa_basildi(tur: String) -> void:
	if tur == "tumen":
		Gecis.ac(_tumen_secim_paneli)
	else:
		insa_istendi.emit(tur)


## Araç sütunundaki "Görevler" açıldı / kapandı.
func _gorevler_degisti(acik: bool) -> void:
	if acik:
		gorevler_istendi.emit()
	else:
		_orta_panelleri_kapat()


func _gorev_panelini_kapat() -> void:
	Gecis.kapat(_gorev_paneli)
	_arac_sutunu.panel_dugmelerini_kapat()


## Görev panelini gösterir ya da (açıksa) yeniler (bkz. GorevPaneli.goster).
func gorevleri_goster(ozet: Dictionary) -> void:
	if not Gecis.acik_mi(_gorev_paneli):
		_orta_paneli_hazirla(_gorev_paneli, _arac_sutunu._gorevler)
	_gorev_paneli.goster(ozet)


func gorevler_acik_mi() -> bool:
	return Gecis.acik_mi(_gorev_paneli)


func _siralama_degisti(acik: bool) -> void:
	if acik:
		siralama_istendi.emit()
	else:
		_orta_panelleri_kapat()


func _teknoloji_degisti(acik: bool) -> void:
	if acik:
		teknoloji_istendi.emit()
	else:
		_orta_panelleri_kapat()


## Arayüzü çentik ve yuvarlak köşelerin dışında, güvenli alanın içinde tutar.
func _guvenli_alani_uygula() -> void:
	var bosluk: Vector4 = GuvenliAlan.bosluklar(get_viewport())
	_kenar.add_theme_constant_override("margin_left", KENAR_BOSLUGU + int(ceilf(bosluk.x)))
	_kenar.add_theme_constant_override("margin_top", KENAR_BOSLUGU + int(ceilf(bosluk.y)))
	_kenar.add_theme_constant_override("margin_right", KENAR_BOSLUGU + int(ceilf(bosluk.z)))
	_kenar.add_theme_constant_override("margin_bottom", KENAR_BOSLUGU + int(ceilf(bosluk.w)))
