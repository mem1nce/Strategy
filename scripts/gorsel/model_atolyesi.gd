class_name ModelAtolyesi
extends RefCounted
## Haritadaki 3B birlik ve bina modellerini basit şekillerden kurar (TASARIM.md 10d-1). Her modelin
## yüzeyleri: ülke renginde gövde, koyu metal ayrıntılar, (askerde) ten,
## (binada) taş ve yerdeki gölge. Modeller +X
## yönüne bakar, tabanları y = 0'dadır ve yaklaşık 2 birim uzunluğundadır.

enum Yuzey { GOVDE, METAL, TEN, TAS, GOLGE }

const METAL_RENGI: Color = Color("#2B313B")
const TEN_RENGI: Color = Color("#D9A77E")
const TAS_RENGI: Color = Color("#CFC8B8")
const GOLGE_RENGI: Color = Color(0.0, 0.0, 0.0, 0.38)
const ALEV_RENGI: Color = Color("#FFC15A")
const DAIRE_BOLUMU: int = 12
## Kameranın yere bakış açısı ve merkeze uzaklığı (ortografik; uzaklık boyu etkilemez).
const KAMERA_EGIMI: float = deg_to_rad(38.0)
const KAMERA_UZAKLIGI: float = 2000.0
const ISIK_YONU: Vector3 = Vector3(-50.0, -35.0, 0.0)
const ISIK_GUCU: float = 1.1
const ORTAM_RENGI: Color = Color("#AEBBD0")
const ORTAM_GUCU: float = 0.5
## Modelleri zeminden ayıran koyu kontur: kalınlığı model biriminde.
const KONTUR_RENGI: Color = Color("#10151D")
const KONTUR_KALINLIGI: float = 0.045
## Askerler araçların yanında seçilsin diye gerçek orandan büyüktür.
const ASKER_OLCEGI: float = 1.45

var _araclar: Array[SurfaceTool] = []


func _init() -> void:
	for i: int in Yuzey.size():
		var arac: SurfaceTool = SurfaceTool.new()
		arac.begin(Mesh.PRIMITIVE_TRIANGLES)
		_araclar.append(arac)


## Saydam bir 3B tuval hazırlar: merkeze eğik bakan ortografik kamera, ışık ve ortam. Kamerayı
## döndürür (boyunu çağıran verir).
static func kamera_ve_isik_ekle(tuval: SubViewport) -> Camera3D:
	tuval.own_world_3d = true
	tuval.transparent_bg = true
	tuval.msaa_3d = Viewport.MSAA_4X
	var kamera: Camera3D = Camera3D.new()
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.basis = Basis(Vector3.RIGHT, -KAMERA_EGIMI)
	kamera.position = kamera.basis.z * KAMERA_UZAKLIGI
	kamera.near = 1.0
	kamera.far = KAMERA_UZAKLIGI * 2.0
	var ortam: Environment = Environment.new()
	ortam.background_mode = Environment.BG_CLEAR_COLOR
	ortam.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ortam.ambient_light_color = ORTAM_RENGI
	ortam.ambient_light_energy = ORTAM_GUCU
	kamera.environment = ortam
	tuval.add_child(kamera)
	var isik: DirectionalLight3D = DirectionalLight3D.new()
	isik.rotation_degrees = ISIK_YONU
	isik.light_energy = ISIK_GUCU
	tuval.add_child(isik)
	return kamera


static func model(ad: String) -> ArrayMesh:
	var m: ModelAtolyesi = ModelAtolyesi.new()
	match ad:
		"piyade":
			m._asker(Vector3(0.4, 0.0, 0.45))
			m._asker(Vector3(-0.4, 0.0, -0.45))
			m._golge(Vector2(1.0, 0.95))
		"zirhli":
			m._tank()
		"topcu":
			m._top()
		"gemi":
			m._gemi()
		"ucak":
			m._ucak()
		"baskent":
			m._baskent()
		"fabrika":
			m._fabrika()
		"liman":
			m._liman()
		"kale_1":
			m._kale(1)
		"kale_2":
			m._kale(2)
		"kale_3":
			m._kale(3)
		"alev":
			return m._alev()
	return m._bitir()


