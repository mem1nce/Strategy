class_name Bayraklar
extends RefCounted
## Ülke bayrakları: lipis/flag-icons (MIT) SVG'lerinden üretilmiş tek bir doku atlası
## (assets/flags/, bkz. tools/bayrak_indir.py ve tools/bayrak_atlasi.gd). Bayrağı olmayan
## ülkeye (Natural Earth'te ISO_A2 kodu eşleşmeyen) ülke renginde sade bir yedek bayrak
## çizilir. Dokular bir kez kurulup önbellekte tutulur.

const ATLAS: String = "res://assets/flags/flags.png"
const DIZIN: String = "res://assets/flags/flags.json"
## Yedek bayrağın boyutu (atlastaki hücreyle aynı oran, 4:3).
const YEDEK_BOYUT: Vector2i = Vector2i(96, 72)
## Kendi ülkenin bayrağının boyutu ve piksel içindeki örnek noktaları (kenar yumuşatma).
const OZEL_BOYUT: Vector2i = Vector2i(120, 90)
const ORNEKLER: Array[Vector2] = [Vector2(0.25, 0.25), Vector2(0.75, 0.25), Vector2(0.25, 0.75), Vector2(0.75, 0.75)]

static var _atlas: Texture2D = null
static var _hucre: Vector2i = Vector2i(96, 72)
static var _sutun: int = 16
static var _sira: Dictionary = {}
static var _dokular: Dictionary[String, Texture2D] = {}


static func _yukle() -> void:
	if _atlas != null:
		return
	_atlas = load(ATLAS)
	var veri: Dictionary = VeriOkuyucu.sozluk_oku(DIZIN)
	var hucre: Array = veri.get("hucre", [96, 72])
	_hucre = Vector2i(int(hucre[0]), int(hucre[1]))
	_sutun = int(veri.get("sutun", 16))
	_sira = veri.get("ulkeler", {})


## Ülkenin bayrağı (4:3). Atlasta yoksa ülke renginde yedek bayrak.
static func doku(ulke: Ulke) -> Texture2D:
	if ulke == null:
		return null
	if _dokular.has(ulke.id):
		return _dokular[ulke.id]
	_yukle()
	var sonuc: Texture2D = null
	if not ulke.ozel_bayrak.is_empty():
		sonuc = ozel(ulke.ozel_bayrak)
	elif _atlas != null and _sira.has(ulke.id):
		var sira: int = int(_sira[ulke.id])
		var parca: AtlasTexture = AtlasTexture.new()
		parca.atlas = _atlas
		@warning_ignore("integer_division")
		parca.region = Rect2((sira % _sutun) * _hucre.x, (sira / _sutun) * _hucre.y, _hucre.x, _hucre.y)
		sonuc = parca
	else:
		sonuc = _yedek(HaritaPaleti.ulke_rengi(ulke))
	_dokular[ulke.id] = sonuc
	return sonuc


## Oyuncunun kurduğu ülkenin bayrağı (TASARIM 5f): `bayrak` {"desen", "renkler": [renk metinleri]}.
## Her piksel 2 × 2 örnekle boyanır ki çapraz, yıldız ve daire kenarları pürüzsüz olsun. Küçük
## önizlemede `piksel` küçültülür (hesap kısalır).
static func ozel(bayrak: Dictionary, piksel: Vector2i = OZEL_BOYUT) -> Texture2D:
	var desen: String = HaritaDuzeni.bayrak_deseni(bayrak)
	var metinler: Array = bayrak.get("renkler", [])
	var renkler: Array[Color] = []
	for k: int in 3:
		renkler.append(Color(str(metinler[k])) if k < metinler.size() else Color.WHITE)
	var boyut: Vector2 = Vector2(piksel)
	var yildiz: PackedVector2Array = _yildiz_koseleri(boyut * 0.5, boyut.y * 0.34)
	var resim: Image = Image.create_empty(piksel.x, piksel.y, false, Image.FORMAT_RGBA8)
	for y: int in piksel.y:
		for x: int in piksel.x:
			var toplam: Color = Color(0.0, 0.0, 0.0, 0.0)
			for ornek: Vector2 in ORNEKLER:
				toplam += renkler[_desen_rengi(desen, Vector2(x, y) + ornek, boyut, yildiz)]
			resim.set_pixel(x, y, toplam / float(ORNEKLER.size()))
	koseleri_yuvarla(resim)
	return ImageTexture.create_from_image(resim)


