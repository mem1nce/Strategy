extends SceneTree
## Headless sınama çalıştırıcısı.
##
## Çalıştırmak için (proje klasöründen):
##   Godot --headless --path . --script res://tests/calistirici.gd
## Yalnızca adında "haber" geçen sınama dosyaları: ... -- --yalniz haber
##
## Her sınama sınıfındaki "sina_" ile başlayan işlevler sırayla çağrılır. İşlev boş metin
## döndürürse sınama geçmiştir; aksi hâlde döndürdüğü metin hata açıklamasıdır.

const SINAMA_SINIFLARI: Array[Script] = [
	preload("res://tests/sim/dunya_testi.gd"),
	preload("res://tests/sim/takvim_testi.gd"),
	preload("res://tests/sim/zaman_testi.gd"),
	preload("res://tests/sim/ordu_kurucu_testi.gd"),
	preload("res://tests/sim/yol_bulucu_testi.gd"),
	preload("res://tests/sim/hareket_testi.gd"),
	preload("res://tests/sim/savas_testi.gd"),
	preload("res://tests/sim/muharebe_testi.gd"),
	preload("res://tests/sim/teslim_ve_baris_testi.gd"),
	preload("res://tests/sim/ekonomi_testi.gd"),
	preload("res://tests/sim/insa_testi.gd"),
	preload("res://tests/sim/yapay_zeka_testi.gd"),
	preload("res://tests/sim/yz_savas_testi.gd"),
	preload("res://tests/sim/kayit_testi.gd"),
	preload("res://tests/sim/guvenli_dosya_testi.gd"),
	preload("res://tests/sim/model_testi.gd"),
	preload("res://tests/sim/sonuc_testi.gd"),
	preload("res://tests/sim/siralama_testi.gd"),
	preload("res://tests/sim/bildirim_testi.gd"),
	preload("res://tests/sim/birlik_turu_testi.gd"),
	preload("res://tests/sim/teknoloji_testi.gd"),
	preload("res://tests/sim/tahkimat_testi.gd"),
	preload("res://tests/sim/savas_sisi_testi.gd"),
	preload("res://tests/sim/ayarlar_testi.gd"),
	preload("res://tests/sim/bonus_testi.gd"),
	preload("res://tests/sim/bicim_testi.gd"),
	preload("res://tests/sim/butce_testi.gd"),
	preload("res://tests/sim/piyasa_testi.gd"),
	preload("res://tests/sim/ticaret_testi.gd"),
	preload("res://tests/sim/olay_testi.gd"),
	preload("res://tests/sim/diplomasi_testi.gd"),
	preload("res://tests/sim/donanma_testi.gd"),
	preload("res://tests/sim/rehber_testi.gd"),
	preload("res://tests/sim/arazi_testi.gd"),
	preload("res://tests/sim/baris_testi.gd"),
	preload("res://tests/sim/karar_testi.gd"),
	preload("res://tests/sim/dil_testi.gd"),
	preload("res://tests/sim/insan_gucu_testi.gd"),
	preload("res://tests/sim/gorev_testi.gd"),
	preload("res://tests/sim/senaryo_testi.gd"),
	preload("res://tests/sim/hava_testi.gd"),
	preload("res://tests/sim/magaza_testi.gd"),
	preload("res://tests/sim/zorluk_testi.gd"),
	preload("res://tests/sim/haber_testi.gd"),
	preload("res://tests/sim/mucadele_testi.gd"),
	preload("res://tests/sim/ozel_kurallar_testi.gd"),
	preload("res://tests/sim/tekrar_testi.gd"),
	preload("res://tests/sim/sefer_testi.gd"),
	preload("res://tests/sim/harita_duzeni_testi.gd"),
	preload("res://tests/sim/gorunum_paketi_testi.gd"),
	preload("res://tests/sim/tecrube_testi.gd"),
	preload("res://tests/sim/komutan_testi.gd"),
	preload("res://tests/sim/kukla_testi.gd"),
	preload("res://tests/sim/kayit_yuvasi_testi.gd"),
	preload("res://tests/sim/politika_testi.gd"),
	preload("res://tests/sim/altyapi_testi.gd"),
	preload("res://tests/sim/istihbarat_testi.gd"),
	preload("res://tests/sim/ozgun_testi.gd"),
	preload("res://tests/sim/gunluk_mucadele_testi.gd"),
	preload("res://tests/sim/geometri_testi.gd"),
	preload("res://tests/sim/menu_testi.gd"),
]


