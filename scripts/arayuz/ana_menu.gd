class_name AnaMenu
extends CanvasLayer
## Açılışta gösterilen ana menü: Yeni oyun, Mücadeleler, Devam et, Nasıl oynanır, Ayarlar; sağ altta
## Başarımlar ve Mağaza. "Yeni oyun" önce oyun seçeneklerini soran küçük bir panel açar.
##
## Oyuncu bir seçim yapana kadar haritanın üstünde durur ve dokunuşu yutar. "Devam et" ve
## "Ayarlar -> Kaydı sil" yalnızca bir kayıt varken etkindir.

## Oyuncu yeni oyun panelinde "Başla"yı onayladığında (varsa eski kayıt zaten silindikten
## sonra) seçtiği savaş sisi tercihiyle yayılır.
signal yeni_oyun_istendi(savas_sisi: bool, senaryo: String, zorluk: String, kurallar: Dictionary, sefer: String)
## Oyuncu bir mücadeleyi başlattığında (varsa eski kayıt zaten silindikten sonra) yayılır.
signal mucadele_istendi(mucadele_id: String)
## Oyuncu "Devam et"e bastığında yayılır (yalnızca kayıt varken düğme etkindir).
signal devam_istendi
## Kayıt yuvası değişti (1-3; TASARIM 11).
signal yuva_degisti(yuva: int)
## "Grafik: Yüksek / Düşük" değiştiğinde yayılır (harita gölgelendiricileri güncellenir).
signal grafik_degisti
## "3B modeller" ayarı değişti.
signal modeller_degisti
## Harita teması (ya da temaların kilidi) değişti.
signal tema_degisti
## Ses paketi (müzik ve efektler) değişti (TASARIM 10e-3).
signal ses_paketi_degisti

const BASLIK: String = "Yerküre"
const ALT_BASLIK: String = "Gerçek dünya haritasında strateji"
const BASLIK_BOYUTU: int = 104
## Başlık ve düğme sütununun ekranın solundan uzaklığı.
const SOL_BOSLUK: float = 140.0
const LISANS_KLASORU: String = "res://lisanslar"
const LISANS_DOSYALARI: Array[String] = ["NaturalEarth.txt", "flag-icons_MIT.txt", "Cinzel_OFL.txt", "Inter_OFL.txt"]
## Lisanslar panelinin giriş satırları (her biri ayrı çevrilir).
const LISANS_GIRISI: Array[String] = ["Harita ve kabartma: Natural Earth (kamu malı).",
		"Bayraklar: lipis/flag-icons (MIT).", "Yazı tipleri: Cinzel ve Inter (SIL Open Font License 1.1).",
		"Simgeler bu oyun için çizilmiştir."]
const DUGME_BOYUTU: Vector2 = Vector2(420.0, 112.0)
## "Devam et"in yanındaki kayıt yuvası düğmesinin genişliği.
const YUVA_DUGME_GENISLIGI: float = 120.0
## Sağ alttaki Başarımlar ve Mağaza düğmelerinin boyutu.
const MAGAZA_DUGMESI_BOYUTU: Vector2 = Vector2(320.0, 112.0)
const METIN_GENISLIGI: float = 1400.0
## "Nasıl oynanır" metninin görünen yüksekliği; daha uzun metin kaydırılır.
const METIN_YUKSEKLIGI: float = 720.0
const METIN_YAZI_BOYUTU: int = 30
## Paragraflar arasındaki boşluk (piksel); boş satırdan daha az yer kaplar.
const PARAGRAF_ARALIGI: int = 18
## Ses düzeyi "−" / "+" düğmelerinin boyutu ve her basışta değişim miktarı.
## Yeni oyun panelinde zorluk ve senaryo açıklamalarına ayrılan yükseklik.
const ACIKLAMA_YUKSEKLIGI: float = 190.0
const KUCUK_DUGME_BOYUTU: Vector2 = Vector2(112.0, 112.0)
const SES_ADIMI: float = 0.1