## Bayrağın köşelerini saydamlaştırır ve kenarına çok hafif açık bir çizgi koyar (koyu bayrak koyu
## panelde kaybolmasın). Atlastakiler de böyledir (tools/bayrak_atlasi.gd).
static func koseleri_yuvarla(resim: Image) -> void:
	var boyut: Vector2 = Vector2(resim.get_size())
	var yaricap: float = boyut.y * 0.125
	for y: int in resim.get_height():
		for x: int in resim.get_width():
			var q: Vector2 = (Vector2(x + 0.5, y + 0.5) - boyut * 0.5).abs() - boyut * 0.5 + Vector2.ONE * yaricap
			var uzaklik: float = q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - yaricap
			if uzaklik < -2.5:
				continue
			var renk: Color = resim.get_pixel(x, y)
			var opaklik: float = renk.a * clampf(0.5 - uzaklik, 0.0, 1.0)
			renk = renk.lerp(Color.WHITE, 0.16 * clampf(uzaklik + 2.5, 0.0, 1.0))
			resim.set_pixel(x, y, Color(renk, opaklik))


## Desende bu noktanın renginin sırası (0: zemin ya da ilk şerit).
static func _desen_rengi(desen: String, n: Vector2, boyut: Vector2, yildiz: PackedVector2Array) -> int:
	var orta: Vector2 = boyut * 0.5
	match desen:
		"dikey":
			return clampi(int(n.x * 3.0 / boyut.x), 0, 2)
		"hac":
			var direk_x: float = boyut.x * 0.36
			var uzaklik: float = minf(absf(n.x - direk_x), absf(n.y - orta.y))
			if uzaklik < boyut.y * 0.07:
				return 2
			return 1 if uzaklik < boyut.y * 0.14 else 0
		"capraz":
			var kosegen: float = boyut.length()
			var d1: float = absf(boyut.y * n.x - boyut.x * n.y) / kosegen
			var d2: float = absf(boyut.y * n.x + boyut.x * n.y - boyut.x * boyut.y) / kosegen
			return 1 if minf(d1, d2) < boyut.y * 0.09 else 0
		"ucgen":
			if n.x < boyut.x * 0.45 * (1.0 - absf(n.y - orta.y) / orta.y):
				return 2
			return 0 if n.y < orta.y else 1
		"yildiz":
			return 1 if Geometry2D.is_point_in_polygon(n, yildiz) else 0
		"daire":
			return 1 if n.distance_to(orta) < boyut.y * 0.3 else 0
	return clampi(int(n.y * 3.0 / boyut.y), 0, 2)


## Beş köşeli yıldızın on köşesi (üst köşe yukarıda).
static func _yildiz_koseleri(merkez: Vector2, yaricap: float) -> PackedVector2Array:
	var koseler: PackedVector2Array = PackedVector2Array()
	for k: int in 10:
		var r: float = yaricap if k % 2 == 0 else yaricap * 0.4
		var aci: float = -PI / 2.0 + float(k) * PI / 5.0
		koseler.append(merkez + Vector2(cos(aci), sin(aci)) * r)
	return koseler


## Önbellekteki bayrağı unutur (kendi ülkenin bayrağı değişince).
static func unut(ulke_id: String) -> void:
	_dokular.erase(ulke_id)


## Atlasta bu ülkenin gerçek bayrağı var mı (yoksa yedek çizilir)?
static func gercek_mi(ulke_id: String) -> bool:
	_yukle()
	return _sira.has(ulke_id)


## Ülke renginde sade yedek bayrak: düz zemin, ortada açık bir yatay şerit.
static func _yedek(renk: Color) -> Texture2D:
	var resim: Image = Image.create_empty(YEDEK_BOYUT.x, YEDEK_BOYUT.y, false, Image.FORMAT_RGBA8)
	resim.fill(renk)
	@warning_ignore("integer_division")
	resim.fill_rect(Rect2i(0, YEDEK_BOYUT.y / 3, YEDEK_BOYUT.x, YEDEK_BOYUT.y / 3), renk.lightened(0.35))
	koseleri_yuvarla(resim)
	return ImageTexture.create_from_image(resim)


## Bayrak düğümü: verilen yükseklikte, 4:3.
static func dugum(ulke: Ulke, yukseklik: float) -> TextureRect:
	return dokulu_dugum(doku(ulke), yukseklik)


static func dokulu_dugum(bayrak_dokusu: Texture2D, yukseklik: float) -> TextureRect:
	var bayrak: TextureRect = TextureRect.new()
	bayrak.texture = bayrak_dokusu
	bayrak.custom_minimum_size = Vector2(yukseklik * 4.0 / 3.0, yukseklik)
	bayrak.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bayrak.stretch_mode = TextureRect.STRETCH_SCALE
	bayrak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bayrak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bayrak
