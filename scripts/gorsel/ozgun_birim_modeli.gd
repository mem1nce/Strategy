class_name OzgunBirimModeli
extends RefCounted
## Ülkelerin özgün birimlerinin 3B modelleri (TASARIM.md 8p). Modeli, data/national.json → "birim" →
## "gorunum" tanımından kurar; aynı kalıp başlık, silah, ek ve renklerle her ülkede başka görünür.
## Hepsi altın kenarlı, ülke renginde bir kaidede durur: haritada seçkin birlik ilk bakışta seçilsin.
##
## Tanım: "kalip" (KALIPLAR'dan biri), "renk" ([giysi/gövde, başlık/ikinci renk, vurgu]), "bas" (başlık),
## "silah", "ek" (üstündekiler), "esya" (kaidedeki eşyalar), "zemin" (ZEMINLER'den biri), "ten" (0-3);
## binicilerde "binek", "binek_renk", "eyer". Askerlerin ikincisi "silah2" ile başka silah taşıyabilir;
## "pantolon", "etek_renk", "pelerin_renk", "flamali", "kule", "zirh" isteğe bağlıdır.

const ALTIN: Color = Color("#D9A441")
const KARA: Color = Color("#23272F")
const METAL: Color = Color("#59626E")
const CELIK: Color = Color("#AEB8C2")
const AHSAP: Color = Color("#7A5230")
const HAKI: Color = Color("#6B6A48")
const TENLER: Array[Color] = [Color("#EBC19C"), Color("#CF9A6C"), Color("#9A6540"), Color("#5E3B27")]
const ZEMINLER: Dictionary[String, Color] = {
	"cim": Color("#6E9A4B"), "kar": Color("#EEF4F8"), "kum": Color("#DDBE82"), "tas": Color("#98938A"),
	"su": Color("#4C94B8"), "toprak": Color("#A3774C"), "orman": Color("#44713A"), "lav": Color("#4A3E3C"),
}
## Kalıp -> kaidenin yarıçapı.
const KALIPLAR: Dictionary[String, float] = {
	"asker": 1.12, "atli": 1.1, "kizak": 1.3, "bisiklet": 1.1, "motosiklet": 1.05, "bot": 1.3, "dron": 1.1,
	"tank": 1.35, "tekerlekli": 1.3, "kamyonet": 1.25, "tren": 1.4, "fil": 1.15,
	"top": 1.2, "kundakli": 1.35, "roketatar": 1.3, "havan": 1.05, "kale_topu": 1.1,
}
## Ateş ederken alevin çıktığı yer: araç ve toplarda kalıba, askerlerde silaha göre. Burada olmayan silah
## (mızrak, yay, kılıç…) alev çıkarmaz.
const KALIP_NAMLULARI: Dictionary[String, Vector3] = {
	"tank": Vector3(1.45, 0.95, 0.0), "tekerlekli": Vector3(1.1, 1.07, 0.0), "kamyonet": Vector3(0.5, 1.33, 0.0),
	"tren": Vector3(0.12, 1.13, 0.0), "bot": Vector3(1.05, 0.9, 0.0), "top": Vector3(1.38, 1.4, 0.0),
	"kundakli": Vector3(1.62, 1.64, 0.0), "roketatar": Vector3(0.14, 1.38, 0.0), "havan": Vector3(0.6, 1.24, 0.0),
	"kale_topu": Vector3(0.9, 0.88, 0.0), "dron": Vector3(0.66, 1.68, -0.1),
}
const SILAH_NAMLULARI: Dictionary[String, Vector3] = {
	"tufek": Vector3(1.5, 1.27, -0.42), "nisanci": Vector3(1.86, 1.28, -0.42), "makineli": Vector3(1.72, 1.1, -0.36),
	"roket": Vector3(1.36, 1.65, 0.04),
}
## Bineklilerde silah askerinkinden bu kadar geride ve yukarıdadır.
const BINEK_KAYMASI: Vector3 = Vector3(-0.62, 0.36, 0.3)
## Yürürken adım atan (zıplayan) kalıplar.
const ADIMLI_KALIPLAR: Array[String] = ["asker", "atli", "fil", "kizak", "havan", "kale_topu", "dron"]
const BASLIKLAR: Array[String] = ["kask", "bere", "kalpak", "ayi_postu", "turban", "kefiye", "hasir", "genis",
	"kivrik", "fes", "kukuleta", "tuylu", "kepi", "usanka", "sapka", "maske", "dalgic", "sombrero",
	"basotho", "culo", "papaha", "mantar", "pakol", "takke", "sorguc", "yele", "migfer", "peceli", "ikikose",
	"limon", "avci", "sivri", "bant", "puskul"]
const SILAHLAR: Array[String] = ["tufek", "nisanci", "makineli", "roket", "mizrak", "yay", "kilic", "pala", "flama",
	"dedektor", "davul", "yok"]
const EKLER: Array[String] = ["pelerin", "canta", "kayak", "etek", "ip", "anten", "yaprak", "yuzgec", "kalkan",
	"apolet", "kusak", "kanat", "panco", "kartal", "tablet"]
const ESYALAR: Array[String] = ["agac", "cam", "palmiye", "kaktus", "baobab", "kaya", "dag", "sazlik", "penguen",
	"koyun", "kopek", "sedir", "kum_torbasi", "ates", "sandik", "muz", "buz", "volkan"]
## Kaidenin önünde duran eşyalar; ötekiler arkadadır.
const ALCAK_ESYALAR: Array[String] = ["penguen", "koyun", "kopek", "kum_torbasi", "ates", "sandik", "kaya"]
## Askerler araçların yanında seçilsin diye gerçek orandan büyüktür (ModelAtolyesi ile aynı).
const ASKER_OLCEGI: float = 1.4
const KAIDE_USTU: float = 0.17

var _t: ModelTezgahi = ModelTezgahi.new()
var _g: Dictionary = {}
var _giysi: Color = HAKI
var _ikinci: Color = KARA
var _vurgu: Color = ALTIN
var _ten: Color = TENLER[0]
var _ulke: Color = Color.WHITE
var _yaricap: float = 1.05


## Alevin çıkacağı nokta; birim ateşli silah taşımıyorsa Vector3.ZERO.
static func namlu_ucu(gorunum: Dictionary) -> Vector3:
	var kalip: String = str(gorunum.get("kalip", "asker"))
	if KALIP_NAMLULARI.has(kalip):
		return KALIP_NAMLULARI[kalip]
	var uc: Vector3 = SILAH_NAMLULARI.get(str(gorunum.get("silah", "tufek")), Vector3.ZERO)
	return uc if uc == Vector3.ZERO or kalip == "asker" else uc + BINEK_KAYMASI


static func adimli_mi(gorunum: Dictionary) -> bool:
	return ADIMLI_KALIPLAR.has(str(gorunum.get("kalip", "asker")))


static func model(gorunum: Dictionary, ulke_rengi: Color) -> ArrayMesh:
	var m: OzgunBirimModeli = OzgunBirimModeli.new()
	m._hazirla(gorunum, ulke_rengi)
	return m._kur()


func _hazirla(gorunum: Dictionary, ulke_rengi: Color) -> void:
	_g = gorunum
	_ulke = ulke_rengi
	var renkler: Array = gorunum.get("renk", [])
	if renkler.size() > 0:
		_giysi = Color(str(renkler[0]))
	if renkler.size() > 1:
		_ikinci = Color(str(renkler[1]))
	if renkler.size() > 2:
		_vurgu = Color(str(renkler[2]))
	_ten = TENLER[clampi(int(gorunum.get("ten", 1)), 0, TENLER.size() - 1)]


func _kur() -> ArrayMesh:
	var kalip: String = str(_g.get("kalip", "asker"))
	_yaricap = KALIPLAR.get(kalip, 1.05)
	_kaide()
	_t.it(Vector3(0.0, KAIDE_USTU, 0.0))
	_esyalar()
	match kalip:
		"atli":
			_atli()
		"fil":
			_fil()
		"kizak":
			_kizak()
		"bisiklet":
			_bisiklet()
		"motosiklet":
			_motosiklet()
		"bot":
			_bot()
		"dron":
			_dron()
		"tank":
			_tank()
		"tekerlekli":
			_tekerlekli()
		"kamyonet":
			_kamyonet()
		"tren":
			_tren()
		"top":
			_top()
		"kundakli":
			_kundakli()
		"roketatar":
			_roketatar()
		"havan":
			_havan()
		"kale_topu":
			_kale_topu()
		_:
			_askerler()
	_t.cek()
	_t.golge(Vector2(_yaricap + 0.22, _yaricap + 0.16))
	return _t.bitir()


## Altın kenarlı kaide: dışta ülke rengi halka, içte arazinin rengi.
func _kaide() -> void:
	var zemin: Color = ZEMINLER.get(str(_g.get("zemin", "cim")), ZEMINLER["cim"])
	_t.silindir(ALTIN, _yaricap + 0.1, _yaricap + 0.07, 0.07, Vector3(0.0, 0.035, 0.0), Vector3.ZERO, 24)
	_t.silindir(_ulke, _yaricap + 0.05, _yaricap + 0.02, 0.07, Vector3(0.0, 0.1, 0.0), Vector3.ZERO, 24)
	_t.silindir(zemin, _yaricap - 0.16, _yaricap - 0.17, 0.05, Vector3(0.0, 0.145, 0.0), Vector3.ZERO, 24)


# --- Askerler -----------------------------------------------------------------------

func _askerler() -> void:
	var ekler: Array = _g.get("ek", [])
	var silah: String = str(_g.get("silah", "tufek"))
	# Haritadaki duruş açısından bakınca yan yana görünürler.
	_asker(Vector3(0.37, 0.0, -0.3), 0.0, silah, ekler)
	_asker(Vector3(-0.36, 0.0, 0.26), 0.0, str(_g.get("silah2", silah)), ekler)


## Yere basan asker; `aci` baktığı yön.
func _asker(yer: Vector3, aci: float, silah: String, ekler: Array, o: float = ASKER_OLCEGI) -> void:
	_t.it(yer, Vector3(0.0, aci, 0.0), Vector3.ONE * o)
	var pantolon: Color = Color(str(_g["pantolon"])) if _g.has("pantolon") else _giysi.darkened(0.22)
	for yan: float in [-0.1, 0.1]:
		_t.kutu(pantolon, Vector3(0.15, 0.32, 0.14), Vector3(yan * 0.6, 0.28, yan))
		_t.kutu(KARA, Vector3(0.21, 0.13, 0.15), Vector3(yan * 0.6 + 0.02, 0.065, yan))
	_govde(ekler)
	_basi_ciz()
	_silahi_ciz(silah)
	_ekleri_ciz(ekler)
	_t.cek()


