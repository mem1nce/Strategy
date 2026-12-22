class_name Geometri
extends RefCounted
## Haritanın ayrıntılı geometrisi: bölgelerin kıyıları ve sınırları, göller, nehirler
## (data/geometry.json ← tools/ayrinti_uret.py; TASARIM.md 2 ve 3).
##
## Oyunun kuralları buna bağlı değildir (komşuluk, nüfus ve yol süreleri data/regions.json'dadır);
## burası yalnızca haritanın nasıl göründüğünü ve bir noktanın hangi bölgeye düştüğünü bilir. Üçgenler
## ve çizgi ağları önceden hesaplanmıştır: görsel katman dizileri olduğu gibi ekran kartına gönderir.
## Geometri hiç değişmediği için bir kez okunur, sonra aynı nesne paylaşılır.

const DOSYA: String = "res://data/geometry.json"
const SURUM: int = 1
## Bir bölgenin "momentler"deki değer sayısı: alan, ∫x, ∫y, ∫x², ∫y², ∫xy (ülke adını yerleştirmek için).
const MOMENT_SAYISI: int = 6

static var _paylasilan: Geometri = null

## İki ayrıntı düzeyi: {"dolgu", "kara_siniri", "kiyi"} → parça listeleri. Bir parça, haritanın bir
## karesindeki ağdır: "kose" (PackedVector2Array), "bilgi" (köşe başına 4 bayt), dolguda "indis",
## çizgilerde "yon" (çizgiye dik gönye yönü; köşeler üçgen şeridi sırasındadır).
var yakin: Dictionary = {}
var uzak: Dictionary = {}
var goller: Dictionary = {}
var nehirler: Array = []
## Bölge sırasıyla: adın ve kartların çizileceği nokta, momentler.
var etiketler: PackedVector2Array = PackedVector2Array()
var momentler: PackedFloat64Array = PackedFloat64Array()
## Bütün toprak parçaları, büyükten küçüğe (küçük olan dokunmada önce bakılır).
var cokgenler: Array[Cokgen] = []
## Bölge sırası → o bölgenin toprak parçaları (büyükten küçüğe) ve sınırlarının `sinirlar`daki sıraları.
var bolge_cokgenleri: Array[Array] = []
var bolge_sinirlari: Array[PackedInt32Array] = []
var sinirlar: Array[Sinir] = []


## Geometriyi okur (ilk çağrıda) ya da okunmuş olanı verir. `bolge_idleri`, data/regions.json'daki
## sıradır; dosya başka bir dünyadan üretilmişse hata yazar ve null döner.
static func yukle(bolge_idleri: PackedStringArray) -> Geometri:
	if _paylasilan == null:
		_paylasilan = _oku(bolge_idleri)
	return _paylasilan


static func _oku(bolge_idleri: PackedStringArray) -> Geometri:
	var veri: Dictionary = VeriOkuyucu.sozluk_oku(DOSYA)
	if veri.is_empty():
		return null
	if int(veri.get("surum", 0)) != SURUM or PackedStringArray(veri.get("bolgeler", [])) != bolge_idleri:
		push_error("%s bu dünyaya ait değil: python tools/ayrinti_uret.py çalıştırılmalı." % DOSYA)
		return null
	var g: Geometri = Geometri.new()
	g.yakin = _duzey(veri["yakin"])
	g.uzak = _duzey(veri["uzak"])
	g.goller = _duzey(veri["goller"])
	g.nehirler = _parcalar(veri["nehirler"])
	g.etiketler = _baytlar(veri["etiketler"]).to_vector2_array()
	g.momentler = _baytlar(veri["momentler"]).to_float64_array()
	g._cokgenleri_kur(_baytlar(veri["cokgenler"]).to_int32_array(),
			_baytlar(veri["cokgen_kutulari"]).to_float32_array(), bolge_idleri)
	g._sinirlari_kur(_baytlar(veri["sinirlar"]).to_int32_array(), bolge_idleri)
	return g


static func _duzey(veri: Dictionary) -> Dictionary:
	var sonuc: Dictionary = {}
	for katman: String in veri:
		sonuc[katman] = _parcalar(veri[katman])
	return sonuc


static func _parcalar(liste: Array) -> Array:
	var sonuc: Array = []
	for parca: Dictionary in liste:
		var p: Dictionary = {"kose": _baytlar(parca["kose"]).to_vector2_array(), "bilgi": _baytlar(parca["bilgi"])}
		if parca.has("yon"):
			p["yon"] = _baytlar(parca["yon"]).to_vector2_array()
		if parca.has("indis"):
			p["indis"] = _baytlar(parca["indis"]).to_int32_array()
		sonuc.append(p)
	return sonuc


## [bayt sayısı, base64(deflate)] → ham baytlar.
static func _baytlar(deger: Array) -> PackedByteArray:
	return Marshalls.base64_to_raw(str(deger[1])).decompress(int(deger[0]), FileAccess.COMPRESSION_DEFLATE)


## Kayıt: bölge, dolgu parçası, ilk köşe, dış halkanın köşe sayısı. Kutu: x, y, genişlik, yükseklik, alan.
func _cokgenleri_kur(kayitlar: PackedInt32Array, kutular: PackedFloat32Array, bolge_idleri: PackedStringArray) -> void:
	for i: int in bolge_idleri.size():
		bolge_cokgenleri.append([])
	@warning_ignore("integer_division")
	for i: int in kayitlar.size() / 4:
		var bolge: int = kayitlar[i * 4]
		var ilk: int = kayitlar[i * 4 + 2]
		var cokgen: Cokgen = Cokgen.new()
		cokgen.bolge_id = bolge_idleri[bolge]
		cokgen.noktalar = (yakin["dolgu"][kayitlar[i * 4 + 1]]["kose"] as PackedVector2Array).slice(ilk,
				ilk + kayitlar[i * 4 + 3])
		cokgen.sinir_kutusu = Rect2(kutular[i * 5], kutular[i * 5 + 1], kutular[i * 5 + 2], kutular[i * 5 + 3])
		cokgen.alan = kutular[i * 5 + 4]
		cokgenler.append(cokgen)
		bolge_cokgenleri[bolge].append(cokgen)
	cokgenler.sort_custom(func(a: Cokgen, b: Cokgen) -> bool: return a.alan > b.alan)


## Kayıt: a, b (kıyıda -1), çizgi ağının parçası, ilk köşe, köşe sayısı.
func _sinirlari_kur(kayitlar: PackedInt32Array, bolge_idleri: PackedStringArray) -> void:
	bolge_sinirlari.resize(bolge_idleri.size())
	@warning_ignore("integer_division")
	for i: int in kayitlar.size() / 5:
		var sinir: Sinir = Sinir.new()
		sinir.a_sira = kayitlar[i * 5]
		sinir.b_sira = kayitlar[i * 5 + 1]
		sinir.a = bolge_idleri[sinir.a_sira]
		sinir.b = "" if sinir.b_sira < 0 else bolge_idleri[sinir.b_sira]
		sinir.parca = kayitlar[i * 5 + 2]
		sinir.ilk = kayitlar[i * 5 + 3]
		sinir.adet = kayitlar[i * 5 + 4]
		bolge_sinirlari[sinir.a_sira].append(i)
		if sinir.b_sira >= 0:
			bolge_sinirlari[sinir.b_sira].append(i)
		sinirlar.append(sinir)
