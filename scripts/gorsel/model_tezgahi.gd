class_name ModelTezgahi
extends RefCounted
## Renkli basit şekilleri tek yüzeyde toplayan 3B model tezgâhı. Özgün birim ve binaların modelleri
## (OzgunBirimModeli, OzgunBinaModeli) bununla kurulur; TASARIM.md 8p.
##
## ModelAtolyesi'nin modellerinde yalnızca gövde ülke rengindedir ve her malzeme ayrı yüzeydir. Burada
## her parça kendi rengini köşelerinde taşır: model ne kadar renkli olursa olsun ekran kartı onu tek
## seferde çizer. Modeller +X yönüne bakar, tabanları y = 0'dadır ve yaklaşık 2 birim genişliğindedir.
##
## `it()` bir dönüşüm yığını açar: sonraki parçalar o çerçevenin içine konur (ör. atın sırtındaki binici);
## `cek()` bir önceki çerçeveye döner.
##
## Hız: şekiller birim boyda bir kez üretilip saklanır, sonra yalnızca dönüştürülüp eklenir; köşe başına
## betik döngüsü yoktur (telefonda model kurmak kare düşürmesin).

## Yuvarlak şekillerin dilim sayısı (az: köşeli ama hafif).
const DILIM: int = 10
## Küçük parçalar siyaha boğulmasın diye kontur ModelAtolyesi'ninkinden incedir.
const KONTUR_KALINLIGI: float = 0.028

static var _malzeme: StandardMaterial3D = null
static var _golge_malzemesi: StandardMaterial3D = null
## Birim boydaki şekiller: ad -> [köşeler, normaller]; üçgen üçgen açılmış (indissiz).
static var _hazir: Dictionary[String, Array] = {}

var _koseler: PackedVector3Array = PackedVector3Array()
var _normaller: PackedVector3Array = PackedVector3Array()
var _renkler: PackedColorArray = PackedColorArray()
var _golge_koseleri: PackedVector3Array = PackedVector3Array()
var _cerceve: Transform3D = Transform3D.IDENTITY
var _yigin: Array[Transform3D] = []


# --- Çerçeve ------------------------------------------------------------------------

func it(yer: Vector3, donus: Vector3 = Vector3.ZERO, olcek: Vector3 = Vector3.ONE) -> void:
	_yigin.append(_cerceve)
	_cerceve = _cerceve * Transform3D(Basis.from_euler(donus) * Basis.from_scale(olcek), yer)


func cek() -> void:
	_cerceve = _yigin.pop_back()


# --- Şekiller -----------------------------------------------------------------------

func kutu(renk: Color, boyut: Vector3, yer: Vector3, donus: Vector3 = Vector3.ZERO) -> void:
	if not _hazir.has("kutu"):
		var sekil: BoxMesh = BoxMesh.new()
		sekil.size = Vector3.ONE
		_sakla("kutu", sekil)
	_ekle(renk, _hazir["kutu"], yer, donus, boyut)


## Ekseni y olan silindir; uçları farklı yarıçapta olabilir (`ust` 0 ise koni). `dilim` 4 ise kare
## tabanlı kule ya da piramit olur (yüzleri köşegenlere bakar).
func silindir(renk: Color, alt: float, ust: float, boy: float, yer: Vector3, donus: Vector3 = Vector3.ZERO,
		dilim: int = DILIM) -> void:
	var buyuk: float = maxf(maxf(alt, ust), 0.0001)
	var ad: String = "s%d:%.2f:%.2f" % [dilim, alt / buyuk, ust / buyuk]
	if not _hazir.has(ad):
		var sekil: CylinderMesh = CylinderMesh.new()
		sekil.bottom_radius = snappedf(alt / buyuk, 0.01)
		sekil.top_radius = snappedf(ust / buyuk, 0.01)
		sekil.height = 1.0
		sekil.radial_segments = dilim
		sekil.rings = 0
		sekil.cap_top = ust > 0.0
		sekil.cap_bottom = alt > 0.0
		_sakla(ad, sekil)
	_ekle(renk, _hazir[ad], yer, donus, Vector3(buyuk, boy, buyuk))


## Küre; `oran` ile basık ya da uzun olur.
func kure(renk: Color, yaricap: float, yer: Vector3, oran: Vector3 = Vector3.ONE,
		donus: Vector3 = Vector3.ZERO) -> void:
	# Küçükler daha az yüzlüdür.
	var ad: String = "kure" if yaricap > 0.08 else "boncuk"
	if not _hazir.has(ad):
		var sekil: SphereMesh = SphereMesh.new()
		sekil.radius = 1.0
		sekil.height = 2.0
		sekil.radial_segments = DILIM if ad == "kure" else 7
		sekil.rings = 5 if ad == "kure" else 3
		_sakla(ad, sekil)
	_ekle(renk, _hazir[ad], yer, donus, oran * yaricap)