## Sınamaların kullandığı kayıt dosyası; oyuncunun gerçek kaydı (user://kayit.json)
## sınamalarda hiçbir zaman okunmaz, yazılmaz ve silinmez.
const SINAMA_KAYIT_DOSYASI: String = "user://sinama_kayit.json"
## Sınamaların kullandığı ayar dosyası; oyuncunun ayarlarına (user://ayarlar.json) dokunulmaz.
const SINAMA_AYAR_DOSYASI: String = "user://sinama_ayarlar.json"
## Sınamaların kullandığı başarım dosyası; oyuncunun açtığı başarımlara dokunulmaz.
const SINAMA_BASARIM_DOSYASI: String = "user://sinama_basarimlar.json"
## Sınamaların kullandığı satın alım dosyası.
const SINAMA_SATIN_ALIM_DOSYASI: String = "user://sinama_satin_alimlar.json"
## Sınamaların kullandığı mücadele dosyası; oyuncunun en iyi yıldızlarına dokunulmaz.
const SINAMA_MUCADELE_DOSYASI: String = "user://sinama_mucadeleler.json"


func _init() -> void:
	KayitYoneticisi.kayit_dosyasi = SINAMA_KAYIT_DOSYASI
	Ayarlar.ayar_dosyasi = SINAMA_AYAR_DOSYASI
	Basarimlar.dosya = SINAMA_BASARIM_DOSYASI
	Basarimlar.acilanlar = {}
	Magaza.dosya = SINAMA_SATIN_ALIM_DOSYASI
	# Kilitler ve satın alım, satış kapalıyken de sınanır (bkz. Magaza.satis_acik).
	Magaza.satis_acik = true
	Mucadele.dosya = SINAMA_MUCADELE_DOSYASI
	Mucadele.en_iyiler = {}
	var toplam: int = 0
	var basarisiz: int = 0
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	var sira: int = argumanlar.find("--yalniz")
	var aranan: String = argumanlar[sira + 1] if sira != -1 and sira + 1 < argumanlar.size() else ""
	for sinif: Script in SINAMA_SINIFLARI:
		if aranan != "" and not sinif.resource_path.get_file().contains(aranan):
			continue
		var sinama: Object = sinif.new()
		for yontem: Dictionary in sinama.get_method_list():
			var ad: String = yontem.name
			if not ad.begins_with("sina_"):
				continue
			toplam += 1
			# Betik hatasında call() metin döndürmez; o da başarısız sayılır.
			var donen: Variant = sinama.call(ad)
			var hata: String = donen if donen is String else "betik hatası (yukarıdaki SCRIPT ERROR'a bak)"
			if hata != "":
				basarisiz += 1
				print("BAŞARISIZ %s.%s: %s" % [sinif.resource_path.get_file(), ad, hata])
	for dosya: String in [SINAMA_KAYIT_DOSYASI, SINAMA_AYAR_DOSYASI, SINAMA_BASARIM_DOSYASI,
			SINAMA_SATIN_ALIM_DOSYASI, SINAMA_MUCADELE_DOSYASI]:
		if FileAccess.file_exists(dosya):
			DirAccess.remove_absolute(dosya)
	print("%d / %d sınama geçti." % [toplam - basarisiz, toplam])
	quit(1 if basarisiz > 0 else 0)
