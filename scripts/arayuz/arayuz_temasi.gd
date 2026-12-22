class_name ArayuzTemasi
extends RefCounted
## Arayüzün tek ortak teması: renkler, yazı tipleri, yazı ölçeği, boşluk ızgarası, köşe
## yarıçapı, gölge ve bileşen türleri. Kural ve değerler STIL.md'dedir; yeni her ekran bu temayı
## ve buradaki sabitleri kullanır (renk ya da yazı boyutu koda elle yazılmaz).

# --- Renkler (STIL.md → Renkler) ----------------------------------------------
const ZEMIN: Color = Color("#0A1019")
const YUZEY: Color = Color(0.063, 0.089, 0.131, 0.95)
const YUKSEK_YUZEY: Color = Color("#1B2534")
const BASILI_YUZEY: Color = Color("#27354A")
## Koyu yüzeyin içine gömülü yuva: sekme grubu, sürgü ve ilerleme çubuğu zemini.
const YUVA: Color = Color(0.0, 0.0, 0.0, 0.28)
const KENAR: Color = Color("#2B384D")
## İnce kenarlık ve ayraç: beyazın çok saydamı, her yüzeyde aynı incelikte durur.
const CIZGI: Color = Color(1.0, 1.0, 1.0, 0.085)
const YAZI: Color = Color("#EEF2F7")
const IKINCIL_YAZI: Color = Color("#A9B4C6")
const SOLUK_YAZI: Color = Color("#6E7B90")
const VURGU: Color = Color("#EDB54B")
const BASILI_VURGU: Color = Color("#CF9731")
const VURGU_USTU: Color = Color("#1C1405")
const BASARI: Color = Color("#55C48F")
const TEHLIKE: Color = Color("#E45B5B")
## Tehlike zeminli yüzeylerin üstündeki ve açık tehlike yazısı.
const TEHLIKE_YAZISI: Color = Color("#FF9F99")
## Yansız bilgi (kısa ileti, bilgi kartı).
const BILGI: Color = Color("#6FB0E8")
const GOLGE_RENGI: Color = Color(0.0, 0.0, 0.0, 0.36)
## Ortadaki seçim pencerelerinin arkasındaki karartma.
const PERDE_RENGI: Color = Color(0.016, 0.027, 0.047, 0.62)

## Renkli hafif yüzey (seçili sekme, rozet, uyarı kartı): rengin bu kadar saydam hâli.
const HAFIF_ZEMIN: float = 0.17
const HAFIF_KENAR: float = 0.5

# --- Yazı ölçeği (STIL.md → Yazı) ---------------------------------------------
const YAZI_DEV: int = 72
const YAZI_BASLIK: int = 38
const YAZI_ALT_BASLIK: int = 32
const YAZI_GOVDE: int = 28
const YAZI_KUCUK: int = 25
const YAZI_MINIK: int = 21
## "Yazı boyutu: Büyük" ayarında bütün yazı boyutlarının çarpanı.
const YAZI_BUYUK_OLCEGI: float = 1.12

# --- Boşluk ızgarası, köşe, gölge (STIL.md) -----------------------------------
const BOSLUK_1: int = 8
const BOSLUK_2: int = 16
const BOSLUK_3: int = 24
const BOSLUK_4: int = 32
const BOSLUK_6: int = 48
const KOSE_KUCUK: int = 10
const KOSE: int = 16
const KOSE_BUYUK: int = 24
const KOSE_HAP: int = 999

## Dokunulabilir öğelerin en küçük boyutu: 96 x 96'nın altına inilmez.
const DUGME_BOYUTU: Vector2 = Vector2(132.0, 96.0)
const DOKUNMA: float = 96.0

