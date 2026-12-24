class_name MucadelePaneli
extends MenuSayfasi
## Mücadeleler sayfası (TASARIM.md 5c, STIL.md): en üstte günün mücadelesi, altında pakete göre
## gruplanmış, iki sütun kartlar (simge, ad, ülke ve süre, açıklama, yıldız eşikleri, en iyi yıldızlar
## ve "Başla" ya da kilitliyse "Mağazada gör"). Her grubun başında adı, toplam yıldızı ve kilitliyse
## rozeti vardır.

signal basla_istendi(mucadele_id: String)
signal magaza_istendi

const SUTUN: int = 2
const BASLA_BOYUTU: Vector2 = Vector2(212.0, 84.0)
const BAYRAK_YUKSEKLIGI: float = 24.0
const YILDIZ_BOYUTU: float = 36.0
const GRUP_YILDIZ_BOYUTU: float = 28.0

## Ülke adı ve bayrağı için (kartlar dünyadaki ülkeye bakar).
var dunya: Dunya = null
var _kartlar: VBoxContainer = null


func _init(dunya_: Dunya = null) -> void:
	super("Mücadeleler")
	dunya = dunya_
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	govde.add_child(Bilesenler.aciklama("Belli bir ülkeyle, belli bir sürede hedefe ulaş. Her mücadelede en çok üç yıldız."))
	var kaydirma: ScrollContainer = Bilesenler.kaydirma_alani(0.0)
	kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	govde.add_child(kaydirma)
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_kartlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirma.add_child(_kartlar)
	yenile()


## Kartları baştan kurar (en iyi yıldızlar ya da kilitler değişince çağrılır).
func yenile() -> void:
	Bilesenler.bosalt(_kartlar)
	# Günün mücadelesi en üstte (TASARIM 5c-1).
	var gunluk: Dictionary = Mucadele.tanim(Mucadele.bugunku_gunluk_id())
	if not gunluk.is_empty():
		var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
		ust.add_child(_grup_adi(Dil.m("Günün mücadelesi · %s")
				% Takvim.gun_metni(Takvim.tarihten_unix(str(gunluk["tarih"])), 0)))
		_kartlar.add_child(ust)
		_kartlar.add_child(_kart(gunluk, true))
	var grup: String = "-"
	var izgara: GridContainer = null
	for t: Dictionary in Mucadele.tanimlar():
		var paket: Dictionary = Magaza.paketi("mucadele", str(t["id"]))
		if izgara == null or str(paket.get("id", "")) != grup:
			grup = str(paket.get("id", ""))
			_kartlar.add_child(_grup_basligi(paket))
			izgara = GridContainer.new()
			izgara.columns = SUTUN
			izgara.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
			izgara.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_2)
			_kartlar.add_child(izgara)
		izgara.add_child(_kart(t, false))
	Bilesenler.kaydirilabilir_yap(_kartlar)


## Grubun başlığı: paketin adı ("Ücretsiz" ya da ürün adı), kilitliyse "Kilitli" rozeti ve
## gruptaki toplam yıldız ("4 / 18").
func _grup_basligi(paket: Dictionary) -> HBoxContainer:
	var paket_id: String = str(paket.get("id", ""))
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.custom_minimum_size.y = 56.0
	sira.add_child(_grup_adi(str(paket["ad"]) if paket_id != "" else ("Ücretsiz" if Magaza.satis_acik else "Başlangıç")))
	var toplam: int = 0
	var en_cok: int = 0
	var kilitli: bool = false
	for t: Dictionary in Mucadele.tanimlar():
		if str(Magaza.paketi("mucadele", str(t["id"])).get("id", "")) != paket_id:
			continue
		toplam += Mucadele.en_iyi(str(t["id"]))
		en_cok += Mucadele.YILDIZ_SAYISI
		kilitli = kilitli or not Magaza.acik_mi("mucadele", str(t["id"]))
	if kilitli:
		sira.add_child(Bilesenler.rozet("Kilitli"))
	sira.add_child(Bilesenler.esnek_bosluk())
	sira.add_child(Simgeler.dugum("yildiz_dolu", GRUP_YILDIZ_BOYUTU, ArayuzTemasi.VURGU))
	var sayi: Label = Bilesenler.deger_yazisi("%d / %d" % [toplam, en_cok])
	sayi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(sayi)
	return sira


static func _grup_adi(ad: String) -> Label:
	var yazi: Label = Bilesenler.baslik(ad, ArayuzTemasi.YAZI_GOVDE)
	yazi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return yazi


