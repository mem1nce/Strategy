class_name Ayarlar
extends RefCounted
## Oyuncunun cihaz ayarları: animasyonlar, ses düzeyi, sessiz, grafik kalitesi. Oyun kaydından ayrıdır (kayıt
## silinse de ayarlar kalır) ve user:// altına tek bir JSON dosyası olarak yazılır.
##
## Ayarlar oyunun kurallarını değil yalnızca sunumunu etkiler; savaş sisi gibi oyuna ait
## seçenekler kayıtta durur (bkz. Oyun.savas_sisi).

## Ayar dosyasının yolu. Sınamalar bunu ayrı bir dosyaya çevirir (bkz. tests/calistirici.gd).
static var ayar_dosyasi: String = "user://ayarlar.json"

## true ise animasyonlar azaltılır: tümenler kaymaz, işaretler atmaz, paneller anında açılır.
static var animasyonlar_azaltilmis: bool = false
## Efekt ses düzeyi (0-1).
static var ses_duzeyi: float = 0.8
static var sessiz: bool = false
## Arka plan müziği (bkz. MuzikYoneticisi); düzeyi ses düzeyinden türer.
static var muzik_acik: bool = true
## true ise "Grafik: Düşük": harita dalgasız, kâğıt dokusuz ve kabartmasız çizilir (zayıf
## telefonlarda kare hızı için).
static var grafik_dusuk: bool = false
## Saniyedeki en çok kare (0: ekranın izin verdiği kadar). Strateji oyununda 60 akıcıdır; 30 pili korur.
static var kare_hizi: int = 60
const KARE_HIZLARI: Array[int] = [30, 60, 0]
## Oyun içi rehberin şu anki adımı (0'dan başlar); -1 ise rehber bitti ya da kapatıldı (bkz. Rehber).
static var rehber_adimi: int = 0
## Seçili harita teması (data/map_themes.json id'si; bkz. HaritaPaleti).
static var harita_temasi: String = "standart"
## Seçili ordu görünümü (data/army_skins.json id'si; bkz. OrduGorunumleri).
static var ordu_gorunumu: String = "standart"
## Seçili ses paketi (data/sound_packs.json id'si; bkz. SesPaketleri).
static var ses_paketi: String = "standart"
## Yakınlaşınca haritada 3B birlik modelleri (bkz. ModelKatmani).
static var modeller_3b: bool = true
## Telefonda önemli olaylarda kısa titreşim (bkz. Titresim).
static var titresim: bool = true
## Oyunun dili ("tr" / "en"; boş = henüz seçilmedi, telefonun dili kullanılır; bkz. Dil).
static var dil: String = ""


## Seçili kayıt yuvası (1-3; TASARIM 11).
static var kayit_yuvasi: int = 1
## "Yazı boyutu: Büyük" (TASARIM 10h); arayüz yazıları ArayuzTemasi.YAZI_BUYUK_OLCEGI ile büyür.
static var yazi_buyuk: bool = false


static func kaydet() -> void:
	GuvenliDosya.yaz(ayar_dosyasi, JSON.stringify({
		"animasyonlar_azaltilmis": animasyonlar_azaltilmis,
		"ses_duzeyi": ses_duzeyi,
		"sessiz": sessiz,
		"muzik_acik": muzik_acik,
		"grafik_dusuk": grafik_dusuk,
		"kare_hizi": kare_hizi,
		"rehber_adimi": rehber_adimi,
		"harita_temasi": harita_temasi,
		"ordu_gorunumu": ordu_gorunumu,
		"ses_paketi": ses_paketi,
		"modeller_3b": modeller_3b,
		"titresim": titresim,
		"dil": dil,
		"kayit_yuvasi": kayit_yuvasi,
		"yazi_buyuk": yazi_buyuk,
	}))


## Dosya yoksa ya da bozuksa varsayılanlar kullanılır.
static func yukle() -> void:
	animasyonlar_azaltilmis = false
	ses_duzeyi = 0.8
	sessiz = false
	muzik_acik = true
	grafik_dusuk = false
	kare_hizi = 60
	rehber_adimi = 0
	harita_temasi = "standart"
	ordu_gorunumu = "standart"
	ses_paketi = "standart"
	modeller_3b = true
	titresim = true
	dil = ""
	kayit_yuvasi = 1
	yazi_buyuk = false
	if not FileAccess.file_exists(ayar_dosyasi):
		return
	var ayristirici: JSON = JSON.new()
	if ayristirici.parse(FileAccess.get_file_as_string(ayar_dosyasi)) != OK or not ayristirici.data is Dictionary:
		push_warning("Ayar dosyası bozuk, varsayılanlar kullanılıyor: %s" % ayar_dosyasi)
		return
	var sozluk: Dictionary = ayristirici.data
	animasyonlar_azaltilmis = bool(sozluk.get("animasyonlar_azaltilmis", false))
	ses_duzeyi = clampf(float(sozluk.get("ses_duzeyi", 0.8)), 0.0, 1.0)
	sessiz = bool(sozluk.get("sessiz", false))
	muzik_acik = bool(sozluk.get("muzik_acik", true))
	grafik_dusuk = bool(sozluk.get("grafik_dusuk", false))
	kare_hizi = int(sozluk.get("kare_hizi", 60))
	if not KARE_HIZLARI.has(kare_hizi):
		kare_hizi = 60
	rehber_adimi = int(sozluk.get("rehber_adimi", 0))
	ordu_gorunumu = str(sozluk.get("ordu_gorunumu", "standart"))
	harita_temasi = str(sozluk.get("harita_temasi", "standart"))
	ses_paketi = str(sozluk.get("ses_paketi", "standart"))
	modeller_3b = bool(sozluk.get("modeller_3b", true))
	titresim = bool(sozluk.get("titresim", true))
	dil = str(sozluk.get("dil", ""))
	kayit_yuvasi = clampi(int(sozluk.get("kayit_yuvasi", 1)), 1, KayitYoneticisi.YUVA_SAYISI)
	yazi_buyuk = bool(sozluk.get("yazi_buyuk", false))
