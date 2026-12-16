class_name Arayuz
extends CanvasLayer
## Haritanın üstündeki arayüz: üst çubuk ve alt bölge paneli.
##
## Paneller ve düğmeler dokunuşu yutar, aralarındaki boşluklar haritaya geçirir.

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
## Üst çubuktaki "Ticaret" açıldı: main.gd ticaret özetini hazırlayıp ticareti_goster() çağırır.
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

## Kaybetme başlığının rengi (üzüntü/tehlike).
const KAYBETME_RENGI: Color = Color("#e05b5b")

## Ekran kenarıyla arayüz arasındaki boşluk (piksel).
const KENAR_BOSLUGU: int = 20
## Bildirim kartlarının üst çubuğun altında kalması için üstten boşluk (piksel).
const BILDIRIM_UST_BOSLUGU: float = 140.0
## Teknoloji paneli büyüktür: sol üstteki hazine yazısının altından ekranın altına kadar olan
## alanda ortalanır. Açıkken alt panel kapalıdır (bkz. main.gd, _teknolojiyi_ac).
const TEKNOLOJI_UST_BOSLUGU: float = 250.0
## Bütçe ve Ticaret panelleri sol kenardaki harita modu düğmelerine ve sağdaki bildirimlere binmez.
const ORTA_PANEL_SOL_BOSLUGU: float = 140.0
## Rehber kartı sol üstteki ülke kartının altında başlar (orta paneller gibi).
const REHBER_UST_BOSLUGU: float = 200.0
## Üst çubuktaki ülke kartının (iki satır kaynakla) altından başlarlar.
const ORTA_PANEL_UST_BOSLUGU: float = 200.0

