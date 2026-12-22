class_name OzgunBinaModeli
extends RefCounted
## Özgün bina modellerinin ortak parçaları (TASARIM.md 8p). Binaların kendisi üç dosyadadır: anıtlar
## (OzgunAnitModelleri), köy ve şehir yapıları (OzgunYapiModelleri), üretim tesisleri (OzgunTesisModelleri).
## Tanım data/national.json → "bina" → "gorunum": "kalip" o dosyalardaki bir işlevin adıdır (başındaki
## alt çizgi olmadan), "tip" aynı kalıbın çeşidi, "renk" [duvar, çatı/ikinci renk, vurgu], "zemin" arazi.
##
## Çizim yeri x'te ±1,1, z'de ±0,85 birimdir; önü +Z'dir (haritada kameraya bakan yüz). Parçalar
## tabanlarından konur: `y` parçanın altıdır.

const ALTIN: Color = Color("#D9A441")
const YALDIZ: Color = Color("#F0C24B")
const KOYU: Color = Color("#2B2622")
const CAM: Color = Color("#34475A")
const TAS: Color = Color("#B9B1A1")
const BEYAZ: Color = Color("#F2EEE4")
const AHSAP: Color = Color("#7A5230")
const TUGLA: Color = Color("#A9533B")
const KIREMIT: Color = Color("#B9553A")
const SAZ: Color = Color("#C2A05C")
const KERPIC: Color = Color("#C08A58")
const METAL: Color = Color("#6C7680")
const CELIK: Color = Color("#AEB8C2")
const SU: Color = Color("#4C94B8")
const KAR: Color = Color("#F2F6F9")
const CIM: Color = Color("#6E9A4B")
const ZEMINLER: Dictionary[String, Color] = {
	"cim": CIM, "kar": KAR, "kum": Color("#DDBE82"), "tas": Color("#A39C90"), "su": SU,
	"toprak": Color("#A3774C"), "orman": Color("#4F7F42"), "kizil": Color("#B9643F"),
}

var _t: ModelTezgahi = ModelTezgahi.new()
var _g: Dictionary = {}
var _tip: String = ""


## `seviye` 2 ve 3'te kaidenin ön köşelerine altın sancak dikilir.
func kur(gorunum: Dictionary, seviye: int = 1) -> ArrayMesh:
	_g = gorunum
	_tip = str(gorunum.get("tip", ""))
	var zemin: Color = ZEMINLER.get(str(gorunum.get("zemin", "cim")), CIM)
	_t.kutu(ALTIN, Vector3(2.44, 0.06, 1.92), Vector3(0.0, 0.03, 0.0))
	_t.kutu(zemin, Vector3(2.3, 0.1, 1.78), Vector3(0.0, 0.09, 0.0))
	_t.it(Vector3(0.0, 0.14, 0.0))
	if has_method("_" + str(gorunum.get("kalip", ""))):
		call("_" + str(gorunum["kalip"]))
	_t.cek()
	for i: int in clampi(seviye - 1, 0, 2):
		_sancak(1.13 if i == 0 else -1.13, 0.87)
	_t.dortgen_golge(Vector2(1.3, 1.04), Vector2(0.05, 0.06))
	return _t.bitir()


## Kaidenin köşesindeki altın sancak (binanın seviyesini gösterir).
func _sancak(x: float, z: float) -> void:
	_boru(KOYU, 0.03, 0.025, 0.78, x, z, 0.06, 6)
	_t.kure(YALDIZ, 0.055, Vector3(x, 0.87, z))
	_t.kutu(YALDIZ, Vector3(0.3, 0.2, 0.03), Vector3(x - signf(x) * 0.16, 0.7, z))


## Tanımdaki `sira`. renk; yoksa `varsayilan`.
func _renk(sira: int, varsayilan: Color) -> Color:
	var renkler: Array = _g.get("renk", [])
	return Color(str(renkler[sira])) if sira < renkler.size() else varsayilan


# --- Tabanından konan şekiller ------------------------------------------------------

func _blok(renk: Color, en: float, boy: float, derin: float, x: float, z: float, y: float = 0.0,
		donus: float = 0.0) -> void:
	_t.kutu(renk, Vector3(en, boy, derin), Vector3(x, y + boy * 0.5, z), Vector3(0.0, donus, 0.0))


func _boru(renk: Color, alt: float, ust: float, boy: float, x: float, z: float, y: float = 0.0,
		dilim: int = 10) -> void:
	_t.silindir(renk, alt, ust, boy, Vector3(x, y + boy * 0.5, z), Vector3(0.0, PI * 0.25 if dilim == 4 else 0.0, 0.0),
			dilim)


func _koni(renk: Color, r: float, boy: float, x: float, z: float, y: float = 0.0, dilim: int = 10) -> void:
	_boru(renk, r, 0.0, boy, x, z, y, dilim)


## Kare tabanlı, yukarı daralan kütle (`en` ve `ust` kenar uzunluğu).
func _kesik(renk: Color, en: float, ust: float, boy: float, x: float, z: float, y: float = 0.0) -> void:
	_boru(renk, en * 0.7071, ust * 0.7071, boy, x, z, y, 4)