# --- Tür adları (theme_type_variation) -----------------------------------------
const BIRINCIL_DUGME: StringName = &"BirincilDugme"
## Geri alması zor ama küçük eylemler (terhis, anlaşmayı bitirme): kırmızının hafif tonu.
const TEHLIKE_DUGME: StringName = &"TehlikeDugme"
## Ekranın ana eylemi olan tehlikeli düğme (savaş ilanı): dolu kırmızı.
const TEHLIKE_ANA_DUGME: StringName = &"TehlikeAnaDugme"
## Teklifi kabul etme gibi küçük olumlu eylem: yeşilin hafif tonu.
const ONAY_DUGMESI: StringName = &"OnayDugmesi"
## Zemini olmayan düğme (kapat, geri, metin bağlantısı).
const SADE_DUGME: StringName = &"SadeDugme"
const SEKME: StringName = &"Sekme"
## Sağ kenardaki araç düğmesi: sekme gibi, yanlardaki iç boşluk dar.
const ARAC_DUGMESI: StringName = &"AracDugmesi"
## Izgaradaki seçim kartı (senaryo, harita, tema) ve kilitli hâli (sağında kilide yer bırakır).
const SECENEK: StringName = &"Secenek"
const SECENEK_KILITLI: StringName = &"SecenekKilitli"
const KART: StringName = &"Kart"
const ROZET: StringName = &"Rozet"
## Kendi kabı (ekranın kenarındaki çubuk, hap) olan panel: iç boşluğu dar.
const CUBUK: StringName = &"Cubuk"
const BASLIK_YAZISI: StringName = &"BaslikYazisi"
## Gösteriş başlığı (Cinzel): oyun adı, zafer şeridi, ülke seçimi.
const GOSTERIS_YAZISI: StringName = &"GosterisYazisi"
const ALT_BASLIK_YAZISI: StringName = &"AltBaslikYazisi"
const IKINCIL_YAZI_TURU: StringName = &"IkincilYazi"
const MINIK_YAZI_TURU: StringName = &"MinikYazi"

# --- Eski adlar (önceki paketlerdeki kod bunları kullanır; yeni değerlere bağlıdır) ----
const YAZI_BOYUTU: int = YAZI_GOVDE
const BASLIK_BOYUTU: int = YAZI_BASLIK
const VURGULU_DUGME: StringName = BIRINCIL_DUGME
const PANEL_RENGI: Color = YUZEY
const DUGME_RENGI: Color = YUKSEK_YUZEY
const ETKIN_RENK: Color = VURGU
const BASILI_ETKIN_RENK: Color = BASILI_VURGU
const SOLUK_RENK: Color = ZEMIN
const YAZI_RENGI: Color = YAZI
const KOYU_YAZI_RENGI: Color = VURGU_USTU
const SOLUK_YAZI_RENGI: Color = SOLUK_YAZI

const INTER: String = "res://assets/fonts/Inter.ttf"
const CINZEL: String = "res://assets/fonts/Cinzel.ttf"

const _YAZI_RENKLERI: Array[String] = ["font_color", "font_hover_color", "font_focus_color"]
const _BASILI_YAZI_RENKLERI: Array[String] = ["font_pressed_color", "font_hover_pressed_color"]
const _SIMGE_RENKLERI: Array[String] = ["icon_normal_color", "icon_hover_color", "icon_focus_color"]
const _BASILI_SIMGE_RENKLERI: Array[String] = ["icon_pressed_color", "icon_hover_pressed_color"]

## Tek paylaşılan Theme kaynağı; ilk çağrıda kurulur, sonrasında aynı nesne döner.
static var _tema: Theme = null
static var _tema_olcegi: float = 1.0
static var _yazi_tipleri: Dictionary[String, Font] = {}


## Yazı boyutu ayarının çarpanı (TASARIM 10h): "Büyük"te YAZI_BUYUK_OLCEGI.
static func yazi_olcegi() -> float:
	return YAZI_BUYUK_OLCEGI if Ayarlar.yazi_buyuk else 1.0


## Bir yazı boyutunun ayara göre ölçeklenmiş hâli (okunan yazılar, yani Label'lar için).
static func yazi(boyut: int) -> int:
	return roundi(boyut * yazi_olcegi())


## Düğüme yazı boyutu verir: Label ve RichTextLabel ayara göre büyür; düğmelerin yazısı sabit kalır,
## çünkü düğme boyutları ekrana sığacak biçimde sabittir (TASARIM 10h).
static func yazi_ayarla(dugum: Control, boyut: int) -> void:
	var olcekli: bool = dugum is Label or dugum is RichTextLabel
	dugum.add_theme_font_size_override("font_size", yazi(boyut) if olcekli else boyut)