var _dunya: Dunya = null
var _kenar: MarginContainer = null
var _ust_cubuk: UstCubuk = null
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
var _serit: SeritPaneli = null
var _mod_secici: HaritaModuSecici = null
## Android geri tuşuyla oyundan ana menüye dönmeden önce sorulan onay.
var _menu_onayi: ConfirmationDialog = null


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

	var dikey: VBoxContainer = VBoxContainer.new()
	dikey.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kenar.add_child(dikey)

	# Rehber kartı üst çubuğun altında, ortada; sonra eklenen orta paneller onun üstünde çizilir.
	var rehber_yeri: CenterContainer = CenterContainer.new()
	rehber_yeri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rehber_yeri.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	rehber_yeri.offset_top = REHBER_UST_BOSLUGU
	rehber_yeri.offset_left = ORTA_PANEL_SOL_BOSLUGU
	rehber_yeri.offset_right = -(BildirimKutusu.KART_BOYUTU.x + 2 * KENAR_BOSLUGU)
	kok.add_child(rehber_yeri)
	# Mücadelenin hedef göstergesi rehber kartının üstünde durur (ikisi aynı anda görünebilir).
	var rehber_yigini: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	rehber_yigini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rehber_yeri.add_child(rehber_yigini)
	_mucadele_gostergesi = MucadeleGostergesi.new()
	_mucadele_gostergesi.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rehber_yigini.add_child(_mucadele_gostergesi)
	_rehber_karti = RehberKarti.new()
	rehber_yigini.add_child(_rehber_karti)
	_rehber_karti.anladim_basildi.connect(func() -> void: rehber_anladim.emit())
	_rehber_karti.atla_basildi.connect(func() -> void: rehber_kapat.emit())

	_ust_cubuk = UstCubuk.new()
	dikey.add_child(_ust_cubuk)
	_ust_cubuk.yz_yonetimi_degisti.connect(func(acik: bool) -> void: yz_yonetimi_degisti.emit(acik))
	_ust_cubuk.siralama_degisti.connect(_siralama_degisti)
	_ust_cubuk.duzenle_istendi.connect(func() -> void: duzenle_istendi.emit())
	_ust_cubuk.gorevler_degisti.connect(_gorevler_degisti)
	_ust_cubuk.butce_istendi.connect(func() -> void:
		if _butce_paneli.visible or _politika_paneli.visible:
			_butceyi_kapat()
		else:
			butce_istendi.emit())
	_ust_cubuk.teknoloji_degisti.connect(_teknoloji_degisti)
	_ust_cubuk.ticaret_degisti.connect(func(acik: bool) -> void:
		if acik:
			ticaret_istendi.emit()
		else:
			Gecis.kapat(_ticaret_paneli))

	# Üst çubukla alt panel arasındaki boşluk; sol kenarında harita modu düğmeleri durur
	# (oyuncu ülkesini seçince belirir).
	var orta: MarginContainer = MarginContainer.new()
	orta.size_flags_vertical = Control.SIZE_EXPAND_FILL
	orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orta.add_theme_constant_override("margin_top", ArayuzTemasi.BOSLUK_2)
	dikey.add_child(orta)
	_mod_secici = HaritaModuSecici.new()
	_mod_secici.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_mod_secici.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_mod_secici.hide()
	# Mod düğmeleri ve açıklama kartı düzeni aşağı itmesin (alt panel ekrandan taşmasın) diye
	# en küçük boyutu olmayan bir kabın içinde durur; alt panel açıklamanın üstüne binebilir.
	var mod_yeri: Control = Control.new()
	mod_yeri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orta.add_child(mod_yeri)
	mod_yeri.add_child(_mod_secici)
	_mod_secici.mod_secildi.connect(func(mod: HaritaPaleti.Mod) -> void: harita_modu_degisti.emit(mod))
	_haber_dugmesi = HaberDugmesi.new()
	_mod_secici.araya_ekle(_haber_dugmesi)
	_haber_dugmesi.basildi.connect(_haber_dugmesine_basildi)

	_bolge_paneli = BolgePaneli.new()
	dikey.add_child(_bolge_paneli)
	_bolge_paneli.oyna_basildi.connect(func(ulke_id: String) -> void: oyna_istendi.emit(ulke_id))
	_bolge_paneli.komsular_degisti.connect(func(acik: bool) -> void: komsular_degisti.emit(acik))
	_bolge_paneli.savas_istendi.connect(func(ulke_id: String) -> void: savas_istendi.emit(ulke_id))
	_bolge_paneli.baris_istendi.connect(func(ulke_id: String) -> void: baris_istendi.emit(ulke_id))
	_bolge_paneli.hava_istendi.connect(func(geri: bool) -> void: hava_istendi.emit(geri))
	_bolge_paneli.insa_istendi.connect(_insa_basildi)
	_bolge_paneli.diplomasi_istendi.connect(func(ulke_id: String) -> void: diplomasi_istendi.emit(ulke_id))

	_birlik_paneli = BirlikPaneli.new()
	dikey.add_child(_birlik_paneli)
	_birlik_paneli.yarisini_ayir_basildi.connect(func() -> void: yarisini_ayir_istendi.emit())
	_birlik_paneli.terhis_onaylandi.connect(func() -> void: terhis_istendi.emit())
	_birlik_paneli.komutan_istendi.connect(func(eylem: String) -> void: komutan_istendi.emit(eylem))
	_birlik_paneli.insa_istendi.connect(_insa_basildi)

	_gecit_paneli = GecitPaneli.new()
	dikey.add_child(_gecit_paneli)

	_filo_paneli = FiloPaneli.new()
	dikey.add_child(_filo_paneli)
	_filo_paneli.yarisini_ayir_basildi.connect(func() -> void: filo_ayir_istendi.emit())
	_filo_paneli.terhis_onaylandi.connect(func() -> void: filo_terhis_istendi.emit())

	var sonuc_ortalayici: CenterContainer = CenterContainer.new()
	sonuc_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sonuc_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kok.add_child(sonuc_ortalayici)
	_sonuc_paneli = SonucPaneli.new()
	sonuc_ortalayici.add_child(_sonuc_paneli)
	_sonuc_paneli.kapat_basildi.connect(func() -> void: sonuc_kapatildi.emit())
	_sonuc_paneli.tekrar_istendi.connect(func() -> void: tekrar_istendi.emit())
	_karar_paneli = KararPaneli.new()
	sonuc_ortalayici.add_child(_karar_paneli)
	_karar_paneli.secildi.connect(func(sira: int) -> void: karar_secildi.emit(sira))

	# Sıralama paneli (Güç / Ekonomi sekmeleriyle uzun): bütçe ve ticaret panelleri gibi ülke
	# kartının altından ekranın altına kadar, soldaki mod düğmeleri ile sağdaki bildirimler
	# arasında durur.
	var siralama_ortalayici: CenterContainer = CenterContainer.new()
	siralama_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	siralama_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	siralama_ortalayici.offset_top = ORTA_PANEL_UST_BOSLUGU
	siralama_ortalayici.offset_bottom = -KENAR_BOSLUGU
	siralama_ortalayici.offset_left = ORTA_PANEL_SOL_BOSLUGU
	siralama_ortalayici.offset_right = -(BildirimKutusu.KART_BOYUTU.x + 2 * KENAR_BOSLUGU)
	kok.add_child(siralama_ortalayici)
	_siralama_paneli = SiralamaPaneli.new()
	siralama_ortalayici.add_child(_siralama_paneli)
	_siralama_paneli.tekrar_istendi.connect(func() -> void: tekrar_istendi.emit())
	_gorev_paneli = GorevPaneli.new()
	siralama_ortalayici.add_child(_gorev_paneli)
	_gorev_paneli.kapat_basildi.connect(_gorev_panelini_kapat)
	_haber_paneli = HaberPaneli.new()
	siralama_ortalayici.add_child(_haber_paneli)
	_haber_paneli.kapat_basildi.connect(func() -> void: Gecis.kapat(_haber_paneli))
	_haber_paneli.habere_dokunuldu.connect(func(bolge_id: String) -> void:
		Gecis.kapat(_haber_paneli)
		bildirime_dokunuldu.emit(bolge_id))

	var teknoloji_ortalayici: CenterContainer = CenterContainer.new()
	teknoloji_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	teknoloji_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	teknoloji_ortalayici.offset_top = TEKNOLOJI_UST_BOSLUGU
	teknoloji_ortalayici.offset_bottom = -KENAR_BOSLUGU
	kok.add_child(teknoloji_ortalayici)
	_teknoloji_paneli = TeknolojiPaneli.new()
	teknoloji_ortalayici.add_child(_teknoloji_paneli)

	var butce_ortalayici: CenterContainer = CenterContainer.new()
	butce_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	butce_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	butce_ortalayici.offset_top = ORTA_PANEL_UST_BOSLUGU
	butce_ortalayici.offset_bottom = -KENAR_BOSLUGU
	butce_ortalayici.offset_left = ORTA_PANEL_SOL_BOSLUGU
	butce_ortalayici.offset_right = -(BildirimKutusu.KART_BOYUTU.x + 2 * KENAR_BOSLUGU)
	kok.add_child(butce_ortalayici)
	_butce_paneli = ButcePaneli.new()
	butce_ortalayici.add_child(_butce_paneli)
	_butce_paneli.kapat_basildi.connect(func() -> void: _butceyi_kapat())
	_politika_paneli = PolitikaPaneli.new()
	butce_ortalayici.add_child(_politika_paneli)
	_politika_paneli.kapat_basildi.connect(func() -> void: _butceyi_kapat())
	_butce_paneli.politikalar_basildi.connect(func() -> void: politikalar_istendi.emit())
	_politika_paneli.politika_secildi.connect(func(grup_id: String, secenek_id: String) -> void:
		politika_secildi.emit(grup_id, secenek_id))
	_teknoloji_paneli.arastirma_istendi.connect(func(dal: String) -> void: arastirma_istendi.emit(dal))

	var ticaret_ortalayici: CenterContainer = CenterContainer.new()
	ticaret_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ticaret_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ticaret_ortalayici.offset_top = ORTA_PANEL_UST_BOSLUGU
	ticaret_ortalayici.offset_bottom = -KENAR_BOSLUGU
	ticaret_ortalayici.offset_left = ORTA_PANEL_SOL_BOSLUGU
	ticaret_ortalayici.offset_right = -(BildirimKutusu.KART_BOYUTU.x + 2 * KENAR_BOSLUGU)
	kok.add_child(ticaret_ortalayici)
	_ticaret_paneli = TicaretPaneli.new()
	ticaret_ortalayici.add_child(_ticaret_paneli)
	_ticaret_paneli.kapat_basildi.connect(_ticaret_panelini_kapat)
	_ticaret_paneli.teklif_istendi.connect(func(ulke_id: String) -> void: ticaret_anlasmasi_istendi.emit(ulke_id, true))
	_ticaret_paneli.bitir_istendi.connect(func(ulke_id: String) -> void: ticaret_anlasmasi_istendi.emit(ulke_id, false))
	_ticaret_paneli.teklif_yanitlandi.connect(func(ulke_id: String, kabul: bool) -> void:
		ticaret_teklifi_yanitlandi.emit(ulke_id, kabul))
	_ticaret_paneli.ambargo_kaldir_istendi.connect(func(ulke_id: String) -> void: ambargo_istendi.emit(ulke_id, false))

	var diplomasi_ortalayici: CenterContainer = CenterContainer.new()
	diplomasi_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diplomasi_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	diplomasi_ortalayici.offset_top = ORTA_PANEL_UST_BOSLUGU
	diplomasi_ortalayici.offset_bottom = -KENAR_BOSLUGU
	diplomasi_ortalayici.offset_left = ORTA_PANEL_SOL_BOSLUGU
	diplomasi_ortalayici.offset_right = -(BildirimKutusu.KART_BOYUTU.x + 2 * KENAR_BOSLUGU)
	kok.add_child(diplomasi_ortalayici)
	_diplomasi_paneli = DiplomasiPaneli.new()
	diplomasi_ortalayici.add_child(_diplomasi_paneli)
	_diplomasi_paneli.kapat_basildi.connect(func() -> void: Gecis.kapat(_diplomasi_paneli))
	_diplomasi_paneli.eylem_istendi.connect(func(ulke_id: String, eylem: String) -> void:
		diplomasi_eylemi.emit(ulke_id, eylem))
	# Barış paneli diplomasi paneliyle aynı yerde durur.
	_baris_paneli = BarisPaneli.new()
	diplomasi_ortalayici.add_child(_baris_paneli)
	_baris_paneli.kapat_basildi.connect(func() -> void: Gecis.kapat(_baris_paneli))
	_baris_paneli.sart_degisti.connect(func(ulke_id: String, tazminat: int, bolge: int) -> void:
		baris_sarti_degisti.emit(ulke_id, tazminat, bolge))
	_baris_paneli.teklif_istendi.connect(func(ulke_id: String, tazminat: int, bolge: int) -> void:
		baris_teklifi_istendi.emit(ulke_id, tazminat, bolge))

	var tumen_ortalayici: CenterContainer = CenterContainer.new()
	tumen_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tumen_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Dört seçenekle (filo dahil) geniştir: bildirim sütununa binmesin diye orta alanda durur.
	tumen_ortalayici.offset_left = ORTA_PANEL_SOL_BOSLUGU
	tumen_ortalayici.offset_right = -(BildirimKutusu.KART_BOYUTU.x + 2 * KENAR_BOSLUGU)
	kok.add_child(tumen_ortalayici)
	_tumen_secim_paneli = TumenSecimPaneli.new()
	tumen_ortalayici.add_child(_tumen_secim_paneli)
	_tumen_secim_paneli.tur_secildi.connect(func(tur: String) -> void: tumen_istendi.emit(tur))

	# Sabit boyut: tek seferlik PRESET_TOP_RIGHT, kutu henüz boşken (sıfır içerik
	# genişliğinde) hesaplanıp donardı; sonradan eklenen kartlar büyümezdi.
	var bildirim_konumu: MarginContainer = MarginContainer.new()
	bildirim_konumu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bildirim_konumu.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bildirim_konumu.offset_top = BILDIRIM_UST_BOSLUGU
	bildirim_konumu.offset_right = -KENAR_BOSLUGU
	bildirim_konumu.offset_left = -KENAR_BOSLUGU - BildirimKutusu.KART_BOYUTU.x
	bildirim_konumu.offset_bottom = BILDIRIM_UST_BOSLUGU + \
			(BildirimKutusu.KART_BOYUTU.y + 10.0) * BildirimKutusu.AZAMI_KART
	kok.add_child(bildirim_konumu)
	_bildirim_kutusu = BildirimKutusu.new()
	bildirim_konumu.add_child(_bildirim_kutusu)
	_bildirim_kutusu.bildirime_dokunuldu.connect(func(bolge_id: String) -> void: bildirime_dokunuldu.emit(bolge_id))
	_bildirim_kutusu.teklif_yanitlandi.connect(func(ulke_id: String, kabul: bool, tur: String) -> void:
		if tur == "ticaret":
			ticaret_teklifi_yanitlandi.emit(ulke_id, kabul)
		else:
			diplomasi_teklifi_yanitlandi.emit(ulke_id, tur, kabul))

	# Oyun sonu paneli bildirimlerin ve öteki panellerin üstünde çizilir.
	kok.move_child(sonuc_ortalayici, -1)
	_serit = SeritPaneli.new()
	kok.add_child(_serit)

	_menu_onayi = ArayuzTemasi.onay_penceresi_olustur()
	_menu_onayi.dialog_text = "Ana menüye dönülsün mü? Oyun kaydedilecek."
	_menu_onayi.confirmed.connect(func() -> void: menuye_donus_istendi.emit())
	kok.add_child(_menu_onayi)

	get_viewport().size_changed.connect(_guvenli_alani_uygula)
	_guvenli_alani_uygula()