## Belden yukarısı (binici de bunu kullanır); y = 0,42 beldir.
func _govde(ekler: Array) -> void:
	_t.kutu(_giysi, Vector3(0.27, 0.42, 0.4), Vector3(0.0, 0.63, 0.0))
	_t.kutu(_vurgu if ekler.has("kusak") else KARA, Vector3(0.29, 0.08, 0.42), Vector3(0.0, 0.45, 0.0))
	for yan: float in [-1.0, 1.0]:
		# Üst kol aşağı, ön kol öne.
		_t.cubuk(_giysi, Vector3(0.0, 0.8, yan * 0.22), Vector3(0.06, 0.58, yan * 0.27), 0.12)
		_t.cubuk(_giysi, Vector3(0.06, 0.6, yan * 0.27), Vector3(0.28, 0.62, yan * 0.16), 0.1)
		_t.kutu(_ten, Vector3(0.09, 0.09, 0.09), Vector3(0.3, 0.63, yan * 0.15))
	if ekler.has("apolet"):
		for yan: float in [-1.0, 1.0]:
			_t.kutu(_vurgu, Vector3(0.18, 0.06, 0.14), Vector3(0.0, 0.86, yan * 0.22))
	_t.kure(_ten, 0.14, Vector3(0.02, 0.98, 0.0))


func _silahi_ciz(silah: String) -> void:
	match silah:
		"tufek":
			_t.it(Vector3(0.3, 0.66, 0.08), Vector3(0.0, 0.3, 0.22))
			_t.kutu(KARA, Vector3(0.42, 0.09, 0.06), Vector3.ZERO)
			_t.kutu(KARA, Vector3(0.36, 0.045, 0.045), Vector3(0.36, 0.015, 0.0))
			_t.kutu(KARA, Vector3(0.07, 0.15, 0.05), Vector3(0.04, -0.1, 0.0))
			_t.cek()
		"nisanci":
			_t.it(Vector3(0.3, 0.68, 0.08), Vector3(0.0, 0.25, 0.16))
			_t.kutu(AHSAP, Vector3(0.46, 0.09, 0.06), Vector3.ZERO)
			_t.kutu(KARA, Vector3(0.62, 0.04, 0.04), Vector3(0.5, 0.02, 0.0))
			_t.kutu(KARA, Vector3(0.18, 0.05, 0.05), Vector3(0.05, 0.09, 0.0))
			_t.cek()
		"makineli":
			_t.it(Vector3(0.32, 0.62, 0.08), Vector3(0.0, 0.2, 0.05))
			_t.kutu(KARA, Vector3(0.5, 0.14, 0.09), Vector3.ZERO)
			_t.kutu(METAL, Vector3(0.44, 0.06, 0.06), Vector3(0.44, 0.02, 0.0))
			_t.kutu(_vurgu, Vector3(0.14, 0.16, 0.12), Vector3(0.02, -0.12, 0.05))
			_t.cek()
		"roket":
			_t.silindir(HAKI.darkened(0.2), 0.075, 0.075, 0.95, Vector3(0.12, 0.98, 0.24),
					Vector3(0.0, 0.0, -PI * 0.5 + 0.12))
			_t.silindir(KARA, 0.11, 0.06, 0.14, Vector3(0.62, 1.04, 0.24), Vector3(0.0, 0.0, PI * 0.5 + 0.12))
		"mizrak":
			_t.cubuk(AHSAP, Vector3(0.3, 0.02, 0.2), Vector3(0.26, 1.62, 0.3), 0.05)
			_t.silindir(CELIK, 0.06, 0.0, 0.22, Vector3(0.258, 1.72, 0.305), Vector3.ZERO, 4)
			if bool(_g.get("flamali", false)):
				_t.kutu(_vurgu, Vector3(0.3, 0.17, 0.025), Vector3(0.1, 1.48, 0.29))
		"flama":
			_t.cubuk(AHSAP, Vector3(0.3, 0.02, 0.2), Vector3(0.24, 1.8, 0.3), 0.05)
			_t.kutu(_ulke, Vector3(0.46, 0.3, 0.03), Vector3(0.01, 1.62, 0.29))
			_t.kutu(_vurgu, Vector3(0.46, 0.07, 0.04), Vector3(0.01, 1.62, 0.29))
		"yay":
			_t.cubuk(AHSAP, Vector3(0.4, 0.66, 0.16), Vector3(0.3, 1.14, 0.16), 0.05)
			_t.cubuk(AHSAP, Vector3(0.4, 0.66, 0.16), Vector3(0.3, 0.2, 0.16), 0.05)
			_t.cubuk(Color.WHITE, Vector3(0.3, 1.14, 0.16), Vector3(0.12, 0.66, 0.16), 0.018)
			_t.cubuk(Color.WHITE, Vector3(0.12, 0.66, 0.16), Vector3(0.3, 0.2, 0.16), 0.018)
			_t.cubuk(CELIK, Vector3(0.12, 0.67, 0.16), Vector3(0.62, 0.67, 0.16), 0.03)
			_t.silindir(AHSAP.darkened(0.3), 0.08, 0.08, 0.5, Vector3(-0.2, 0.75, -0.08), Vector3(0.25, 0.0, 0.2))
		"kilic":
			_t.cubuk(CELIK, Vector3(0.32, 0.66, 0.2), Vector3(0.52, 1.08, 0.24), 0.055)
			_t.cubuk(CELIK, Vector3(0.52, 1.06, 0.24), Vector3(0.52, 1.3, 0.25), 0.05)
			_t.kutu(ALTIN, Vector3(0.12, 0.06, 0.14), Vector3(0.32, 0.67, 0.2))
		"pala":
			_t.cubuk(CELIK, Vector3(0.32, 0.64, 0.2), Vector3(0.6, 0.86, 0.24), 0.07)
			_t.cubuk(CELIK, Vector3(0.58, 0.86, 0.24), Vector3(0.8, 0.86, 0.25), 0.085)
			_t.kutu(AHSAP, Vector3(0.12, 0.08, 0.08), Vector3(0.3, 0.63, 0.2))
		"dedektor":
			_t.cubuk(METAL, Vector3(0.24, 0.72, 0.2), Vector3(0.74, 0.1, 0.2), 0.05)
			_t.silindir(_vurgu, 0.16, 0.16, 0.05, Vector3(0.78, 0.05, 0.2))
			_t.kutu(KARA, Vector3(0.14, 0.1, 0.1), Vector3(0.24, 0.72, 0.2))
		"davul":
			_t.silindir(_vurgu, 0.2, 0.2, 0.26, Vector3(0.3, 0.52, 0.0), Vector3(0.0, 0.0, -0.2))
			_t.silindir(Color("#F2E6CC"), 0.205, 0.205, 0.05, Vector3(0.325, 0.66, 0.0), Vector3(0.0, 0.0, -0.2))
			for yan: float in [-0.12, 0.12]:
				_t.cubuk(AHSAP, Vector3(0.2, 0.86, yan * 2.0), Vector3(0.38, 0.7, yan * 0.5), 0.03)


