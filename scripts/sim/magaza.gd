class_name Magaza
extends RefCounted
## Mağaza (TASARIM.md 10e-2): ürünler, sahiplik ve kilitler. Ürünler data/store.json'da;
## sahiplik oyun kaydından ayrı bir dosyada durur. Para işi Odeme'nindir.

## Her şeyi açan ürün.
const PREMIUM: String = "tam_surum"
const URUN_DOSYASI: String = "res://data/store.json"
const GERCEK_DOSYA: String = "user://satin_alimlar.json"
## Deneme ödemesinin sahiplik dosyası; yayın sürümü bunu hiç okumaz.
const DENEME_DOSYASI: String = "user://deneme_satin_alimlar.json"

## Sahiplik dosyası. Sınamalar bunu ayrı bir dosyaya çevirir (bkz. tests/calistirici.gd).
static var dosya: String = GERCEK_DOSYA
static var odeme: Odeme = null
## Satış var mı? false yapılırsa bütün içerik herkese açılır ve mağaza hiç görünmez.
static var satis_acik: bool = true
## Sahip olunan ürün id'si -> true.
static var sahip_olunanlar: Dictionary[String, bool] = {}
static var _urunler: Array[Dictionary] = []
static var _dil: String = ""


## Açılışta bir kez: ödeme sağlayıcısını seçer ve sahipliği okur. Deneme ödemesi yalnızca hata
## ayıklama derlemesinde kullanılır; yayın sürümünde Google Play eklentisi yoksa mağaza kapalı kalır.
static func baslat() -> void:
	yukle()
	if OS.is_debug_build():
		odeme = DenemeOdeme.new()
		if dosya == GERCEK_DOSYA:
			dosya = DENEME_DOSYASI
		yukle()
	elif GooglePlayOdeme.var_mi():
		# Sahne yeniden kurulunca (ana menüye dönüş) bağlantı korunur.
		if odeme is GooglePlayOdeme:
			odeme.tazele()
		else:
			odeme = GooglePlayOdeme.new()
	else:
		odeme = Odeme.new()


static func urunler() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _urunler.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_urunler.clear()
		for u: Dictionary in (VeriOkuyucu.sozluk_oku(URUN_DOSYASI).get("urunler", []) as Array):
			_urunler.append(u)
	return _urunler


static func sahip_mi(urun_id: String) -> bool:
	return sahip_olunanlar.has(urun_id)


## `tur` ("senaryo", "tema", "mucadele", "ordu"…) içindeki öğe kullanılabilir mi: hiçbir ürün kilitlemiyorsa ya
## da açan ürünlerden biri alındıysa. Satış kapalıysa her şey açıktır.
static func acik_mi(tur: String, oge_id: String) -> bool:
	if not satis_acik:
		return true
	var kilitli: bool = false
	for u: Dictionary in urunler():
		if ((u.get("acar", {}) as Dictionary).get(tur, []) as Array).has(oge_id):
			if sahip_mi(str(u["id"])):
				return true
			kilitli = true
	return not kilitli


## Öğeyi açan ürünlerden en dar olanı (en az şey açan; ör. tam sürüm değil, paketin kendisi).
## Hiçbir ürün açmıyorsa (ücretsizse) boş sözlük.
static func paketi(tur: String, oge_id: String) -> Dictionary:
	var sonuc: Dictionary = {}
	var en_az: int = 0
	for u: Dictionary in urunler():
		var acar: Dictionary = u.get("acar", {})
		if not (acar.get(tur, []) as Array).has(oge_id):
			continue
		var sayi: int = 0
		for liste: Variant in acar.values():
			sayi += (liste as Array).size()
		if sonuc.is_empty() or sayi < en_az:
			sonuc = u
			en_az = sayi
	return sonuc


## Alınmamış ürünün açtığı her şey başka bir ürünle zaten açık mı? Böyle ürün satılmaz (oyuncu
## aynı içeriğe iki kez para vermesin).
static func zaten_acik_mi(urun: Dictionary) -> bool:
	var acar: Dictionary = urun.get("acar", {})
	if acar.is_empty() or sahip_mi(str(urun["id"])):
		return false
	for tur: String in acar:
		for id: Variant in (acar[tur] as Array):
			if not acik_mi(tur, str(id)):
				return false
	return true


## Ürünü kalıcı olarak oyuncuya verir. Yalnızca ödemesi tamamlanan ürün için Odeme çağırır.
static func sahiplik_ver(urun_id: String) -> void:
	for u: Dictionary in urunler():
		if u["id"] == urun_id:
			sahip_olunanlar[urun_id] = true
			kaydet()
			return
	push_error("Bilinmeyen ürün: %s" % urun_id)


## Sahipliği ödeme sağlayıcısının bildirdiği listeye eşitler; listede olmayan ürün düşer (ör. iade).
static func sahipligi_esitle(idler: Array[String]) -> void:
	var yeni: Dictionary[String, bool] = {}
	for u: Dictionary in urunler():
		if idler.has(str(u["id"])):
			yeni[str(u["id"])] = true
	if yeni != sahip_olunanlar:
		sahip_olunanlar = yeni
		kaydet()


static func premium_mu() -> bool:
	return sahip_mi(PREMIUM)


## Bu paketin içinde satılan başka ürünler (ör. koleksiyonun içindeki paketler).
static func icindekiler(urun: Dictionary) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for u: Dictionary in urunler():
		if u["id"] != urun["id"] and not (u["acar"] as Dictionary).is_empty() and _kapsar_mi(urun["acar"], u["acar"]):
			sonuc.append(u)
	return sonuc


static func _kapsar_mi(genis: Dictionary, dar: Dictionary) -> bool:
	for tur: String in dar:
		for id: Variant in (dar[tur] as Array):
			if not (genis.get(tur, []) as Array).has(id):
				return false
	return true


static func kaydet() -> void:
	GuvenliDosya.yaz(dosya, JSON.stringify(sahip_olunanlar.keys()))


## Dosya yoksa ya da bozuksa hiçbir ürün alınmamış sayılır.
static func yukle() -> void:
	sahip_olunanlar = {}
	if not FileAccess.file_exists(dosya):
		return
	var ayristirici: JSON = JSON.new()
	if ayristirici.parse(FileAccess.get_file_as_string(dosya)) != OK or not ayristirici.data is Array:
		push_warning("Satın alım dosyası bozuk: %s" % dosya)
		return
	for id: Variant in (ayristirici.data as Array):
		sahip_olunanlar[str(id)] = true
