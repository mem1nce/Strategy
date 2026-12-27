class_name ModelKatmani
extends Sprite2D
## Haritanın üstündeki 3B birlik ve bina modelleri (TASARIM.md 10d-1). Modeller saydam bir SubViewport'ta
## eğik bakan tek bir ortografik kamerayla çizilir; sonuç bu sprite'la haritaya oturtulur. Her
## model türü tek MultiMesh'tir. Nerede ne duracağını HaritaGorunumu ve FiloKatmani söyler;
## uçaklar burada hesaplanır.
##
## Bir yer: {"tur": model adı, "konum": harita noktası, "kayma": ekran pikseli, "renk": Color,
## "yan": yana kayma (model birimi; yoksa 0), "aci": baktığı yön (radyan), "yuruyor": bool, "ates": bool,
## "olcek": ek büyüklük (yoksa 1)}.
##
## Özgün birim ve binalar (TASARIM 8p) ülkeye özeldir: "birim:TUR" ve "bina:TUR:2" (seviye). Modeli ilk
## görünmesinde kurulur; kare takılmasın diye karede yalnızca KURMA_SURESI_US kadarı kurulur, o ana dek
## yerdeki "yedek" model (birimin türü) durur, yedeği yoksa hiçbir şey çizilmez.

const TURLER: Array[String] = ["piyade", "zirhli", "topcu", "gemi", "ucak", "alev",
	"baskent", "fabrika", "liman", "kale_1", "kale_2", "kale_3"]
## Modeller bu yakınlıktan sonra görünür; uzakta kartlar yeter ve harita sade kalır.
const GORUNME_YAKINLIGI: float = 5.0
## Bir model biriminin ekran pikseli: yakınlaştıkça biraz büyür.
const BIRIM_PIKSEL: float = 34.0
const EN_KUCUK_OLCEK: float = 0.85
const EN_BUYUK_OLCEK: float = 1.7
const TAM_OLCEK_YAKINLIGI: float = 7.0
## Duran birliğin baktığı yön: sağ öne, hafif kameraya.
const DURUS_ACISI: float = -0.55
const NAMLU_UCU: Dictionary[String, Vector3] = {
	"piyade": Vector3(1.52, 0.8, -0.5), "zirhli": Vector3(1.55, 0.87, 0.0), "topcu": Vector3(1.42, 1.46, 0.0),
}
const ATES_ARALIGI_SN: float = 1.1
const ATES_SURESI_SN: float = 0.12
const GERI_TEPME: float = 0.12
const ADIM_HIZI: float = 9.0
const ADIM_YUKSEKLIGI: float = 0.07
const UCAK_YUKSEKLIGI: float = 3.4
const UCAK_YARICAPI: float = 1.9
const UCAK_HIZI: float = 0.9
const UCAK_YATISI: float = 0.4
## Uçaklar kameraya bu kadar yakın durur ki yerdeki modellerin içinden geçmesin.
const UCAK_ONE_PAYI: float = 400.0
const KURMA_SURESI_US: int = 4000
const OZGUN_BIRIM: String = "birim:"
const OZGUN_BINA: String = "bina:"

var _dunya: Dunya = null
var _oyun: Oyun = null
var _tuval: SubViewport = null
var _kamera: Camera3D = null
var _aglar: Dictionary[String, MultiMesh] = {}
## Modeli kurulmayı bekleyen özgün adlar -> ülke rengi.
var _kurulacaklar: Dictionary[String, Color] = {}
var _merkez: Vector2 = Vector2.ZERO
var _yakinlik: float = 1.0
var _ekran: Vector2 = Vector2.ONE
var _gorunen: Rect2 = Rect2()
var _kara: Array[Dictionary] = []
var _deniz: Array[Dictionary] = []
var _binalar: Array[Dictionary] = []


func kur(dunya: Dunya, oyun: Oyun) -> void:
	_dunya = dunya
	_oyun = oyun
	_tuval = SubViewport.new()
	_tuval.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_tuval)
	_kamera = ModelAtolyesi.kamera_ve_isik_ekle(_tuval)
	for tur: String in TURLER:
		_ag_ekle(tur, ModelAtolyesi.model(tur))
	texture = _tuval.get_texture()
	# Saydam SubViewport'un renkleri alfa ile önceden çarpılmıştır.
	var karisim: CanvasItemMaterial = CanvasItemMaterial.new()
	karisim.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = karisim
	hide()


func _ag_ekle(tur: String, model: ArrayMesh) -> void:
	var ag: MultiMesh = MultiMesh.new()
	ag.transform_format = MultiMesh.TRANSFORM_3D
	ag.use_colors = true
	ag.mesh = model
	var dugum: MultiMeshInstance3D = MultiMeshInstance3D.new()
	dugum.multimesh = ag
	# Örnekler bütün ekrana dağılır; kırpma kutusu elle hesaplanmaz.
	dugum.custom_aabb = AABB(Vector3.ONE * -ModelAtolyesi.KAMERA_UZAKLIGI,
			Vector3.ONE * ModelAtolyesi.KAMERA_UZAKLIGI * 2.0)
	_tuval.add_child(dugum)
	_aglar[tur] = ag


