class_name YolBulucu
extends AStar2D
## Bölgeler arasında, saat cinsinden süreye göre en hızlı yolu bulur.
##
## Kara komşuluğu geçişi, iki bölgenin yerleri (Bolge.konum) arasındaki mesafeyle orantılıdır
## (alt ve üst sınırla); böylece sık bölgeli ülkelerde yürümek anlamsızca yavaşlamaz. Deniz
## yolu da mesafeyle orantılıdır ama taban süresi yüzünden belirgin biçimde daha yavaştır (bkz. TASARIM.md 7. Birlikler, data/balance.json → "hareket").
## en_kisa_yol() yalnızca coğrafyaya bakar; izinli_yol() verilen ülkelerin toprağından çıkmaz
## (askerin nereden geçebileceğini Oyun.birlikleri_yurut söyler).

const DENGE_DOSYASI: String = "res://data/balance.json"

var _bolge_id: Dictionary[String, int] = {}
var _id_bolge: PackedStringArray = PackedStringArray()
## (küçük sıra, büyük sıra) -> saat.
var _saat: Dictionary[Vector2i, float] = {}
var _bolgeler: Array[Bolge] = []
var _deniz_taban_saat: float = 48.0
var _deniz_saat_birim_basi: float = 1.5
## izinli_yol() araması sürerken: toprağından geçilebilen ülkeler ve hedefin sırası.
var _gecilebilir: Dictionary[String, bool] = {}
var _hedef_sira: int = -1


static func kur(dunya: Dunya) -> YolBulucu:
	var ayarlar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("hareket", {})
	var kara_saat_birim_basi: float = float(ayarlar.get("kara_saat_birim_basi", 0.33))
	var kara_asgari_saat: float = float(ayarlar.get("kara_asgari_saat", 8.0))
	var kara_azami_saat: float = float(ayarlar.get("kara_azami_saat", 48.0))
	var deniz_taban_saat: float = float(ayarlar.get("deniz_taban_saat", 48.0))
	var deniz_saat_birim_basi: float = float(ayarlar.get("deniz_saat_birim_basi", 1.5))
	# Arazi: dağa ya da çöle girip çıkmak yavaştır (iki ucun büyük çarpanı).
	var arazi_ayari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("arazi", {})
	var arazi_carpani: Dictionary = {"duz": 1.0, "dag": float(arazi_ayari.get("dag_hareket", 1.5)),
		"col": float(arazi_ayari.get("col_hareket", 1.2))}

	var yb: YolBulucu = YolBulucu.new()
	yb._deniz_taban_saat = deniz_taban_saat
	yb._deniz_saat_birim_basi = deniz_saat_birim_basi
	yb._bolgeler = dunya.bolge_listesi
	for i: int in dunya.bolge_listesi.size():
		var bolge: Bolge = dunya.bolge_listesi[i]
		yb._id_bolge.append(bolge.id)
		yb._bolge_id[bolge.id] = i
		yb.add_point(i, bolge.konum)

	for bolge: Bolge in dunya.bolge_listesi:
		var a: int = yb._bolge_id[bolge.id]
		for komsu_id: String in bolge.kara_komsulari:
			var mesafe: float = bolge.konum.distance_to(dunya.bolgeler[komsu_id].konum)
			var carpan: float = maxf(float(arazi_carpani[dunya.arazi_turu(bolge.id)]),
					float(arazi_carpani[dunya.arazi_turu(komsu_id)]))
			yb._baglanti_ekle(a, yb._bolge_id[komsu_id],
					clampf(mesafe * kara_saat_birim_basi, kara_asgari_saat, kara_azami_saat) * carpan)
		for komsu_id: String in bolge.deniz_gecisleri:
			var komsu: Bolge = dunya.bolgeler[komsu_id]
			var uzaklik: float = bolge.konum.distance_to(komsu.konum)
			yb._baglanti_ekle(a, yb._bolge_id[komsu_id], deniz_taban_saat + uzaklik * deniz_saat_birim_basi)
	return yb


## İki bölge arasındaki en hızlı yolun bölge id listesi (başlangıç ve bitiş dahil).
## Yol yoksa (dünya verisi tek parça olduğu için pratikte olmamalı) boş dizi döner.
func en_kisa_yol(bolge_a: String, bolge_b: String) -> Array[String]:
	if not _bolge_id.has(bolge_a) or not _bolge_id.has(bolge_b):
		return []
	var siralar: PackedInt64Array = get_id_path(_bolge_id[bolge_a], _bolge_id[bolge_b])
	var sonuc: Array[String] = []
	for sira: int in siralar:
		sonuc.append(_id_bolge[sira])
	return sonuc