func _kutu(yuzey: Yuzey, boyut: Vector3, yer: Vector3, donus: Vector3 = Vector3.ZERO) -> void:
	var sekil: BoxMesh = BoxMesh.new()
	sekil.size = boyut
	_ekle(yuzey, sekil, yer, donus)


## Ekseni y olan silindir; uçları farklı yarıçapta olabilir.
func _silindir(yuzey: Yuzey, alt: float, ust: float, boy: float, yer: Vector3, donus: Vector3 = Vector3.ZERO) -> void:
	var sekil: CylinderMesh = CylinderMesh.new()
	sekil.bottom_radius = alt
	sekil.top_radius = ust
	sekil.height = boy
	sekil.radial_segments = DAIRE_BOLUMU
	sekil.rings = 1
	_ekle(yuzey, sekil, yer, donus)


func _kure(yuzey: Yuzey, yaricap: float, yer: Vector3) -> void:
	var sekil: SphereMesh = SphereMesh.new()
	sekil.radius = yaricap
	sekil.height = yaricap * 2.0
	sekil.radial_segments = DAIRE_BOLUMU
	sekil.rings = 6
	_ekle(yuzey, sekil, yer, Vector3.ZERO)


func _ekle(yuzey: Yuzey, sekil: PrimitiveMesh, yer: Vector3, donus: Vector3) -> void:
	_araclar[yuzey].append_from(sekil, 0, Transform3D(Basis.from_euler(donus), yer))


## Yerde düz, elips biçimli gölge (yarıçaplar x ve z).
func _golge(yaricap: Vector2) -> void:
	var sekil: CylinderMesh = CylinderMesh.new()
	sekil.bottom_radius = 1.0
	sekil.top_radius = 1.0
	sekil.height = 0.001
	sekil.radial_segments = 24
	sekil.rings = 1
	_araclar[Yuzey.GOLGE].append_from(sekil, 0, Transform3D(
			Basis.from_scale(Vector3(yaricap.x, 1.0, yaricap.y)), Vector3(0.0, 0.01, 0.0)))


func _asker(yer: Vector3) -> void:
	var o: float = ASKER_OLCEGI
	for yan: float in [-0.11, 0.11]:
		_kutu(Yuzey.METAL, Vector3(0.17, 0.4, 0.16) * o, yer + Vector3(yan * 0.6, 0.2, yan) * o)
	_kutu(Yuzey.GOVDE, Vector3(0.26, 0.46, 0.42) * o, yer + Vector3(0.0, 0.62, 0.0) * o)
	_kutu(Yuzey.METAL, Vector3(0.16, 0.34, 0.32) * o, yer + Vector3(-0.2, 0.66, 0.0) * o)
	_kure(Yuzey.TEN, 0.14 * o, yer + Vector3(0.02, 0.97, 0.0) * o)
	_silindir(Yuzey.GOVDE, 0.21 * o, 0.12 * o, 0.16 * o, yer + Vector3(0.0, 1.07, 0.0) * o)
	_kutu(Yuzey.METAL, Vector3(0.8, 0.07, 0.07) * o, yer + Vector3(0.28, 0.66, 0.2) * o, Vector3(0.0, 0.0, 0.2))