func _kart(t: Dictionary, one_cikan: bool) -> PanelContainer:
	var id: String = t["id"]
	var kart: PanelContainer = null
	if one_cikan:
		kart = Bilesenler.renkli_kart(ArayuzTemasi.VURGU, ArayuzTemasi.BOSLUK_3)
	else:
		kart = PanelContainer.new()
		kart.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE,
				ArayuzTemasi.BOSLUK_3))
	kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	kart.add_child(sira)
	var karo: PanelContainer = Bilesenler.simge_karosu(str(t["simge"]), ArayuzTemasi.VURGU, 64.0)
	karo.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	sira.add_child(karo)

	var yazilar: VBoxContainer = Bilesenler.yigin(6)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(str(t["ad"]), ArayuzTemasi.YAZI_GOVDE + 2))
	yazilar.add_child(_ulke_ve_sure(t))
	yazilar.add_child(Bilesenler.aciklama(str(t["aciklama"]), ArayuzTemasi.YAZI_MINIK + 2))
	var hedef: Label = Bilesenler.aciklama(hedef_metni(t), ArayuzTemasi.YAZI_MINIK + 2)
	hedef.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	yazilar.add_child(hedef)

	var sag: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	sag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(sag)
	var yildizlar: HBoxContainer = Bilesenler.yildizlar(Mucadele.en_iyi(id), YILDIZ_BOYUTU)
	yildizlar.alignment = BoxContainer.ALIGNMENT_CENTER
	sag.add_child(yildizlar)
	var acik: bool = Magaza.acik_mi("mucadele", id)
	var dugme: Button = Bilesenler.ikincil_dugme("Başla" if acik else "Mağazada gör", "", BASLA_BOYUTU)
	ArayuzTemasi.yazi_ayarla(dugme, ArayuzTemasi.YAZI_KUCUK)
	if acik:
		if one_cikan:
			dugme.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME
		dugme.pressed.connect(func() -> void: basla_istendi.emit(id))
	else:
		dugme.pressed.connect(func() -> void: magaza_istendi.emit())
	sag.add_child(dugme)
	return kart


## Bayrak, ülke adı ve süre ("Macaristan · 5 yıl").
func _ulke_ve_sure(t: Dictionary) -> HBoxContainer:
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	var ulke: Ulke = dunya.ulkeler.get(str(t["ulke"])) if dunya != null else null
	if ulke != null:
		sira.add_child(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))
	var hazirlik: int = int(t.get("savas_gun", 0))
	var sure: String = _sure_metni(int(t["sure_gun"]) - hazirlik)
	if hazirlik > 0:
		sure = Dil.m("%d gün hazırlık + %s") % [hazirlik, sure]
	sira.add_child(Bilesenler.deger_yazisi(Dil.m("%s · %s") % [ulke.ad if ulke != null else str(t["ulke"]), sure],
			ArayuzTemasi.YAZI_MINIK + 2))
	return sira


static func _sure_metni(gun: int) -> String:
	return Dil.adet("%d yıl", roundi(gun / 365.0)) if gun % 365 == 0 else Dil.adet("%d gün", gun)


## Yıldız eşiklerinin metni ("Yıldızlar: 9 / 12 / 16 bölgeye ulaş").
static func hedef_metni(t: Dictionary) -> String:
	var olcu: String = t["olcu"]
	var esikler: Array = t["yildizlar"]
	var sayilar: String = " / ".join(PackedStringArray(esikler.map(func(e: Variant) -> String:
		return MucadeleGostergesi.deger_metni(olcu, float(e)))))
	match olcu:
		"kayip":
			return Dil.m("Yıldızlar: en çok %s bölge kaybet") % sayilar
		"gelir":
			return Dil.m("Yıldızlar: günlük %s gelire ulaş") % sayilar
		"guc_sirasi":
			return Dil.m("Yıldızlar: güç sıralamasında ilk %s") % sayilar
		"alinan":
			return Dil.m("Yıldızlar: düşmandan %s bölge al") % sayilar
		"kazanilan":
			return Dil.m("Yıldızlar: %s bölge kazan") % sayilar
	return Dil.m("Yıldızlar: %s bölgeye ulaş") % sayilar


## Günün mücadelesinin tek satırlık hedefi ("3 yıl içinde 3 / 6 / 10 bölge kazan").
static func kisa_hedef(t: Dictionary) -> String:
	return Dil.m("%s içinde %s bölge kazan") % [_sure_metni(int(t["sure_gun"])),
			" / ".join(PackedStringArray((t["yildizlar"] as Array).map(func(e: Variant) -> String: return str(int(e)))))]