## Android geri tuşu: üstte açık bir pencere/panel varsa onu kapatır ve true döner.
## Sıra: onay pencereleri, tür seçimi, teknoloji, sıralama, sonuç. Alt panel (bölge/birlik)
## main.gd'de seçim kaldırılarak kapanır.
func acik_paneli_kapat() -> bool:
	# Ülke olayı kartı seçim yapılmadan kapanmaz; geri tuşu yutulur.
	if _karar_paneli.bekliyor:
		return true
	for pencere: Window in _acik_pencereler():
		pencere.hide()
		return true
	if _tumen_secim_paneli.visible:
		Gecis.kapat(_tumen_secim_paneli)
		return true
	if _butce_paneli.visible or _politika_paneli.visible:
		_butceyi_kapat()
		return true
	if _ticaret_paneli.visible:
		_ticaret_panelini_kapat()
		return true
	if _diplomasi_paneli.visible or _baris_paneli.visible:
		Gecis.kapat(_diplomasi_paneli)
		Gecis.kapat(_baris_paneli)
		return true
	if _teknoloji_paneli.visible:
		_teknoloji_panelini_kapat()
		return true
	if _haber_paneli.visible:
		Gecis.kapat(_haber_paneli)
		return true
	if _gorev_paneli.visible:
		_gorev_panelini_kapat()
		return true
	if _siralama_paneli.visible:
		Gecis.kapat(_siralama_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()
		_gorev_panelini_kapat()
		return true
	if _sonuc_paneli.visible:
		Gecis.kapat(_sonuc_paneli)
		sonuc_kapatildi.emit()
		return true
	return false


## Sıralama paneli açıksa kapatır (ör. "Tekrarı izle"den önce).
func siralamayi_kapat() -> void:
	if _siralama_paneli.visible:
		Gecis.kapat(_siralama_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()


## "Ana menüye dönülsün mü?" onayını gösterir.
func menuye_donus_sor() -> void:
	_menu_onayi.popup_centered()


func _acik_pencereler() -> Array[Window]:
	var sonuc: Array[Window] = []
	for dugum: Node in find_children("*", "ConfirmationDialog", true, false):
		if (dugum as Window).visible:
			sonuc.append(dugum)
	return sonuc


## Ekranın ortasından geçen kısa, tam genişlikte bir şerit gösterir (bkz. SeritPaneli).
func serit_goster(metin: String, renk: Color) -> void:
	_serit.goster(metin, renk)


## Zafer bildirimini ortada gösterir. Oyun kilitlenmez; "sonrasında oynamaya devam edilebilir".
## `ozet`: main.gd, _oyun_ozeti() (bkz. OzetGorunumu.goster).
## `oran`: zafer için gereken bölge payı (bkz. Oyun.zafer_orani).
## `seferde`: kıta seferinde mi (yazı "Seferdeki bölgelerin…" olur).
func zaferi_goster(ozet: Dictionary, oran: float = Oyun.ZAFER_ORANI, seferde: bool = false) -> void:
	serit_goster("ZAFER", ArayuzTemasi.ETKIN_RENK)
	var metin: String = Dil.m("Seferdeki bölgelerin %%%d ya da fazlası artık senin. Oynamaya devam edebilirsin.") if seferde \
			else Dil.m("Kıtandaki bölgelerin %%%d ya da fazlası artık senin. Oynamaya devam edebilirsin.")
	_sonuc_paneli.goster("Zafer!", metin % roundi(oran * 100),
			ArayuzTemasi.ETKIN_RENK, ozet)


## Mücadelenin hedef göstergesini günceller (`ozet`: Mucadele.ozet(); boşsa gizlenir).
func mucadeleyi_goster(ozet: Dictionary) -> void:
	_mucadele_gostergesi.goster(ozet)


## Mücadele bitti: yıldızlar, başlık ve oyun özeti ortada gösterilir.
func mucadele_sonucunu_goster(yildiz: int, ad: String, teslim: bool, ozet: Dictionary) -> void:
	var basarili: bool = yildiz > 0
	serit_goster("MÜCADELE TAMAMLANDI" if basarili else "MÜCADELE BAŞARISIZ",
			ArayuzTemasi.ETKIN_RENK if basarili else KAYBETME_RENGI)
	var metin: String
	if teslim:
		metin = Dil.m("%s: ülken teslim oldu.") % ad
	elif basarili:
		metin = Dil.m("%s: %d yıldız. Oynamaya devam edebilirsin.") % [ad, yildiz]
	else:
		metin = Dil.m("%s: hedefe ulaşılamadı. Oynamaya devam edebilirsin.") % ad
	_sonuc_paneli.goster("Mücadele tamamlandı" if basarili else "Mücadele başarısız", metin,
			ArayuzTemasi.ETKIN_RENK if basarili else KAYBETME_RENGI, ozet, yildiz)


## Ülke olayı kartını ortada gösterir (`ozet`: Kararlar.ozet()).
func karari_goster(ozet: Dictionary) -> void:
	_karar_paneli.goster(ozet)


## Kaybetme bildirimini ortada gösterir.
func kaybi_goster(ozet: Dictionary) -> void:
	serit_goster("ÜLKEN TESLİM OLDU", KAYBETME_RENGI)
	_sonuc_paneli.goster("Kaybettin", "Ülken teslim oldu.", KAYBETME_RENGI, ozet)


## Alt panelde verilen bölgeyi ve ülkesini gösterir. Null verilirse panel gizlenir.
## Teknoloji paneli alt panelle aynı yeri kapladığı için bir bölge gösterilince kapanır.
func bolgeyi_goster(bolge: Bolge, oyna_dugmesi_gorunur: bool,
		savas_dugmesi_gorunur: bool = false, baris_dugmesi_gorunur: bool = false,
		insa_dugmeleri_gorunur: bool = false, ulke_ozeti: Dictionary = {}, sefer_disi: bool = false) -> void:
	if bolge != null:
		_teknoloji_panelini_kapat()
	_birlik_paneli.hide()
	_gecit_paneli.hide()
	_filo_paneli.hide()
	_bolge_paneli.goster(bolge, _dunya, oyna_dugmesi_gorunur, savas_dugmesi_gorunur, baris_dugmesi_gorunur,
			insa_dugmeleri_gorunur, ulke_ozeti, sefer_disi)


## Bölge panelindeki "Birlikler: …" satırını yazar (bkz. BolgePaneli.birlikleri_yaz).
func bolge_birliklerini_yaz(metin: String, gorunur: bool) -> void:
	_bolge_paneli.birlikleri_yaz(metin, gorunur)


## Alt panelde, verilen bölgedeki oyuncu tümenlerini gösterir (bölge paneli yerine).
func birligi_goster(bolge: Bolge, birlikler: Array[Birlik], ulke: Ulke, komutan: Dictionary = {}) -> void:
	_teknoloji_panelini_kapat()
	_bolge_paneli.hide()
	_gecit_paneli.hide()
	_filo_paneli.hide()
	_birlik_paneli.goster(bolge, birlikler, ulke, komutan)


## Alt panelde bir geçidi gösterir (bölge ve birlik paneli yerine; bkz. GecitPaneli.goster).
func gecidi_goster(ozet: Dictionary) -> void:
	_teknoloji_panelini_kapat()
	_bolge_paneli.hide()
	_birlik_paneli.hide()
	_filo_paneli.hide()
	_gecit_paneli.goster(ozet)


## Alt panelde oyuncunun bir kıyıdaki filolarını gösterir (bkz. FiloPaneli.goster).
func filoyu_goster(bolge: Bolge, filolar: Array[Filo], ulke: Ulke, durum: String) -> void:
	_teknoloji_panelini_kapat()
	_bolge_paneli.hide()
	_birlik_paneli.hide()
	_gecit_paneli.hide()
	_filo_paneli.goster(bolge, filolar, ulke, durum)


func filo_paneli_acik_mi() -> bool:
	return _filo_paneli.visible


## Tümen seçim panelindeki "Filo" seçeneği (seçili bölge limanlı kendi kıyın ise).
func filo_secenegini_ayarla(gorunur: bool, maliyet: float, sure_saat: int) -> void:
	_tumen_secim_paneli.filo_secenegini_ayarla(gorunur, maliyet, sure_saat)


## Oyuncunun ülkesini üst çubuğa yazar.
func oyuncuyu_goster(ulke: Ulke) -> void:
	_ust_cubuk.oyuncuyu_goster(ulke)
	_tumen_secim_paneli.ulkeyi_ayarla(ulke)
	_mod_secici.show()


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


## Bütçe panelini açar ya da (açıksa) yeniler; diğer orta panelleri kapatır (bkz. ButcePaneli.goster).
func butceyi_goster(ozet: Dictionary) -> void:
	if not _butce_paneli.visible:
		_teknoloji_panelini_kapat()
		Gecis.kapat(_diplomasi_paneli)
		Gecis.kapat(_baris_paneli)
		_ticaret_panelini_kapat()
		Gecis.kapat(_siralama_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()
		_gorev_panelini_kapat()
	_butce_paneli.goster(ozet)


## Bütçe ve politika panellerini kapatır.
func _butceyi_kapat() -> void:
	Gecis.kapat(_butce_paneli)
	Gecis.kapat(_politika_paneli)


## Politika panelini bütçe panelinin yerinde açar ya da yeniler (bkz. PolitikaPaneli.goster).
func politikalari_goster(ozet: Dictionary) -> void:
	if _butce_paneli.visible:
		_butce_paneli.hide()
	_politika_paneli.goster(ozet)


func politika_acik_mi() -> bool:
	return _politika_paneli.visible


func butce_acik_mi() -> bool:
	return _butce_paneli.visible


## Ticaret panelini açar ya da (açıksa) yeniler; diğer orta panelleri kapatır (bkz. TicaretPaneli.goster).
func ticareti_goster(ozet: Dictionary) -> void:
	if not _ticaret_paneli.visible:
		_teknoloji_panelini_kapat()
		Gecis.kapat(_diplomasi_paneli)
		Gecis.kapat(_baris_paneli)
		_butceyi_kapat()
		Gecis.kapat(_siralama_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()
		_gorev_panelini_kapat()
	_ticaret_paneli.goster(ozet, _dunya)


func ticaret_acik_mi() -> bool:
	return _ticaret_paneli.visible


func _ticaret_panelini_kapat() -> void:
	Gecis.kapat(_ticaret_paneli)
	_ust_cubuk.ticaret_dugmesini_kapat()


## Rehber kartını verilen adımla gösterir (bkz. RehberKarti.goster); boş adım kartı gizler.
func rehberi_goster(adim: Dictionary, sira: int, toplam: int) -> void:
	if adim.is_empty():
		Gecis.kapat(_rehber_karti)
	else:
		_rehber_karti.goster(adim, sira, toplam)


## Diplomasi panelini açar ya da (açıksa) yeniler; diğer orta panelleri kapatır.
func diplomasiyi_goster(ozet: Dictionary) -> void:
	if not _diplomasi_paneli.visible:
		Gecis.kapat(_baris_paneli)
		_teknoloji_panelini_kapat()
		_ticaret_panelini_kapat()
		_butceyi_kapat()
		Gecis.kapat(_siralama_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()
		_gorev_panelini_kapat()
	_diplomasi_paneli.goster(ozet)


## Barış panelini açar ya da (açıksa) yeniler; diğer orta panelleri kapatır.
func barisi_goster(ozet: Dictionary) -> void:
	if not _baris_paneli.visible:
		_teknoloji_panelini_kapat()
		_ticaret_panelini_kapat()
		_butceyi_kapat()
		Gecis.kapat(_siralama_paneli)
		Gecis.kapat(_diplomasi_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()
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
	_ust_cubuk.yz_yonetimini_goster(acik)


## Güç sıralamasını ortada gösterir. `siralama`, Oyun.guc_siralamasi()'nin döndürdüğü listedir.
func siralamayi_goster(siralama: Array[Dictionary], oyuncu_ulkesi: String, ekonomi: Array[Dictionary] = [],
		ozet: Dictionary = {}) -> void:
	_siralama_paneli.goster(siralama, _dunya, oyuncu_ulkesi, ekonomi, ozet)


## Haberler düğmesi: açıksa kapatır, değilse öteki orta panelleri kapatıp listeyi ister.
func _haber_dugmesine_basildi() -> void:
	if _haber_paneli.visible:
		Gecis.kapat(_haber_paneli)
		return
	Gecis.kapat(_siralama_paneli)
	_ust_cubuk.siralama_dugmesini_kapat()
	_gorev_panelini_kapat()
	_teknoloji_panelini_kapat()
	_ticaret_panelini_kapat()
	_butceyi_kapat()
	for panel: Control in [_diplomasi_paneli, _baris_paneli]:
		Gecis.kapat(panel)
	haberler_istendi.emit()


## Haber panelini açar; bütün haberler okunmuş sayılır (bkz. HaberPaneli.goster).
func haberleri_goster(haberler: Array) -> void:
	_haber_dugmesi.okundu()
	_haber_paneli.goster(haberler)


## Yeni haber: rozet artar, `seritte` ise düğmenin yanında kısa bir şerit belirir.
func haber_geldi(haber: Dictionary, seritte: bool) -> void:
	var gorunum: Array = HaberPaneli.gorunum(str(haber["tur"]))
	_haber_dugmesi.haber_geldi(str(haber["metin"]), gorunum[0], gorunum[1], seritte and not _haber_paneli.visible)


## Yeni bir bildirim kartı gösterir (bkz. Oyun.bildirim_gonder).
func bildirim_goster(metin: String, bolge_id: String) -> void:
	var ulke: Ulke = null
	if _dunya.bolgeler.has(bolge_id):
		ulke = _dunya.bolgenin_sahibi(bolge_id)
	var tur: Array = _bildirim_turu(metin)
	_bildirim_kutusu.ekle(metin, bolge_id, ulke, tur[0], tur[1])


## Bildirim metninden kartın simgesini ve rengini seçer (simülasyon yalnızca metin gönderir).
static func _bildirim_turu(metin: String) -> Array:
	var kucuk: String = metin.to_lower()
	# Her kural: Türkçe anahtar, İngilizce anahtar (bkz. data/translation_en.json), simge, renk.
	for kural: Array in [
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
	_teknoloji_paneli.goster(seviyeler, suren)


## Oyuncunun ülke bonusuna göre tümen fiyatlarını ve araştırma sürelerini panellere yazar.
func oyuncu_fiyatlarini_ayarla(tumen_fiyatlari: Dictionary, arastirma_sure_carpani: float) -> void:
	_tumen_secim_paneli.fiyatlari_ayarla(tumen_fiyatlari)
	_teknoloji_paneli.sure_carpani = arastirma_sure_carpani


## Teknoloji paneli açıksa yalnızca ilerleme çubuğunu günceller.
func teknoloji_ilerlemesini_goster(seviyeler: Dictionary, suren: Dictionary) -> void:
	if _teknoloji_paneli.visible:
		_teknoloji_paneli.ilerlemeyi_goster(seviyeler, suren)


func _teknoloji_panelini_kapat() -> void:
	Gecis.kapat(_teknoloji_paneli)
	_ust_cubuk.teknoloji_dugmesini_kapat()


func teknoloji_acik_mi() -> bool:
	return _teknoloji_paneli.visible


## Bölge/birlik panelindeki inşa düğmeleri: "Tümen kur" tür seçimini açar, diğerleri
## doğrudan main.gd'ye iletilir.
func _insa_basildi(tur: String) -> void:
	if tur == "tumen":
		_tumen_secim_paneli.show()
	else:
		insa_istendi.emit(tur)


## Görevler paneli: açılınca öteki orta paneller kapanır.
func _gorevler_degisti(acik: bool) -> void:
	if acik:
		Gecis.kapat(_siralama_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()
		_teknoloji_panelini_kapat()
		_ticaret_panelini_kapat()
		_butceyi_kapat()
		Gecis.kapat(_diplomasi_paneli)
		Gecis.kapat(_baris_paneli)
		Gecis.kapat(_haber_paneli)
		gorevler_istendi.emit()
	else:
		Gecis.kapat(_gorev_paneli)


## Görev panelini ve aynı yerde duran haber panelini kapatır (başka bir orta panel açılırken).
func _gorev_panelini_kapat() -> void:
	Gecis.kapat(_gorev_paneli)
	Gecis.kapat(_haber_paneli)
	_ust_cubuk.gorevler_dugmesini_kapat()


## Görev panelini gösterir ya da (açıksa) yeniler (bkz. GorevPaneli.goster).
func gorevleri_goster(ozet: Dictionary) -> void:
	_gorev_paneli.goster(ozet)


func gorevler_acik_mi() -> bool:
	return _gorev_paneli.visible


## Sıralama ve teknoloji panelleri aynı yerde durur; biri açılınca öteki kapanır.
func _siralama_degisti(acik: bool) -> void:
	if acik:
		_gorev_panelini_kapat()
		_teknoloji_panelini_kapat()
		_ticaret_panelini_kapat()
		_butceyi_kapat()
		Gecis.kapat(_diplomasi_paneli)
		Gecis.kapat(_baris_paneli)
		siralama_istendi.emit()
	else:
		Gecis.kapat(_siralama_paneli)


func _teknoloji_degisti(acik: bool) -> void:
	if acik:
		_gorev_panelini_kapat()
		Gecis.kapat(_siralama_paneli)
		_ust_cubuk.siralama_dugmesini_kapat()
		_gorev_panelini_kapat()
		_ticaret_panelini_kapat()
		_butceyi_kapat()
		Gecis.kapat(_diplomasi_paneli)
		Gecis.kapat(_baris_paneli)
		teknoloji_istendi.emit()
	else:
		Gecis.kapat(_teknoloji_paneli)


## Arayüzü çentik ve yuvarlak köşelerin dışında, güvenli alanın içinde tutar.
func _guvenli_alani_uygula() -> void:
	var bosluk: Vector4 = guvenli_bosluklar(get_viewport())
	_kenar.add_theme_constant_override("margin_left", KENAR_BOSLUGU + int(ceilf(bosluk.x)))
	_kenar.add_theme_constant_override("margin_top", KENAR_BOSLUGU + int(ceilf(bosluk.y)))
	_kenar.add_theme_constant_override("margin_right", KENAR_BOSLUGU + int(ceilf(bosluk.z)))
	_kenar.add_theme_constant_override("margin_bottom", KENAR_BOSLUGU + int(ceilf(bosluk.w)))


## Güvenli alanın dışında kalan pay (sol, üst, sağ, alt), arayüzün biriminde. Güvenli alan
## yalnızca telefonda anlamlıdır; bilgisayarda bütün pencere güvenlidir.
static func guvenli_bosluklar(gorunum: Viewport) -> Vector4:
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var pencere: Vector2 = Vector2(DisplayServer.window_get_size())
	var guvenli: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	if pencere.x <= 0.0 or pencere.y <= 0.0 or guvenli.size.x <= 0.0 or guvenli.size.y <= 0.0:
		return Vector4.ZERO
	# Güvenli alan gerçek ekran pikseliyle gelir; arayüzün birimine çevrilir.
	var olcek: Vector2 = gorunum.get_visible_rect().size / pencere
	return Vector4(maxf(0.0, guvenli.position.x) * olcek.x, maxf(0.0, guvenli.position.y) * olcek.y,
			maxf(0.0, pencere.x - guvenli.end.x) * olcek.x, maxf(0.0, pencere.y - guvenli.end.y) * olcek.y)