func acik_mi() -> bool:
	return Ayarlar.modeller_3b and _yakinlik >= GORUNME_YAKINLIGI


func gorunumu_ayarla(merkez: Vector2, yakinlik: float, ekran: Vector2, gorunen: Rect2) -> void:
	_merkez = merkez
	_yakinlik = yakinlik
	_gorunen = gorunen
	# Tuval gerçek pencere pikselindedir; pencere boyutu değişince yeniden kurulur.
	var pencere: Vector2i = get_tree().root.size
	if ekran != _ekran or _tuval.size != pencere:
		_ekran = ekran
		_tuval.size = pencere
		_kamera.size = ekran.y
	position = merkez
	scale = ekran / Vector2(_tuval.size) / yakinlik


func karayi_ayarla(yerler: Array[Dictionary], binalar: Array[Dictionary] = []) -> void:
	_kara = yerler
	_binalar = binalar
	guncelle()


func denizi_ayarla(yerler: Array[Dictionary]) -> void:
	_deniz = yerler
	guncelle()


func _process(_delta: float) -> void:
	if not _kurulacaklar.is_empty() and acik_mi():
		var son: int = Time.get_ticks_usec() + KURMA_SURESI_US
		for tur: String in _kurulacaklar.keys():
			_ozgun_modeli(tur, _kurulacaklar[tur])
			_kurulacaklar.erase(tur)
			if Time.get_ticks_usec() >= son:
				break
		guncelle()
		return
	# Uçaklar oyun akarken daire çizer.
	if _oyun != null and acik_mi() and not Zaman.durdu and not Ayarlar.animasyonlar_azaltilmis \
			and not _oyun.hava.kanatlar.is_empty():
		guncelle()


## Bütün örnekleri baştan yazar ve bir kare çizdirir; gösterilecek model yoksa çizim durur.
func guncelle() -> void:
	if _oyun == null:
		return
	var ornekler: Dictionary[String, Array] = {}
	if acik_mi():
		for yer: Dictionary in _binalar + _kara + _deniz:
			_yeri_ekle(yer, ornekler)
		_ucaklari_ekle(ornekler)
	for tur: String in _aglar:
		var liste: Array = ornekler.get(tur, [])
		var ag: MultiMesh = _aglar[tur]
		if ag.instance_count < liste.size():
			ag.instance_count = maxi(16 if TURLER.has(tur) else 2, liste.size() * 2)
		ag.visible_instance_count = liste.size()
		for i: int in liste.size():
			ag.set_instance_transform(i, liste[i][0])
			ag.set_instance_color(i, liste[i][1])
	visible = not ornekler.is_empty()
	_tuval.render_target_update_mode = SubViewport.UPDATE_ONCE if visible else SubViewport.UPDATE_DISABLED


func _olcek() -> float:
	return BIRIM_PIKSEL * clampf(sqrt(_yakinlik / TAM_OLCEK_YAKINLIGI), EN_KUCUK_OLCEK, EN_BUYUK_OLCEK)


## Harita noktası ve ekran kaymasının 3B karşılığı: hepsi kameraya dik tek bir düzlemdedir, bu
## yüzden modeller ekranda tam istenen yere oturur.
func _yer(konum: Vector2, kayma: Vector2) -> Vector3:
	var ekranda: Vector2 = (konum - _merkez) * _yakinlik + kayma
	return _kamera.basis.x * ekranda.x - _kamera.basis.y * ekranda.y


## Özgün adın ("birim:TUR", "bina:TUR:2") modeli; yoksa kurulur (birkaç milisaniye).
static func _ozgun_modeli(tur: String, renk: Color) -> ArrayMesh:
	var parcalar: PackedStringArray = tur.split(":")
	if tur.begins_with(OZGUN_BIRIM):
		return OzgunModeller.birim(parcalar[1], renk)
	return OzgunModeller.bina(parcalar[1], int(parcalar[2]))


## Özgün model çizilebilir mi? Değilse kurulma sırasına girer.
func _ozgun_hazir_mi(tur: String, renk: Color) -> bool:
	var parcalar: PackedStringArray = tur.split(":")
	var hazir: bool = OzgunModeller.birim_hazir_mi(parcalar[1], renk) if tur.begins_with(OZGUN_BIRIM) \
			else OzgunModeller.bina_hazir_mi(parcalar[1], int(parcalar[2]))
	if not hazir:
		_kurulacaklar[tur] = renk
		return false
	var model: ArrayMesh = _ozgun_modeli(tur, renk)
	if not _aglar.has(tur):
		_ag_ekle(tur, model)
	elif _aglar[tur].mesh != model:
		_aglar[tur].mesh = model  # Ülke rengi (harita teması) değişti.
	return true


