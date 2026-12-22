class_name Mucadele
extends RefCounted
## Mücadeleler (TASARIM.md 5c): belli bir ülkeyle, belli bir sürede, belli bir hedefe ulaşılan
## bölümler. Tanımlar data/challenges.json'dadır. Statik kısım tanımları ve oyunlar arası kalıcı
## en iyi yıldızları tutar; örnek (`oyun.mucadele`) o oyunun mücadelesinin durumunu tutar.

const TANIM_DOSYASI: String = "res://data/challenges.json"
const KAYIT_DOSYASI: String = "user://mucadeleler.json"
const YILDIZ_SAYISI: int = 3
## Değeri çok olanın iyi olduğu ölçüler; ötekilerde az olan iyidir.
const COK_IYI_OLCULER: Array[String] = ["bolge", "gelir", "alinan", "kazanilan"]
const OLCULER: Array[String] = ["bolge", "kayip", "gelir", "guc_sirasi", "alinan", "kazanilan"]
## Günün mücadelesinin id öneki; ardından yerel tarih gelir ("gunluk_2026-12-16"; TASARIM 5c-1).
const GUNLUK_ONEKI: String = "gunluk_"
## Çoğunlukla yalnızca kötüleşen ölçüler: göstergede sıradaki yıldızın eşiği yerine eldeki
## yıldızları korumanın sınırı gösterilir.
const KORUNAN_OLCULER: Array[String] = ["kayip"]

## En iyi yıldızların dosyası. Sınamalar bunu ayrı bir dosyaya çevirir (bkz. tests/calistirici.gd).
static var dosya: String = KAYIT_DOSYASI
## Mücadele id'si -> o mücadelede alınmış en çok yıldız.
static var en_iyiler: Dictionary[String, int] = {}
static var _tanimlar: Array[Dictionary] = []
static var _dil: String = ""

## Bu oyunun mücadelesi; boşsa oyun bir mücadele değildir.
var id: String = ""
var baslangic_saati: int = 0
## Oyuncunun başlangıçtaki bölgeleri ("kayip" ölçüsü bunlara bakar).
var baslangic_bolgeleri: Array[String] = []
## Tanımdaki `savas` ülkeleri oyuncuya savaş açtı mı (`savas_gun`. gün gelince açarlar)?
var savaslar_basladi: bool = false
var bitti: bool = false
var yildiz: int = 0


