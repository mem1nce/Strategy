class_name KurallarPaneli
extends MenuSayfasi
## Özel kurallar sayfası (TASARIM.md 5d): her kural bir satır (simge, ad, seçili seçeneğin açıklaması)
## ve sağında seçenekleri yan yana; kilitliyse "Mağazada gör". Başlıkta başarım uyarısı, altta
## "Varsayılana dön". Oyun durumuna dokunmaz; seçimleri tutar.

signal magaza_istendi
## Seçimler değişti (yeni oyun sayfasındaki özet yazısı için).
signal degisti

const SECENEK_BOYUTU: Vector2 = Vector2(180.0, 84.0)

## Kural id'si -> seçenek id'si (yalnızca varsayılandan farklılar; bkz. OzelKurallar.temizle).
var secimler: Dictionary[String, String] = {}
var _satirlar: VBoxContainer = null
var _varsayilan: Button = null


func _init() -> void:
	super("Özel kurallar")
	sag_alan.add_child(Bilesenler.rozet("Özel kurallarla başarım açılmaz.", ArayuzTemasi.VURGU))
	govde.add_child(Bilesenler.aciklama("Oyunun kurallarını değiştir. Oyun başlayınca kurallar değişmez."))
	_satirlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	govde.add_child(_satirlar)
	_varsayilan = Bilesenler.ikincil_dugme("Varsayılana dön", "bastan", Vector2(340.0, 96.0))
	_varsayilan.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_varsayilan.pressed.connect(func() -> void: _degistir({}))
	govde.add_child(_varsayilan)
	yenile()


## Satırları baştan kurar (seçim ya da kilit değişince).
func yenile() -> void:
	Bilesenler.bosalt(_satirlar)
	for t: Dictionary in OzelKurallar.tanimlar():
		_satirlar.add_child(_satir(t))
	_varsayilan.disabled = secimler.is_empty()


## Seçili kurallardan şu an açık olanlar (deneme sıfırlanınca kilitlenen kural düşer).
func acik_secimler() -> Dictionary[String, String]:
	var sonuc: Dictionary[String, String] = {}
	for id: String in secimler:
		if Magaza.acik_mi("kural", id):
			sonuc[id] = secimler[id]
	return sonuc


func _satir(t: Dictionary) -> AyarSatiri:
	var id: String = t["id"]
	var secili: Dictionary = OzelKurallar.secenek(id, secimler.get(id, ""))
	var denetim: Control = null
	if Magaza.acik_mi("kural", id):
		denetim = _secenekler(t, str(secili.get("id", "")))
	else:
		var magaza: Button = Bilesenler.ikincil_dugme("Mağazada gör", "kilit", Vector2(300.0, 84.0))
		magaza.add_theme_constant_override("icon_max_width", 28)
		magaza.pressed.connect(func() -> void: magaza_istendi.emit())
		denetim = magaza
	var satir: AyarSatiri = AyarSatiri.new(str(t["simge"]), str(t["ad"]), str(secili.get("aciklama", "")), denetim)
	ArayuzTemasi.yazi_ayarla(satir.aciklama, ArayuzTemasi.YAZI_KUCUK)
	return satir


func _secenekler(t: Dictionary, secili_id: String) -> SekmeGrubu:
	var id: String = t["id"]
	var secenekler: Array = t["secenekler"]
	var grup: SekmeGrubu = SekmeGrubu.new()
	for i: int in secenekler.size():
		grup.ekle(str((secenekler[i] as Dictionary)["ad"]), "", SECENEK_BOYUTU)
		if (secenekler[i] as Dictionary)["id"] == secili_id:
			grup.sec(i)
	grup.secildi.connect(func(sira: int) -> void:
		var yeni: Dictionary = secimler.duplicate()
		yeni[id] = str((secenekler[sira] as Dictionary)["id"])
		_degistir(yeni))
	return grup


func _degistir(yeni: Dictionary) -> void:
	secimler = OzelKurallar.temizle(yeni)
	yenile()
	degisti.emit()