## Arayüz yazı tipi (Inter) verilen ağırlıkta (400 normal, 600 yarı kalın, 700 başlık).
static func arayuz_fontu(agirlik: int = 400) -> Font:
	return _font(INTER, agirlik)


## Gösteriş yazı tipi (Cinzel) verilen ağırlıkta. Cinzel'de olmayan harfler (ör. "Â") Inter'den gelir.
static func baslik_fontu(agirlik: int = 700) -> Font:
	return _font(CINZEL, agirlik)


static func _font(yol: String, agirlik: int) -> Font:
	var anahtar: String = "%s:%d" % [yol, agirlik]
	if _yazi_tipleri.has(anahtar):
		return _yazi_tipleri[anahtar]
	var taban: Font = load(yol)
	var sonuc: Font = ThemeDB.fallback_font
	if taban != null:
		var cesit: FontVariation = FontVariation.new()
		cesit.base_font = taban
		cesit.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): agirlik}
		if yol == CINZEL:
			var yedekler: Array[Font] = [arayuz_fontu(600)]
			cesit.fallbacks = yedekler
		sonuc = cesit
	_yazi_tipleri[anahtar] = sonuc
	return sonuc


static func olustur() -> Theme:
	# Yazı boyutu ayarı değişince (sahne yeniden kurulurken) tema yeniden oluşturulur.
	if _tema != null and is_equal_approx(_tema_olcegi, yazi_olcegi()):
		return _tema
	_tema_olcegi = yazi_olcegi()
	var tema: Theme = Theme.new()
	tema.default_font = arayuz_fontu(400)
	tema.default_font_size = YAZI_GOVDE
	tema.set_font_size("font_size", "Label", yazi(YAZI_GOVDE))
	_panelleri_kur(tema)
	_yazilari_kur(tema)
	_dugmeleri_kur(tema)
	_cubuklari_kur(tema)
	_yazi_kutusunu_kur(tema)
	_tema = tema
	return tema


static func _panelleri_kur(tema: Theme) -> void:
	tema.set_stylebox("panel", "PanelContainer", panel_kutusu(BOSLUK_3))
	# Kart: panel içindeki ikinci katman.
	tema.set_type_variation(KART, "PanelContainer")
	tema.set_stylebox("panel", KART, kutu(YUKSEK_YUZEY, KOSE, BOSLUK_2))
	# Çubuk: ekran kenarındaki dar iç boşluklu yüzey (üst çubuk, mod ve araç sütunları).
	tema.set_type_variation(CUBUK, "PanelContainer")
	tema.set_stylebox("panel", CUBUK, panel_kutusu(BOSLUK_1))
	# Rozet: küçük hap.
	tema.set_type_variation(ROZET, "PanelContainer")
	tema.set_stylebox("panel", ROZET, rozet_kutusu(KENAR))


static func _yazilari_kur(tema: Theme) -> void:
	tema.set_color("font_color", "Label", YAZI)
	tema.set_type_variation(BASLIK_YAZISI, "Label")
	tema.set_font("font", BASLIK_YAZISI, arayuz_fontu(700))
	tema.set_font_size("font_size", BASLIK_YAZISI, yazi(YAZI_BASLIK))
	tema.set_type_variation(GOSTERIS_YAZISI, "Label")
	tema.set_font("font", GOSTERIS_YAZISI, baslik_fontu(700))
	tema.set_font_size("font_size", GOSTERIS_YAZISI, yazi(YAZI_BASLIK))
	tema.set_type_variation(ALT_BASLIK_YAZISI, "Label")
	tema.set_font("font", ALT_BASLIK_YAZISI, arayuz_fontu(600))
	tema.set_font_size("font_size", ALT_BASLIK_YAZISI, yazi(YAZI_ALT_BASLIK))
	tema.set_type_variation(IKINCIL_YAZI_TURU, "Label")
	tema.set_color("font_color", IKINCIL_YAZI_TURU, IKINCIL_YAZI)
	tema.set_font_size("font_size", IKINCIL_YAZI_TURU, yazi(YAZI_KUCUK))
	tema.set_type_variation(MINIK_YAZI_TURU, "Label")
	tema.set_font_size("font_size", MINIK_YAZI_TURU, yazi(YAZI_MINIK))