# --- Yapı parçaları -----------------------------------------------------------------

## Ön yüzde (z) kemerli kapı ya da pencere.
func _kemerli(renk: Color, en: float, boy: float, x: float, z: float, y: float = 0.0) -> void:
	_t.kemer(renk, en, boy, Vector3(x, y, z + 0.018))


## Yan yüzde (x) kemerli kapı ya da pencere.
func _kemerli_yan(renk: Color, en: float, boy: float, x: float, z: float, y: float = 0.0) -> void:
	_t.kemer(renk, en, boy, Vector3(x + 0.018, y, z), true)


## Ön yüzde x0'dan x1'e `n` pencere; `yan` ise yan yüzde z0'dan z1'e.
func _pencereler(n: int, bas: float, son: float, yuz: float, y: float, en: float = 0.08, boy: float = 0.12,
		renk: Color = CAM, yan: bool = false) -> void:
	for i: int in n:
		var k: float = lerpf(bas, son, (i + 0.5) / n)
		if yan:
			_t.kutu(renk, Vector3(0.03, boy, en), Vector3(yuz, y + boy * 0.5, k))
		else:
			_t.kutu(renk, Vector3(en, boy, 0.03), Vector3(k, y + boy * 0.5, yuz))


## Sur dişleri: (x0, z0) ile (x1, z1) arasında `n` diş.
func _disler(renk: Color, bas: Vector2, son: Vector2, y: float, n: int, boyut: float = 0.09) -> void:
	for i: int in n:
		var k: Vector2 = bas.lerp(son, (i + 0.5) / n)
		_t.kutu(renk, Vector3(boyut, boyut, boyut), Vector3(k.x, y + boyut * 0.5, k.y))


## Yuvarlak kule: üstü koni çatılı (`cati_boy` > 0) ya da dişli.
func _kule(renk: Color, cati: Color, r: float, boy: float, x: float, z: float, y: float = 0.0,
		cati_boy: float = 0.3) -> void:
	_boru(renk, r, r * 0.94, boy, x, z, y)
	_boru(renk.lightened(0.06), r * 1.12, r * 1.12, 0.07, x, z, y + boy - 0.07)
	if cati_boy > 0.0:
		_koni(cati, r * 1.25, cati_boy, x, z, y + boy)
	else:
		for i: int in 6:
			var a: float = TAU * i / 6.0
			_t.kutu(renk, Vector3(0.07, 0.08, 0.07), Vector3(x + cos(a) * r, y + boy + 0.04, z + sin(a) * r),
					Vector3(0.0, -a, 0.0))


## Beşik çatılı ev: mahyası x boyunca, kapısı ve pencereleri önde.
func _ev(duvar: Color, cati: Color, en: float, boy: float, derin: float, cati_boy: float, x: float, z: float,
		y: float = 0.0, donus: float = 0.0) -> void:
	_t.it(Vector3(x, y, z), Vector3(0.0, donus, 0.0))
	_blok(duvar, en, boy, derin, 0.0, 0.0)
	_t.cati(duvar, Vector3(en * 0.98, cati_boy * 0.9, derin * 0.98), Vector3(0.0, boy, 0.0))
	for yan: float in [-1.0, 1.0]:
		var egim: float = atan2(cati_boy, derin * 0.5)
		_t.kutu(cati, Vector3(en * 1.12, 0.05, sqrt(cati_boy * cati_boy + derin * derin * 0.25) * 1.14),
				Vector3(0.0, boy + cati_boy * 0.5, yan * derin * 0.25), Vector3(yan * egim, 0.0, 0.0))
	_t.kutu(KOYU, Vector3(en * 0.2, boy * 0.6, 0.03), Vector3(0.0, boy * 0.3, derin * 0.5))
	if en > 0.4:
		for px: float in [-0.32, 0.32]:
			_t.kutu(CAM, Vector3(en * 0.14, boy * 0.3, 0.03), Vector3(en * px, boy * 0.58, derin * 0.5))
	_t.cek()


## Sivri külahlı, tek şerefeli minare.
func _minare(renk: Color, kulah: Color, x: float, z: float, boy: float, r: float = 0.06, y: float = 0.0) -> void:
	_blok(renk, r * 2.6, boy * 0.16, r * 2.6, x, z, y)
	_boru(renk, r, r * 0.85, boy * 0.84, x, z, y + boy * 0.16, 8)
	_boru(renk.lightened(0.08), r * 1.6, r * 1.6, 0.05, x, z, y + boy * 0.72, 8)
	_koni(kulah, r * 1.15, boy * 0.22, x, z, y + boy, 8)


## Tepesi sivri kubbe: kasnak, kubbe ve alem.
func _kubbe(renk: Color, r: float, x: float, z: float, y: float, dik: float = 1.0, kasnak: float = 0.0,
		alem: Color = YALDIZ) -> void:
	if kasnak > 0.0:
		_boru(renk.lightened(0.1), r * 0.98, r * 0.98, kasnak, x, z, y, 12)
	_t.kubbe(renk, r, Vector3(x, y + kasnak, z), Vector3(1.0, dik, 1.0))
	_koni(alem, r * 0.1 + 0.015, r * 0.35 + 0.05, x, z, y + kasnak + r * dik - 0.02, 6)