func _yeri_ekle(yer: Dictionary, ornekler: Dictionary[String, Array]) -> void:
	var tur: String = yer["tur"]
	var renk: Color = yer["renk"]
	var adimli: bool = tur == "piyade"
	var namlu: Vector3 = NAMLU_UCU.get(tur, Vector3.ZERO)
	if tur.begins_with(OZGUN_BIRIM) or tur.begins_with(OZGUN_BINA):
		if _ozgun_hazir_mi(tur, Color(renk, 1.0)):
			var gorunum: Dictionary = {}
			if tur.begins_with(OZGUN_BIRIM):
				gorunum = Ozgun.birim_gorunumu(tur.get_slice(":", 1))
			adimli = not gorunum.is_empty() and OzgunBirimModeli.adimli_mi(gorunum)
			namlu = OzgunBirimModeli.namlu_ucu(gorunum) if not gorunum.is_empty() else Vector3.ZERO
			renk = Color.WHITE  # Renkleri modelin içindedir.
		else:
			tur = str(yer.get("yedek", ""))
			if tur == "":
				return
	var olcek: float = _olcek() * float(yer.get("olcek", 1.0))
	var yon: Basis = Basis(Vector3.UP, float(yer["aci"]))
	var konum: Vector3 = _yer(yer["konum"], yer["kayma"] + Vector2(float(yer.get("yan", 0.0)) * olcek, 0.0))
	var sn: float = Time.get_ticks_msec() / 1000.0
	var canli: bool = not Ayarlar.animasyonlar_azaltilmis and not Zaman.durdu
	if bool(yer.get("yuruyor", false)) and canli and adimli:
		konum += Vector3.UP * absf(sin(sn * ADIM_HIZI)) * ADIM_YUKSEKLIGI * olcek
	if bool(yer.get("ates", false)) and canli:
		# İki taraf sırayla ateş etsin diye an, baktığı yöne göre kayar.
		var an: float = fmod(sn + (0.0 if cos(float(yer["aci"])) > 0.0 else ATES_ARALIGI_SN * 0.5), ATES_ARALIGI_SN)
		if an < ATES_SURESI_SN:
			konum -= yon.x * GERI_TEPME * olcek
			if namlu != Vector3.ZERO:
				_ornek(ornekler, "alev", Transform3D(yon.scaled(Vector3.ONE * olcek), konum + yon * namlu * olcek),
						Color.WHITE)
	_ornek(ornekler, tur, Transform3D(yon.scaled(Vector3.ONE * olcek), konum), renk)


## Görevdeki kanatlar: bölgenin üstünde, ülke başına bir uçak daire çizer.
func _ucaklari_ekle(ornekler: Dictionary[String, Array]) -> void:
	var cizilen: Dictionary[String, bool] = {}
	var olcek: float = _olcek()
	var aci: float = Time.get_ticks_msec() / 1000.0 * UCAK_HIZI
	for k: Kanat in _oyun.hava.kanatlar:
		var anahtar: String = k.gorev_bolge_id + k.sahip
		if k.bosta_mi() or cizilen.has(anahtar) or not _oyun.oyuncu_bolgeyi_goruyor_mu(k.gorev_bolge_id):
			continue
		var bolge: Bolge = _dunya.bolgeler[k.gorev_bolge_id]
		if not _gorunen.has_point(bolge.etiket):
			continue
		cizilen[anahtar] = true
		# Aynı bölgedeki farklı ülkelerin uçakları dairenin farklı yerindedir.
		var a: float = aci + float(hash(k.sahip) % 628) / 100.0
		var yon: Basis = Basis(Vector3.UP, a + PI / 2.0) * Basis(Vector3.RIGHT, -UCAK_YATISI)
		var konum: Vector3 = _yer(bolge.etiket, Vector2.ZERO) + Vector3.UP * UCAK_YUKSEKLIGI * olcek \
				+ Vector3(cos(a), 0.0, -sin(a)) * UCAK_YARICAPI * olcek + _kamera.basis.z * UCAK_ONE_PAYI
		_ornek(ornekler, "ucak", Transform3D(yon.scaled(Vector3.ONE * olcek), konum),
				birlik_rengi(k.sahip))


## Birliğin gövde rengi: ülkesinin rengi; oyuncununkiler seçili ordu görünümüyle boyanır (10e-4).
func birlik_rengi(ulke_id: String) -> Color:
	var ulke: Ulke = _dunya.ulkeler.get(ulke_id)
	var renk: Color = HaritaPaleti.ulke_rengi(ulke) if ulke != null else Color.GRAY
	return OrduGorunumleri.oyuncu_rengi(renk) if _oyun != null and ulke_id == _oyun.oyuncu_ulkesi else renk


func _ornek(ornekler: Dictionary[String, Array], tur: String, donusum: Transform3D, renk: Color) -> void:
	(ornekler.get_or_add(tur, []) as Array).append([donusum, renk])


## Haritada `yon` yönüne giden birliğin açısı (modeller +X'e bakar; ekranın altı +Z'dir).
static func yon_acisi(yon: Vector2) -> float:
	return atan2(-yon.y, yon.x)
