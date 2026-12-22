class_name HaritaZemini
extends Node2D
## Haritanın zemini: kara dolguları, göller, nehirler, bölge ve ülke sınırları, kıyılar.
##
## Ağlar (bkz. Geometri) bir kez ekran kartına gönderilir ve bir daha değişmez. Oyun ilerledikçe değişen
## her şey küçük bir "durum dokusu"ndadır; her bölgenin bir sütunu vardır:
## - 0. satır: dolgu rengi,
## - 1. satır: sahibinin numarası (kırmızı ve yeşil), savaş sisi (mavi), vurgu (opaklık).
## Sınırın ülke sınırı mı bölge sınırı mı olduğuna gölgelendirici, iki yandaki sahip numaralarına bakarak
## karar verir. Bu yüzden bir bölge el değiştirince yalnızca iki piksel yazılır; harita yeniden kurulmaz.
##
## İki ayrıntı düzeyi vardır: uzaktan sadeleştirilmiş ağ, yakından ayrıntılı ve parçalara bölünmüş ağ
## (ekran dışındaki parçaları Godot çizmez).

const KARA: Shader = preload("res://scripts/gorsel/kara.gdshader")
const SINIR: Shader = preload("res://scripts/gorsel/sinir.gdshader")
const NEHIR: Shader = preload("res://scripts/gorsel/nehir.gdshader")
const KABARTMA: Texture2D = preload("res://assets/relief.png")

## Bu yakınlığın altında sadeleştirilmiş (uzak) ağ çizilir.
const UZAK_SINIRI: float = 1.25
## Çizgiler gölgelendiricide açıldığı için parçaların çizim alanı bu kadar büyütülür (harita birimi).
const PARCA_PAYI: float = 24.0

## Uzaktan bakınca küçük ülkeler çizgilerin altında kaybolmasın diye çizgi ve bant incelir.
const UZAK_ULKE_CIZGISI: float = 1.3
const ULKE_CIZGISI: float = 2.3
const UZAK_ULKE_BANDI: float = 4.5
const ULKE_BANDI: float = 15.0
const UZAK_KIYI_BANDI: float = 2.5
const KIYI_BANDI: float = 9.0
const BOLGE_SINIRI_OPAKLIGI: float = 0.42
## Savaş sisi altındaki bölgenin rengi bu oranda griye çekilir ve bu kadar ışığı kalır: görünen yerden
## koyudur ama ülkeler renklerinden yine tanınır.
const SIS_GRILIGI: float = 0.18
const SIS_ISIGI: float = 0.78

enum Vurgu { YOK, KARA_KOMSUSU, DENIZ_KOMSUSU, SECILI }

## Aynı ağlar oyun haritasında, oyun tekrarında ve sahne yeniden yüklenince kullanılır.
static var _aglar: Dictionary = {}

var _adet: int = 0
var _veri: PackedByteArray = PackedByteArray()
var _resim: Image = null
var _doku: ImageTexture = null
var _degisti: bool = true
var _kara: ShaderMaterial = null
var _sinir: ShaderMaterial = null
var _kiyi: ShaderMaterial = null
var _nehir: ShaderMaterial = null
var _yakin_dugumler: Array[Node2D] = []
var _uzak_dugumler: Array[Node2D] = []
var _goller: Node2D = null
var _yakinlik: float = 1.0