## Nasıl oynanır paragrafları; her biri tek parça çevrilir (bkz. Dil). Sonuncusu zafer oranını alır.
const NASIL_OYNANIR_PARAGRAFLARI: Array[String] = [
	"Bir bölgeye dokunup \"Bu ülkeyle oyna\" ile ülkeni seç. İlk oyunda üstte adım adım bir rehber çıkar; Ayarlar'daki \"Rehber\" düğmesiyle yeniden açabilirsin.",
	"Bölgelere dokunarak bilgi al; kendi tümenlerinin olduğu bölgeye dokunup başka bir bölgeye yürüt.",
	"Komşu bir ülkeye savaş ilan edebilir, savaştaki bir ülkeye barış teklif edebilirsin. Barış panelinde tazminat ya da sınır bölgesi isteyebilir (öndeysen) veya verebilirsin (gerideysen); karşı tarafın kabul edip etmeyeceği önceden yazar.",
	"İstikrar: savaş, borç ve kaybedilen toprak düşürür; geliri etkiler. Ele geçirdiğin bölgelerde tümen yoksa isyan çıkabilir; tümen gönderip bastırmazsan bölge eski ülkesine döner.",
	"İnsan gücü: her tümen 10 bin asker ister; asker sayın nüfusuna bağlıdır ve yavaşça yenilenir. Kendi toprağında duran hırpalanmış tümenler buradan takviye alıp güçlenir.",
	"Hava kuvvetleri: \"Tümen kur\"dan hava kanadı kur. Savaştığın ülkenin bölgesinde \"Hava görevi\" ile kanat gönder: oradaki muharebede tümenlerine destek olur, muharebe yoksa bölgeyi bombalar. Boştaki kanatlar kendi toprağındaki muharebelere kendiliğinden destek verir.",
	"Senaryolar: yeni oyun açarken kriz, silahlanma yarışı, savaşlarla ya da ittifaklarla dolu bir dünyada başlamayı seçebilirsin (bunlar tam sürümdedir; serbest oyun ücretsizdir).",
	"Mücadeleler: belli bir ülkeyle, belli bir sürede bir hedefe ulaşmaya çalış. Üstte hedefin ve kalan gün yazar; sonunda en çok üç yıldız alırsın. En iyi sonucun saklanır.",
	"Zorluk: yeni oyun açarken Kolay, Normal ya da Zor seç. Yalnızca senin gelirini, hazineni, tümenlerinin gücünü ve yapay zekânın sana ne kadar çabuk saldıracağını değiştirir.",
	"Haberler: soldaki gazete düğmesi dünyada olan biteni listeler; habere dokununca harita oraya gider. Sıralama panelindeki \"Ülkem\" ülkenin oyun başından beri nasıl büyüdüğünü gösterir.",
	"Görevler: üst çubuktaki \"Görevler\"de her zaman üç hedefin olur; bitirince ödül alırsın, yerine yenisi gelir. Başarımlar oyunlar arasında kalır; ana menüden bakabilirsin.",
	"Hazinenle kendi bölgelerinde tümen, fabrika ya da tahkimat kur.",
	"Tümen türleri: zırhlı piyadeyi, piyade topçuyu, topçu zırhlıyı yener (%%50 fazla hasar). Zırhlı hızlı ama pahalı, piyade ucuz ama yavaş.",
	"Teknoloji: üst çubuktaki düğmeden aynı anda bir araştırma seç. Sanayi geliri, Silah saldırıyı, Savunma dayanıklılığı, Lojistik hızı artırır.",
	"Tahkimat: her seviye bölgeni savunanlara %%15 güç katar; bölge el değiştirince bir seviye düşer.",
	"Arazi: dağda savunan %%30 güçlüdür, dağa ve çöle yürümek uzun sürer; nehri geçerek saldıran tümen %%20 zayıf savaşır.",
	"İkmal: kendi ya da müttefik toprağından kopan (ona komşu olmayan) tümen her gün güç kaybeder, çölde iki katı. Düşman kıyısına çıktıysan oraya kendi filonu getir.",
	"Savaş sisi: yalnızca kendi bölgelerini, tümenlerinin olduğu yerleri ve bunların komşularını görürsün; karanlık bölgelerdeki düşman tümenleri görünmez.",
	"Her ülkenin küçük bir bonusu var (en çok %%15); bölge panelinde yazar.",
	"Bütçe: sol üstteki ülke kartına dokun. Gelirin sanayi, ticaret, kaynak satışı ve geçiş ücretlerinden gelir; ordu bakımı, kaynak alımı ve borç faizi gider. Barışta kendi toprağındaki tümenler daha az bakım ister; gereksiz tümeni birlik kartından terhis et. Hazine eksiye düşerse borçlanırsın; borç 90 günlük geliri geçerse iflas edersin: inşaat durur, tümenler güç kaybeder.",
	"Kaynaklar: petrol (sanayi ve zırhlılar) ve maden (inşaatlar). Fazlası kendiliğinden satılır, eksiği alınır; fiyat arz ve talebe göre değişir. Alamadığın petrol gelirini ve zırhlılarını, maden inşaatı yavaşlatır.",
	"Ticaret: üst çubuktaki \"Ticaret\" düğmesinden anlaşma teklif et, gelen teklifleri yanıtla. Anlaşma iki tarafa da her gün gelir getirir; kapasiteni limanlarınla (kıyı bölgende \"Liman\") artırırsın. Bir ülkeye ambargo uygulayabilirsin; savaş da ambargo sayılır.",
	"Geçitler: İstanbul, Süveyş, Panama gibi geçitlerden geçen rotalar geçidi tutana ücret öder. Savaştığın ülkenin geçidinden ne ticaretin ne donanman geçebilir; rota dolanır ya da kesilir.",
	"Barışta daha çok bölge kaybeden taraf 180 gün tazminat öder. Teslim olan ülkenin hazinesi başkentini alana geçer.",
	"Diplomasi: yabancı bir bölgede \"Diplomasi\" düğmesine bas. Saldırmazlık paktı bir yıl boyunca iki ülkenin birbirine savaş açmasını engeller. İttifakta müttefikine saldıran, seninle de savaşa girer (sana saldırana da müttefiklerin girer). Kabul için yakınlık gerekir: ticaret, ortak düşman ve pakt yakınlığı artırır; ambargo ve yakın zamandaki savaş azaltır.",
	"Donanma: limanı olan kıyı bölgende \"Tümen kur\"dan Filo seç. Filo kartına dokunup bir kıyı bölgesine dokunarak onu gönder. Düşman filolarıyla aynı kıyıda çarpışır. Düşmanın kıyısında ondan güçlü filon varsa orası ablukadadır: oradan denizden asker geçemez, ticaret rotası geçemez. Savaştığın ülkenin geçidinden filon da geçemez.",
	"Sol kenardaki düğmeler haritayı değiştirir: siyasi, diplomasi (sen / müttefik / pakt / savaştığın / tarafsız), ekonomi (bölgelerin sanayisi) ve ticaret (rotalar, limanlar, geçitler; geçide dokununca bilgisi açılır).",
	"Olaylar: ara sıra ülkene iki seçenekli bir olay gelir; oyun durur, her seçeneğin etkisi kartta yazar.",
	"Amaç: kıtandaki bölgelerin %%%d'ı ya da daha fazlasını ele geçirmek ya da ülkeni teslim olmaktan korumak.",
]

var _kok: Control = null
var _kayit_var: bool = false
var _devam: Button = null
var _yuva_dugmesi: Button = null
var _yuva_ozeti: Label = null
var _yuva: int = 1
## Kayıt dosyası eski bir sürüme aitse (açılamaz) başlığın altında görünen uyarı.
var _eski_kayit_yazisi: Label = null
var _kaydi_sil: Button = null
var _yeni_oyun_onayi: ConfirmationDialog = null
var _kaydi_sil_onayi: ConfirmationDialog = null
var _nasil_oynanir_paneli: CenterContainer = null
var _ayarlar_paneli: CenterContainer = null
var _yeni_oyun_paneli: CenterContainer = null
var _lisanslar_paneli: CenterContainer = null
var _basarimlar_paneli: CenterContainer = null
## Başarım satırlarının durduğu ızgara (panel her açılışta yeniden doldurulur).
var _basarim_izgarasi: GridContainer = null
## Ana düğmelerin paneli; bir alt panel (yeni oyun, ayarlar) açıkken gizlenir ki arkadan sızmasın.
var _ana_ortalayici: CenterContainer = null
var _savas_sisi: Button = null
var _animasyonlar: Button = null
var _ses_duzeyi: Label = null
var _sessiz: Button = null
var _muzik: Button = null
var _titresim: Button = null
var _dil: Button = null
var _tema: Button = null
var _ses_paketi: Button = null
var _modeller: Button = null
var _alt_baslik: Label = null
## Sağ alttaki düğmeler (Başarımlar, Mağaza); bir alt panel açıkken gizlenir.
var _sag_alt: HBoxContainer = null
var _mucadele_paneli: CenterContainer = null
var _mucadele_listesi: MucadelePaneli = null
## Onay bekleyen mücadele; boşsa onay penceresi yeni oyun içindir.
var _bekleyen_mucadele: String = ""
## Mücadele kartlarındaki ülke adı ve bayrağı için (main.gd kur()'dan önce verir).
var dunya: Dunya = null
var _magaza_paneli: CenterContainer = null
## Mağaza kapanınca dönülecek alt panel (yeni oyun); yoksa ana menüye dönülür.
var _magaza_donusu: CenterContainer = null
var _basla: Button = null
var _senaryo: Button = null
var _senaryo_aciklamasi: Label = null
## Seçili senaryonun Senaryo.tanimlar() içindeki sırası.
var _senaryo_sirasi: int = 0
var _zorluk: Button = null
## Kıta seferi (TASARIM 5e): 0 = bütün dünya, sonrakiler Sefer.tanimlar() sırasıyla.
var _sefer: Button = null
var _sefer_aciklamasi: Label = null
var _sefer_sirasi: int = 0
var _zorluk_aciklamasi: Label = null
## Seçili zorluğun Zorluk.tanimlar() içindeki sırası.
var _zorluk_sirasi: int = 0
## Özel kurallar (TASARIM 5d): yeni oyun panelinden açılan alt panel.
var _kurallar_paneli: CenterContainer = null
var _kurallar: KurallarPaneli = null
var _kurallar_dugmesi: Button = null
var _grafik: Button = null
var _rehber: Button = null