## en_kisa_yol() gibi, ama ara bölgelerin sahibi `gecilebilir` ülkelerden biri olmalıdır (başlangıç ve
## hedef kimin olursa olsun). Böyle bir yol yoksa boş dizi döner.
func izinli_yol(bolge_a: String, bolge_b: String, gecilebilir: Dictionary[String, bool]) -> Array[String]:
	_gecilebilir = gecilebilir
	_hedef_sira = _bolge_id.get(bolge_b, -1)
	neighbor_filter_enabled = true
	var yol: Array[String] = en_kisa_yol(bolge_a, bolge_b)
	neighbor_filter_enabled = false
	return yol


## İki bölge arasındaki en hızlı yolun toplam süresi (saat). Yol yoksa -1 döner.
func en_kisa_sure(bolge_a: String, bolge_b: String) -> float:
	if bolge_a == bolge_b:
		return 0.0
	var yol: Array[String] = en_kisa_yol(bolge_a, bolge_b)
	if yol.is_empty():
		return -1.0
	return yol_suresi(yol)


## en_kisa_yol()'un döndürdüğü bir yolun toplam süresi (saat). Yolu zaten bulmuş olan
## çağıran, aramayı ikinci kez yaptırmamak için bunu kullanır.
func yol_suresi(yol: Array[String]) -> float:
	var toplam: float = 0.0
	for i: int in yol.size() - 1:
		toplam += _compute_cost(_bolge_id[yol[i]], _bolge_id[yol[i + 1]])
	return toplam


## İki bölge arasındaki tek adımın süresi (saat). Aralarında bağlantı yoksa deniz nakliyesidir
## (bkz. Oyun._nakliye_yolu); bilinmeyen bölgede 0.
func adim_suresi(bolge_a: String, bolge_b: String) -> float:
	if not _bolge_id.has(bolge_a) or not _bolge_id.has(bolge_b):
		return 0.0
	var a: int = _bolge_id[bolge_a]
	var b: int = _bolge_id[bolge_b]
	if not _saat.has(Vector2i(mini(a, b), maxi(a, b))):
		return _deniz_taban_saat + _bolgeler[a].konum.distance_to(_bolgeler[b].konum) * _deniz_saat_birim_basi
	return _compute_cost(a, b)


## Verilen bölgeleri (geçilemez) ve bölge çiftleri arasındaki bağlantıları geçici olarak kapatır;
## geri_ac() için gereken kaydı döndürür (ör. düşmanın tuttuğu geçitler, bkz. Oyun.birlikleri_yurut).
func gecici_kapat(bolgeler: Array[String], ciftler: Array[Vector2i]) -> Dictionary:
	var kapatilan_noktalar: Array[int] = []
	for bolge_id: String in bolgeler:
		if _bolge_id.has(bolge_id) and not is_point_disabled(_bolge_id[bolge_id]):
			set_point_disabled(_bolge_id[bolge_id], true)
			kapatilan_noktalar.append(_bolge_id[bolge_id])
	var kapatilan_baglantilar: Array[Vector2i] = []
	for cift: Vector2i in ciftler:
		if are_points_connected(cift.x, cift.y):
			disconnect_points(cift.x, cift.y)
			kapatilan_baglantilar.append(cift)
	return {"noktalar": kapatilan_noktalar, "baglantilar": kapatilan_baglantilar}


func geri_ac(kayit: Dictionary) -> void:
	for nokta: int in (kayit.get("noktalar", []) as Array):
		set_point_disabled(nokta, false)
	for cift: Vector2i in (kayit.get("baglantilar", []) as Array):
		connect_points(cift.x, cift.y)


## İki bölgenin YolBulucu'daki sıra çifti (bölge yoksa (-1, -1)).
func bolge_cifti(bolge_a: String, bolge_b: String) -> Vector2i:
	if not _bolge_id.has(bolge_a) or not _bolge_id.has(bolge_b):
		return Vector2i(-1, -1)
	return Vector2i(_bolge_id[bolge_a], _bolge_id[bolge_b])


func _baglanti_ekle(a: int, b: int, saat: float) -> void:
	if not are_points_connected(a, b):
		connect_points(a, b)
	_saat[Vector2i(mini(a, b), maxi(a, b))] = saat


## izinli_yol() sırasında true dönen komşu atlanır.
func _filter_neighbor(_from_id: int, neighbor_id: int) -> bool:
	return neighbor_id != _hedef_sira and not _gecilebilir.has(_bolgeler[neighbor_id].sahip)


## AStar2D'nin varsayılan (iki nokta arası Öklid uzaklığı) maliyetini, gerçek saat
## cinsinden süreyle değiştirir.
func _compute_cost(from_id: int, to_id: int) -> float:
	return _saat.get(Vector2i(mini(from_id, to_id), maxi(from_id, to_id)), 1.0)


## Her zaman 0 döner: kıyaslama için kullanılan tahmini maliyet gerçek maliyeti hiçbir
## zaman aşmamalı (admissible heuristic); saatler coğrafi uzaklıkla orantılı olmadığından
## (alt sınır ve deniz yolunun taban süresi yüzünden) güvenli tek seçenek budur.
func _estimate_cost(_from_id: int, _to_id: int) -> float:
	return 0.0
