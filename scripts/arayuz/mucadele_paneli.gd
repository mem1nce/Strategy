class_name MucadelePaneli
extends PanelContainer
## Mücadeleler ekranı (TASARIM.md 5c, STIL.md): her mücadele bir kart (simge, ad, ülke ve süre,
## açıklama, yıldız eşikleri, en iyi yıldızlar ve "Başla" ya da kilitliyse "Mağazada gör").
## Kartlar pakete göre gruplanır; her grubun başında adı, toplam yıldızı ve kilitliyse rozeti.

signal kapat_basildi
signal basla_istendi(mucadele_id: String)
signal magaza_istendi

const GENISLIK: float = 1400.0
const LISTE_YUKSEKLIGI: float = 640.0
const BASLA_BOYUTU: Vector2 = Vector2(260.0, 104.0)
const SIMGE_BOYUTU: float = 56.0
const BAYRAK_YUKSEKLIGI: float = 26.0
const YILDIZ_BOYUTU: float = 40.0
const GRUP_YILDIZ_BOYUTU: float = 28.0

## Ülke adı ve bayrağı için (kartlar dünyadaki ülkeye bakar).
var dunya: Dunya = null
var _kartlar: VBoxContainer = null


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var panel: BaslikliPanel = BaslikliPanel.new("Mücadeleler")
	panel.isaret_ayarla(Simgeler.dugum("mucadele", 44.0, ArayuzTemasi.VURGU))
	add_child(panel)
	var kapat: Button = Bilesenler.ikincil_dugme("", "kapat", Vector2(96.0, 96.0))
	kapat.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kapat.pressed.connect(func() -> void: kapat_basildi.emit())
	panel.sag_alan.add_child(kapat)
	panel.govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	panel.govde.add_child(Bilesenler.ikincil_yazi("Belli bir ülkeyle, belli bir sürede hedefe ulaş. Her mücadelede en çok üç yıldız."))

	var kaydirici: ScrollContainer = ScrollContainer.new()
	kaydirici.custom_minimum_size = Vector2(0.0, LISTE_YUKSEKLIGI)
	kaydirici.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.govde.add_child(kaydirici)
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_kartlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirici.add_child(_kartlar)
	yenile()


## Kartları baştan kurar (en iyi yıldızlar ya da kilitler değişince çağrılır).
func yenile() -> void:
	if _kartlar == null:
		return
	for cocuk: Node in _kartlar.get_children():
		cocuk.queue_free()
	# Günün mücadelesi en üstte (TASARIM 5c-1).
	var gunluk: Dictionary = Mucadele.tanim(Mucadele.bugunku_gunluk_id())
	if not gunluk.is_empty():
		var baslik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
		var ad: Label = Bilesenler.baslik(Dil.m("Günün mücadelesi · %s") % Takvim.gun_metni(Takvim.tarihten_unix(str(gunluk["tarih"])), 0),
				ArayuzTemasi.YAZI_GOVDE)
		baslik.add_child(ad)
		_kartlar.add_child(baslik)
		_kartlar.add_child(_kart(gunluk))
	var grup: String = "-"
	for t: Dictionary in Mucadele.tanimlar():
		var paket: Dictionary = Magaza.paketi("mucadele", str(t["id"]))
		if str(paket.get("id", "")) != grup:
			grup = str(paket.get("id", ""))
			_kartlar.add_child(_grup_basligi(paket))
		_kartlar.add_child(_kart(t))


## Grubun başlığı: paketin adı ("Ücretsiz" ya da ürün adı), kilitliyse "Kilitli" rozeti ve
## gruptaki toplam yıldız ("4 / 18").
func _grup_basligi(paket: Dictionary) -> HBoxContainer:
	var paket_id: String = str(paket.get("id", ""))
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	var ad: Label = Bilesenler.baslik(str(paket["ad"]) if paket_id != "" else "Ücretsiz", ArayuzTemasi.YAZI_GOVDE)
	ad.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(ad)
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
		var rozet: PanelContainer = Bilesenler.rozet("Kilitli")
		rozet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sira.add_child(rozet)
	var bosluk: Control = Control.new()
	bosluk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(bosluk)
	var yildiz: TextureRect = Simgeler.dugum("yildiz_dolu", GRUP_YILDIZ_BOYUTU, ArayuzTemasi.VURGU)
	yildiz.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(yildiz)
	var sayi: Label = Bilesenler.ikincil_yazi("%d / %d" % [toplam, en_cok])
	sayi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(sayi)
	return sira


func _kart(t: Dictionary) -> PanelContainer:
	var id: String = t["id"]
	var kart: PanelContainer = Bilesenler.kart()
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	kart.add_child(sira)
	var simge: TextureRect = Simgeler.dugum(str(t["simge"]), SIMGE_BOYUTU, ArayuzTemasi.VURGU)
	simge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(simge)

	var yazilar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(str(t["ad"]), ArayuzTemasi.YAZI_ALT_BASLIK))
	yazilar.add_child(_ulke_ve_sure(t))
	var aciklama: Label = Bilesenler.ikincil_yazi(str(t["aciklama"]))
	aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazilar.add_child(aciklama)
	var hedef: Label = Bilesenler.ikincil_yazi(hedef_metni(t))
	hedef.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	yazilar.add_child(hedef)

	var sag: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	sag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(sag)
	var yildizlar: HBoxContainer = yildiz_sirasi(Mucadele.en_iyi(id), YILDIZ_BOYUTU)
	yildizlar.alignment = BoxContainer.ALIGNMENT_CENTER
	sag.add_child(yildizlar)
	if Magaza.acik_mi("mucadele", id):
		var basla: Button = Bilesenler.birincil_dugme("Başla", "oynat", BASLA_BOYUTU)
		basla.pressed.connect(func() -> void: basla_istendi.emit(id))
		sag.add_child(basla)
	else:
		var magaza: Button = Bilesenler.ikincil_dugme("Mağazada gör", "magaza", BASLA_BOYUTU)
		magaza.pressed.connect(func() -> void: magaza_istendi.emit())
		sag.add_child(magaza)
	return kart


## Bayrak, ülke adı ve süre ("Macaristan · 5 yıl").
func _ulke_ve_sure(t: Dictionary) -> HBoxContainer:
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	var ulke: Ulke = dunya.ulkeler.get(str(t["ulke"])) if dunya != null else null
	if ulke != null:
		var bayrak: TextureRect = Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI)
		bayrak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sira.add_child(bayrak)
	var hazirlik: int = int(t.get("savas_gun", 0))
	var sure: String = _sure_metni(int(t["sure_gun"]) - hazirlik)
	if hazirlik > 0:
		sure = Dil.m("%d gün hazırlık + %s") % [hazirlik, sure]
	sira.add_child(Bilesenler.ikincil_yazi(Dil.m("%s · %s") % [ulke.ad if ulke != null else str(t["ulke"]), sure]))
	return sira


static func _sure_metni(gun: int) -> String:
	return Dil.m("%d yıl") % roundi(gun / 365.0) if gun % 365 == 0 else Dil.m("%d gün") % gun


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


## `dolu` tanesi dolu, kalanı boş üç yıldız.
static func yildiz_sirasi(dolu: int, boyut: float) -> HBoxContainer:
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	for i: int in Mucadele.YILDIZ_SAYISI:
		var acik: bool = i < dolu
		sira.add_child(Simgeler.dugum("yildiz_dolu" if acik else "yildiz", boyut,
				ArayuzTemasi.VURGU if acik else ArayuzTemasi.IKINCIL_YAZI))
	return sira