func kur() -> void:
	layer = 10

	_kok = Control.new()
	_kok.theme = ArayuzTemasi.olustur()
	_kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_kok)

	# Arkada harita yavaşça kayar (bkz. HaritaKamerasi.menu_gezintisi); üstünde soldan sağa
	# açılan koyu bir örtü, sol taraftaki başlık ve düğmeler okunaklı kalsın diye. Örtü
	# dokunuşu yutar: menü açıkken harita kımıldamaz.
	var ortu: TextureRect = TextureRect.new()
	ortu.texture = _ortu_dokusu()
	ortu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ortu.stretch_mode = TextureRect.STRETCH_SCALE
	ortu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(ortu)

	var ana_ortalayici: CenterContainer = CenterContainer.new()
	ana_ortalayici.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	ana_ortalayici.offset_left = SOL_BOSLUK
	ana_ortalayici.offset_right = SOL_BOSLUK + DUGME_BOYUTU.x + 80.0
	ana_ortalayici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kok.add_child(ana_ortalayici)
	_ana_ortalayici = ana_ortalayici

	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	dikey.custom_minimum_size = Vector2(DUGME_BOYUTU.x, 0.0)
	ana_ortalayici.add_child(dikey)

	var baslik: Label = Bilesenler.baslik(Bicim.buyuk_harf(BASLIK), BASLIK_BOYUTU)
	baslik.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	dikey.add_child(baslik)
	_alt_baslik = Bilesenler.ikincil_yazi(ALT_BASLIK)
	ArayuzTemasi.yazi_ayarla(_alt_baslik, ArayuzTemasi.YAZI_GOVDE)
	dikey.add_child(_alt_baslik)
	var cizgi: ColorRect = ColorRect.new()
	cizgi.color = ArayuzTemasi.VURGU
	cizgi.custom_minimum_size = Vector2(120.0, 3.0)
	cizgi.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	dikey.add_child(cizgi)
	var ara: Control = Control.new()
	ara.custom_minimum_size = Vector2(0.0, ArayuzTemasi.BOSLUK_3)
	dikey.add_child(ara)

	_eski_kayit_yazisi = Label.new()
	_eski_kayit_yazisi.text = "Bu kayıt eski bir sürüme ait.\nYeni oyun başlat."
	_eski_kayit_yazisi.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	_eski_kayit_yazisi.hide()
	dikey.add_child(_eski_kayit_yazisi)

	var yeni_oyun: Button = _dugme_ekle(dikey, "Yeni oyun", "oynat")
	yeni_oyun.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME
	yeni_oyun.pressed.connect(_yeni_oyun_basildi)

	_mucadele_paneli = _mucadele_paneli_olustur()
	var mucadeleler: Button = _dugme_ekle(dikey, "Mücadeleler", "mucadele")
	mucadeleler.pressed.connect(func() -> void:
		_mucadele_listesi.yenile()
		_alt_paneli_ac(_mucadele_paneli))

	var devam_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	devam_sirasi.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	dikey.add_child(devam_sirasi)
	_devam = Bilesenler.ikincil_dugme("Devam et", "tarih", Vector2(DUGME_BOYUTU.x - YUVA_DUGME_GENISLIGI - ArayuzTemasi.BOSLUK_2,
			DUGME_BOYUTU.y))
	_devam.alignment = HORIZONTAL_ALIGNMENT_LEFT
	devam_sirasi.add_child(_devam)
	_devam.pressed.connect(func() -> void:
		_kok.hide()
		devam_istendi.emit())
	# Kayıt yuvası: dokundukça 1 → 2 → 3 → 1 (TASARIM 11).
	_yuva_dugmesi = Bilesenler.ikincil_dugme("", "", Vector2(YUVA_DUGME_GENISLIGI, DUGME_BOYUTU.y))
	ArayuzTemasi.yazi_ayarla(_yuva_dugmesi, ArayuzTemasi.YAZI_KUCUK)
	_yuva_dugmesi.pressed.connect(func() -> void:
		yuva_degisti.emit(_yuva % KayitYoneticisi.YUVA_SAYISI + 1))
	devam_sirasi.add_child(_yuva_dugmesi)
	_yuva_ozeti = Bilesenler.ikincil_yazi()
	_yuva_ozeti.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_yuva_ozeti.custom_minimum_size.x = DUGME_BOYUTU.x
	_yuva_ozeti.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	dikey.add_child(_yuva_ozeti)

	_yeni_oyun_onayi = ArayuzTemasi.onay_penceresi_olustur()
	_yeni_oyun_onayi.dialog_text = "Mevcut kayıt silinip yeni bir oyuna başlanacak. Emin misin?"
	_yeni_oyun_onayi.confirmed.connect(_yeni_oyun_onaylandi)
	_kok.add_child(_yeni_oyun_onayi)

	_nasil_oynanir_paneli = _bilgi_paneli_olustur("Nasıl oynanır", "bilgi",
			"\n".join(PackedStringArray(NASIL_OYNANIR_PARAGRAFLARI.map(func(p: String) -> String: return Dil.m(p))))
			% roundi(Oyun.ZAFER_ORANI * 100))
	var nasil_oynanir: Button = _dugme_ekle(dikey, "Nasıl oynanır", "bilgi")
	nasil_oynanir.pressed.connect(func() -> void: _alt_paneli_ac(_nasil_oynanir_paneli))

	_basarimlar_paneli = _basarimlar_paneli_olustur()

	_lisanslar_paneli = _bilgi_paneli_olustur("Lisanslar", "lisans", _lisans_metni())
	_ayarlar_paneli = _ayarlar_paneli_olustur()
	_yeni_oyun_paneli = _yeni_oyun_paneli_olustur()
	var ayarlar: Button = _dugme_ekle(dikey, "Ayarlar", "ayarlar")
	ayarlar.pressed.connect(func() -> void: _alt_paneli_ac(_ayarlar_paneli))
	_magazayi_kur()

	_kok.hide()


