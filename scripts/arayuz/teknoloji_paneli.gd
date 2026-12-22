class_name TeknolojiPaneli
extends BaslikliPanel
## Araç sütunundaki "Teknoloji" düğmesiyle açılan panel: her dal için bir satır (simge, ad, seviye), her
## seviye için bir kutu (ne verdiği, fiyatı, süresi). Biten seviyeler yeşil onaylı, süren araştırma altın
## kenarlı ve ilerleme çubuklu, sıradaki seviye dokunulabilir, sonrakiler kilitlidir.

## Oyuncu araştırılabilir bir kutuya dokunduğunda, dalın adıyla yayılır.
signal arastirma_istendi(dal: String)
signal kapat_basildi

const DAL_GENISLIGI: float = 270.0
const KUTU_BOYUTU: Vector2 = Vector2(396.0, 132.0)
## Dalların simgeleri (art/icons).
const DAL_SIMGELERI: Dictionary[String, String] = {
	"sanayi": "sanayi", "silah": "muharebe", "savunma": "tahkimat", "lojistik": "kamyon"}

enum Durum { BITTI, SURUYOR, SIRADA, BEKLIYOR, KILITLI }

## Dal -> o dalın seviye kutuları (seviye 1'den başlayarak): {"dugme", "baslik", "aciklama", "isaret",
## "alt", "fiyat", "sure", "cubuk"}.
var _kutular: Dictionary[String, Array] = {}
var _seviye_yazilari: Dictionary[String, Label] = {}
var _durum: Label = null
## Oyuncunun araştırma süresi çarpanı (ülke bonusu varsa 1'den küçük; bkz. Oyun.arastirma_sure_carpani).
var sure_carpani: float = 1.0


func _init() -> void:
	super("Teknoloji")
	simge_ayarla("teknoloji")
	kapat_dugmesi_ekle()
	kapat_istendi.connect(func() -> void: kapat_basildi.emit())


func _ready() -> void:
	_durum = Bilesenler.ikincil_yazi()
	sag_alan.add_child(_durum)
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_1 + 4)
	for dal: String in Teknoloji.DALLAR:
		var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
		govde.add_child(satir)
		satir.add_child(_dal_basligi(dal))
		var liste: Array[Dictionary] = []
		for seviye: int in range(1, Teknoloji.azami_seviye() + 1):
			var kutu: Dictionary = _kutu_kur(dal, seviye)
			satir.add_child(kutu["dugme"])
			liste.append(kutu)
		_kutular[dal] = liste
	hide()


func _dal_basligi(dal: String) -> HBoxContainer:
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.custom_minimum_size.x = DAL_GENISLIGI
	sira.add_child(Bilesenler.simge_karosu(DAL_SIMGELERI.get(dal, "teknoloji"), ArayuzTemasi.IKINCIL_YAZI, 60.0))
	var yazilar: VBoxContainer = Bilesenler.yigin(0)
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(Teknoloji.ad(dal), ArayuzTemasi.YAZI_GOVDE))
	var seviye: Label = Bilesenler.ikincil_yazi()
	ArayuzTemasi.yazi_ayarla(seviye, ArayuzTemasi.YAZI_MINIK)
	yazilar.add_child(seviye)
	_seviye_yazilari[dal] = seviye
	return sira


func _kutu_kur(dal: String, seviye: int) -> Dictionary:
	var dugme: Button = Bilesenler.ikincil_dugme("", "", KUTU_BOYUTU)
	dugme.pressed.connect(func() -> void: arastirma_istendi.emit(dal))
	var ic: VBoxContainer = Bilesenler.yigin(2)
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, ArayuzTemasi.BOSLUK_2)
	ic.alignment = BoxContainer.ALIGNMENT_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dugme.add_child(ic)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(ust)
	var baslik_yazisi: Label = Bilesenler.deger_yazisi(Dil.m("Seviye %d") % seviye, ArayuzTemasi.YAZI_MINIK, ArayuzTemasi.IKINCIL_YAZI)
	baslik_yazisi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(baslik_yazisi)
	var isaret: TextureRect = Simgeler.dugum("onay", 26.0, ArayuzTemasi.BASARI)
	ust.add_child(isaret)
	var aciklama: Label = Bilesenler.deger_yazisi(Teknoloji.seviye_aciklamasi(dal, seviye), ArayuzTemasi.YAZI_KUCUK)
	Bilesenler.sigdir(aciklama, KUTU_BOYUTU.x - ArayuzTemasi.BOSLUK_2 * 2.0)
	aciklama.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ic.add_child(aciklama)
	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(alt)
	alt.add_child(Simgeler.dugum("para", 22.0, ArayuzTemasi.VURGU))
	var fiyat: Label = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_MINIK, ArayuzTemasi.VURGU)
	alt.add_child(fiyat)
	alt.add_child(Simgeler.dugum("tarih", 22.0, ArayuzTemasi.IKINCIL_YAZI))
	var sure: Label = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_MINIK, ArayuzTemasi.IKINCIL_YAZI)
	alt.add_child(sure)
	var cubuk: ProgressBar = Bilesenler.ilerleme_cubugu()
	ic.add_child(cubuk)
	return {"dugme": dugme, "baslik": baslik_yazisi, "aciklama": aciklama, "isaret": isaret, "alt": alt,
		"fiyat": fiyat, "sure": sure, "cubuk": cubuk}