static func _dugmeleri_kur(tema: Theme) -> void:
	# İkincil (varsayılan) düğme. Dokunmatik ekranda "üzerine gelme" olmadığı için hover görünümü
	# normalle aynıdır. Basılı ya da açık (toggle) hâli vurgunun hafif tonudur; dolu altın yalnızca
	# birincil düğmededir ki ekrandaki ana eylem hep bir bakışta bulunsun.
	var normal: StyleBoxFlat = _dugme_kutusu(YUKSEK_YUZEY, CIZGI)
	var basili: StyleBoxFlat = _dugme_kutusu(hafif(VURGU), Color(VURGU, HAFIF_KENAR))
	_dugme_turu(tema, "Button", normal, basili, _dugme_kutusu(Color(YUKSEK_YUZEY, 0.45), Color(CIZGI, 0.04)))
	tema.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	_dugme_renkleri(tema, "Button", YAZI, VURGU, IKINCIL_YAZI, VURGU)
	tema.set_color("font_disabled_color", "Button", SOLUK_YAZI)
	tema.set_color("icon_disabled_color", "Button", SOLUK_YAZI)
	tema.set_font("font", "Button", arayuz_fontu(500))
	tema.set_constant("h_separation", "Button", BOSLUK_1 + 4)
	tema.set_constant("icon_max_width", "Button", 40)

	# Birincil düğme: hep vurgu renginde, basılıyken biraz koyulaşır, yarı kalın yazı.
	tema.set_type_variation(BIRINCIL_DUGME, "Button")
	_dugme_turu(tema, BIRINCIL_DUGME, _dugme_kutusu(VURGU, Color(1.0, 1.0, 1.0, 0.22)),
			_dugme_kutusu(BASILI_VURGU, Color(1.0, 1.0, 1.0, 0.12)))
	_dugme_renkleri(tema, BIRINCIL_DUGME, VURGU_USTU, VURGU_USTU, VURGU_USTU, VURGU_USTU)
	tema.set_font("font", BIRINCIL_DUGME, arayuz_fontu(650))

	# Tehlike düğmeleri: küçük eylemde hafif kırmızı, ana eylemde (savaş ilanı) dolu kırmızı.
	tema.set_type_variation(TEHLIKE_DUGME, "Button")
	_dugme_turu(tema, TEHLIKE_DUGME, _dugme_kutusu(hafif(TEHLIKE), Color(TEHLIKE, 0.38)),
			_dugme_kutusu(Color(TEHLIKE, 0.34), Color(TEHLIKE, 0.6)))
	_dugme_renkleri(tema, TEHLIKE_DUGME, TEHLIKE_YAZISI, YAZI, TEHLIKE_YAZISI, YAZI)
	tema.set_type_variation(TEHLIKE_ANA_DUGME, "Button")
	_dugme_turu(tema, TEHLIKE_ANA_DUGME, _dugme_kutusu(TEHLIKE.darkened(0.12), Color(1.0, 1.0, 1.0, 0.18)),
			_dugme_kutusu(TEHLIKE.darkened(0.3), Color(1.0, 1.0, 1.0, 0.1)))
	_dugme_renkleri(tema, TEHLIKE_ANA_DUGME, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE)
	tema.set_font("font", TEHLIKE_ANA_DUGME, arayuz_fontu(650))

	tema.set_type_variation(ONAY_DUGMESI, "Button")
	_dugme_turu(tema, ONAY_DUGMESI, _dugme_kutusu(hafif(BASARI), Color(BASARI, 0.42)),
			_dugme_kutusu(Color(BASARI, 0.34), Color(BASARI, 0.65)))
	_dugme_renkleri(tema, ONAY_DUGMESI, BASARI.lightened(0.35), YAZI, BASARI.lightened(0.35), YAZI)

	# Sade düğme: zeminsiz (kapat, geri).
	tema.set_type_variation(SADE_DUGME, "Button")
	_dugme_turu(tema, SADE_DUGME, _dugme_kutusu(Color(0, 0, 0, 0), Color(0, 0, 0, 0)),
			_dugme_kutusu(BASILI_YUZEY, Color(0, 0, 0, 0)))
	_dugme_renkleri(tema, SADE_DUGME, IKINCIL_YAZI, YAZI, IKINCIL_YAZI, YAZI)

	# Sekme: koyu yuva içinde yan yana; seçili olan vurgunun hafif tonunda, diğerleri saydam.
	tema.set_type_variation(SEKME, "Button")
	var sekme_bos: StyleBoxFlat = _dugme_kutusu(Color(0, 0, 0, 0), Color(0, 0, 0, 0))
	var sekme_secili: StyleBoxFlat = _dugme_kutusu(hafif(VURGU), Color(VURGU, 0.42))
	_dugme_turu(tema, SEKME, sekme_bos, sekme_secili, sekme_bos)
	_dugme_renkleri(tema, SEKME, IKINCIL_YAZI, VURGU, IKINCIL_YAZI, VURGU)

	# Seçim kartı: seçilince vurgu kenarı belirginleşir.
	for tur: StringName in [SECENEK, SECENEK_KILITLI]:
		tema.set_type_variation(tur, "Button")
		var secenek: StyleBoxFlat = _dugme_kutusu(YUKSEK_YUZEY, CIZGI)
		var secenek_secili: StyleBoxFlat = _dugme_kutusu(hafif(VURGU), VURGU)
		secenek_secili.set_border_width_all(3)
		for kutu_: StyleBoxFlat in [secenek, secenek_secili]:
			kutu_.content_margin_left = 20.0
			kutu_.content_margin_right = 60.0 if tur == SECENEK_KILITLI else 16.0
			kutu_.content_margin_top = 8.0
			kutu_.content_margin_bottom = 8.0
		_dugme_turu(tema, tur, secenek, secenek_secili)
		_dugme_renkleri(tema, tur, YAZI if tur == SECENEK else IKINCIL_YAZI, YAZI, IKINCIL_YAZI, VURGU)

	# Araç düğmesi: sekmenin dar iç boşluklu hâli.
	tema.set_type_variation(ARAC_DUGMESI, "Button")
	var kutular: Array[StyleBoxFlat] = []
	for kaynak: StyleBoxFlat in [sekme_bos, sekme_secili]:
		var dar: StyleBoxFlat = kaynak.duplicate()
		dar.content_margin_left = 4
		dar.content_margin_right = 4
		dar.content_margin_top = 10
		dar.content_margin_bottom = 8
		kutular.append(dar)
	_dugme_turu(tema, ARAC_DUGMESI, kutular[0], kutular[1], kutular[0])
	_dugme_renkleri(tema, ARAC_DUGMESI, IKINCIL_YAZI, VURGU, YAZI, VURGU)