## Yarım küre (kubbe, sığınak); düz yüzü yerdedir.
func kubbe(renk: Color, yaricap: float, yer: Vector3, oran: Vector3 = Vector3.ONE) -> void:
	if not _hazir.has("kubbe"):
		var sekil: SphereMesh = SphereMesh.new()
		sekil.radius = 1.0
		sekil.height = 1.0
		sekil.is_hemisphere = true
		sekil.radial_segments = DILIM + 2
		sekil.rings = 4
		_sakla("kubbe", sekil)
	_ekle(renk, _hazir["kubbe"], yer, Vector3.ZERO, oran * yaricap)


## Beşik çatı: üçgen prizma. Mahyası x boyuncadır; `boyut`: (uzunluk, yükseklik, genişlik).
func cati(renk: Color, boyut: Vector3, yer: Vector3, donus: Vector3 = Vector3.ZERO) -> void:
	if not _hazir.has("cati"):
		var sekil: PrismMesh = PrismMesh.new()
		sekil.size = Vector3.ONE
		_sakla("cati", sekil)
	# PrismMesh'in mahyası z boyuncadır: çeyrek tur çevrilir.
	_ekle(renk, _hazir["cati"], yer + Vector3(0.0, boyut.y * 0.5, 0.0), donus + Vector3(0.0, PI * 0.5, 0.0),
			Vector3(boyut.z, boyut.y, boyut.x))


## Halka (simit); ekseni y.
func halka(renk: Color, yaricap: float, kalinlik: float, yer: Vector3, donus: Vector3 = Vector3.ZERO) -> void:
	var ad: String = "h%.2f" % (kalinlik / yaricap)
	if not _hazir.has(ad):
		var oran: float = snappedf(kalinlik / yaricap, 0.01)
		var sekil: TorusMesh = TorusMesh.new()
		sekil.inner_radius = 1.0 - oran
		sekil.outer_radius = 1.0 + oran
		sekil.rings = 14
		sekil.ring_segments = 4
		_sakla(ad, sekil)
	_ekle(renk, _hazir[ad], yer, donus, Vector3.ONE * yaricap)


## Ortası boş yuvarlak duvar (surlar, basamaklı ocak): üstü, içi ve dışı görünür. Tabanı yerdedir.
func cember_duvar(renk: Color, ic: float, dis: float, boy: float, yer: Vector3, dilim: int = 18) -> void:
	var ad: String = "d%d:%.2f" % [dilim, ic / dis]
	if not _hazir.has(ad):
		var k: PackedVector3Array = PackedVector3Array()
		var n: PackedVector3Array = PackedVector3Array()
		var oran: float = snappedf(ic / dis, 0.01)
		for i: int in dilim:
			var a: Vector3 = Vector3(cos(TAU * i / dilim), 0.0, sin(TAU * i / dilim))
			var b: Vector3 = Vector3(cos(TAU * (i + 1) / dilim), 0.0, sin(TAU * (i + 1) / dilim))
			var orta: Vector3 = (a + b).normalized()
			_dortgen(k, n, a, b, b + Vector3.UP, a + Vector3.UP, orta)
			_dortgen(k, n, b * oran, a * oran, a * oran + Vector3.UP, b * oran + Vector3.UP, -orta)
			_dortgen(k, n, a + Vector3.UP, b + Vector3.UP, b * oran + Vector3.UP, a * oran + Vector3.UP, Vector3.UP)
		_hazir[ad] = [k, n]
	_ekle(renk, _hazir[ad], yer, Vector3.ZERO, Vector3(dis, boy, dis))


static func _dortgen(k: PackedVector3Array, n: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		normal: Vector3) -> void:
	for nokta: Vector3 in [a, b, c, a, c, d]:
		k.append(nokta)
		n.append(normal)


## Üstü yarım daire olan düz yüzey (kemerli kapı, pencere); `yer` alt kenarının ortasıdır. +Z'ye,
## `yan` ise +X'e bakar. Tek yüzlüdür ve konturu yoktur: küçük pencereler hafif kalır.
func kemer(renk: Color, en: float, boy: float, yer: Vector3, yan: bool = false) -> void:
	const PARCA: int = 7
	var ad: String = "k%.2f" % (boy / en)
	if not _hazir.has(ad):
		var oran: float = snappedf(boy / en, 0.01)
		var egri: Array[Vector2] = [Vector2(-0.5, 0.0), Vector2(0.5, 0.0)]
		for i: int in PARCA + 1:
			egri.append(Vector2(cos(PI * i / PARCA) * 0.5, maxf(0.0, oran - 0.5) + sin(PI * i / PARCA) * minf(0.5,
					oran)))
		var k: PackedVector3Array = PackedVector3Array()
		var n: PackedVector3Array = PackedVector3Array()
		for i: int in egri.size() - 2:
			for nokta: Vector2 in [egri[0], egri[i + 2], egri[i + 1]]:
				k.append(Vector3(nokta.x, nokta.y, 0.0))
				n.append(Vector3.BACK)
		_hazir[ad] = [k, n]
	_ekle(renk, _hazir[ad], yer, Vector3(0.0, PI * 0.5 if yan else 0.0, 0.0), Vector3(en, en, 1.0))