func _ekleri_ciz(ekler: Array) -> void:
	for ek: Variant in ekler:
		match str(ek):
			"pelerin":
				var pelerin: Color = Color(str(_g["pelerin_renk"])) if _g.has("pelerin_renk") else _ikinci
				_t.kutu(pelerin, Vector3(0.06, 0.66, 0.5), Vector3(-0.21, 0.56, 0.0), Vector3(0.0, 0.0, 0.16))
				_t.kutu(pelerin, Vector3(0.22, 0.08, 0.52), Vector3(-0.07, 0.86, 0.0))
			"canta":
				_t.kutu(_ikinci.darkened(0.1), Vector3(0.22, 0.42, 0.36), Vector3(-0.25, 0.68, 0.0))
				_t.silindir(_vurgu, 0.08, 0.08, 0.42, Vector3(-0.24, 0.94, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
			"kayak":
				for yan: float in [-0.12, 0.12]:
					_t.kutu(_vurgu, Vector3(1.05, 0.04, 0.09), Vector3(0.1, 0.02, yan))
					_t.kutu(_vurgu, Vector3(0.16, 0.04, 0.09), Vector3(0.67, 0.07, yan), Vector3(0.0, 0.0, 0.6))
				_t.cubuk(KARA, Vector3(0.2, 0.0, -0.34), Vector3(0.1, 0.72, -0.28), 0.03)
			"etek":
				var etek: Color = Color(str(_g["etek_renk"])) if _g.has("etek_renk") else _ikinci
				_t.silindir(etek, 0.31, 0.2, 0.27, Vector3(0.0, 0.36, 0.0))
			"ip":
				_t.halka(_vurgu, 0.2, 0.045, Vector3(0.02, 0.66, 0.02), Vector3(0.9, 0.0, PI * 0.5))
			"anten":
				_t.kutu(HAKI.darkened(0.3), Vector3(0.18, 0.34, 0.3), Vector3(-0.24, 0.68, 0.0))
				_t.cubuk(KARA, Vector3(-0.26, 0.8, -0.1), Vector3(-0.36, 1.7, -0.1), 0.025)
				_t.kure(_vurgu, 0.045, Vector3(-0.36, 1.7, -0.1))
			"yaprak":
				var yesiller: Array[Color] = [Color("#4F7A35"), Color("#6B9440"), Color("#3D6130")]
				var yerler: Array[Vector3] = [Vector3(-0.05, 1.14, 0.08), Vector3(-0.1, 1.1, -0.1),
						Vector3(0.0, 0.86, 0.24), Vector3(-0.02, 0.86, -0.24), Vector3(-0.18, 0.72, 0.1),
						Vector3(-0.16, 0.56, -0.12)]
				for i: int in yerler.size():
					_t.kure(yesiller[i % 3], 0.11, yerler[i], Vector3(1.2, 0.7, 1.0))
			"yuzgec":
				for yan: float in [-0.1, 0.1]:
					_t.kutu(_vurgu, Vector3(0.36, 0.05, 0.2), Vector3(0.14, 0.03, yan * 1.3))
				_t.silindir(_vurgu, 0.1, 0.1, 0.42, Vector3(-0.22, 0.68, 0.0))
			"kalkan":
				_t.it(Vector3(0.34, 0.6, -0.2), Vector3(0.0, 0.25, -PI * 0.5), Vector3(1.0, 1.0, 0.72))
				_t.silindir(_ikinci, 0.3, 0.3, 0.05, Vector3.ZERO, Vector3.ZERO, 14)
				_t.silindir(_vurgu, 0.11, 0.05, 0.08, Vector3(0.0, 0.05, 0.0))
				_t.cek()
			"kanat":
				# Sırttan yükselip başın üstüne kıvrılan iki kavisli çıta ve tüyleri.
				for yan: float in [-1.0, 1.0]:
					var onceki: Vector3 = Vector3(-0.2, 0.5, yan * 0.15)
					for i: int in 8:
						var aci: float = PI * 0.62 * float(i + 1) / 8.0
						var nokta: Vector3 = Vector3(-0.26 - sin(aci) * 0.26 + i * 0.03,
								0.56 + (1.0 - cos(aci)) * 0.95, yan * (0.15 + i * 0.012))
						_t.cubuk(ALTIN, onceki, nokta, 0.05)
						_t.kutu(_vurgu if i % 2 == 0 else Color.WHITE, Vector3(0.3, 0.12, 0.03),
								nokta + Vector3(-0.14, 0.03, 0.0), Vector3(0.0, 0.0, -0.25 - aci * 0.35))
						onceki = nokta
			"panco":
				_t.silindir(_ikinci, 0.34, 0.12, 0.42, Vector3(0.0, 0.7, 0.0), Vector3.ZERO, 8)
				_t.silindir(_vurgu, 0.36, 0.33, 0.06, Vector3(0.0, 0.5, 0.0), Vector3.ZERO, 8)
			"kartal":
				_t.cubuk(_giysi, Vector3(0.02, 0.8, -0.22), Vector3(0.3, 0.96, -0.44), 0.11)
				_kartal(Vector3(0.32, 1.0, -0.46))
			"tablet":
				_t.kutu(KARA, Vector3(0.05, 0.2, 0.3), Vector3(0.36, 0.7, 0.0), Vector3(0.0, 0.0, -0.5))
				_t.kutu(Color("#6FD3F2"), Vector3(0.03, 0.15, 0.25), Vector3(0.335, 0.715, 0.0),
						Vector3(0.0, 0.0, -0.5))


## Yumruğa konmuş, kanatları açık kartal.
func _kartal(yer: Vector3) -> void:
	var kahve: Color = Color("#6E4A2C")
	_t.it(yer, Vector3(0.0, -0.3, 0.0), Vector3.ONE * 1.35)
	_t.kure(kahve, 0.1, Vector3(0.0, 0.1, 0.0), Vector3(1.0, 1.5, 0.9))
	_t.kure(Color("#F1E7D2"), 0.065, Vector3(0.04, 0.28, 0.0))
	_t.silindir(ALTIN, 0.035, 0.0, 0.09, Vector3(0.12, 0.27, 0.0), Vector3(0.0, 0.0, -PI * 0.5), 4)
	for yan: float in [-1.0, 1.0]:
		_t.kutu(kahve, Vector3(0.18, 0.03, 0.22), Vector3(-0.02, 0.26, yan * 0.16), Vector3(yan * -0.7, 0.0, 0.0))
		_t.kutu(kahve.darkened(0.25), Vector3(0.14, 0.03, 0.2), Vector3(-0.03, 0.4, yan * 0.31),
				Vector3(yan * -0.9, 0.0, 0.0))
	_t.cek()


# --- Başlıklar ----------------------------------------------------------------------

func _basi_ciz() -> void:
	var b: Color = _ikinci
	var v: Color = _vurgu
	match str(_g.get("bas", "kask")):
		"kask":
			_t.kubbe(b, 0.19, Vector3(0.01, 0.98, 0.0), Vector3(1.05, 1.0, 1.0))
			_t.silindir(b.darkened(0.15), 0.215, 0.2, 0.035, Vector3(0.01, 0.99, 0.0))
		"bere":
			_t.silindir(b, 0.155, 0.155, 0.05, Vector3(0.0, 1.05, 0.0))
			_t.kure(b, 0.2, Vector3(-0.01, 1.1, -0.03), Vector3(1.0, 0.42, 1.05), Vector3(-0.28, 0.0, 0.0))
			_t.kutu(v, Vector3(0.03, 0.08, 0.07), Vector3(0.15, 1.1, 0.07))
		"kalpak":
			_t.silindir(b, 0.16, 0.19, 0.24, Vector3(0.0, 1.15, 0.0))
			_t.silindir(v, 0.17, 0.12, 0.05, Vector3(0.0, 1.29, 0.0))
		"ayi_postu":
			_t.kure(b, 0.2, Vector3(0.0, 1.2, 0.0), Vector3(0.95, 1.3, 0.98))
			_t.cubuk(v, Vector3(0.14, 0.88, -0.1), Vector3(0.14, 0.88, 0.1), 0.03)
			_t.kutu(v, Vector3(0.06, 0.18, 0.05), Vector3(0.0, 1.24, 0.2))
		"turban":
			_t.kure(b, 0.21, Vector3(-0.01, 1.08, 0.0), Vector3(1.0, 0.62, 1.0))
			_t.kure(b.lightened(0.12), 0.17, Vector3(-0.01, 1.16, 0.0), Vector3(1.0, 0.55, 1.0))
			_t.kutu(v, Vector3(0.05, 0.12, 0.06), Vector3(0.18, 1.12, 0.0))
			_t.kutu(b.darkened(0.1), Vector3(0.05, 0.3, 0.12), Vector3(-0.18, 0.9, 0.08))
		"kefiye":
			_t.kubbe(b, 0.175, Vector3(0.0, 0.99, 0.0))
			_t.kutu(b, Vector3(0.14, 0.32, 0.36), Vector3(-0.13, 0.9, 0.0))
			_t.halka(KARA, 0.155, 0.03, Vector3(0.0, 1.07, 0.0))
			_t.kutu(v, Vector3(0.1, 0.05, 0.38), Vector3(-0.13, 0.76, 0.0))
		"hasir":
			_t.silindir(b, 0.36, 0.0, 0.22, Vector3(0.0, 1.13, 0.0))
			_t.cubuk(v, Vector3(0.1, 1.03, 0.12), Vector3(0.08, 0.84, 0.0), 0.025)
		"genis":
			_t.silindir(b, 0.32, 0.3, 0.035, Vector3(0.0, 1.06, 0.0), Vector3.ZERO, 14)
			_t.silindir(b, 0.16, 0.13, 0.17, Vector3(0.0, 1.15, 0.0))
			_t.silindir(v, 0.165, 0.16, 0.045, Vector3(0.0, 1.09, 0.0))
		"kivrik":
			_t.silindir(b, 0.3, 0.28, 0.035, Vector3(0.0, 1.06, -0.02), Vector3.ZERO, 14)
			_t.kutu(b, Vector3(0.34, 0.2, 0.03), Vector3(0.0, 1.16, 0.2), Vector3(-0.2, 0.0, 0.0))
			_t.silindir(b, 0.16, 0.13, 0.17, Vector3(0.0, 1.15, 0.0))
			_t.silindir(v, 0.165, 0.16, 0.045, Vector3(0.0, 1.09, 0.0))
			_t.kutu(v, Vector3(0.1, 0.16, 0.05), Vector3(-0.02, 1.27, 0.22))
		"fes":
			_t.silindir(b, 0.15, 0.115, 0.2, Vector3(0.0, 1.15, 0.0))
			_t.cubuk(v, Vector3(0.0, 1.26, 0.0), Vector3(-0.14, 1.12, 0.08), 0.035)
		"kukuleta":
			_t.kure(b, 0.21, Vector3(-0.05, 1.0, 0.0), Vector3(1.0, 1.08, 1.05))
			_t.halka(v, 0.15, 0.05, Vector3(0.1, 0.98, 0.0), Vector3(0.0, 0.0, PI * 0.5))
			_t.kure(_ten, 0.12, Vector3(0.09, 0.98, 0.0))
		"tuylu":
			_t.kubbe(b, 0.18, Vector3(0.0, 1.0, 0.0))
			_t.silindir(b.darkened(0.1), 0.24, 0.22, 0.03, Vector3(0.0, 1.02, 0.0))
			for i: int in 5:
				_t.kure(v if i % 2 == 0 else v.lightened(0.2), 0.09,
						Vector3(0.06 - i * 0.07, 1.16 - i * 0.045, 0.17 + i * 0.015), Vector3(1.1, 1.0, 0.7))
		"kepi":
			_t.silindir(b, 0.15, 0.14, 0.17, Vector3(0.0, 1.13, 0.0))
			_t.kutu(KARA, Vector3(0.14, 0.025, 0.22), Vector3(0.18, 1.05, 0.0), Vector3(0.0, 0.0, -0.2))
			_t.silindir(v, 0.155, 0.155, 0.04, Vector3(0.0, 1.07, 0.0))
		"usanka":
			_t.silindir(b, 0.185, 0.18, 0.15, Vector3(0.0, 1.1, 0.0))
			for yan: float in [-1.0, 1.0]:
				_t.kutu(b, Vector3(0.13, 0.17, 0.05), Vector3(0.0, 0.96, yan * 0.155))
			_t.kutu(b.lightened(0.1), Vector3(0.05, 0.12, 0.24), Vector3(0.18, 1.11, 0.0))
			_t.kutu(v, Vector3(0.03, 0.06, 0.06), Vector3(0.215, 1.12, 0.0))
		"sapka":
			_t.silindir(b, 0.15, 0.15, 0.07, Vector3(0.0, 1.07, 0.0))
			_t.silindir(b, 0.17, 0.21, 0.06, Vector3(0.0, 1.13, 0.0))
			_t.silindir(v, 0.155, 0.155, 0.03, Vector3(0.0, 1.06, 0.0))
			_t.kutu(KARA, Vector3(0.13, 0.025, 0.22), Vector3(0.18, 1.04, 0.0), Vector3(0.0, 0.0, -0.25))
		"maske":
			_t.kure(b, 0.165, Vector3(0.0, 0.99, 0.0))
			_t.kutu(v, Vector3(0.06, 0.09, 0.25), Vector3(0.13, 1.01, 0.0))
		"dalgic":
			_t.kure(b, 0.165, Vector3(-0.01, 0.99, 0.0))
			_t.kutu(v, Vector3(0.07, 0.13, 0.24), Vector3(0.13, 1.01, 0.0))
			_t.cubuk(v.darkened(0.2), Vector3(0.1, 0.9, 0.15), Vector3(0.02, 1.26, 0.17), 0.035)
		"sombrero":
			_t.silindir(b, 0.42, 0.4, 0.035, Vector3(0.0, 1.06, 0.0), Vector3.ZERO, 16)
			_t.halka(v, 0.4, 0.035, Vector3(0.0, 1.09, 0.0))
			_t.silindir(b, 0.16, 0.08, 0.24, Vector3(0.0, 1.18, 0.0))
			_t.silindir(v, 0.165, 0.155, 0.04, Vector3(0.0, 1.09, 0.0))
		"basotho":
			_t.silindir(b, 0.33, 0.05, 0.28, Vector3(0.0, 1.16, 0.0))
			_t.silindir(v, 0.3, 0.26, 0.04, Vector3(0.0, 1.07, 0.0))
			_t.kure(v, 0.06, Vector3(0.0, 1.33, 0.0))
		"culo":
			_t.kubbe(b, 0.165, Vector3(0.0, 1.0, 0.0), Vector3(1.0, 1.25, 1.0))
			_t.silindir(v, 0.17, 0.165, 0.05, Vector3(0.0, 1.04, 0.0))
			for yan: float in [-1.0, 1.0]:
				_t.kutu(b, Vector3(0.1, 0.18, 0.04), Vector3(0.0, 0.93, yan * 0.15))
				_t.kure(v, 0.03, Vector3(0.0, 0.82, yan * 0.15))
			_t.kure(v, 0.055, Vector3(0.0, 1.25, 0.0))
		"papaha":
			_t.kure(b, 0.25, Vector3(0.0, 1.12, 0.0), Vector3(1.0, 0.72, 1.0))
			for i: int in 6:
				_t.kure(b.darkened(0.08), 0.1, Vector3(cos(TAU * i / 6.0) * 0.18, 1.06, sin(TAU * i / 6.0) * 0.18))
		"mantar":
			_t.silindir(b, 0.29, 0.2, 0.06, Vector3(0.0, 1.04, 0.0), Vector3.ZERO, 14)
			_t.kubbe(b, 0.2, Vector3(0.0, 1.05, 0.0), Vector3(1.05, 0.85, 1.0))
			_t.kutu(v, Vector3(0.03, 0.08, 0.08), Vector3(0.2, 1.12, 0.0))
		"pakol":
			_t.silindir(b, 0.19, 0.19, 0.07, Vector3(0.0, 1.06, 0.0))
			_t.silindir(b.lightened(0.1), 0.2, 0.17, 0.05, Vector3(0.0, 1.12, 0.0))
		"takke":
			_t.silindir(b, 0.155, 0.13, 0.12, Vector3(0.0, 1.09, 0.0), Vector3(0.0, PI * 0.25, 0.0), 6)
			_t.silindir(v, 0.16, 0.155, 0.03, Vector3(0.0, 1.05, 0.0), Vector3(0.0, PI * 0.25, 0.0), 6)
		"sorguc":
			_t.kubbe(b, 0.18, Vector3(0.0, 1.0, 0.0), Vector3(1.0, 1.05, 1.0))
			_t.silindir(b.darkened(0.15), 0.19, 0.185, 0.04, Vector3(0.0, 1.02, 0.0))
			for i: int in 5:
				var a: float = -0.7 + i * 0.35
				_t.cubuk(v if i % 2 == 0 else v.lightened(0.25), Vector3(0.0, 1.18, 0.0),
						Vector3(-sin(a) * 0.12 - 0.05, 1.18 + 0.27 * cos(a), sin(a) * 0.24), 0.06)
		"yele":
			for i: int in 11:
				var a: float = TAU * i / 11.0
				_t.kure(b if i % 2 == 0 else b.lightened(0.15), 0.085, Vector3(-0.1, 1.0 + sin(a) * 0.2, cos(a) * 0.2))
			_t.kubbe(b.darkened(0.15), 0.155, Vector3(-0.03, 1.02, 0.0))
		"migfer":
			_t.kubbe(b, 0.185, Vector3(0.0, 1.0, 0.0), Vector3(1.0, 1.1, 1.0))
			_t.kutu(b, Vector3(0.1, 0.2, 0.35), Vector3(-0.1, 0.94, 0.0))
			for i: int in 6:
				_t.kutu(v, Vector3(0.09, 0.13, 0.05), Vector3(0.16 - i * 0.075, 1.2 + sin(PI * i / 5.0) * 0.07, 0.0))
		"peceli":
			_t.kure(b, 0.18, Vector3(-0.01, 0.98, 0.0))
			_t.kure(b.lightened(0.08), 0.21, Vector3(-0.01, 1.08, 0.0), Vector3(1.0, 0.65, 1.0))
			_t.kutu(_ten, Vector3(0.05, 0.05, 0.2), Vector3(0.15, 1.0, 0.0))
			_t.kutu(v, Vector3(0.04, 0.07, 0.07), Vector3(0.18, 1.12, 0.0))
		"ikikose":
			_t.silindir(b, 0.15, 0.13, 0.1, Vector3(0.0, 1.08, 0.0))
			_t.kutu(b, Vector3(0.05, 0.2, 0.52), Vector3(0.07, 1.14, 0.0), Vector3(0.0, 0.0, 0.2))
			_t.kutu(b, Vector3(0.05, 0.22, 0.52), Vector3(-0.08, 1.15, 0.0), Vector3(0.0, 0.0, -0.2))
			_t.kutu(v, Vector3(0.03, 0.12, 0.07), Vector3(0.11, 1.2, 0.08))
		"limon":
			_t.silindir(b, 0.31, 0.29, 0.03, Vector3(0.0, 1.06, 0.0), Vector3.ZERO, 14)
			_t.silindir(b, 0.16, 0.03, 0.28, Vector3(0.0, 1.21, 0.0), Vector3.ZERO, 6)
			_t.silindir(v, 0.165, 0.155, 0.04, Vector3(0.0, 1.09, 0.0))
		"avci":
			_t.silindir(b, 0.23, 0.21, 0.03, Vector3(0.0, 1.06, 0.0), Vector3.ZERO, 14)
			_t.silindir(b, 0.16, 0.12, 0.16, Vector3(0.0, 1.14, 0.0))
			_t.silindir(v, 0.165, 0.16, 0.035, Vector3(0.0, 1.08, 0.0))
			_t.cubuk(Color("#F0EBDD"), Vector3(-0.06, 1.1, 0.15), Vector3(-0.18, 1.4, 0.18), 0.05)
		"sivri":
			_t.silindir(b, 0.17, 0.0, 0.42, Vector3(0.0, 1.24, 0.0))
			_t.silindir(v, 0.18, 0.175, 0.05, Vector3(0.0, 1.05, 0.0))
			_t.kutu(v, Vector3(0.04, 0.14, 0.05), Vector3(0.12, 1.18, 0.0), Vector3(0.0, 0.0, 0.38))
		"bant":
			_t.kubbe(Color("#2A2320"), 0.155, Vector3(-0.01, 1.0, 0.0), Vector3(1.0, 1.05, 1.02))
			_t.silindir(b, 0.16, 0.155, 0.06, Vector3(0.0, 1.05, 0.0))
			_t.kutu(v, Vector3(0.03, 0.09, 0.09), Vector3(0.15, 1.07, 0.0))
		"puskul":
			_t.silindir(b, 0.155, 0.15, 0.1, Vector3(0.0, 1.07, 0.0))
			_t.kure(b, 0.15, Vector3(-0.02, 1.13, 0.0), Vector3(1.0, 0.5, 1.0))
			_t.cubuk(v, Vector3(0.0, 1.17, 0.08), Vector3(-0.1, 1.0, 0.22), 0.04)
			_t.cubuk(v, Vector3(-0.1, 1.02, 0.22), Vector3(-0.1, 0.72, 0.2), 0.06)


# --- Binekliler ---------------------------------------------------------------------

func _atli() -> void:
	var renk: Color = Color(str(_g.get("binek_renk", "#7B4B2A")))
	var sirt: float = 1.0
	match str(_g.get("binek", "at")):
		"deve":
			_deve(renk)
			sirt = 1.32
		"katir":
			_at(renk, 0.92, true)
			sirt = 0.94
		"yak":
			_yak(renk)
			sirt = 1.02
		_:
			_at(renk, 1.0, false)
	_binici(Vector3(-0.06, sirt, 0.0))


## Eyerde oturan binici; bacakları iki yana sarkar.
func _binici(yer: Vector3, o: float = 1.12) -> void:
	var ekler: Array = _g.get("ek", [])
	var pantolon: Color = Color(str(_g["pantolon"])) if _g.has("pantolon") else _giysi.darkened(0.22)
	_t.it(yer + Vector3(0.0, -0.42 * o, 0.0), Vector3.ZERO, Vector3.ONE * o)
	for yan: float in [-1.0, 1.0]:
		_t.cubuk(pantolon, Vector3(0.0, 0.44, yan * 0.14), Vector3(0.2, 0.3, yan * 0.27), 0.14)
		_t.cubuk(KARA, Vector3(0.2, 0.32, yan * 0.27), Vector3(0.14, 0.04, yan * 0.29), 0.12)
	_govde(ekler)
	_basi_ciz()
	_silahi_ciz(str(_g.get("silah", "tufek")))
	_ekleri_ciz(ekler)
	_t.cek()


func _at(renk: Color, o: float, uzun_kulak: bool) -> void:
	var koyu: Color = renk.darkened(0.35)
	var yele: Color = Color(str(_g["yele"])) if _g.has("yele") else koyu
	_t.it(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * o)
	_t.kure(renk, 0.3, Vector3(0.0, 0.78, 0.0), Vector3(1.75, 0.86, 0.78))
	_bacaklar(renk, koyu, 0.4, 0.13, 0.62)
	_t.cubuk(renk, Vector3(0.36, 0.86, 0.0), Vector3(0.62, 1.28, 0.0), 0.22)
	_t.kutu(renk, Vector3(0.4, 0.2, 0.18), Vector3(0.76, 1.26, 0.0), Vector3(0.0, 0.0, -0.5))
	_t.kutu(koyu, Vector3(0.12, 0.16, 0.17), Vector3(0.92, 1.16, 0.0), Vector3(0.0, 0.0, -0.5))
	for yan: float in [-1.0, 1.0]:
		_t.cubuk(renk, Vector3(0.6, 1.34, yan * 0.06), Vector3(0.57, 1.6 if uzun_kulak else 1.48, yan * 0.09), 0.06)
	for i: int in 4:
		_t.kutu(yele, Vector3(0.12, 0.17, 0.07), Vector3(0.32 + i * 0.075, 1.04 + i * 0.115, 0.0),
				Vector3(0.0, 0.0, -0.5))
	_t.cubuk(yele, Vector3(-0.5, 0.9, 0.0), Vector3(-0.66, 0.42, 0.0), 0.11)
	_eyer(0.98, 0.5)
	if _g.has("zirh"):
		var zirh: Color = Color(str(_g["zirh"]))
		_t.kure(zirh, 0.315, Vector3(0.02, 0.76, 0.0), Vector3(1.72, 0.84, 0.82))
		_t.cubuk(zirh, Vector3(0.4, 0.9, 0.0), Vector3(0.6, 1.22, 0.0), 0.26)
	_t.cek()


## Eyer örtüsü ("eyer" rengi, yoksa ikinci renk; vurgu kenarlı); `sirt` sırtın yüksekliği.
func _eyer(sirt: float, genislik: float) -> void:
	var ortu: Color = Color(str(_g["eyer"])) if _g.has("eyer") else _ikinci
	_t.kutu(ortu, Vector3(0.46, 0.07, genislik), Vector3(-0.06, sirt, 0.0))
	for yan: float in [-1.0, 1.0]:
		_t.kutu(ortu, Vector3(0.44, 0.3, 0.04), Vector3(-0.06, sirt - 0.14, yan * genislik * 0.5))
		_t.kutu(_vurgu, Vector3(0.45, 0.06, 0.05), Vector3(-0.06, sirt - 0.28, yan * genislik * 0.5))


func _bacaklar(renk: Color, toynak: Color, x: float, z: float, boy: float) -> void:
	for on: float in [-1.0, 1.0]:
		for yan: float in [-1.0, 1.0]:
			_t.kutu(renk, Vector3(0.13, boy, 0.12), Vector3(on * x + yan * 0.04, boy * 0.5 + 0.05, yan * z))
			_t.kutu(toynak, Vector3(0.15, 0.1, 0.14), Vector3(on * x + yan * 0.04, 0.05, yan * z))


func _deve(renk: Color) -> void:
	var koyu: Color = renk.darkened(0.3)
	_t.kure(renk, 0.3, Vector3(0.0, 1.02, 0.0), Vector3(1.75, 0.86, 0.76))
	_t.kure(renk, 0.2, Vector3(-0.08, 1.24, 0.0), Vector3(1.3, 0.9, 0.9))
	_bacaklar(renk, koyu, 0.38, 0.13, 0.86)
	_t.cubuk(renk, Vector3(0.42, 1.0, 0.0), Vector3(0.72, 1.0, 0.0), 0.2)
	_t.cubuk(renk, Vector3(0.68, 0.94, 0.0), Vector3(0.82, 1.62, 0.0), 0.16)
	_t.kutu(renk, Vector3(0.34, 0.17, 0.17), Vector3(0.94, 1.64, 0.0), Vector3(0.0, 0.0, -0.15))
	_t.kutu(koyu, Vector3(0.08, 0.1, 0.16), Vector3(1.1, 1.59, 0.0))
	_t.cubuk(koyu, Vector3(-0.5, 1.12, 0.0), Vector3(-0.6, 0.72, 0.0), 0.06)
	_eyer(1.3, 0.48)
	for yan: float in [-1.0, 1.0]:
		_t.kutu(_vurgu, Vector3(0.26, 0.26, 0.1), Vector3(-0.32, 1.02, yan * 0.27))
		_t.kure(_vurgu, 0.04, Vector3(0.9, 1.48, yan * 0.08))


func _yak(renk: Color) -> void:
	_t.kure(renk, 0.34, Vector3(0.0, 0.76, 0.0), Vector3(1.7, 0.95, 0.85))
	_t.kutu(renk.darkened(0.15), Vector3(0.95, 0.4, 0.62), Vector3(0.0, 0.46, 0.0))
	_bacaklar(renk.darkened(0.2), KARA, 0.36, 0.16, 0.36)
	_t.kutu(renk, Vector3(0.34, 0.32, 0.3), Vector3(0.68, 0.8, 0.0), Vector3(0.0, 0.0, -0.3))
	_t.kutu(renk.lightened(0.25), Vector3(0.12, 0.16, 0.22), Vector3(0.86, 0.7, 0.0), Vector3(0.0, 0.0, -0.3))
	for yan: float in [-1.0, 1.0]:
		_t.cubuk(Color("#E6DCC8"), Vector3(0.66, 0.94, yan * 0.12), Vector3(0.7, 1.06, yan * 0.36), 0.06)
		_t.cubuk(Color("#E6DCC8"), Vector3(0.7, 1.05, yan * 0.35), Vector3(0.74, 1.3, yan * 0.36), 0.045)
	_t.kure(renk.lightened(0.15), 0.14, Vector3(-0.62, 0.66, 0.0), Vector3(0.7, 1.7, 0.7))
	_eyer(1.02, 0.6)


## Savaş fili: sırtında köşklü binici.
func _fil() -> void:
	var renk: Color = Color(str(_g.get("binek_renk", "#8A8F96")))
	var koyu: Color = renk.darkened(0.2)
	_t.kure(renk, 0.44, Vector3(-0.1, 0.96, 0.0), Vector3(1.45, 0.98, 1.0))
	for on: float in [-0.5, 0.3]:
		for yan: float in [-1.0, 1.0]:
			_t.silindir(koyu, 0.17, 0.16, 0.66, Vector3(on, 0.33, yan * 0.25))
	_t.kure(renk, 0.3, Vector3(0.6, 1.16, 0.0), Vector3(1.0, 1.1, 0.95))
	for yan: float in [-1.0, 1.0]:
		_t.kure(koyu, 0.27, Vector3(0.44, 1.14, yan * 0.36), Vector3(0.75, 1.1, 0.18), Vector3(0.0, yan * 0.35, 0.0))
		_t.cubuk(Color("#F1EAD8"), Vector3(0.78, 0.96, yan * 0.15), Vector3(1.04, 0.92, yan * 0.19), 0.07)
	_t.cubuk(renk, Vector3(0.84, 1.1, 0.0), Vector3(0.96, 0.62, 0.0), 0.17)
	_t.cubuk(renk, Vector3(0.96, 0.64, 0.0), Vector3(0.9, 0.24, 0.0), 0.13)
	_t.kutu(_vurgu, Vector3(0.12, 0.3, 0.26), Vector3(0.86, 1.34, 0.0), Vector3(0.0, 0.0, -0.35))
	_t.kutu(_ikinci, Vector3(0.8, 0.08, 0.92), Vector3(-0.16, 1.38, 0.0))
	for yan: float in [-1.0, 1.0]:
		_t.kutu(_ikinci, Vector3(0.78, 0.5, 0.05), Vector3(-0.16, 1.14, yan * 0.47))
		_t.kutu(_vurgu, Vector3(0.8, 0.08, 0.06), Vector3(-0.16, 0.9, yan * 0.47))
	_t.kutu(_vurgu.darkened(0.1), Vector3(0.6, 0.26, 0.6), Vector3(-0.2, 1.54, 0.0))
	_binici(Vector3(-0.2, 1.62, 0.0), 0.95)


## Köpek ya da ren geyiği çeken kızak.
func _kizak() -> void:
	var geyik: bool = str(_g.get("binek", "kopek")) == "geyik"
	for yan: float in [-0.22, 0.22]:
		_t.kutu(AHSAP, Vector3(1.0, 0.06, 0.07), Vector3(-0.56, 0.05, yan))
		_t.cubuk(AHSAP, Vector3(-0.08, 0.06, yan), Vector3(0.06, 0.22, yan), 0.06)
	_t.kutu(AHSAP.lightened(0.15), Vector3(0.9, 0.06, 0.52), Vector3(-0.56, 0.2, 0.0))
	_t.kutu(_ikinci, Vector3(0.4, 0.26, 0.42), Vector3(-0.34, 0.36, 0.0))
	_asker(Vector3(-0.8, 0.2, 0.0), 0.0, str(_g.get("silah", "yok")), _g.get("ek", []), 1.05)
	var cekenler: Array[Vector3] = [Vector3(0.42, 0.0, 0.24), Vector3(0.62, 0.0, -0.24)]
	if geyik:
		cekenler = [Vector3(0.5, 0.0, 0.0)]
	for yer: Vector3 in cekenler:
		if geyik:
			_geyik(yer)
		else:
			_kopek(yer, Color(str(_g.get("binek_renk", "#6C7580"))), 1.0)
		_t.cubuk(KARA, Vector3(-0.1, 0.24, yer.z * 0.6), yer + Vector3(-0.1, 0.34, 0.0), 0.025)


func _kopek(yer: Vector3, renk: Color, o: float) -> void:
	_t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	_t.kure(renk, 0.15, Vector3(0.0, 0.36, 0.0), Vector3(1.7, 0.9, 0.8))
	_t.kutu(Color("#F1EEE6"), Vector3(0.3, 0.1, 0.17), Vector3(0.0, 0.27, 0.0))
	for on: float in [-0.17, 0.17]:
		for yan: float in [-0.07, 0.07]:
			_t.kutu(renk.lightened(0.3), Vector3(0.07, 0.28, 0.06), Vector3(on, 0.14, yan))
	_t.kutu(renk, Vector3(0.18, 0.18, 0.17), Vector3(0.28, 0.52, 0.0))
	_t.kutu(Color("#F1EEE6"), Vector3(0.13, 0.09, 0.1), Vector3(0.41, 0.48, 0.0))
	for yan: float in [-0.06, 0.06]:
		_t.silindir(renk, 0.04, 0.0, 0.1, Vector3(0.25, 0.66, yan), Vector3.ZERO, 4)
	_t.cubuk(renk, Vector3(-0.24, 0.42, 0.0), Vector3(-0.32, 0.66, 0.0), 0.08)
	_t.cek()


func _geyik(yer: Vector3) -> void:
	var renk: Color = Color(str(_g.get("binek_renk", "#8A6A4C")))
	_t.it(yer, Vector3.ZERO, Vector3.ONE * 0.9)
	_t.kure(renk, 0.23, Vector3(0.0, 0.64, 0.0), Vector3(1.7, 0.85, 0.8))
	_bacaklar(renk.darkened(0.15), KARA, 0.28, 0.1, 0.5)
	_t.cubuk(Color("#E9E2D4"), Vector3(0.28, 0.7, 0.0), Vector3(0.46, 0.98, 0.0), 0.17)
	_t.kutu(renk, Vector3(0.28, 0.15, 0.14), Vector3(0.58, 1.0, 0.0), Vector3(0.0, 0.0, -0.25))
	for yan: float in [-1.0, 1.0]:
		_t.cubuk(AHSAP, Vector3(0.46, 1.06, yan * 0.05), Vector3(0.36, 1.4, yan * 0.24), 0.04)
		_t.cubuk(AHSAP, Vector3(0.4, 1.26, yan * 0.17), Vector3(0.56, 1.42, yan * 0.2), 0.035)
		_t.cubuk(AHSAP, Vector3(0.36, 1.39, yan * 0.23), Vector3(0.46, 1.6, yan * 0.26), 0.035)
	_t.cek()


func _tekerlek(yer: Vector3, yaricap: float, kalinlik: float, jant: Color) -> void:
	_t.silindir(KARA, yaricap, yaricap, kalinlik, yer, Vector3(PI * 0.5, 0.0, 0.0), 14)
	_t.silindir(jant, yaricap * 0.5, yaricap * 0.5, kalinlik + 0.04, yer, Vector3(PI * 0.5, 0.0, 0.0), 8)


func _bisiklet() -> void:
	for sira: int in 2:
		var kayma: Vector3 = Vector3(0.2 - sira * 0.36, 0.0, 0.4 - sira * 0.78)
		for x: float in [-0.42, 0.42]:
			_t.halka(KARA, 0.27, 0.035, kayma + Vector3(x, 0.3, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
			_t.kutu(CELIK, Vector3(0.5, 0.015, 0.015), kayma + Vector3(x, 0.3, 0.0), Vector3(0.0, 0.0, 0.7))
			_t.kutu(CELIK, Vector3(0.5, 0.015, 0.015), kayma + Vector3(x, 0.3, 0.0), Vector3(0.0, 0.0, -0.7))
		for c: Array in [[Vector3(-0.42, 0.3, 0.0), Vector3(-0.12, 0.66, 0.0)],
				[Vector3(-0.12, 0.66, 0.0), Vector3(0.3, 0.66, 0.0)], [Vector3(-0.12, 0.66, 0.0),
				Vector3(0.0, 0.26, 0.0)], [Vector3(0.0, 0.26, 0.0), Vector3(0.3, 0.66, 0.0)],
				[Vector3(0.42, 0.3, 0.0), Vector3(0.28, 0.86, 0.0)], [Vector3(0.26, 0.86, -0.2),
				Vector3(0.26, 0.86, 0.2)]]:
			_t.cubuk(_vurgu, kayma + (c[0] as Vector3), kayma + (c[1] as Vector3), 0.045)
		_binici(kayma + Vector3(-0.14, 0.76, 0.0), 1.02)


func _motosiklet() -> void:
	for x: float in [-0.52, 0.56]:
		_tekerlek(Vector3(x, 0.27, 0.0), 0.27, 0.14, CELIK)
	_t.kutu(KARA, Vector3(0.62, 0.22, 0.22), Vector3(0.0, 0.34, 0.0))
	_t.kutu(_ikinci, Vector3(0.44, 0.2, 0.24), Vector3(0.14, 0.58, 0.0))
	_t.kutu(KARA, Vector3(0.52, 0.09, 0.22), Vector3(-0.3, 0.6, 0.0))
	_t.cubuk(CELIK, Vector3(0.56, 0.28, 0.0), Vector3(0.34, 0.84, 0.0), 0.08)
	_t.cubuk(KARA, Vector3(0.32, 0.84, -0.26), Vector3(0.32, 0.84, 0.26), 0.05)
	_t.kure(_vurgu, 0.09, Vector3(0.48, 0.74, 0.0))
	_t.kutu(_ikinci.darkened(0.15), Vector3(0.26, 0.24, 0.12), Vector3(-0.5, 0.52, 0.2))
	_t.silindir(CELIK, 0.05, 0.05, 0.6, Vector3(-0.3, 0.24, 0.18), Vector3(0.0, 0.0, PI * 0.5))
	_binici(Vector3(-0.22, 0.7, 0.0), 1.2)


## Nehir ya da kıyı botu: içinde iki asker, pruvada silah.
func _bot() -> void:
	var tekne: Color = Color(str(_g.get("binek_renk", "#5C6B57")))
	_t.kutu(tekne, Vector3(1.5, 0.26, 0.72), Vector3(-0.16, 0.17, 0.0))
	_t.kutu(tekne, Vector3(0.52, 0.26, 0.52), Vector3(0.6, 0.17, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	_t.kutu(_ikinci, Vector3(1.52, 0.07, 0.78), Vector3(-0.16, 0.31, 0.0))
	_t.kutu(_ikinci, Vector3(0.55, 0.07, 0.55), Vector3(0.6, 0.31, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	_t.kutu(tekne.darkened(0.35), Vector3(1.3, 0.05, 0.56), Vector3(-0.16, 0.34, 0.0))
	if bool(_g.get("burun", false)):
		# Kıvrık yaldızlı burun (saltanat kayığı).
		_t.cubuk(_vurgu, Vector3(0.86, 0.26, 0.0), Vector3(1.12, 0.66, 0.0), 0.13)
		_t.cubuk(_vurgu, Vector3(1.12, 0.62, 0.0), Vector3(1.06, 0.98, 0.0), 0.09)
		_t.cubuk(_vurgu, Vector3(-0.9, 0.26, 0.0), Vector3(-1.1, 0.72, 0.0), 0.11)
	else:
		_t.cubuk(KARA, Vector3(0.5, 0.34, 0.0), Vector3(0.5, 0.62, 0.0), 0.06)
		_t.cubuk(KARA, Vector3(0.36, 0.64, 0.0), Vector3(1.0, 0.72, 0.0), 0.06)
	_asker(Vector3(-0.5, 0.26, 0.0), 0.0, str(_g.get("silah", "tufek")), _g.get("ek", []), 1.12)
	_asker(Vector3(0.1, 0.12, 0.0), 0.0, "yok", _g.get("ek", []), 1.08)
	for dalga: Vector3 in [Vector3(-1.02, 0.02, 0.32), Vector3(0.62, 0.02, 0.56), Vector3(-0.2, 0.02, 0.62)]:
		_t.kutu(Color("#DDF0F7"), Vector3(0.3, 0.03, 0.05), dalga)


## Kumandalı asker ve havada dört pervaneli dron.
func _dron() -> void:
	_asker(Vector3(-0.42, 0.0, 0.28), 0.0, "yok", (_g.get("ek", []) as Array) + ["tablet"])
	_t.kutu(HAKI.darkened(0.2), Vector3(0.42, 0.3, 0.36), Vector3(-0.3, 0.15, -0.5))
	_t.it(Vector3(0.42, 1.62, -0.1), Vector3(0.0, 0.35, -0.12), Vector3.ONE * 1.15)
	_t.kutu(KARA, Vector3(0.42, 0.13, 0.22), Vector3.ZERO)
	_t.kure(_vurgu, 0.07, Vector3(0.2, -0.05, 0.0))
	_t.silindir(METAL, 0.05, 0.05, 0.3, Vector3(0.0, -0.13, 0.0), Vector3(0.0, 0.0, PI * 0.5))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			_t.cubuk(METAL, Vector3(0.0, 0.03, 0.0), Vector3(x * 0.38, 0.09, z * 0.38), 0.05)
			_t.silindir(KARA, 0.04, 0.04, 0.1, Vector3(x * 0.38, 0.12, z * 0.38))
			_t.silindir(_vurgu, 0.24, 0.24, 0.02, Vector3(x * 0.38, 0.18, z * 0.38), Vector3.ZERO, 12)
	_t.cek()


# --- Araçlar ve toplar --------------------------------------------------------------

func _paletler(x: float, z: float) -> void:
	for yan: float in [-z, z]:
		_t.kutu(KARA, Vector3(x * 2.0, 0.34, 0.28), Vector3(0.0, 0.22, yan))
		for uc: float in [-x, x]:
			_t.silindir(KARA, 0.17, 0.17, 0.28, Vector3(uc, 0.22, yan), Vector3(PI * 0.5, 0.0, 0.0))
		for i: int in 5:
			_t.silindir(METAL, 0.11, 0.11, 0.3, Vector3(-x * 0.8 + i * x * 0.4, 0.18, yan),
					Vector3(PI * 0.5, 0.0, 0.0), 8)


## Renk lekeleri (kamuflaj) gövdenin üstünde ince levhalardır.
func _tank() -> void:
	_paletler(0.86, 0.46)
	_t.kutu(_giysi, Vector3(1.75, 0.3, 0.95), Vector3(0.0, 0.48, 0.0))
	_t.kutu(_giysi, Vector3(0.46, 0.26, 0.95), Vector3(0.78, 0.42, 0.0), Vector3(0.0, 0.0, -0.45))
	for yan: float in [-1.0, 1.0]:
		_t.kutu(_giysi.darkened(0.12), Vector3(1.5, 0.2, 0.05), Vector3(-0.05, 0.42, yan * 0.61))
	for leke: Array in [[Vector3(-0.6, 0.632, 0.3), Vector3(0.4, 0.012, 0.3)],
			[Vector3(0.44, 0.632, -0.28), Vector3(0.42, 0.012, 0.3)],
			[Vector3(-0.62, 0.632, -0.32), Vector3(0.3, 0.012, 0.2)]]:
		_t.kutu(_ikinci, leke[1], leke[0], Vector3(0.0, 0.35, 0.0))
	_t.it(Vector3(-0.12, 0.62, 0.0))
	match str(_g.get("kule", "kama")):
		"yuvarlak":
			_t.kubbe(_giysi, 0.5, Vector3.ZERO, Vector3(1.05, 0.72, 0.9))
			_t.kutu(_ikinci, Vector3(0.3, 0.02, 0.26), Vector3(-0.14, 0.34, -0.12))
			_t.silindir(_ikinci, 0.13, 0.13, 0.08, Vector3(-0.12, 0.38, 0.14))
		"kutu":
			_t.kutu(_giysi, Vector3(0.95, 0.32, 0.76), Vector3(-0.05, 0.16, 0.0))
			_t.kutu(_ikinci, Vector3(0.3, 0.02, 0.5), Vector3(-0.3, 0.325, 0.0))
			_t.silindir(_giysi.darkened(0.15), 0.14, 0.14, 0.09, Vector3(0.08, 0.36, 0.16))
		_:
			_t.kutu(_giysi, Vector3(0.72, 0.3, 0.8), Vector3(-0.18, 0.15, 0.0))
			_t.silindir(_giysi, 0.42, 0.34, 0.3, Vector3(0.2, 0.15, 0.0), Vector3(0.0, PI * 0.25, 0.0), 4)
			_t.kutu(_ikinci, Vector3(0.26, 0.02, 0.6), Vector3(-0.36, 0.305, 0.0))
			_t.silindir(_giysi.darkened(0.15), 0.13, 0.13, 0.09, Vector3(-0.06, 0.34, 0.16))
	_t.silindir(_giysi.darkened(0.25), 0.07, 0.055, 1.15, Vector3(0.92, 0.16, 0.0), Vector3(0.0, 0.0, -PI * 0.5))
	_t.silindir(KARA, 0.085, 0.085, 0.16, Vector3(1.44, 0.16, 0.0), Vector3(0.0, 0.0, -PI * 0.5))
	if bool(_g.get("cizgi", false)):
		for i: int in 3:
			_t.kutu(_ikinci, Vector3(0.07, 0.31, 0.84), Vector3(-0.42 + i * 0.2, 0.158, 0.0))
	_t.cubuk(KARA, Vector3(-0.42, 0.3, -0.26), Vector3(-0.5, 0.95, -0.26), 0.025)
	_t.kutu(_ulke, Vector3(0.3, 0.17, 0.02), Vector3(-0.64, 0.86, -0.26))
	_t.kutu(_vurgu, Vector3(0.16, 0.16, 0.02), Vector3(-0.2, 0.16, 0.405))
	_t.cek()


## Sekiz tekerlekli zırhlı araç.
func _tekerlekli() -> void:
	for yan: float in [-0.44, 0.44]:
		for i: int in 4:
			_tekerlek(Vector3(-0.72 + i * 0.48, 0.21, yan), 0.21, 0.2, METAL)
	_t.kutu(_giysi, Vector3(1.8, 0.34, 0.8), Vector3(-0.02, 0.48, 0.0))
	_t.kutu(_giysi, Vector3(0.5, 0.26, 0.8), Vector3(0.86, 0.46, 0.0), Vector3(0.0, 0.0, -0.5))
	_t.kutu(_giysi.lightened(0.06), Vector3(1.5, 0.12, 0.62), Vector3(-0.12, 0.7, 0.0))
	for leke: Array in [[Vector3(-0.5, 0.765, 0.14), Vector3(0.4, 0.012, 0.24)],
			[Vector3(0.36, 0.765, -0.16), Vector3(0.3, 0.012, 0.22)]]:
		_t.kutu(_ikinci, leke[1], leke[0], Vector3(0.0, 0.4, 0.0))
	_t.kutu(_ikinci, Vector3(0.44, 0.2, 0.02), Vector3(-0.3, 0.5, 0.405))
	_t.it(Vector3(-0.08, 0.76, 0.0))
	_t.silindir(_giysi.darkened(0.08), 0.36, 0.28, 0.24, Vector3(0.0, 0.12, 0.0), Vector3.ZERO, 8)
	_t.silindir(_giysi.darkened(0.3), 0.055, 0.045, 0.95, Vector3(0.66, 0.14, 0.0), Vector3(0.0, 0.0, -PI * 0.5))
	_t.kutu(_vurgu, Vector3(0.14, 0.14, 0.02), Vector3(0.0, 0.12, 0.33))
	_t.cubuk(KARA, Vector3(-0.2, 0.2, -0.14), Vector3(-0.28, 0.85, -0.14), 0.025)
	_t.kutu(_ulke, Vector3(0.3, 0.17, 0.02), Vector3(-0.42, 0.76, -0.14))
	_t.cek()


## Kasasında silah olan çöl kamyoneti.
func _kamyonet() -> void:
	for x: float in [-0.6, 0.6]:
		for yan: float in [-0.4, 0.4]:
			_tekerlek(Vector3(x, 0.23, yan), 0.23, 0.18, CELIK)
	_t.kutu(_giysi, Vector3(1.8, 0.24, 0.74), Vector3(0.0, 0.42, 0.0))
	_t.kutu(_giysi, Vector3(0.52, 0.2, 0.74), Vector3(0.62, 0.58, 0.0))
	_t.kutu(_giysi.darkened(0.1), Vector3(0.5, 0.36, 0.68), Vector3(0.14, 0.72, 0.0))
	_t.kutu(Color("#2F3A45"), Vector3(0.05, 0.24, 0.58), Vector3(0.4, 0.74, 0.0), Vector3(0.0, 0.0, 0.25))
	_t.kutu(_giysi, Vector3(0.06, 0.2, 0.74), Vector3(-0.87, 0.62, 0.0))
	for yan: float in [-1.0, 1.0]:
		_t.kutu(_giysi, Vector3(0.78, 0.2, 0.06), Vector3(-0.5, 0.62, yan * 0.34))
		_t.kutu(_ikinci, Vector3(0.6, 0.1, 0.02), Vector3(-0.5, 0.62, yan * 0.38))
	_t.cubuk(METAL, Vector3(-0.4, 0.55, 0.0), Vector3(-0.4, 1.0, 0.0), 0.09)
	_t.it(Vector3(-0.4, 1.04, 0.0), Vector3(0.0, 0.0, 0.12))
	_t.kutu(KARA, Vector3(0.42, 0.14, 0.12), Vector3.ZERO)
	_t.kutu(KARA, Vector3(0.7, 0.05, 0.05), Vector3(0.5, 0.02, 0.0))
	_t.kutu(METAL, Vector3(0.05, 0.36, 0.46), Vector3(0.16, 0.02, 0.0))
	_t.cek()
	_asker(Vector3(-0.72, 0.5, 0.0), 0.0, "yok", _g.get("ek", []), 0.95)
	_t.cubuk(KARA, Vector3(-0.84, 0.7, -0.3), Vector3(-0.9, 1.6, -0.3), 0.025)
	_t.kutu(_ulke, Vector3(0.34, 0.2, 0.02), Vector3(-1.06, 1.48, -0.3))


## Rayda zırhlı lokomotif ve top vagonu.
func _tren() -> void:
	for yan: float in [-0.24, 0.24]:
		_t.kutu(METAL, Vector3(2.3, 0.05, 0.06), Vector3(0.0, 0.06, yan))
	for i: int in 8:
		_t.kutu(AHSAP, Vector3(0.12, 0.05, 0.72), Vector3(-1.02 + i * 0.29, 0.025, 0.0))
	for x: float in [-0.86, -0.5, 0.2, 0.52, 0.86]:
		for yan: float in [-0.25, 0.25]:
			_tekerlek(Vector3(x, 0.2, yan), 0.13, 0.08, METAL)
	# Lokomotif.
	_t.kutu(_giysi, Vector3(1.05, 0.22, 0.6), Vector3(0.52, 0.36, 0.0))
	_t.silindir(_giysi, 0.24, 0.24, 0.72, Vector3(0.66, 0.64, 0.0), Vector3(0.0, 0.0, PI * 0.5))
	_t.kutu(_giysi, Vector3(0.36, 0.62, 0.62), Vector3(0.14, 0.76, 0.0))
	_t.kutu(_ikinci, Vector3(0.44, 0.06, 0.7), Vector3(0.14, 1.09, 0.0))
	_t.silindir(KARA, 0.07, 0.1, 0.3, Vector3(0.88, 0.98, 0.0))
	_t.silindir(_vurgu, 0.12, 0.12, 0.05, Vector3(1.04, 0.66, 0.0), Vector3(0.0, 0.0, PI * 0.5))
	for duman: Vector3 in [Vector3(0.84, 1.26, 0.0), Vector3(0.72, 1.44, 0.02), Vector3(0.54, 1.6, 0.0)]:
		_t.kure(Color("#D9DDE0"), 0.1 + duman.y * 0.04, duman)
	# Top vagonu.
	_t.kutu(_giysi.darkened(0.08), Vector3(0.94, 0.4, 0.62), Vector3(-0.66, 0.46, 0.0))
	for i: int in 3:
		_t.kutu(KARA, Vector3(0.12, 0.07, 0.02), Vector3(-0.94 + i * 0.28, 0.52, 0.315))
	_t.kutu(_ikinci, Vector3(0.95, 0.07, 0.03), Vector3(-0.66, 0.36, 0.315))
	_t.silindir(_giysi, 0.28, 0.22, 0.24, Vector3(-0.72, 0.78, 0.0), Vector3.ZERO, 8)
	_t.silindir(KARA, 0.05, 0.04, 0.7, Vector3(-0.26, 0.88, 0.0), Vector3(0.0, 0.0, -PI * 0.5 + 0.2))


## Çekili obüs ve mürettebatı.
func _top() -> void:
	for yan: float in [-0.38, 0.38]:
		_tekerlek(Vector3(0.1, 0.32, yan), 0.32, 0.12, _ikinci)
		_t.cubuk(_giysi, Vector3(0.0, 0.34, yan * 0.4), Vector3(-0.98, 0.06, yan * 1.25), 0.1)
	_t.kutu(_giysi, Vector3(0.08, 0.62, 0.82), Vector3(0.34, 0.62, 0.0), Vector3(0.0, 0.0, 0.18))
	_t.kutu(_ikinci, Vector3(0.085, 0.16, 0.83), Vector3(0.335, 0.64, 0.0), Vector3(0.0, 0.0, 0.18))
	_t.it(Vector3(0.12, 0.62, 0.0), Vector3(0.0, 0.0, 0.42))
	_t.kutu(_giysi.darkened(0.12), Vector3(0.6, 0.22, 0.26), Vector3(-0.1, 0.0, 0.0))
	_t.silindir(_giysi.darkened(0.3), 0.09, 0.065, 1.3, Vector3(0.76, 0.04, 0.0), Vector3(0.0, 0.0, -PI * 0.5))
	_t.silindir(KARA, 0.095, 0.095, 0.16, Vector3(1.4, 0.04, 0.0), Vector3(0.0, 0.0, -PI * 0.5))
	_t.cek()
	if str(_g.get("binek", "")) == "katir":
		_t.it(Vector3(-0.58, 0.0, 0.62), Vector3(0.0, 0.25, 0.0), Vector3.ONE * 0.72)
		_at(Color(str(_g.get("binek_renk", "#6A5140"))), 1.0, true)
		_t.cek()
	else:
		_asker(Vector3(-0.62, 0.0, 0.6), 0.0, "yok", _g.get("ek", []), 1.05)
	_asker(Vector3(-0.52, 0.0, -0.56), 0.0, "yok", _g.get("ek", []), 1.05)


## Paletli, geniş kuleli kundağı motorlu obüs.
func _kundakli() -> void:
	_paletler(0.84, 0.46)
	_t.kutu(_giysi, Vector3(1.8, 0.3, 0.94), Vector3(0.0, 0.48, 0.0))
	_t.kutu(_giysi, Vector3(1.02, 0.46, 0.86), Vector3(-0.3, 0.84, 0.0))
	_t.kutu(_ikinci, Vector3(0.4, 0.02, 0.4), Vector3(-0.44, 1.075, 0.1), Vector3(0.0, 0.3, 0.0))
	_t.kutu(_ikinci, Vector3(0.6, 0.18, 0.02), Vector3(-0.3, 0.84, 0.435))
	_t.silindir(_giysi.darkened(0.28), 0.08, 0.06, 1.5, Vector3(0.84, 1.16, 0.0), Vector3(0.0, 0.0, -PI * 0.5 + 0.38))
	_t.kutu(KARA, Vector3(0.18, 0.15, 0.17), Vector3(1.52, 1.43, 0.0), Vector3(0.0, 0.0, 0.38))
	_t.cubuk(KARA, Vector3(-0.7, 1.06, -0.3), Vector3(-0.78, 1.6, -0.3), 0.025)
	_t.kutu(_ulke, Vector3(0.3, 0.17, 0.02), Vector3(-0.92, 1.5, -0.3))


## Kamyon üstünde yukarı bakan roket kovanları.
func _roketatar() -> void:
	for x: float in [-0.66, -0.3, 0.64]:
		for yan: float in [-0.36, 0.36]:
			_tekerlek(Vector3(x, 0.2, yan), 0.2, 0.18, METAL)
	_t.kutu(_giysi.darkened(0.15), Vector3(1.9, 0.14, 0.66), Vector3(0.0, 0.36, 0.0))
	_t.kutu(_giysi, Vector3(0.52, 0.5, 0.7), Vector3(0.7, 0.66, 0.0))
	_t.kutu(Color("#2F3A45"), Vector3(0.04, 0.2, 0.56), Vector3(0.965, 0.76, 0.0))
	_t.kutu(_vurgu, Vector3(0.03, 0.12, 0.2), Vector3(0.965, 0.52, 0.0))
	_t.it(Vector3(-0.42, 0.5, 0.0), Vector3(0.0, 0.0, 0.6))
	_t.kutu(_giysi, Vector3(1.2, 0.44, 0.66), Vector3(0.2, 0.26, 0.0))
	_t.kutu(_ikinci, Vector3(0.2, 0.46, 0.68), Vector3(0.05, 0.26, 0.0))
	for satir: int in 2:
		for sutun: int in 4:
			_t.silindir(KARA, 0.065, 0.065, 0.06, Vector3(0.81, 0.16 + satir * 0.2, -0.24 + sutun * 0.16),
					Vector3(0.0, 0.0, PI * 0.5), 8)
			_t.silindir(_vurgu, 0.04, 0.0, 0.1, Vector3(0.87, 0.16 + satir * 0.2, -0.24 + sutun * 0.16),
					Vector3(0.0, 0.0, -PI * 0.5), 6)
	_t.cek()


## Havan ve iki kişilik mürettebatı.
func _havan() -> void:
	_t.silindir(METAL, 0.2, 0.2, 0.05, Vector3(0.12, 0.03, 0.0))
	_t.cubuk(_vurgu.darkened(0.4), Vector3(0.12, 0.06, 0.0), Vector3(0.56, 0.98, 0.0), 0.15)
	_t.cubuk(METAL, Vector3(0.44, 0.7, 0.0), Vector3(0.74, 0.02, 0.2), 0.05)
	_t.cubuk(METAL, Vector3(0.44, 0.7, 0.0), Vector3(0.74, 0.02, -0.2), 0.05)
	_asker(Vector3(-0.34, 0.0, 0.4), -0.2, "yok", _g.get("ek", []), 1.25)
	_asker(Vector3(-0.3, 0.0, -0.46), 0.2, "yok", _g.get("ek", []), 1.25)
	for i: int in 3:
		_t.it(Vector3(0.24 + i * 0.16, 0.02, 0.6 - i * 0.05))
		_t.silindir(_vurgu, 0.05, 0.05, 0.2, Vector3(0.0, 0.12, 0.0), Vector3.ZERO, 8)
		_t.silindir(_vurgu, 0.05, 0.0, 0.08, Vector3(0.0, 0.26, 0.0), Vector3.ZERO, 8)
		_t.cek()


## Eski usul kale topu ve topçusu.
func _kale_topu() -> void:
	_t.kutu(Color("#A79F90"), Vector3(0.3, 0.34, 1.5), Vector3(0.66, 0.17, 0.0))
	for z: float in [-0.6, 0.0, 0.6]:
		_t.kutu(Color("#B8B0A1"), Vector3(0.3, 0.2, 0.3), Vector3(0.66, 0.42, z))
	for yan: float in [-0.24, 0.24]:
		_tekerlek(Vector3(0.24, 0.2, yan), 0.2, 0.09, AHSAP)
		_tekerlek(Vector3(-0.28, 0.16, yan), 0.16, 0.09, AHSAP)
		_t.kutu(AHSAP, Vector3(0.9, 0.18, 0.08), Vector3(-0.02, 0.34, yan * 0.7), Vector3(0.0, 0.0, 0.12))
	_t.silindir(Color("#3A3F47"), 0.2, 0.13, 1.15, Vector3(0.26, 0.62, 0.0), Vector3(0.0, 0.0, -PI * 0.5 + 0.1))
	_t.silindir(ALTIN, 0.16, 0.16, 0.08, Vector3(0.8, 0.675, 0.0), Vector3(0.0, 0.0, -PI * 0.5 + 0.1))
	_t.kure(Color("#3A3F47"), 0.16, Vector3(-0.34, 0.56, 0.0))
	for i: int in 3:
		_t.kure(KARA, 0.09, Vector3(0.1 + i * 0.19, 0.09, 0.62))
	_asker(Vector3(-0.56, 0.0, 0.42), 0.1, str(_g.get("silah", "kilic")), _g.get("ek", []), 1.25)
	_asker(Vector3(-0.44, 0.0, -0.5), 0.0, "yok", _g.get("ek", []), 1.25)


# --- Kaidedeki eşyalar --------------------------------------------------------------

func _esyalar() -> void:
	# Alçaklar önde; boylular iki askerin solunda ya da binicinin, aracın arkasında durur.
	var arka: Vector3 = Vector3(-0.8, 0.0, 0.2) if str(_g.get("kalip", "asker")) == "asker" else Vector3(0.12, 0.0,
			-0.78)
	for ad: Variant in (_g.get("esya", []) as Array):
		_t.it(Vector3(0.6, 0.0, 0.42) if ALCAK_ESYALAR.has(str(ad)) else arka)
		_esya(str(ad))
		_t.cek()


func _esya(ad: String) -> void:
	match ad:
		"agac":
			DogaModelleri.agac(_t, Vector3.ZERO, 0.95, Color("#5C8A3C"))
		"cam":
			DogaModelleri.cam(_t, Vector3.ZERO, 1.05, Color("#3E6B45"))
		"sedir":
			DogaModelleri.sedir(_t, Vector3.ZERO, 1.15)
		"palmiye":
			DogaModelleri.palmiye(_t, Vector3.ZERO, 1.25)
		"muz":
			DogaModelleri.muz(_t, Vector3.ZERO, 0.95)
		"kaktus":
			DogaModelleri.kaktus(_t, Vector3.ZERO, 0.9)
		"baobab":
			DogaModelleri.baobab(_t, Vector3.ZERO, 1.3)
		"kaya":
			DogaModelleri.kaya(_t, Vector3.ZERO, 0.42, Color("#8E8A83"))
		"dag":
			DogaModelleri.dag(_t, Vector3(0.0, 0.0, -0.05), 1.05, Color("#7E7A74"), true)
		"volkan":
			DogaModelleri.volkan(_t, Vector3(0.0, 0.0, -0.05), 0.95)
		"buz":
			DogaModelleri.buz(_t, Vector3.ZERO, 0.75)
		"sazlik":
			DogaModelleri.sazlik(_t, Vector3.ZERO, 0.7)
		"penguen":
			_penguen(Vector3(-0.08, 0.0, 0.1), 1.0)
			_penguen(Vector3(0.2, 0.0, -0.06), 0.8)
		"koyun":
			DogaModelleri.koyun(_t, Vector3.ZERO, 1.0)
		"kopek":
			_kopek(Vector3(0.1, 0.0, 0.0), Color(str(_g.get("binek_renk", "#8B8378"))), 1.25)
		"kum_torbasi":
			for i: int in 5:
				_t.kure(Color("#C2AA7C"), 0.13, Vector3(-0.24 + (i % 3) * 0.22 + (0.11 if i > 2 else 0.0),
						0.08 if i < 3 else 0.21, 0.05), Vector3(1.2, 0.65, 0.85))
		"ates":
			for i: int in 3:
				_t.cubuk(AHSAP, Vector3(cos(i * 2.1) * 0.18, 0.03, sin(i * 2.1) * 0.18), Vector3(0.0, 0.12, 0.0), 0.06)
			_t.silindir(Color("#F08A24"), 0.12, 0.0, 0.34, Vector3(0.0, 0.22, 0.0), Vector3.ZERO, 6)
			_t.silindir(Color("#FFD25A"), 0.07, 0.0, 0.22, Vector3(0.03, 0.18, 0.03), Vector3.ZERO, 6)
		"sandik":
			_t.kutu(AHSAP, Vector3(0.42, 0.26, 0.3), Vector3(0.0, 0.13, 0.0))
			_t.kutu(ALTIN, Vector3(0.44, 0.05, 0.32), Vector3(0.0, 0.2, 0.0))


func _penguen(yer: Vector3, o: float) -> void:
	_t.it(yer, Vector3(0.0, -0.6, 0.0), Vector3.ONE * o)
	_t.kure(KARA, 0.13, Vector3(0.0, 0.22, 0.0), Vector3(0.9, 1.5, 1.0))
	_t.kure(Color("#F7F7F2"), 0.11, Vector3(0.045, 0.2, 0.0), Vector3(0.8, 1.4, 0.85))
	_t.kure(KARA, 0.085, Vector3(0.01, 0.44, 0.0))
	_t.silindir(Color("#F2A33A"), 0.035, 0.0, 0.1, Vector3(0.12, 0.43, 0.0), Vector3(0.0, 0.0, -PI * 0.5), 4)
	for yan: float in [-1.0, 1.0]:
		_t.kutu(KARA, Vector3(0.06, 0.2, 0.03), Vector3(0.0, 0.24, yan * 0.14), Vector3(yan * -0.25, 0.0, 0.0))
		_t.kutu(Color("#F2A33A"), Vector3(0.1, 0.03, 0.06), Vector3(0.05, 0.015, yan * 0.05))
	_t.cek()