## Mağaza paneli; sağ altta Başarımlar ve Mağaza düğmeleri (sol sütunda altıncı düğmeye yer yok).
func _magazayi_kur() -> void:
	_magaza_paneli = CenterContainer.new()
	_magaza_paneli.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(_magaza_paneli)
	var panel: MagazaPaneli = MagazaPaneli.new()
	_magaza_paneli.add_child(panel)
	panel.kapat_basildi.connect(_magazayi_kapat)
	panel.sahiplik_degisti.connect(_sahiplik_degisti)
	_magaza_paneli.hide()

	_sag_alt = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	_sag_alt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_sag_alt.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_sag_alt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_sag_alt.offset_right = -SOL_BOSLUK
	_sag_alt.offset_bottom = -ArayuzTemasi.BOSLUK_6
	_kok.add_child(_sag_alt)
	var basarimlar: Button = Bilesenler.ikincil_dugme("Başarımlar", "basarim", MAGAZA_DUGMESI_BOYUTU)
	basarimlar.pressed.connect(func() -> void:
		_basarimlari_doldur()
		_alt_paneli_ac(_basarimlar_paneli))
	_sag_alt.add_child(basarimlar)
	var magaza: Button = Bilesenler.ikincil_dugme("Mağaza", "magaza", MAGAZA_DUGMESI_BOYUTU)
	magaza.pressed.connect(func() -> void: _magazayi_ac(null))
	_sag_alt.add_child(magaza)
	_sahiplik_degisti()


## Mücadele listesi (TASARIM 5c); kilitli bir mücadeleden mağazaya gidilirse geri buraya dönülür.
func _mucadele_paneli_olustur() -> CenterContainer:
	var ortalayici: CenterContainer = CenterContainer.new()
	ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(ortalayici)
	_mucadele_listesi = MucadelePaneli.new()
	_mucadele_listesi.dunya = dunya
	ortalayici.add_child(_mucadele_listesi)
	_mucadele_listesi.kapat_basildi.connect(func() -> void: _alt_paneli_kapat(ortalayici))
	_mucadele_listesi.magaza_istendi.connect(func() -> void: _magazayi_ac(ortalayici))
	_mucadele_listesi.basla_istendi.connect(_mucadele_basla_basildi)
	ortalayici.hide()
	return ortalayici


func _mucadele_basla_basildi(mucadele_id: String) -> void:
	_bekleyen_mucadele = mucadele_id
	if _kayit_var:
		_yeni_oyun_onayi.popup_centered()
	else:
		_yeni_oyun_onaylandi()


## `donus` verilirse (yeni oyun paneli) mağaza kapanınca oraya dönülür.
func _magazayi_ac(donus: CenterContainer) -> void:
	_magaza_donusu = donus
	if donus != null:
		donus.hide()
	_alt_paneli_ac(_magaza_paneli)


func _magazayi_kapat() -> void:
	if _magaza_donusu != null:
		_magaza_paneli.hide()
		Gecis.ac(_magaza_donusu)
		_magaza_donusu = null
	else:
		_alt_paneli_kapat(_magaza_paneli)


## Satın alımdan sonra kilitler, tema ve destekçi yazısı yenilenir.
func _sahiplik_degisti() -> void:
	_senaryo_yazisini_yenile()
	_mucadele_listesi.yenile()
	_kurallar.yenile()
	_kurallar_yazisini_yenile()
	_ayar_yazilarini_yenile()
	_alt_baslik.text = "Desteğin için teşekkürler!" if Magaza.sahip_mi("destek") else ALT_BASLIK
	tema_degisti.emit()
	ses_paketi_degisti.emit()


## Açık temalar arasında bir sonrakine geçer (kilitliler atlanır; onlar mağazada görünür).
func _temayi_degistir() -> void:
	var acik: Array[String] = []
	for t: Dictionary in HaritaPaleti.temalar():
		if Magaza.acik_mi("tema", str(t["id"])):
			acik.append(str(t["id"]))
	Ayarlar.harita_temasi = acik[(acik.find(str(HaritaPaleti.tema()["id"])) + 1) % acik.size()]
	Ayarlar.kaydet()
	tema_degisti.emit()
	_ayar_yazilarini_yenile()


## Soldan sağa koyudan yarı saydama giden örtü dokusu.
static func _ortu_dokusu() -> GradientTexture2D:
	var gecis: Gradient = Gradient.new()
	gecis.colors = PackedColorArray([Color(ArayuzTemasi.ZEMIN, 0.92), Color(ArayuzTemasi.ZEMIN, 0.72),
			Color(ArayuzTemasi.ZEMIN, 0.35)])
	gecis.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	var doku: GradientTexture2D = GradientTexture2D.new()
	doku.gradient = gecis
	doku.fill_from = Vector2(0.0, 0.5)
	doku.fill_to = Vector2(1.0, 0.5)
	doku.width = 256
	doku.height = 4
	return doku


## lisanslar/ klasöründeki her metni başlığıyla birlikte tek metinde toplar.
static func _lisans_metni() -> String:
	var parcalar: PackedStringArray = PackedStringArray(["\n".join(PackedStringArray(LISANS_GIRISI.map(func(m: String) -> String: return Dil.m(m))))])
	for dosya: String in LISANS_DOSYALARI:
		var metin: String = FileAccess.get_file_as_string(LISANS_KLASORU.path_join(dosya))
		if metin == "":
			metin = Dil.m("(lisans dosyası bulunamadı: %s)") % dosya
		parcalar.append(Dil.m("— %s —\n%s") % [dosya.get_basename().replace("_", " "), metin.strip_edges()])
	return "\n\n".join(parcalar)


## Menüyü gösterir. `kayit_var`, "Devam et" ve "Kaydı sil" düğmelerinin başlangıç durumunu
## belirler (main.gd, açılabilen bir kayıt bulunca true verir). `eski_kayit` true ise kayıt
## dosyası var ama eski bir sürüme ait: "Devam et" kapalı kalır, uyarı yazısı görünür ve
## "Yeni oyun" onay sormadan eski kaydı silip yeni oyuna başlar.
## Menü ekranda mı?
func gorunur_mu() -> bool:
	return _kok.visible