## Paneli oyuncunun güncel durumuyla doldurur. `seviyeler`: dal -> seviye; `suren`:
## Oyun.suren_arastirma()'nın döndürdüğü sözlük (yoksa boş).
func goster(seviyeler: Dictionary, suren: Dictionary) -> void:
	var suren_dal: String = str(suren.get("dal", ""))
	for dal: String in Teknoloji.DALLAR:
		var mevcut: int = int(seviyeler.get(dal, 0))
		_seviye_yazilari[dal].text = Dil.m("Seviye %d/%d") % [mevcut, Teknoloji.azami_seviye()]
		var liste: Array = _kutular[dal]
		for i: int in liste.size():
			var seviye: int = i + 1
			var durum: Durum = Durum.KILITLI
			if seviye <= mevcut:
				durum = Durum.BITTI
			elif seviye == mevcut + 1:
				durum = Durum.SURUYOR if dal == suren_dal else (Durum.SIRADA if suren.is_empty() else Durum.BEKLIYOR)
			_kutuyu_yaz(liste[i], seviye, durum)
	ilerlemeyi_goster(seviyeler, suren)
	Gecis.ac_gizliyse(self)


func _kutuyu_yaz(kutu: Dictionary, seviye: int, durum: Durum) -> void:
	var dugme: Button = kutu["dugme"]
	var acik: bool = durum == Durum.SIRADA
	dugme.disabled = not acik
	dugme.remove_theme_stylebox_override("disabled")
	if durum == Durum.BITTI or durum == Durum.SURUYOR:
		var renk: Color = ArayuzTemasi.BASARI if durum == Durum.BITTI else ArayuzTemasi.VURGU
		var zemin: StyleBoxFlat = ArayuzTemasi.kutu(Color(renk, 0.11), ArayuzTemasi.KOSE, 0)
		zemin.border_color = Color(renk, 0.45)
		zemin.set_border_width_all(2)
		dugme.add_theme_stylebox_override("disabled", zemin)
	(kutu["isaret"] as TextureRect).visible = durum != Durum.SIRADA and durum != Durum.SURUYOR
	(kutu["isaret"] as TextureRect).texture = Simgeler.doku("onay" if durum == Durum.BITTI else "kilit")
	(kutu["isaret"] as TextureRect).modulate = ArayuzTemasi.BASARI if durum == Durum.BITTI else ArayuzTemasi.SOLUK_YAZI
	(kutu["alt"] as Control).visible = durum != Durum.BITTI and durum != Durum.SURUYOR
	(kutu["cubuk"] as Control).visible = durum == Durum.SURUYOR
	(kutu["fiyat"] as Label).text = str(roundi(Teknoloji.maliyet(seviye)))
	(kutu["sure"] as Label).text = Dil.adet("%d gün", roundi(Teknoloji.sure_saat(seviye) * sure_carpani / 24.0))
	var soluk: bool = durum == Durum.KILITLI or durum == Durum.BEKLIYOR
	(kutu["aciklama"] as Label).modulate.a = 0.6 if soluk else 1.0
	(kutu["alt"] as Control).modulate.a = 0.6 if soluk else 1.0


## Yalnızca başlıktaki durum yazısını ve süren araştırmanın çubuğunu günceller (her oyun saati).
func ilerlemeyi_goster(seviyeler: Dictionary, suren: Dictionary) -> void:
	if suren.is_empty():
		_durum.text = "Araştırma yok: sıradaki bir seviyeye dokun."
		return
	var dal: String = suren["dal"]
	var toplam: float = maxf(1.0, float(suren["toplam_saat"]))
	var kalan: int = int(suren["kalan_saat"])
	var seviye: int = int(seviyeler.get(dal, 0)) + 1
	_durum.text = Dil.m("%s %d araştırılıyor, %d gün kaldı") % [Teknoloji.ad(dal), seviye, ceili(kalan / 24.0)]
	var liste: Array = _kutular[dal]
	if seviye <= liste.size():
		(liste[seviye - 1]["cubuk"] as ProgressBar).value = 1.0 - kalan / toplam