func _tank() -> void:
	for yan: float in [-0.5, 0.5]:
		_kutu(Yuzey.METAL, Vector3(1.9, 0.36, 0.3), Vector3(0.0, 0.24, yan))
		for x: float in [-0.95, 0.95]:
			_silindir(Yuzey.METAL, 0.18, 0.18, 0.3, Vector3(x, 0.24, yan), Vector3(PI / 2.0, 0.0, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(1.8, 0.34, 0.95), Vector3(0.0, 0.52, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(0.5, 0.3, 0.95), Vector3(0.82, 0.45, 0.0), Vector3(0.0, 0.0, -0.45))
	_silindir(Yuzey.GOVDE, 0.5, 0.4, 0.34, Vector3(-0.15, 0.85, 0.0))
	_silindir(Yuzey.METAL, 0.16, 0.16, 0.08, Vector3(-0.28, 1.05, 0.14))
	_silindir(Yuzey.METAL, 0.075, 0.065, 1.15, Vector3(0.75, 0.88, 0.0), Vector3(0.0, 0.0, -PI / 2.0))
	_silindir(Yuzey.METAL, 0.11, 0.11, 0.16, Vector3(1.3, 0.88, 0.0), Vector3(0.0, 0.0, -PI / 2.0))
	_golge(Vector2(1.35, 0.85))


func _top() -> void:
	for yan: float in [-0.45, 0.45]:
		_silindir(Yuzey.METAL, 0.4, 0.4, 0.14, Vector3(0.0, 0.4, yan), Vector3(PI / 2.0, 0.0, 0.0))
		_silindir(Yuzey.GOVDE, 0.18, 0.18, 0.18, Vector3(0.0, 0.4, yan), Vector3(PI / 2.0, 0.0, 0.0))
		_kutu(Yuzey.METAL, Vector3(1.25, 0.1, 0.1), Vector3(-0.7, 0.24, yan * 0.55), Vector3(0.0, -yan * 0.5, 0.3))
	_kutu(Yuzey.GOVDE, Vector3(0.12, 0.7, 1.0), Vector3(0.28, 0.72, 0.0), Vector3(0.0, 0.0, 0.2))
	_kutu(Yuzey.GOVDE, Vector3(0.6, 0.26, 0.3), Vector3(-0.1, 0.66, 0.0), Vector3(0.0, 0.0, 0.42))
	_silindir(Yuzey.METAL, 0.12, 0.08, 1.6, Vector3(0.6, 1.0, 0.0), Vector3(0.0, 0.0, 0.42 - PI / 2.0))
	_golge(Vector2(1.2, 0.75))


func _gemi() -> void:
	_kutu(Yuzey.METAL, Vector3(1.7, 0.3, 0.6), Vector3(-0.2, 0.15, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(1.7, 0.14, 0.64), Vector3(-0.2, 0.36, 0.0))
	# Sivri burun: köşesi öne bakan, yarısı gövdenin içinde kalan kutu.
	_kutu(Yuzey.METAL, Vector3(0.45, 0.3, 0.45), Vector3(0.64, 0.15, 0.0), Vector3(0.0, PI / 4.0, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(0.47, 0.14, 0.47), Vector3(0.64, 0.36, 0.0), Vector3(0.0, PI / 4.0, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(0.6, 0.34, 0.42), Vector3(-0.2, 0.58, 0.0))
	_kutu(Yuzey.METAL, Vector3(0.34, 0.2, 0.34), Vector3(-0.12, 0.84, 0.0))
	_silindir(Yuzey.METAL, 0.03, 0.02, 0.6, Vector3(-0.15, 1.2, 0.0))
	_silindir(Yuzey.METAL, 0.12, 0.1, 0.34, Vector3(-0.42, 0.88, 0.0), Vector3(0.0, 0.0, 0.15))
	for x: float in [0.45, -0.8]:
		_silindir(Yuzey.GOVDE, 0.17, 0.14, 0.16, Vector3(x, 0.5, 0.0))
		_silindir(Yuzey.METAL, 0.04, 0.04, 0.45, Vector3(x + (0.25 if x > 0.0 else -0.25), 0.54, 0.0),
				Vector3(0.0, 0.0, PI / 2.0))
	_golge(Vector2(1.35, 0.5))


func _ucak() -> void:
	_silindir(Yuzey.GOVDE, 0.15, 0.2, 1.5, Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, -PI / 2.0))
	_silindir(Yuzey.METAL, 0.2, 0.02, 0.45, Vector3(0.97, 0.0, 0.0), Vector3(0.0, 0.0, -PI / 2.0))
	_kure(Yuzey.METAL, 0.16, Vector3(0.35, 0.14, 0.0))
	for yan: float in [-1.0, 1.0]:
		_kutu(Yuzey.GOVDE, Vector3(0.5, 0.06, 1.0), Vector3(-0.1, 0.0, yan * 0.55), Vector3(0.0, -yan * 0.45, 0.0))
		_kutu(Yuzey.GOVDE, Vector3(0.28, 0.05, 0.45), Vector3(-0.72, 0.04, yan * 0.28), Vector3(0.0, -yan * 0.45, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(0.32, 0.45, 0.06), Vector3(-0.7, 0.28, 0.0), Vector3(0.0, 0.0, 0.3))


## Hükûmet binası: basamaklı taş taban, sütunlu ön yüz, ülke renginde kubbe ve bayrak.
func _baskent() -> void:
	_kutu(Yuzey.TAS, Vector3(2.1, 0.14, 1.5), Vector3(0.0, 0.07, 0.0))
	_kutu(Yuzey.TAS, Vector3(1.8, 0.7, 1.0), Vector3(0.0, 0.49, -0.1))
	for i: int in 5:
		_silindir(Yuzey.TAS, 0.08, 0.08, 0.66, Vector3(-0.7 + i * 0.35, 0.47, 0.55))
	_kutu(Yuzey.METAL, Vector3(0.24, 0.42, 0.06), Vector3(0.0, 0.35, 0.42))
	_kutu(Yuzey.TAS, Vector3(1.95, 0.16, 1.4), Vector3(0.0, 0.88, 0.0))
	_silindir(Yuzey.TAS, 0.5, 0.48, 0.3, Vector3(0.0, 1.1, 0.0))
	_kure(Yuzey.GOVDE, 0.47, Vector3(0.0, 1.26, 0.0))
	_bayrak(Vector3(0.0, 1.7, 0.0), 0.6)
	_golge(Vector2(1.35, 0.95))


## Fabrika: testere dişli çatılı salon ve iki baca.
func _fabrika() -> void:
	_kutu(Yuzey.TAS, Vector3(1.7, 0.6, 1.0), Vector3(-0.1, 0.3, 0.0))
	for i: int in 3:
		_kutu(Yuzey.GOVDE, Vector3(0.5, 0.2, 1.04), Vector3(-0.65 + i * 0.55, 0.68, 0.0), Vector3(0.0, 0.0, 0.42))
	for x: float in [-0.6, -0.1, 0.4]:
		_kutu(Yuzey.METAL, Vector3(0.28, 0.22, 0.04), Vector3(x, 0.34, 0.51))
	for z: float in [-0.25, 0.2]:
		_silindir(Yuzey.METAL, 0.16, 0.11, 1.5, Vector3(0.95, 0.75, z))
		_silindir(Yuzey.GOVDE, 0.14, 0.14, 0.12, Vector3(0.95, 1.42, z))
	_golge(Vector2(1.3, 0.8))


## Liman: taş rıhtım, ülke renginde konteynerler ve vinç.
func _liman() -> void:
	_kutu(Yuzey.TAS, Vector3(1.9, 0.16, 1.1), Vector3(0.0, 0.08, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(0.6, 0.28, 0.3), Vector3(-0.55, 0.3, 0.2))
	_kutu(Yuzey.METAL, Vector3(0.6, 0.28, 0.3), Vector3(-0.55, 0.3, -0.2))
	_kutu(Yuzey.GOVDE, Vector3(0.6, 0.28, 0.3), Vector3(-0.5, 0.58, 0.0))
	for yan: float in [-0.3, 0.3]:
		_kutu(Yuzey.METAL, Vector3(0.1, 1.3, 0.1), Vector3(0.3, 0.8, yan))
		_kutu(Yuzey.METAL, Vector3(0.1, 1.3, 0.1), Vector3(0.75, 0.8, yan))
	_kutu(Yuzey.GOVDE, Vector3(1.9, 0.14, 0.24), Vector3(0.6, 1.5, 0.0))
	_kutu(Yuzey.METAL, Vector3(0.3, 0.26, 0.34), Vector3(0.5, 1.3, 0.0))
	_kutu(Yuzey.METAL, Vector3(0.04, 0.6, 0.04), Vector3(1.35, 1.15, 0.0))
	_golge(Vector2(1.25, 0.8))


## Kale: mazgallı sur ve seviyesi kadar kule (en yükseği bayraklı).
func _kale(seviye: int) -> void:
	_kutu(Yuzey.TAS, Vector3(1.6, 0.55, 0.9), Vector3(0.0, 0.28, 0.0))
	for i: int in 5:
		for z: float in [-0.4, 0.4]:
			_kutu(Yuzey.TAS, Vector3(0.18, 0.16, 0.12), Vector3(-0.66 + i * 0.33, 0.63, z))
	_kutu(Yuzey.METAL, Vector3(0.3, 0.38, 0.05), Vector3(0.0, 0.2, 0.46))
	var yerler: Array[Vector3] = [Vector3(-0.8, 0.0, 0.2), Vector3(0.8, 0.0, 0.2), Vector3(0.0, 0.0, -0.4)]
	for i: int in seviye:
		var boy: float = 1.45 if i == 2 else 1.05
		_silindir(Yuzey.TAS, 0.28, 0.25, boy, yerler[i] + Vector3(0.0, boy * 0.5, 0.0))
		_silindir(Yuzey.GOVDE, 0.36, 0.02, 0.4, yerler[i] + Vector3(0.0, boy + 0.2, 0.0))
	var bayrakli: Vector3 = yerler[seviye - 1]
	_bayrak(bayrakli + Vector3(0.0, (1.45 if seviye == 3 else 1.05) + 0.35, 0.0), 0.45)
	_golge(Vector2(1.25, 0.75))


## Direk ve ülke renginde bayrak; `yer` direğin dibidir.
func _bayrak(yer: Vector3, boy: float) -> void:
	_silindir(Yuzey.METAL, 0.025, 0.025, boy, yer + Vector3(0.0, boy * 0.5, 0.0))
	_kutu(Yuzey.GOVDE, Vector3(0.42, 0.24, 0.03), yer + Vector3(0.22, boy - 0.12, 0.0))


## Namlu alevi: kendinden ışıklı, iki kat küre.
func _alev() -> ArrayMesh:
	var sekil: SphereMesh = SphereMesh.new()
	sekil.radius = 0.24
	sekil.height = 0.36
	sekil.radial_segments = 8
	sekil.rings = 4
	var arac: SurfaceTool = _araclar[Yuzey.GOVDE]
	arac.append_from(sekil, 0, Transform3D(Basis.IDENTITY, Vector3.ZERO))
	var m: ArrayMesh = arac.commit()
	var malzeme: StandardMaterial3D = StandardMaterial3D.new()
	malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malzeme.albedo_color = ALEV_RENGI
	m.surface_set_material(0, malzeme)
	return m


## Şişirilmiş arka yüzlerden koyu kontur.
static func _kontur() -> StandardMaterial3D:
	var malzeme: StandardMaterial3D = StandardMaterial3D.new()
	malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malzeme.cull_mode = BaseMaterial3D.CULL_FRONT
	malzeme.albedo_color = KONTUR_RENGI
	malzeme.grow = true
	malzeme.grow_amount = KONTUR_KALINLIGI
	return malzeme


func _bitir() -> ArrayMesh:
	var sonuc: ArrayMesh = ArrayMesh.new()
	for yuzey: int in Yuzey.size():
		var once: int = sonuc.get_surface_count()
		_araclar[yuzey].commit(sonuc)
		if sonuc.get_surface_count() == once:
			continue  # Bu modelde o yüzey yok (ör. uçağın gölgesi).
		var malzeme: StandardMaterial3D = StandardMaterial3D.new()
		malzeme.roughness = 0.75
		match yuzey:
			Yuzey.GOVDE:
				# Renk MultiMesh örneğinden (ülke rengi) gelir.
				malzeme.vertex_color_use_as_albedo = true
				malzeme.vertex_color_is_srgb = true
				malzeme.next_pass = _kontur()
			Yuzey.METAL:
				malzeme.albedo_color = METAL_RENGI
				malzeme.next_pass = _kontur()
			Yuzey.TEN:
				malzeme.albedo_color = TEN_RENGI
			Yuzey.TAS:
				malzeme.albedo_color = TAS_RENGI
				malzeme.next_pass = _kontur()
			Yuzey.GOLGE:
				malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				malzeme.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				malzeme.albedo_color = GOLGE_RENGI
		sonuc.surface_set_material(once, malzeme)
	return sonuc
