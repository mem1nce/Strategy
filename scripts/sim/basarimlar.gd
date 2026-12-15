class_name Basarimlar
extends RefCounted
## Başarımlar (TASARIM.md 8h). Tanımlar data/achievements.json'da; açılanlar oyunlar arasında
## kalıcıdır ve ayarlar gibi oyun kaydından ayrı bir JSON dosyasında (user://) durur.

const TANIM_DOSYASI: String = "res://data/achievements.json"
## Oyuncunun o oyundaki sayaçlarından (Oyun.sayaclar) okunan ölçüler; ötekiler oyun durumundan
## ölçülür (bkz. Gorevler.olc).
const SAYAC_OLCULERI: Array[String] = ["ele_gecirilen", "teslim_alinan", "sartli_baris", "isyan_bastirilan", "zafer"]

## Açılan başarımların dosyası. Sınamalar bunu ayrı bir dosyaya çevirir (bkz. tests/calistirici.gd).
static var dosya: String = "user://basarimlar.json"
## Başarım id'si -> açıldığı tarih ("2026-11-30").
static var acilanlar: Dictionary[String, String] = {}
static var _tanimlar: Array[Dictionary] = []
static var _dil: String = ""


static func tanimlar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _tanimlar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_tanimlar.clear()
		for t: Dictionary in (VeriOkuyucu.sozluk_oku(TANIM_DOSYASI).get("basarimlar", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


## Oyunun durumuna göre yeni açılan başarımları işaretler, dosyaya yazar ve döndürür.
static func denetle(oyun: Oyun) -> Array[Dictionary]:
	var yeniler: Array[Dictionary] = []
	var ulke_id: String = oyun.oyuncu_ulkesi
	# Özel kurallarla oynanan oyunda başarım açılmaz (TASARIM 5d).
	if ulke_id == "" or oyun.ozel_kurallar_var_mi() or oyun.duzen.var_mi():
		return yeniler
	for t: Dictionary in tanimlar():
		var id: String = t["id"]
		if acilanlar.has(id):
			continue
		var olcu: String = t["olcu"]
		var deger: float = float(oyun.sayaclar.get(olcu, 0)) if olcu in SAYAC_OLCULERI else Gorevler.olc(oyun, ulke_id, olcu)
		if olcu == "tamamlanan_gorev":
			deger = float(oyun.gorevler.tamamlanan)
		if deger >= float(t["deger"]):
			acilanlar[id] = Time.get_date_string_from_system()
			yeniler.append(t)
	if not yeniler.is_empty():
		kaydet()
	return yeniler


static func kaydet() -> void:
	var f: FileAccess = FileAccess.open(dosya, FileAccess.WRITE)
	if f == null:
		push_error("Başarım dosyası yazılamadı: %s (hata %d)" % [dosya, FileAccess.get_open_error()])
		return
	f.store_string(JSON.stringify(acilanlar))
	f.close()


## Dosya yoksa ya da bozuksa hiç başarım açılmamış sayılır.
static func yukle() -> void:
	acilanlar = {}
	if not FileAccess.file_exists(dosya):
		return
	var ayristirici: JSON = JSON.new()
	if ayristirici.parse(FileAccess.get_file_as_string(dosya)) != OK or not ayristirici.data is Dictionary:
		push_warning("Başarım dosyası bozuk: %s" % dosya)
		return
	var veri: Dictionary = ayristirici.data
	for id: Variant in veri:
		acilanlar[str(id)] = str(veri[id])
