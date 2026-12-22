class_name KayitYoneticisi
extends RefCounted
## Oyunun durumunu user:// altına JSON dosyası olarak kaydeder ve yükler.
##
## Üç kayıt yuvası vardır (TASARIM 11); işlemler seçili yuvanın dosyasına (`kayit_dosyasi`) yapılır,
## yeni kayıt eskisinin üzerine yazılır. Dosyada bir sürüm
## numarası durur; okurken sürüm uyuşmazsa kayıt yok sayılır (oyun sıfırdan başlar).

## 2: tümen türleri, teknoloji ve tahkimat eklendi.
## 3: bölgeler daha ayrıntılı şehir verisiyle yeniden üretildi; bölge kimlikleri değişti, bu
## yüzden daha eski kayıtlar artık açılamaz (bkz. eski_kayit_mi).
## 4: savaş sisi tercihi eklendi. 3. sürüm kayıt açılınca sis açık sayılır.
## 5: ekonomi ve ticaret (bütçe, kaynaklar, limanlar, anlaşmalar, ambargolar, olaylar,
## tazminat). Eski kayıtta bu alanlar varsayılanla dolar.
## 6: şehir sayısı artırıldı; bölge kimlikleri yine değişti, daha eski kayıtlar açılamaz.
const SURUM: int = 6
## Açılabilen sürümler.
const ACILABILEN_SURUMLER: Array[int] = [6]

## Kayıt dosyasının yolu. Sınamalar bunu ayrı bir dosyaya çevirir ki oyuncunun gerçek
## kaydına dokunmasınlar (bkz. tests/calistirici.gd).
static var kayit_dosyasi: String = "user://kayit.json"
const YUVA_SAYISI: int = 3


## `yuva`nın dosyası: 1. yuva kökün kendisi (ör. kayit.json), diğerleri kayit_2.json, kayit_3.json.
## Kök, o anki `kayit_dosyasi`'ndan türer; böylece sınamaların ayrı dosyası da ayrı yuvalara bölünür.
static func yuva_dosyasi(yuva: int) -> String:
	var kok: String = kayit_dosyasi.trim_suffix(".json")
	for i: int in range(2, YUVA_SAYISI + 1):
		kok = kok.trim_suffix("_%d" % i)
	return kok + (".json" if yuva <= 1 else "_%d.json" % yuva)


## Seçili yuvayı değiştirir (sonraki kayıt ve yüklemeler o dosyaya).
static func yuvayi_sec(yuva: int) -> void:
	kayit_dosyasi = yuva_dosyasi(clampi(yuva, 1, YUVA_SAYISI))


## Yuvanın özeti: {"bos": bool, "eski": bool (açılamayan sürüm), "ulke": String, "saat": int, "kendi_ulke":
## Dictionary (oyuncunun kurduğu ülkenin tanımı; yoksa boş)}.
static func yuva_ozeti(yuva: int) -> Dictionary:
	var onceki: String = kayit_dosyasi
	kayit_dosyasi = yuva_dosyasi(yuva)
	var veri: Dictionary = _oku()
	kayit_dosyasi = onceki
	if veri.is_empty():
		return {"bos": true, "eski": false, "ulke": "", "saat": 0, "kendi_ulke": {}}
	return {"bos": false, "eski": not ACILABILEN_SURUMLER.has(int(veri.get("surum", -1))),
		"ulke": str(veri.get("oyuncu_ulkesi", "")), "saat": int((veri.get("zaman", {}) as Dictionary).get("toplam_saat", 0)),
		"kendi_ulke": (veri.get("duzen", {}) as Dictionary).get("ozel", {})}


## Yuvalardan herhangi birinde kayıt dosyası var mı?
static func hic_kayit_var_mi() -> bool:
	for yuva: int in range(1, YUVA_SAYISI + 1):
		if FileAccess.file_exists(yuva_dosyasi(yuva)):
			return true
	return false


static func kayit_var_mi() -> bool:
	return FileAccess.file_exists(kayit_dosyasi)


## Kayıt dosyası var, okunabiliyor ama sürümü açılamayacak kadar eskiyse true. Ana menü
## bunu "Bu kayıt eski bir sürüme ait" diye gösterir (bkz. main.gd).
static func eski_kayit_mi() -> bool:
	var veri: Dictionary = _oku()
	var surum: int = int(veri.get("surum", -1))
	return not veri.is_empty() and surum < SURUM and not ACILABILEN_SURUMLER.has(surum)


## Kayıt dosyasını siler (yoksa bir şey yapmaz). Ana menüdeki "Yeni oyun" ve "Ayarlar ->
## Kaydı sil" tarafından kullanılır.
static func sil() -> void:
	if kayit_var_mi():
		DirAccess.remove_absolute(kayit_dosyasi)


## `zaman_durumu`, Zaman.durumu_al()'ın döndürdüğü sözlüktür; KayitYoneticisi Zaman
## autoload'ına bağlı olmasın diye çağıran taraftan parametre olarak alınır.
static func kaydet(oyun: Oyun, zaman_durumu: Dictionary) -> void:
	var veri: Dictionary = oyun.kaydet_icin_veri()
	veri["surum"] = SURUM
	veri["zaman"] = zaman_durumu
	var dosya: FileAccess = FileAccess.open(kayit_dosyasi, FileAccess.WRITE)
	if dosya == null:
		push_error("Kayıt dosyası yazılamadı: %s (hata %d)" % [kayit_dosyasi, FileAccess.get_open_error()])
		return
	dosya.store_string(JSON.stringify(veri))
	dosya.close()


## Kayıt yoksa, okunamazsa ya da sürümü uyuşmazsa boş sözlük döner. Bulunursa
## `{"oyun_verisi": Dictionary, "zaman_durumu": Dictionary}` döner; `oyun_verisi`
## doğrudan `Oyun.kayittan_yukle()`'ye, `zaman_durumu` `Zaman.durumu_uygula()`'ya verilir.
static func yukle() -> Dictionary:
	var veri: Dictionary = _oku()
	if veri.is_empty():
		return {}
	if not ACILABILEN_SURUMLER.has(int(veri.get("surum", -1))):
		push_warning("Kayıt dosyasının sürümü (%s) bu oyunun sürümüyle (%d) uyuşmuyor, yok sayılıyor." % [
			str(veri.get("surum")), SURUM])
		return {}
	return {"oyun_verisi": veri, "zaman_durumu": veri.get("zaman", {})}


## Kayıt dosyasını JSON sözlüğü olarak okur; yoksa, okunamazsa ya da bozuksa boş sözlük.
static func _oku() -> Dictionary:
	if not kayit_var_mi():
		return {}
	var dosya: FileAccess = FileAccess.open(kayit_dosyasi, FileAccess.READ)
	if dosya == null:
		push_error("Kayıt dosyası okunamadı: %s (hata %d)" % [kayit_dosyasi, FileAccess.get_open_error()])
		return {}
	var ayristirici: JSON = JSON.new()
	if ayristirici.parse(dosya.get_as_text()) != OK or not ayristirici.data is Dictionary:
		push_error("Kayıt dosyası bozuk: %s" % ayristirici.get_error_message())
		return {}
	return ayristirici.data