## Android geri tuşu: açık bir onay penceresi ya da alt panel (yeni oyun, ayarlar, nasıl
## oynanır) varsa onu kapatır ve true döner; menünün kendisindeyse false döner (main.gd
## uygulamadan çıkar).
func geri_basildi() -> bool:
	for pencere: ConfirmationDialog in [_yeni_oyun_onayi, _kaydi_sil_onayi]:
		if pencere.visible:
			pencere.hide()
			return true
	if _magaza_paneli.visible:
		_magazayi_kapat()
		return true
	if _kurallar_paneli.visible:
		_kurallar.kapat_basildi.emit()
		return true
	if _lisanslar_paneli.visible:
		_lisanslar_paneli.hide()
		Gecis.ac(_ayarlar_paneli)
		return true
	for panel: CenterContainer in [_yeni_oyun_paneli, _ayarlar_paneli, _nasil_oynanir_paneli, _basarimlar_paneli,
			_mucadele_paneli]:
		if panel.visible:
			_alt_paneli_kapat(panel)
			return true
	return false


func goster(kayit_var: bool, eski_kayit: bool = false) -> void:
	_kayit_var_ayarla(kayit_var)
	_eski_kayit_yazisi.visible = eski_kayit
	if eski_kayit:
		_kaydi_sil.disabled = false
	_kok.show()


## Seçili kayıt yuvasını ve özetini yazar (bkz. main.gd, _yuva_ozeti_metni).
func yuvayi_goster(yuva: int, ozet: String) -> void:
	_yuva = yuva
	_yuva_dugmesi.text = Dil.m("Yuva\n%d") % yuva
	_yuva_ozeti.text = Dil.m("Yuva %d · %s") % [yuva, ozet]


func _kayit_var_ayarla(kayit_var: bool) -> void:
	_kayit_var = kayit_var
	_devam.disabled = not kayit_var
	_kaydi_sil.disabled = not kayit_var


func _dugme_ekle(ebeveyn: Control, metin: String, simge: String = "") -> Button:
	var dugme: Button = Bilesenler.ikincil_dugme(metin, simge, DUGME_BOYUTU)
	dugme.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	dugme.alignment = HORIZONTAL_ALIGNMENT_LEFT if simge != "" else HORIZONTAL_ALIGNMENT_CENTER
	ebeveyn.add_child(dugme)
	return dugme


## Ortalanmış, başlık + kaydırılabilir metin + "Kapat" düğmesinden oluşan, başlangıçta
## gizli bir bilgi paneli kurar (Nasıl oynanır için kullanılır). Döndürülen CenterContainer
## göster/gizle için kullanılır (içindeki PanelContainer değil — gizli bir ebeveynin
## görünür bir çocuğu yine görünmez).
func _bilgi_paneli_olustur(baslik_metni: String, simge: String, govde_metni: String) -> CenterContainer:
	var ortalayici: CenterContainer = CenterContainer.new()
	ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(ortalayici)

	var panel: BaslikliPanel = BaslikliPanel.new(baslik_metni)
	panel.isaret_ayarla(Simgeler.dugum(simge, 44.0, ArayuzTemasi.VURGU))
	ortalayici.add_child(panel)
	var dikey: VBoxContainer = panel.govde
	dikey.custom_minimum_size = Vector2(METIN_GENISLIGI, 0.0)
	dikey.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)

	# Metin uzarsa ekrandan taşmasın: belli bir yükseklikten sonra parmakla kaydırılır.
	var kaydirici: ScrollContainer = ScrollContainer.new()
	kaydirici.custom_minimum_size = Vector2(0.0, METIN_YUKSEKLIGI)
	kaydirici.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dikey.add_child(kaydirici)
	var govde: Label = Label.new()
	govde.text = govde_metni
	govde.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	govde.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ArayuzTemasi.yazi_ayarla(govde, METIN_YAZI_BOYUTU)
	govde.add_theme_constant_override("paragraph_spacing", PARAGRAF_ARALIGI)
	kaydirici.add_child(govde)

	var kapat: Button = _dugme_ekle(dikey, "Kapat")
	kapat.pressed.connect(func() -> void: _alt_paneli_kapat(ortalayici))

	ortalayici.hide()
	return ortalayici


## Başarımlar listesi (TASARIM 8h): iki sütunlu ızgara, kaydırılabilir; açılanlar renkli simge ve
## tarihle, açılmayanlar soluk.
func _basarimlar_paneli_olustur() -> CenterContainer:
	var ortalayici: CenterContainer = CenterContainer.new()
	ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(ortalayici)
	var panel: BaslikliPanel = BaslikliPanel.new("Başarımlar")
	panel.isaret_ayarla(Simgeler.dugum("basarim", 44.0, ArayuzTemasi.VURGU))
	ortalayici.add_child(panel)
	var dikey: VBoxContainer = panel.govde
	dikey.custom_minimum_size = Vector2(METIN_GENISLIGI, 0.0)
	dikey.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	var kaydirici: ScrollContainer = ScrollContainer.new()
	kaydirici.custom_minimum_size = Vector2(0.0, METIN_YUKSEKLIGI)
	kaydirici.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dikey.add_child(kaydirici)
	_basarim_izgarasi = GridContainer.new()
	_basarim_izgarasi.columns = 2
	_basarim_izgarasi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basarim_izgarasi.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	_basarim_izgarasi.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_2)
	kaydirici.add_child(_basarim_izgarasi)
	var kapat: Button = _dugme_ekle(dikey, "Kapat")
	kapat.pressed.connect(func() -> void: _alt_paneli_kapat(ortalayici))
	ortalayici.hide()
	return ortalayici


func _basarimlari_doldur() -> void:
	for cocuk: Node in _basarim_izgarasi.get_children():
		cocuk.queue_free()
	for t: Dictionary in Basarimlar.tanimlar():
		var acik: bool = Basarimlar.acilanlar.has(str(t["id"]))
		var kart: PanelContainer = Bilesenler.kart()
		kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kart.modulate.a = 1.0 if acik else 0.45
		var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
		kart.add_child(sira)
		sira.add_child(Simgeler.dugum(str(t.get("simge", "basarim")), 48.0,
				ArayuzTemasi.VURGU if acik else ArayuzTemasi.IKINCIL_YAZI))
		var yazilar: VBoxContainer = Bilesenler.yigin(2)
		yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sira.add_child(yazilar)
		yazilar.add_child(Bilesenler.baslik(str(t["ad"]), ArayuzTemasi.YAZI_GOVDE))
		var aciklama: Label = Bilesenler.ikincil_yazi(str(t["aciklama"]))
		aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		yazilar.add_child(aciklama)
		if acik:
			yazilar.add_child(Bilesenler.ikincil_yazi(Dil.m("Açıldı: %s") % Basarimlar.acilanlar[str(t["id"])]))
		_basarim_izgarasi.add_child(kart)