static func _cubuklari_kur(tema: Theme) -> void:
	# İlerleme çubuğu: ince, yuvarlak.
	tema.set_stylebox("background", "ProgressBar", kutu(Color(1.0, 1.0, 1.0, 0.1), KOSE_HAP, 0))
	tema.set_stylebox("fill", "ProgressBar", kutu(VURGU, KOSE_HAP, 0))
	tema.set_color("font_color", "ProgressBar", YAZI)
	tema.set_font_size("font_size", "ProgressBar", YAZI_MINIK)

	# Ayraçlar.
	for tur: String in ["HSeparator", "VSeparator"]:
		var ayrac: StyleBoxLine = StyleBoxLine.new()
		ayrac.color = CIZGI
		ayrac.thickness = 2
		ayrac.vertical = tur == "VSeparator"
		tema.set_stylebox("separator", tur, ayrac)
		tema.set_constant("separation", tur, BOSLUK_2)

	# Kaydırma çubuğu: ince, yuvarlak, zeminsiz.
	var bos: StyleBoxFlat = kutu(Color(0, 0, 0, 0), KOSE_HAP, 0)
	bos.content_margin_left = 6.0
	tema.set_stylebox("scroll", "VScrollBar", bos)
	for durum: Array in [["grabber", 0.18], ["grabber_highlight", 0.18], ["grabber_pressed", 0.4]]:
		tema.set_stylebox(durum[0], "VScrollBar", kutu(Color(1.0, 1.0, 1.0, durum[1]), KOSE_HAP, 3))