func kur(geometri: Geometri, boyut: Vector2) -> void:
	_adet = geometri.etiketler.size()
	_veri.resize(_adet * 2 * 4)
	_veri.fill(255)
	for i: int in _adet:
		_sahip_baytlarini_yaz(i, 0)
		_veri[(_adet + i) * 4 + 2] = 0
	_resim = Image.create_from_data(_adet, 2, false, Image.FORMAT_RGBA8, _veri)
	_doku = ImageTexture.create_from_image(_resim)

	_kara = _malzeme(KARA)
	_kara.set_shader_parameter("kabartma", KABARTMA)
	_kara.set_shader_parameter("harita_boyutu", boyut)
	_kara.set_shader_parameter("kara_vurgusu", Color(HaritaGorunumu.KARA_KOMSUSU_RENGI, HaritaGorunumu.VURGU_OPAKLIGI))
	_kara.set_shader_parameter("deniz_vurgusu", Color(HaritaGorunumu.DENIZ_GECISI_RENGI, HaritaGorunumu.VURGU_OPAKLIGI))
	_kara.set_shader_parameter("secim_vurgusu", Color(HaritaGorunumu.SECIM_ISIGI_RENGI, HaritaGorunumu.SECIM_ISIGI_OPAKLIGI))
	_kara.set_shader_parameter("sis_griligi", SIS_GRILIGI)
	_sinir = _malzeme(SINIR)
	_kiyi = _malzeme(SINIR)
	_kiyi.set_shader_parameter("kiyi", true)
	for malzeme: ShaderMaterial in [_kara, _sinir, _kiyi]:
		malzeme.set_shader_parameter("sis_isigi", SIS_ISIGI)
	_nehir = _malzeme(NEHIR)

	if _aglar.is_empty():
		_aglar = {
			"yakin": _duzeyi_kur(geometri.yakin), "uzak": _duzeyi_kur(geometri.uzak),
			"goller": _duzeyi_kur(geometri.goller), "nehirler": _aglari_kur(geometri.nehirler),
		}
	# Çizim sırası: dolgular, göller, nehirler, bölge ve ülke sınırları, kıyılar.
	_yakin_dugumler.append(_katman("Dolgu", _aglar["yakin"]["dolgu"], _kara))  # metin-degil
	_uzak_dugumler.append(_katman("UzakDolgu", _aglar["uzak"]["dolgu"], _kara))
	_goller = _katman("Goller", _aglar["goller"]["dolgu"], null)  # metin-degil
	_katman("Nehirler", _aglar["nehirler"], _nehir)  # metin-degil
	_yakin_dugumler.append(_katman("Sinirlar", _aglar["yakin"]["kara_siniri"], _sinir))  # metin-degil
	_uzak_dugumler.append(_katman("UzakSinirlar", _aglar["uzak"]["kara_siniri"], _sinir))
	_yakin_dugumler.append(_katman("Kiyilar", _aglar["yakin"]["kiyi"], _kiyi))  # metin-degil
	_uzak_dugumler.append(_katman("UzakKiyilar", _aglar["uzak"]["kiyi"], _kiyi))
	yakinligi_ayarla(_yakinlik)


# --- Durum dokusu ------------------------------------------------------------------

func rengi_yaz(sira: int, renk: Color) -> void:
	_veri[sira * 4] = renk.r8
	_veri[sira * 4 + 1] = renk.g8
	_veri[sira * 4 + 2] = renk.b8
	_degisti = true


## `sahip`, ülkelere verilen herhangi bir ayırt edici numaradır (0-65535).
func sahibi_yaz(sira: int, sahip: int) -> void:
	_sahip_baytlarini_yaz(sira, sahip)
	_degisti = true


func sisi_yaz(sira: int, sisli: bool) -> void:
	_veri[(_adet + sira) * 4 + 2] = 255 if sisli else 0
	_degisti = true


func vurguyu_yaz(sira: int, vurgu: Vurgu) -> void:
	_veri[(_adet + sira) * 4 + 3] = 255 - vurgu
	_degisti = true


## Yazılan değişiklikleri ekran kartına gönderir (değişiklik yoksa bir şey yapmaz).
func uygula() -> void:
	if not _degisti:
		return
	_degisti = false
	_resim.set_data(_adet, 2, false, Image.FORMAT_RGBA8, _veri)
	_doku.update(_resim)


## Bölgenin ekranda görünen (kabartma dışında) rengi: dolgusu, sis altındaysa koyulaşmış olarak.
## Üstüne yazılan adların mürekkebi buna göre seçilir (kara.gdshader'daki sisle aynı hesap).
func gorunen_rengi(sira: int) -> Color:
	var renk: Color = Color8(_veri[sira * 4], _veri[sira * 4 + 1], _veri[sira * 4 + 2])
	if _veri[(_adet + sira) * 4 + 2] == 0:
		return renk
	var gri: float = renk.r * 0.299 + renk.g * 0.587 + renk.b * 0.114
	return (renk.lerp(Color(gri * 0.8, gri * 0.9, gri * 1.08), SIS_GRILIGI) * SIS_ISIGI).clamp()


func _sahip_baytlarini_yaz(sira: int, sahip: int) -> void:
	_veri[(_adet + sira) * 4] = sahip & 255
	_veri[(_adet + sira) * 4 + 1] = sahip >> 8


# --- Görünüm -----------------------------------------------------------------------