func _ayarlar_paneli_olustur() -> CenterContainer:
	var ortalayici: CenterContainer = CenterContainer.new()
	ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(ortalayici)

	var panel: BaslikliPanel = BaslikliPanel.new("Ayarlar")
	panel.isaret_ayarla(Simgeler.dugum("ayarlar", 44.0, ArayuzTemasi.VURGU))
	ortalayici.add_child(panel)
	var dikey: VBoxContainer = panel.govde
	dikey.custom_minimum_size = Vector2(DUGME_BOYUTU.x * 2.0 + ArayuzTemasi.BOSLUK_2 + 80.0, 0.0)
	dikey.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	# Düğmeler iki sütunda durur; tek sütunda panel ekrandan taşıyordu.
	var izgara: GridContainer = GridContainer.new()
	izgara.columns = 2
	izgara.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	izgara.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	izgara.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_2)

	_animasyonlar = _dugme_ekle(izgara, "")
	_animasyonlar.toggle_mode = true
	_animasyonlar.button_pressed = not Ayarlar.animasyonlar_azaltilmis
	_animasyonlar.toggled.connect(func(acik: bool) -> void:
		Ayarlar.animasyonlar_azaltilmis = not acik
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile())

	var ses_sirasi: HBoxContainer = HBoxContainer.new()
	ses_sirasi.alignment = BoxContainer.ALIGNMENT_CENTER
	ses_sirasi.add_theme_constant_override("separation", 12)
	dikey.add_child(ses_sirasi)
	var azalt: Button = _dugme_ekle(ses_sirasi, "−")
	azalt.custom_minimum_size = KUCUK_DUGME_BOYUTU
	azalt.pressed.connect(_ses_duzeyini_degistir.bind(-SES_ADIMI))
	_ses_duzeyi = Label.new()
	_ses_duzeyi.custom_minimum_size = Vector2(200.0, 0.0)
	_ses_duzeyi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ses_sirasi.add_child(_ses_duzeyi)
	var artir: Button = _dugme_ekle(ses_sirasi, "+")
	artir.custom_minimum_size = KUCUK_DUGME_BOYUTU
	artir.pressed.connect(_ses_duzeyini_degistir.bind(SES_ADIMI))
	_titresim = _dugme_ekle(ses_sirasi, "")
	_titresim.toggle_mode = true
	_titresim.button_pressed = Ayarlar.titresim
	_titresim.toggled.connect(func(acik: bool) -> void:
		Ayarlar.titresim = acik
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile()
		Titresim.titret(Titresim.KISA))

	dikey.add_child(izgara)
	_tema = _dugme_ekle(izgara, "")
	ArayuzTemasi.yazi_ayarla(_tema, ArayuzTemasi.YAZI_KUCUK)
	_tema.pressed.connect(_temayi_degistir)
	_modeller = _dugme_ekle(izgara, "")
	_modeller.toggle_mode = true
	_modeller.button_pressed = Ayarlar.modeller_3b
	_modeller.toggled.connect(func(acik: bool) -> void:
		Ayarlar.modeller_3b = acik
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile()
		modeller_degisti.emit())
	_sessiz = _dugme_ekle(izgara, "")
	_sessiz.toggle_mode = true
	_sessiz.button_pressed = Ayarlar.sessiz
	_sessiz.toggled.connect(func(acik: bool) -> void:
		Ayarlar.sessiz = acik
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile())
	_muzik = _dugme_ekle(izgara, "")
	_muzik.toggle_mode = true
	_muzik.button_pressed = Ayarlar.muzik_acik
	_muzik.toggled.connect(func(acik: bool) -> void:
		Ayarlar.muzik_acik = acik
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile())
	_grafik = _dugme_ekle(izgara, "")
	_grafik.toggle_mode = true
	_grafik.button_pressed = not Ayarlar.grafik_dusuk
	_grafik.toggled.connect(func(yuksek: bool) -> void:
		Ayarlar.grafik_dusuk = not yuksek
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile()
		grafik_degisti.emit())
	_rehber = _dugme_ekle(izgara, "")
	_rehber.toggle_mode = true
	_rehber.button_pressed = Ayarlar.rehber_adimi >= 0
	_rehber.toggled.connect(func(acik: bool) -> void:
		# Açmak rehberi baştan başlatır; kapatmak bir daha göstermez.
		Ayarlar.rehber_adimi = 0 if acik else -1
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile())
	_ayar_yazilarini_yenile()

	_kaydi_sil = _dugme_ekle(izgara, "Kaydı sil")
	_kaydi_sil.pressed.connect(func() -> void: _kaydi_sil_onayi.popup_centered())

	_kaydi_sil_onayi = ArayuzTemasi.onay_penceresi_olustur()
	_kaydi_sil_onayi.dialog_text = "Kayıtlı oyun silinecek. Emin misin?"
	_kaydi_sil_onayi.confirmed.connect(_kaydi_silindi)
	panel.add_child(_kaydi_sil_onayi)

	var lisanslar: Button = _dugme_ekle(izgara, "Lisanslar", "lisans")
	lisanslar.pressed.connect(func() -> void:
		ortalayici.hide()
		Gecis.ac(_lisanslar_paneli))

	# Dil değişince sahne yeniden kurulur (bkz. TASARIM.md 10g); düğme her iki dilde de okunur.
	_dil = _dugme_ekle(izgara, "")
	_dil.text = "Dil: Türkçe" if Dil.kod == "tr" else "Language: English"
	_dil.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_dil.pressed.connect(func() -> void:
		Ayarlar.dil = "en" if Dil.kod == "tr" else "tr"
		Ayarlar.kaydet()
		Dil.uygula(Ayarlar.dil)
		get_tree().reload_current_scene.call_deferred())

	# Yazı boyutu (TASARIM 10h): bütün arayüz yeni boyutla kurulsun diye sahne yeniden kurulur.
	var yazi_boyutu: Button = _dugme_ekle(izgara, "Yazı boyutu: Büyük" if Ayarlar.yazi_buyuk else "Yazı boyutu: Normal")
	yazi_boyutu.pressed.connect(func() -> void:
		Ayarlar.yazi_buyuk = not Ayarlar.yazi_buyuk
		Ayarlar.kaydet()
		get_tree().reload_current_scene.call_deferred())

	# Ses paketi: açık paketler arasında döner (kilitliler mağazada; TASARIM 10e-3).
	_ses_paketi = _dugme_ekle(izgara, "")
	_ses_paketi.pressed.connect(func() -> void:
		Ayarlar.ses_paketi = SesPaketleri.sonraki()
		Ayarlar.kaydet()
		_ayar_yazilarini_yenile()
		ses_paketi_degisti.emit())

	# Kapat başlıkta (satır sayısı ekrana sığsın). Sıralar: animasyon ve grafik, tema ve 3B, sessiz ve
	# müzik, rehber ve kayıt, lisanslar ve dil, yazı boyutu ve ses paketi.
	var kapat: Button = Bilesenler.ikincil_dugme("", "kapat", Vector2(96.0, 96.0))
	kapat.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kapat.pressed.connect(func() -> void: _alt_paneli_kapat(ortalayici))
	panel.sag_alan.add_child(kapat)
	izgara.move_child(_grafik, 1)

	ortalayici.hide()
	return ortalayici