static func tanimlar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _tanimlar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_tanimlar.clear()
		for t: Dictionary in (VeriOkuyucu.sozluk_oku(TANIM_DOSYASI).get("mucadeleler", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


static func tanim(mucadele_id: String) -> Dictionary:
	if mucadele_id.begins_with(GUNLUK_ONEKI):
		return gunluk_tanim(mucadele_id.trim_prefix(GUNLUK_ONEKI))
	for t: Dictionary in tanimlar():
		if t["id"] == mucadele_id:
			return t
	return {}


## Bugünün (cihazın yerel tarihi) günlük mücadele id'si.
static func bugunku_gunluk_id() -> String:
	return GUNLUK_ONEKI + Time.get_date_string_from_system()


## "YYYY-AA-GG" tarihinin günlük mücadelesi: havuzdan, tarih metninin FNV-1a özetiyle tohumlanan
## üreteçle seçilir; her cihazda aynıdır. Tarih ya da havuz bozuksa boş sözlük.
static func gunluk_tanim(tarih: String) -> Dictionary:
	var havuz: Dictionary = VeriOkuyucu.sozluk_oku(TANIM_DOSYASI).get("gunluk", {})
	var ulkeler: Array = havuz.get("ulkeler", [])
	var zorluklar: Array = havuz.get("zorluklar", [Zorluk.VARSAYILAN])
	var secenekler: Array = havuz.get("secenekler", [])
	if tarih.length() != 10 or ulkeler.is_empty() or secenekler.is_empty():
		return {}
	var uretec: RandomNumberGenerator = RandomNumberGenerator.new()
	uretec.seed = tarih_tohumu(tarih)
	var secenek: Dictionary = secenekler[uretec.randi_range(0, secenekler.size() - 1)]
	return {
		"id": GUNLUK_ONEKI + tarih,
		"ad": Dil.m("Günün mücadelesi"),
		"aciklama": Dil.m("Bugün herkes aynı ülke ve hedefle oynar. Yarın yeni bir mücadele gelir."),
		"simge": "tarih",
		"ulke": str(ulkeler[uretec.randi_range(0, ulkeler.size() - 1)]),
		"senaryo": "serbest",
		"zorluk": str(zorluklar[uretec.randi_range(0, zorluklar.size() - 1)]),
		"sure_gun": int(secenek.get("sure_gun", 1095)),
		"olcu": "kazanilan",
		"yildizlar": (secenek.get("yildizlar", [3, 6, 10]) as Array).duplicate(),
		"tarih": tarih,
	}


## Metnin 32 bitlik FNV-1a özeti (String.hash'e bağlı kalmamak için elle; her cihazda aynı).
static func tarih_tohumu(metin: String) -> int:
	var tohum: int = 2166136261
	for bayt: int in metin.to_utf8_buffer():
		tohum = ((tohum ^ bayt) * 16777619) & 0xFFFFFFFF
	return tohum


## Ölçünün değeri çok olan mı iyidir?
static func cok_iyi_mi(olcu: String) -> bool:
	return olcu in COK_IYI_OLCULER


## Ölçülen değerin kaç yıldız ettiği (0-3).
static func yildiz_hesapla(t: Dictionary, deger: float) -> int:
	var sayi: int = 0
	var cok_iyi: bool = cok_iyi_mi(str(t["olcu"]))
	for esik: Variant in (t["yildizlar"] as Array):
		if (cok_iyi and deger >= float(esik)) or (not cok_iyi and deger <= float(esik)):
			sayi += 1
	return sayi


static func en_iyi(mucadele_id: String) -> int:
	return en_iyiler.get(mucadele_id, 0)


## Sonucu yazar; yalnızca öncekinden iyiyse dosyaya kaydeder ve true döndürür.
static func sonucu_yaz(mucadele_id: String, yeni_yildiz: int) -> bool:
	if en_iyiler.has(mucadele_id) and en_iyiler[mucadele_id] >= yeni_yildiz:
		return false
	en_iyiler[mucadele_id] = yeni_yildiz
	kaydet()
	return true


static func kaydet() -> void:
	var f: FileAccess = FileAccess.open(dosya, FileAccess.WRITE)
	if f == null:
		push_error("Mücadele dosyası yazılamadı: %s (hata %d)" % [dosya, FileAccess.get_open_error()])
		return
	f.store_string(JSON.stringify(en_iyiler))
	f.close()


## Dosya yoksa ya da bozuksa hiçbir mücadele oynanmamış sayılır.
static func yukle() -> void:
	en_iyiler = {}
	if not FileAccess.file_exists(dosya):
		return
	var ayristirici: JSON = JSON.new()
	if ayristirici.parse(FileAccess.get_file_as_string(dosya)) != OK or not ayristirici.data is Dictionary:
		push_warning("Mücadele dosyası bozuk: %s" % dosya)
		return
	var veri: Dictionary = ayristirici.data
	for anahtar: Variant in veri:
		en_iyiler[str(anahtar)] = clampi(int(veri[anahtar]), 0, YILDIZ_SAYISI)


## Bu oyun bir mücadele mi (bitmiş olsa da)?
func var_mi() -> bool:
	return id != ""


## Mücadele sürüyor mu (henüz bitmedi)?
func suruyor_mu() -> bool:
	return id != "" and not bitti


## Mücadeleyi taze kurulmuş oyuna uygular: zorluk ve senaryo, oyuncunun ülkesi; `savas_gun` 0 ise
## savaşlar da hemen başlar. Tanım yoksa ya da ülke haritada yoksa hiçbir şey yapmaz ve false döndürür.
func baslat(oyun: Oyun, mucadele_id: String, su_anki_saat: int) -> bool:
	var t: Dictionary = tanim(mucadele_id)
	if t.is_empty() or oyun.oyuncu_secildi_mi() or not oyun.dunya.ulkeler.has(str(t["ulke"])):
		return false
	var ulke_id: String = t["ulke"]
	oyun.savas_sisi = false
	oyun.zorluk = str(t.get("zorluk", Zorluk.VARSAYILAN))
	Senaryo.uygula(oyun, str(t.get("senaryo", Senaryo.VARSAYILAN)))
	id = mucadele_id
	baslangic_saati = su_anki_saat
	bitti = false
	yildiz = 0
	baslangic_bolgeleri = []
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
		baslangic_bolgeleri.append(bolge.id)
	oyun.oyuncuyu_sec(ulke_id)
	savaslar_basladi = false
	if int(t.get("savas_gun", 0)) <= 0:
		_savaslari_baslat(oyun, su_anki_saat)
	return true


## `savas` ülkeleri oyuncuya savaş açar. Hazırlıkta kurulan pakt ya da ittifak bu savaşı önlemez
## (önce düşer); ateşkes de sayılmaz. Oyuncunun müttefikleri olağan kurala göre savaşa girer.
func _savaslari_baslat(oyun: Oyun, su_anki_saat: int) -> void:
	savaslar_basladi = true
	var oyuncu: String = oyun.oyuncu_ulkesi
	for dusman: Variant in (tanim(id).get("savas", []) as Array):
		var dusman_id: String = str(dusman)
		if not oyun.dunya.ulkeler.has(dusman_id) or oyun.dunya.ulkenin_bolge_sayisi(dusman_id) == 0:
			continue
		if oyun.savasta_mi(dusman_id, oyuncu):
			continue
		var anahtar: String = Diplomasi.anahtar(dusman_id, oyuncu)
		oyun.diplomasi.paktlar.erase(anahtar)
		oyun.diplomasi.son_savaslar.erase(anahtar)
		oyun.diplomasi.ittifaktan_cik(oyun, dusman_id, oyuncu)
		if not oyun.savas_ilan_et(dusman_id, oyuncu, su_anki_saat):
			push_warning("Mücadele savaşı açılamadı: %s -> %s" % [dusman_id, oyuncu])
	oyun._dizini_gecersiz_kil()


## Savaşların başlayacağı saat (savaş yoksa -1).
func savas_saati() -> int:
	var t: Dictionary = tanim(id)
	if (t.get("savas", []) as Array).is_empty():
		return -1
	return baslangic_saati + int(t.get("savas_gun", 0)) * 24


## `a` ile `b` arasında barış şu an yasak mı: mücadele sürüyor, biri oyuncu, öteki tanımdaki savaş
## ülkelerinden ve savaş başladıktan sonraki ilk `barissiz_gun` gün dolmadı.
func baris_yasak_mi(oyun: Oyun, a: String, b: String, su_anki_saat: int) -> bool:
	if not suruyor_mu() or not savaslar_basladi:
		return false
	var t: Dictionary = tanim(id)
	var gun: int = int(t.get("barissiz_gun", 0))
	if gun <= 0 or su_anki_saat - savas_saati() >= gun * 24:
		return false
	var oyuncu: String = oyun.oyuncu_ulkesi
	var diger: String = b if a == oyuncu else (a if b == oyuncu else "")
	return diger != "" and (t.get("savas", []) as Array).has(diger)


## Ölçünün şu anki değeri (gelirde ondalıklı, ötekilerde tam sayı).
func olc(oyun: Oyun) -> float:
	var t: Dictionary = tanim(id)
	var oyuncu: String = oyun.oyuncu_ulkesi
	match str(t.get("olcu", "")):
		"bolge":
			return oyun.dunya.ulkenin_bolge_sayisi(oyuncu)
		"gelir":
			# Ekranda bir ondalıkla gösterilir; yıldız da ekrandaki değerle hesaplansın.
			return snappedf(oyun.ekonomi.gunluk_gelir(oyun, oyuncu), 0.1)
		"guc_sirasi":
			var siralama: Array[Dictionary] = oyun.guc_siralamasi()
			for i: int in siralama.size():
				if siralama[i]["ulke_id"] == oyuncu:
					return i + 1
			return siralama.size() + 1
		"alinan":
			var sayi: int = 0
			for dusman: Variant in (t.get("savas", []) as Array):
				var ulke: Ulke = oyun.dunya.ulkeler.get(str(dusman))
				if ulke == null:
					continue
				for bolge_id: String in ulke.baslangic_bolgeleri:
					if oyun.dunya.bolgeler[bolge_id].sahip == oyuncu:
						sayi += 1
			return sayi
		"kazanilan":
			return oyun.dunya.ulkenin_bolge_sayisi(oyuncu) - baslangic_bolgeleri.size()
		"kayip":
			var sayi: int = 0
			for bolge_id: String in baslangic_bolgeleri:
				var bolge: Bolge = oyun.dunya.bolgeler.get(bolge_id)
				if bolge == null or bolge.sahip != oyuncu:
					sayi += 1
			return sayi
	return 0


func kalan_gun(su_anki_saat: int) -> int:
	var sure_saat: int = int(tanim(id).get("sure_gun", 0)) * 24
	return maxi(0, ceili(float(baslangic_saati + sure_saat - su_anki_saat) / 24.0))


## Gün başında: hedefin üçüncü eşiğine erken ulaşıldıysa ya da süre dolduysa mücadeleyi bitirir
## ve yıldızı döndürür; sürüyorsa -1.
func gunu_isle(oyun: Oyun, su_anki_saat: int) -> int:
	if not suruyor_mu():
		return -1
	var t: Dictionary = tanim(id)
	if t.is_empty():
		return -1
	if not savaslar_basladi and savas_saati() >= 0 and su_anki_saat >= savas_saati():
		_savaslari_baslat(oyun, su_anki_saat)
	var deger: float = olc(oyun)
	var esikler: Array = t["yildizlar"]
	if cok_iyi_mi(str(t["olcu"])) and deger >= float(esikler[esikler.size() - 1]):
		return bitir(YILDIZ_SAYISI)
	if kalan_gun(su_anki_saat) == 0:
		return bitir(yildiz_hesapla(t, deger))
	return -1


## Mücadeleyi verilen yıldızla bitirir (teslimde 0) ve en iyi sonucu yazar.
func bitir(yeni_yildiz: int) -> int:
	bitti = true
	yildiz = clampi(yeni_yildiz, 0, YILDIZ_SAYISI)
	sonucu_yaz(id, yildiz)
	return yildiz


## Oyun içi hedef göstergesinin ve sonuç ekranının verisi: {ad, olcu, deger, esik, yildiz (şu anki
## değerle), kalan_gun, savasa_kalan_gun (hazırlık bittiyse 0), bitti}. `esik`, KORUNAN_OLCULER'de
## şu anki yıldızları korumak için sınır (hiç yıldız yoksa birinci yıldızın sınırı); ötekilerde
## sıradaki yıldızın eşiği (üç yıldızdaysa üçüncününki).
func ozet(oyun: Oyun, su_anki_saat: int) -> Dictionary:
	var t: Dictionary = tanim(id)
	if t.is_empty():
		return {}
	var deger: float = olc(oyun)
	var simdi: int = yildiz if bitti else yildiz_hesapla(t, deger)
	var esikler: Array = t["yildizlar"]
	return {
		"ad": t.get("ad", ""),
		"olcu": t["olcu"],
		"deger": deger,
		"esik": float(esikler[maxi(simdi - 1, 0)]) if str(t["olcu"]) in KORUNAN_OLCULER else float(esikler[mini(simdi, esikler.size() - 1)]),
		"yildiz": simdi,
		"kalan_gun": kalan_gun(su_anki_saat),
		"savasa_kalan_gun": 0 if savaslar_basladi or savas_saati() < 0
				else maxi(1, ceili(float(savas_saati() - su_anki_saat) / 24.0)),
		"bitti": bitti,
	}


func kayit_verisi() -> Dictionary:
	return {"id": id, "baslangic_saati": baslangic_saati, "baslangic_bolgeleri": baslangic_bolgeleri,
		"savaslar_basladi": savaslar_basladi, "bitti": bitti, "yildiz": yildiz}


func kayittan_yukle(veri: Dictionary) -> void:
	id = str(veri.get("id", ""))
	baslangic_saati = int(veri.get("baslangic_saati", 0))
	baslangic_bolgeleri = []
	for bolge_id: Variant in (veri.get("baslangic_bolgeleri", []) as Array):
		baslangic_bolgeleri.append(str(bolge_id))
	savaslar_basladi = bool(veri.get("savaslar_basladi", false))
	bitti = bool(veri.get("bitti", false))
	yildiz = int(veri.get("yildiz", 0))