## Yazı kutusu (ör. kendi ülkenin adı): koyu yuva, odakta vurgu kenarı.
static func _yazi_kutusunu_kur(tema: Theme) -> void:
	var yazi_kutusu: StyleBoxFlat = _dugme_kutusu(YUVA, CIZGI)
	var yazi_kutusu_odak: StyleBoxFlat = _dugme_kutusu(YUVA, VURGU)
	yazi_kutusu_odak.set_border_width_all(2)
	tema.set_stylebox("normal", "LineEdit", yazi_kutusu)
	tema.set_stylebox("focus", "LineEdit", yazi_kutusu_odak)
	tema.set_color("font_color", "LineEdit", YAZI)
	tema.set_color("caret_color", "LineEdit", VURGU)
	tema.set_color("font_placeholder_color", "LineEdit", SOLUK_YAZI)
	tema.set_color("selection_color", "LineEdit", Color(VURGU, 0.35))


# --- Kutular -------------------------------------------------------------------------

## Rengin hafif zemin tonu (seçili sekme, rozet, uyarı).
static func hafif(renk: Color) -> Color:
	return Color(renk, HAFIF_ZEMIN)


## Düz renkli, köşe yarıçaplı kutu. `ic_bosluk` her kenardaki iç boşluktur.
static func kutu(renk: Color, kose: int, ic_bosluk: int = BOSLUK_1) -> StyleBoxFlat:
	var sonuc: StyleBoxFlat = StyleBoxFlat.new()
	sonuc.bg_color = renk
	sonuc.set_corner_radius_all(kose)
	sonuc.set_content_margin_all(float(ic_bosluk))
	sonuc.anti_aliasing = true
	return sonuc


## Haritanın üstünde duran yüzey: ince açık kenar ve geniş, yumuşak gölge.
static func panel_kutusu(ic_bosluk: int = BOSLUK_3, kose: int = KOSE_BUYUK) -> StyleBoxFlat:
	var sonuc: StyleBoxFlat = kutu(YUZEY, kose, ic_bosluk)
	sonuc.border_color = CIZGI
	sonuc.set_border_width_all(2)
	golge_ver(sonuc)
	return sonuc


static func golge_ver(kutu_: StyleBoxFlat) -> void:
	kutu_.shadow_color = GOLGE_RENGI
	kutu_.shadow_size = 18
	kutu_.shadow_offset = Vector2(0.0, 6.0)


## Rozetin hap zemini.
static func rozet_kutusu(renk: Color) -> StyleBoxFlat:
	var sonuc: StyleBoxFlat = kutu(renk, KOSE_HAP, 0)
	sonuc.content_margin_left = BOSLUK_2
	sonuc.content_margin_right = BOSLUK_2
	sonuc.content_margin_top = 4
	sonuc.content_margin_bottom = 4
	return sonuc


static func _dugme_kutusu(renk: Color, kenar: Color) -> StyleBoxFlat:
	var sonuc: StyleBoxFlat = kutu(renk, KOSE, BOSLUK_2)
	sonuc.content_margin_left = BOSLUK_3
	sonuc.content_margin_right = BOSLUK_3
	sonuc.border_color = kenar
	sonuc.set_border_width_all(2)
	return sonuc


static func _dugme_turu(tema: Theme, tur: StringName, normal: StyleBox, basili: StyleBox, kapali: StyleBox = null) -> void:
	tema.set_stylebox("normal", tur, normal)
	tema.set_stylebox("hover", tur, normal)
	tema.set_stylebox("pressed", tur, basili)
	tema.set_stylebox("hover_pressed", tur, basili)
	if kapali != null:
		tema.set_stylebox("disabled", tur, kapali)


static func _dugme_renkleri(tema: Theme, tur: StringName, yazi_: Color, basili_yazi: Color, simge: Color,
		basili_simge: Color) -> void:
	for ad: String in _YAZI_RENKLERI:
		tema.set_color(ad, tur, yazi_)
	for ad: String in _BASILI_YAZI_RENKLERI:
		tema.set_color(ad, tur, basili_yazi)
	for ad: String in _SIMGE_RENKLERI:
		tema.set_color(ad, tur, simge)
	for ad: String in _BASILI_SIMGE_RENKLERI:
		tema.set_color(ad, tur, basili_simge)