func _ses_duzeyini_degistir(fark: float) -> void:
	Ayarlar.ses_duzeyi = clampf(snappedf(Ayarlar.ses_duzeyi + fark, SES_ADIMI), 0.0, 1.0)
	Ayarlar.kaydet()
	_ayar_yazilarini_yenile()


func _ayar_yazilarini_yenile() -> void:
	_animasyonlar.text = "Animasyonlar: Açık" if _animasyonlar.button_pressed else "Animasyonlar: Azaltılmış"
	_ses_duzeyi.text = Dil.m("Ses: %%%d") % roundi(Ayarlar.ses_duzeyi * 100.0)
	_sessiz.text = "Sessiz: Açık" if _sessiz.button_pressed else "Sessiz: Kapalı"
	_tema.text = Dil.m("Harita teması:\n%s") % Dil.m(str(HaritaPaleti.tema()["ad"]))
	if _ses_paketi != null:
		_ses_paketi.text = Dil.m("Ses paketi: %s") % Dil.m(str(SesPaketleri.secili().get("ad", "Standart")))
	_modeller.text = "3B modeller: Açık" if _modeller.button_pressed else "3B modeller: Kapalı"
	_muzik.text = "Müzik: Açık" if _muzik.button_pressed else "Müzik: Kapalı"
	_titresim.text = "Titreşim: Açık" if _titresim.button_pressed else "Titreşim: Kapalı"
	if _rehber != null:
		_rehber.text = "Rehber: Açık" if _rehber.button_pressed else "Rehber: Kapalı"
	if _grafik != null:
		_grafik.text = "Grafik: Yüksek" if _grafik.button_pressed else "Grafik: Düşük"


func _alt_paneli_ac(panel: CenterContainer) -> void:
	_ana_ortalayici.hide()
	_sag_alt.hide()
	Gecis.ac(panel)


func _alt_paneli_kapat(panel: CenterContainer) -> void:
	panel.hide()
	Gecis.ac(_ana_ortalayici)
	_sag_alt.show()


## Yeni oyun seçenekleri: yan yana zorluk ve senaryo (altlarında açıklamaları), savaş sisi,
## en altta "Vazgeç" ve "Başla".
func _yeni_oyun_paneli_olustur() -> CenterContainer:
	var ortalayici: CenterContainer = CenterContainer.new()
	ortalayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(ortalayici)

	var panel: BaslikliPanel = BaslikliPanel.new("Yeni oyun")
	panel.isaret_ayarla(Simgeler.dugum("oynat", 44.0, ArayuzTemasi.VURGU))
	ortalayici.add_child(panel)
	var dikey: VBoxContainer = panel.govde
	dikey.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_3)

	var secimler: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	dikey.add_child(secimler)
	var zorluk_sutunu: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	secimler.add_child(zorluk_sutunu)
	var senaryo_sutunu: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	secimler.add_child(senaryo_sutunu)
	var sefer_sutunu: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	secimler.add_child(sefer_sutunu)

	# Zorluk: her dokunuş bir sonrakine geçer (TASARIM 5b).
	_zorluk = _dugme_ekle(zorluk_sutunu, "")
	for i: int in Zorluk.tanimlar().size():
		if Zorluk.tanimlar()[i]["id"] == Zorluk.VARSAYILAN:
			_zorluk_sirasi = i
	_zorluk.pressed.connect(func() -> void:
		_zorluk_sirasi = (_zorluk_sirasi + 1) % maxi(1, Zorluk.tanimlar().size())
		_zorluk_yazisini_yenile())
	_zorluk_aciklamasi = _secenek_aciklamasi(zorluk_sutunu)
	_zorluk_yazisini_yenile()

	# Savaş sisi ve özel kurallar yan yana.
	var ayar_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	dikey.add_child(ayar_sirasi)
	_savas_sisi = _dugme_ekle(ayar_sirasi, "")
	_kurallar_dugmesi = _dugme_ekle(ayar_sirasi, "", "ayarlar")
	_kurallar_dugmesi.pressed.connect(func() -> void:
		ortalayici.hide()
		Gecis.ac(_kurallar_paneli))
	_kurallar_paneli_olustur(ortalayici)
	_savas_sisi.toggle_mode = true
	_savas_sisi.button_pressed = true
	_savas_sisi.toggled.connect(func(_acik: bool) -> void: _savas_sisi_yazisini_yenile())
	_savas_sisi_yazisini_yenile()

	# Senaryo: her dokunuş bir sonrakine geçer; altında açıklaması (bkz. TASARIM 5a).
	_senaryo = _dugme_ekle(senaryo_sutunu, "")
	_senaryo.pressed.connect(func() -> void:
		_senaryo_sirasi = (_senaryo_sirasi + 1) % maxi(1, Senaryo.tanimlar().size())
		_senaryo_yazisini_yenile())
	_senaryo_aciklamasi = _secenek_aciklamasi(senaryo_sutunu)

	# Harita: bütün dünya ya da bir kıta seferi; her dokunuş bir sonrakine geçer (TASARIM 5e).
	_sefer = _dugme_ekle(sefer_sutunu, "", "alan")
	_sefer.pressed.connect(func() -> void:
		_sefer_sirasi = (_sefer_sirasi + 1) % (Sefer.tanimlar().size() + 1)
		_senaryo_yazisini_yenile())
	_sefer_aciklamasi = _secenek_aciklamasi(sefer_sutunu)

	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	dikey.add_child(alt)
	var vazgec: Button = _dugme_ekle(alt, "Vazgeç")
	vazgec.pressed.connect(func() -> void: _alt_paneli_kapat(ortalayici))
	_basla = _dugme_ekle(alt, "Başla")
	_basla.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME
	_basla.pressed.connect(_basla_basildi)
	_senaryo_yazisini_yenile()

	ortalayici.hide()
	return ortalayici