## İki nokta arasında çubuk (direk, halat, kiriş).
func cubuk(renk: Color, bas: Vector3, son: Vector3, kalinlik: float) -> void:
	var yon: Vector3 = son - bas
	var boy: float = yon.length()
	if boy < 0.001:
		return
	var y: Vector3 = yon / boy
	var x: Vector3 = (Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD).cross(y).normalized()
	_yigin.append(_cerceve)
	_cerceve = _cerceve * Transform3D(Basis(x, y, x.cross(y)), (bas + son) * 0.5)
	kutu(renk, Vector3(kalinlik, boy, kalinlik), Vector3.ZERO)
	cek()


## Yerde düz, elips biçimli gölge (yarıçaplar x ve z).
func golge(yaricap: Vector2, merkez: Vector2 = Vector2.ZERO) -> void:
	const PARCA: int = 20
	for i: int in PARCA:
		for aci: float in [NAN, TAU * (i + 1) / PARCA, TAU * i / PARCA]:
			var nokta: Vector2 = Vector2.ZERO if is_nan(aci) else Vector2(cos(aci) * yaricap.x, sin(aci) * yaricap.y)
			_golge_koseleri.append(_cerceve * Vector3(merkez.x + nokta.x, 0.005, merkez.y + nokta.y))


## Yerde dikdörtgen gölge (yarım kenarlar x ve z).
func dortgen_golge(yarim: Vector2, merkez: Vector2) -> void:
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_golge_koseleri.append(_cerceve * Vector3(merkez.x + k.x * yarim.x, 0.005, merkez.y + k.y * yarim.y))


## Şekli üçgen üçgen açıp saklar.
static func _sakla(ad: String, sekil: PrimitiveMesh) -> void:
	var diziler: Array = sekil.get_mesh_arrays()
	var kaynak_kose: PackedVector3Array = diziler[Mesh.ARRAY_VERTEX]
	var kaynak_normal: PackedVector3Array = diziler[Mesh.ARRAY_NORMAL]
	var k: PackedVector3Array = PackedVector3Array()
	var n: PackedVector3Array = PackedVector3Array()
	for i: int in (diziler[Mesh.ARRAY_INDEX] as PackedInt32Array):
		k.append(kaynak_kose[i])
		n.append(kaynak_normal[i])
	_hazir[ad] = [k, n]


func _ekle(renk: Color, sekil: Array, yer: Vector3, donus: Vector3, olcek: Vector3 = Vector3.ONE) -> void:
	var donusum: Transform3D = _cerceve * Transform3D(Basis.from_euler(donus) * Basis.from_scale(olcek), yer)
	_koseler.append_array(donusum * (sekil[0] as PackedVector3Array))
	# Eşit olmayan ölçekte normaller ters devrikle döner; boyları önemsizdir (yüzey kurulurken birimlenir).
	_normaller.append_array(Transform3D(donusum.basis.inverse().transposed(),
			Vector3.ZERO) * (sekil[1] as PackedVector3Array))
	var renkler: PackedColorArray = PackedColorArray()
	renkler.resize(_koseler.size() - _renkler.size())
	renkler.fill(renk)
	_renkler.append_array(renkler)


# --- Sonuç --------------------------------------------------------------------------

func bitir() -> ArrayMesh:
	var diziler: Array = []
	diziler.resize(Mesh.ARRAY_MAX)
	diziler[Mesh.ARRAY_VERTEX] = _koseler
	diziler[Mesh.ARRAY_NORMAL] = _normaller
	diziler[Mesh.ARRAY_COLOR] = _renkler
	# Ortak köşeler birleştirilir: ekran kartı her köşeyi bir kez işler.
	var arac: SurfaceTool = SurfaceTool.new()
	arac.create_from_arrays(diziler)
	arac.index()
	arac.set_material(_renkli_malzeme())
	var sonuc: ArrayMesh = arac.commit()
	if not _golge_koseleri.is_empty():
		var golgeler: Array = []
		golgeler.resize(Mesh.ARRAY_MAX)
		golgeler[Mesh.ARRAY_VERTEX] = _golge_koseleri
		sonuc.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, golgeler)
		sonuc.surface_set_material(1, _golge())
	return sonuc


## Rengini köşelerden alan malzeme ve koyu kontur.
static func _renkli_malzeme() -> StandardMaterial3D:
	if _malzeme == null:
		_malzeme = StandardMaterial3D.new()
		_malzeme.vertex_color_use_as_albedo = true
		_malzeme.vertex_color_is_srgb = true
		_malzeme.roughness = 0.75
		var kontur: StandardMaterial3D = ModelAtolyesi._kontur()
		kontur.grow_amount = KONTUR_KALINLIGI
		_malzeme.next_pass = kontur
	return _malzeme


static func _golge() -> StandardMaterial3D:
	if _golge_malzemesi == null:
		_golge_malzemesi = StandardMaterial3D.new()
		_golge_malzemesi.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_golge_malzemesi.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_golge_malzemesi.cull_mode = BaseMaterial3D.CULL_DISABLED
		_golge_malzemesi.albedo_color = ModelAtolyesi.GOLGE_RENGI
	return _golge_malzemesi