func yakinligi_ayarla(yakinlik: float) -> void:
	_yakinlik = yakinlik
	var uzaktan: bool = yakinlik < UZAK_SINIRI
	for dugum: Node2D in _yakin_dugumler:
		dugum.visible = not uzaktan
	for dugum: Node2D in _uzak_dugumler:
		dugum.visible = uzaktan
	for malzeme: ShaderMaterial in [_kara, _sinir, _kiyi, _nehir]:
		malzeme.set_shader_parameter("yakinlik", yakinlik)
	# Bölge ayrıntıları belirirken (HaritaGorunumu.BOLGE_BELIRME_SONU) çizgiler tam kalınlığına ulaşır.
	var t: float = smoothstep(0.5, HaritaGorunumu.BOLGE_BELIRME_SONU, yakinlik)
	_sinir.set_shader_parameter("ulke_kalinligi", lerpf(UZAK_ULKE_CIZGISI, ULKE_CIZGISI, t))
	_sinir.set_shader_parameter("bant_genisligi", lerpf(UZAK_ULKE_BANDI, ULKE_BANDI, t))
	_sinir.set_shader_parameter("bolge_opakligi", BOLGE_SINIRI_OPAKLIGI * HaritaGorunumu.bolge_gorunurlugu(yakinlik))
	_kiyi.set_shader_parameter("kiyi_banti", lerpf(UZAK_KIYI_BANDI, KIYI_BANDI, t))


## "Grafik: Yüksek / Düşük".
func ayrintiyi_ayarla(yuksek: bool) -> void:
	_kara.set_shader_parameter("ayrinti", 1.0 if yuksek else 0.0)


func temayi_ayarla(kagit_gucu: float, gol_rengi: Color, nehir_rengi: Color, kiyi_rengi: Color) -> void:
	_kara.set_shader_parameter("kagit_gucu", kagit_gucu)
	_goller.modulate = gol_rengi
	_nehir.set_shader_parameter("renk", nehir_rengi)
	_kiyi.set_shader_parameter("kiyi_cizgisi", kiyi_rengi)


# --- Ağlar --------------------------------------------------------------------------

func _malzeme(golgelendirici: Shader) -> ShaderMaterial:
	var malzeme: ShaderMaterial = ShaderMaterial.new()
	malzeme.shader = golgelendirici
	malzeme.set_shader_parameter("durum", _doku)
	return malzeme


func _katman(ad: String, aglar: Array, malzeme: Material) -> Node2D:
	var katman: Node2D = Node2D.new()
	katman.name = ad
	add_child(katman)
	for ag: ArrayMesh in aglar:
		var dugum: MeshInstance2D = MeshInstance2D.new()
		dugum.mesh = ag
		dugum.material = malzeme
		katman.add_child(dugum)
		# Çizgiler köşelerinin dışına açılır: ekran dışı denetimi bunu hesaba katsın.
		var kutu: AABB = ag.get_aabb()
		RenderingServer.canvas_item_set_custom_rect(dugum.get_canvas_item(), true,
				Rect2(kutu.position.x, kutu.position.y, kutu.size.x, kutu.size.y).grow(PARCA_PAYI))
	return katman


static func _duzeyi_kur(duzey: Dictionary) -> Dictionary:
	var sonuc: Dictionary = {}
	for katman: String in duzey:
		sonuc[katman] = _aglari_kur(duzey[katman])
	return sonuc


static func _aglari_kur(parcalar: Array) -> Array:
	var sonuc: Array = []
	for parca: Dictionary in parcalar:
		sonuc.append(ag_kur(parca["kose"], parca.get("yon", PackedVector2Array()), parca["bilgi"],
				parca.get("indis", PackedInt32Array())))
	return sonuc


## Köşelerden ağ: `indisler` boşsa köşeler üçgen şeridi sırasındadır (çizgiler), değilse üçgen listesi.
static func ag_kur(koseler: PackedVector2Array, yonler: PackedVector2Array, bilgiler: PackedByteArray,
		indisler: PackedInt32Array = PackedInt32Array()) -> ArrayMesh:
	if koseler.is_empty():
		return null
	var diziler: Array = []
	diziler.resize(Mesh.ARRAY_MAX)
	diziler[Mesh.ARRAY_VERTEX] = koseler
	diziler[Mesh.ARRAY_CUSTOM0] = bilgiler
	if not yonler.is_empty():
		diziler[Mesh.ARRAY_TEX_UV] = yonler
	if not indisler.is_empty():
		diziler[Mesh.ARRAY_INDEX] = indisler
	var ag: ArrayMesh = ArrayMesh.new()
	ag.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP if indisler.is_empty() else Mesh.PRIMITIVE_TRIANGLES,
			diziler, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return ag