## Özel kurallar alt paneli; kapanınca yeni oyun paneline, mağazadan da kurallar paneline dönülür.
func _kurallar_paneli_olustur(yeni_oyun: CenterContainer) -> void:
	_kurallar_paneli = CenterContainer.new()
	_kurallar_paneli.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.add_child(_kurallar_paneli)
	_kurallar = KurallarPaneli.new()
	_kurallar_paneli.add_child(_kurallar)
	_kurallar.kapat_basildi.connect(func() -> void:
		_kurallar_paneli.hide()
		Gecis.ac(yeni_oyun))
	_kurallar.magaza_istendi.connect(func() -> void: _magazayi_ac(_kurallar_paneli))
	_kurallar.degisti.connect(_kurallar_yazisini_yenile)
	_kurallar_paneli.hide()
	_kurallar_yazisini_yenile()


func _kurallar_yazisini_yenile() -> void:
	var sayi: int = _secili_kurallar().size()
	_kurallar_dugmesi.text = Dil.m("Özel kurallar: %d değişik") % sayi if sayi > 0 else "Özel kurallar: Yok"


## Seçili kurallardan şu an açık olanlar (deneme sıfırlanınca kilitlenen kural düşer).
func _secili_kurallar() -> Dictionary[String, String]:
	var sonuc: Dictionary[String, String] = {}
	for id: String in _kurallar.secimler:
		if Magaza.acik_mi("kural", id):
			sonuc[id] = _kurallar.secimler[id]
	return sonuc


## Bir seçeneğin altındaki açıklama; panel açıklama değişince zıplamasın diye yeri sabittir.
func _secenek_aciklamasi(ebeveyn: Control) -> Label:
	var yazi: Label = Bilesenler.ikincil_yazi()
	yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazi.custom_minimum_size = Vector2(DUGME_BOYUTU.x, ACIKLAMA_YUKSEKLIGI)
	yazi.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ebeveyn.add_child(yazi)
	return yazi


func _zorluk_yazisini_yenile() -> void:
	var t: Dictionary = Zorluk.tanim(_secili_zorluk())
	_zorluk.text = Dil.m("Zorluk: %s") % t.get("ad", "Normal")
	_zorluk_aciklamasi.text = str(t.get("aciklama", ""))


func _secili_zorluk() -> String:
	var tanimlar: Array[Dictionary] = Zorluk.tanimlar()
	return str(tanimlar[_zorluk_sirasi % tanimlar.size()]["id"]) if not tanimlar.is_empty() else Zorluk.VARSAYILAN


func _senaryo_yazisini_yenile() -> void:
	var tanimlar: Array[Dictionary] = Senaryo.tanimlar()
	if tanimlar.is_empty():
		_senaryo.text = "Senaryo: Serbest oyun"
		_senaryo_aciklamasi.text = ""
		return
	var t: Dictionary = tanimlar[_senaryo_sirasi % tanimlar.size()]
	var acik: bool = Magaza.acik_mi("senaryo", str(t["id"]))
	_senaryo.text = Dil.m("Senaryo: %s") % t["ad"]
	_senaryo_aciklamasi.text = str(t.get("aciklama", "")) + ("" if acik else Dil.m("\nKilitli: %s ile açılır.") % str(Magaza.paketi("senaryo", str(t["id"])).get("ad", "")))
	_sefer_yazisini_yenile()
	var sefer_acik: bool = Magaza.acik_mi("sefer", _secili_sefer())
	_basla.text = "Başla" if acik and sefer_acik else "Mağazada gör"


func _sefer_yazisini_yenile() -> void:
	var sefer_id: String = _secili_sefer()
	if sefer_id == "":
		_sefer.text = "Harita: Bütün dünya"
		_sefer_aciklamasi.text = Dil.m("Bütün ülkeler oyunda. Kazanmak için kıtandaki bölgelerin %%%d ya da fazlası.") \
				% roundi(Oyun.ZAFER_ORANI * 100)
		return
	var t: Dictionary = Sefer.tanim(sefer_id)
	_sefer.text = Dil.m("Harita: %s") % t["ad"]
	var metin: String = str(t.get("aciklama", ""))
	if dunya != null:
		metin += Dil.m("\n%d ülke; ötekiler donmuş. Kazanmak için bölgelerin %%%d ya da fazlası.") \
				% [Sefer.ulke_sayisi(dunya, sefer_id), roundi(Sefer.zafer_orani() * 100)]
	if not Magaza.acik_mi("sefer", sefer_id):
		metin += Dil.m("\nKilitli: %s ile açılır.") % str(Magaza.paketi("sefer", sefer_id).get("ad", ""))
	_sefer_aciklamasi.text = metin


## Seçili seferin id'si; bütün dünya seçiliyse boş.
func _secili_sefer() -> String:
	var tanimlar: Array[Dictionary] = Sefer.tanimlar()
	if _sefer_sirasi <= 0 or _sefer_sirasi > tanimlar.size():
		return ""
	return str(tanimlar[_sefer_sirasi - 1]["id"])


func _secili_senaryo() -> String:
	var tanimlar: Array[Dictionary] = Senaryo.tanimlar()
	return str(tanimlar[_senaryo_sirasi % tanimlar.size()]["id"]) if not tanimlar.is_empty() else Senaryo.VARSAYILAN


func _savas_sisi_yazisini_yenile() -> void:
	_savas_sisi.text = "Savaş sisi: Açık" if _savas_sisi.button_pressed else "Savaş sisi: Kapalı"


func _yeni_oyun_basildi() -> void:
	_alt_paneli_ac(_yeni_oyun_paneli)


func _basla_basildi() -> void:
	_bekleyen_mucadele = ""
	if not Magaza.acik_mi("senaryo", _secili_senaryo()) or not Magaza.acik_mi("sefer", _secili_sefer()):
		_magazayi_ac(_yeni_oyun_paneli)
		return
	if _kayit_var:
		_yeni_oyun_onayi.popup_centered()
	else:
		_yeni_oyun_onaylandi()


func _yeni_oyun_onaylandi() -> void:
	KayitYoneticisi.sil()
	if _bekleyen_mucadele != "":
		_alt_paneli_kapat(_mucadele_paneli)
		_kok.hide()
		mucadele_istendi.emit(_bekleyen_mucadele)
		return
	_alt_paneli_kapat(_yeni_oyun_paneli)
	_kok.hide()
	yeni_oyun_istendi.emit(_savas_sisi.button_pressed, _secili_senaryo(), _secili_zorluk(), _secili_kurallar(),
			_secili_sefer())


func _kaydi_silindi() -> void:
	KayitYoneticisi.sil()
	_kayit_var_ayarla(false)
	_eski_kayit_yazisi.hide()