## Soğan kubbe.
func _sogan(renk: Color, r: float, x: float, z: float, y: float) -> void:
	_boru(BEYAZ, r * 0.72, r * 0.72, r * 0.5, x, z, y, 10)
	_t.kure(renk, r, Vector3(x, y + r * 1.15, z), Vector3(1.0, 0.95, 1.0))
	_koni(renk, r * 0.62, r * 1.15, x, z, y + r * 1.72)
	_t.cubuk(YALDIZ, Vector3(x, y + r * 2.7, z), Vector3(x, y + r * 3.3, z), 0.03)


## (x0, z) ile (x1, z) arasında `n` sütun.
func _sutunlar(renk: Color, n: int, x0: float, x1: float, z: float, boy: float, r: float, y: float = 0.0) -> void:
	for i: int in n:
		var x: float = lerpf(x0, x1, float(i) / maxf(1.0, n - 1))
		_boru(renk, r, r * 0.86, boy, x, z, y, 8)
		_blok(renk, r * 2.5, r * 0.7, r * 2.5, x, z, y + boy - r * 0.35)


## Yukarı kıvrık saçaklı Uzak Doğu çatısı.
func _sacakli(renk: Color, en: float, derin: float, boy: float, x: float, z: float, y: float) -> void:
	_t.it(Vector3(x, y, z), Vector3.ZERO, Vector3(en, 1.0, derin))
	_boru(renk, 0.72, 0.4, boy * 0.55, 0.0, 0.0, 0.0, 4)
	_t.cek()
	_t.cati(renk, Vector3(en * 0.62, boy * 0.6, derin * 0.56), Vector3(x, y + boy * 0.5, z))
	_blok(renk.darkened(0.3), en * 0.66, 0.045, 0.06, x, z, y + boy * 1.06)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_t.cubuk(renk, Vector3(x + sx * en * 0.44, y + 0.03, z + sz * derin * 0.44),
					Vector3(x + sx * en * 0.56, y + 0.1, z + sz * derin * 0.56), 0.06)


func _tekne(renk: Color, x: float, z: float, o: float, donus: float = 0.0, y: float = 0.0) -> void:
	_t.it(Vector3(x, y, z), Vector3(0.0, donus, 0.0), Vector3.ONE * o)
	_t.kutu(renk, Vector3(0.7, 0.14, 0.24), Vector3(0.0, 0.07, 0.0))
	for uc: float in [-1.0, 1.0]:
		_t.kutu(renk, Vector3(0.17, 0.14, 0.17), Vector3(uc * 0.35, 0.075, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	_t.kutu(renk.darkened(0.4), Vector3(0.58, 0.02, 0.15), Vector3(0.0, 0.145, 0.0))
	_t.cek()


func _yelkenli(renk: Color, yelken: Color, x: float, z: float, o: float, donus: float = 0.0) -> void:
	_tekne(renk, x, z, o, donus)
	_t.it(Vector3(x, 0.0, z), Vector3(0.0, donus, 0.0), Vector3.ONE * o)
	_t.cubuk(AHSAP, Vector3(0.0, 0.1, 0.0), Vector3(0.0, 0.8, 0.0), 0.035)
	_t.silindir(yelken, 0.3, 0.0, 0.56, Vector3(-0.02, 0.48, 0.0), Vector3(0.0, 0.0, -0.12), 3)
	_t.cek()


func _duman(renk: Color, x: float, z: float, y: float, o: float) -> void:
	_t.kure(renk, 0.1 * o, Vector3(x, y, z))
	_t.kure(renk.lightened(0.06), 0.14 * o, Vector3(x - 0.08 * o, y + 0.17 * o, z))
	_t.kure(renk.lightened(0.12), 0.17 * o, Vector3(x - 0.2 * o, y + 0.36 * o, z))


## Kaidenin yarısını kaplayan su; `z0` kıyının z'si (önü sudur).
func _deniz(z0: float, renk: Color = SU) -> void:
	_t.kutu(renk, Vector3(2.3, 0.03, 0.89 - z0), Vector3(0.0, 0.0, (0.89 + z0) * 0.5))
	for d: Vector2 in [Vector2(-0.7, 0.3), Vector2(0.15, 0.62), Vector2(0.75, 0.4)]:
		_t.kutu(renk.lightened(0.55), Vector3(0.22, 0.012, 0.03), Vector3(d.x, 0.02, lerpf(z0, 0.86, d.y)))


## Yuvarlak göl.
func _gol(x: float, z: float, r: float, oran: float = 0.75, renk: Color = SU) -> void:
	_t.it(Vector3(x, 0.0, z), Vector3.ZERO, Vector3(1.0, 1.0, oran))
	_t.silindir(renk.lightened(0.35), r * 1.05, r * 1.05, 0.02, Vector3.ZERO, Vector3.ZERO, 18)
	_t.silindir(renk, r, r, 0.03, Vector3.ZERO, Vector3.ZERO, 18)
	_t.cek()
