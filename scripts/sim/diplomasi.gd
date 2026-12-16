class_name Diplomasi
extends RefCounted
## Diplomasi (TASARIM.md 8a): saldırmazlık paktı, savunma ittifakı, yakınlık, teklifler ve
## yapay zekânın diplomasi kararları. Sayılar data/balance.json → "diplomasi".
##
## Oyun'a başvuru tutmaz (Oyun bunu tuttuğu için döngü olurdu); işlevler oyunu parametre alır.

const DENGE_DOSYASI: String = "res://data/balance.json"
const ITTIFAK: String = "ittifak"
const PAKT: String = "pakt"

var pakt_suresi_gun: int = 720
var azami_muttefik: int = 3
var savas_hafizasi_gun: int = 365
var pakt_esigi: float = -10.0
var ittifak_esigi: float = 35.0
var yz_teklif_olasiligi: float = 0.03
## Yapay zekâ pakt teklifini, kendisinden en az bu kat güçlü bir komşuya yapar.
var yz_pakt_guc_orani: float = 1.5
var oyuncuya_azami_teklif: int = 2
var ret_bekleme_gun: int = 90
var teklif_suresi_gun: int = 30
## Yakınlık puanları (bkz. yakinlik_gerekceleri).
var puan_ticaret: float = 25.0
var puan_pakt: float = 20.0
var puan_ittifak: float = 40.0
var puan_ortak_dusman: float = 30.0
var puan_ambargo: float = -40.0
var puan_savas_hafizasi: float = -40.0
var puan_tehdit: float = -15.0
## Tehdit: komşu ve bu kattan güçlü.
var tehdit_guc_orani: float = 2.0

## "a|b" (a < b) -> paktın bittiği saat.
var paktlar: Dictionary[String, int] = {}
## "a|b" (a < b) -> true.
var ittifaklar: Dictionary[String, bool] = {}
## "a|b" (a < b) -> aralarındaki son savaşın bittiği saat.
var son_savaslar: Dictionary[String, int] = {}
## Barıştan sonra iki taraf bu kadar gün birbirine savaş ilan edemez (ateşkes; TASARIM 8d).
## Pakt değildir: müttefiklerin savunmaya girmesini engellemez.
var ateskes_gun: int = 365
## Oyuncuya gelen teklifler: {"kimden", "kime", "tur": ITTIFAK|PAKT, "bitis_saati"}.
var teklifler: Array[Dictionary] = []
## Oyuncunun reddettiği (ya da yanıtsız bıraktığı) ülke -> yeniden teklif edebileceği saat.
var reddedilenler: Dictionary[String, int] = {}

## Kukla devletler (TASARIM 8l): kukla id -> {"efendi": String, "bagimsizlik": float 0-100}.
var kuklalar: Dictionary[String, Dictionary] = {}
var kukla_bedeli: float = 50.0
var kukla_gelir_payi: float = 0.2
var kukla_gunluk_artis: float = 0.15
var kukla_yz_olasilik: float = 0.4

## Ülke -> müttefikleri (ittifaklar değişince yeniden kurulur).
var _muttefik_dizini: Dictionary[String, Array] = {}
## Gün başında temizlenen önbellek: ülke -> toplam tümen gücü.
var _guc_onbellegi: Dictionary[String, float] = {}


func _init() -> void:
	var ayar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("diplomasi", {})
	pakt_suresi_gun = int(ayar.get("pakt_suresi_gun", pakt_suresi_gun))
	ateskes_gun = int(ayar.get("ateskes_gun", ateskes_gun))
	azami_muttefik = int(ayar.get("azami_muttefik", azami_muttefik))
	savas_hafizasi_gun = int(ayar.get("savas_hafizasi_gun", savas_hafizasi_gun))
	pakt_esigi = float(ayar.get("pakt_esigi", pakt_esigi))
	ittifak_esigi = float(ayar.get("ittifak_esigi", ittifak_esigi))
	yz_teklif_olasiligi = float(ayar.get("yz_teklif_olasiligi", yz_teklif_olasiligi))
	yz_pakt_guc_orani = float(ayar.get("yz_pakt_guc_orani", yz_pakt_guc_orani))
	oyuncuya_azami_teklif = int(ayar.get("oyuncuya_azami_teklif", oyuncuya_azami_teklif))
	ret_bekleme_gun = int(ayar.get("ret_bekleme_gun", ret_bekleme_gun))
	teklif_suresi_gun = int(ayar.get("teklif_suresi_gun", teklif_suresi_gun))
	tehdit_guc_orani = float(ayar.get("tehdit_guc_orani", tehdit_guc_orani))
	var puanlar: Dictionary = ayar.get("yakinlik", {})
	puan_ticaret = float(puanlar.get("ticaret", puan_ticaret))
	puan_pakt = float(puanlar.get("pakt", puan_pakt))
	puan_ittifak = float(puanlar.get("ittifak", puan_ittifak))
	puan_ortak_dusman = float(puanlar.get("ortak_dusman", puan_ortak_dusman))
	puan_ambargo = float(puanlar.get("ambargo", puan_ambargo))
	puan_savas_hafizasi = float(puanlar.get("savas_hafizasi", puan_savas_hafizasi))
	puan_tehdit = float(puanlar.get("tehdit", puan_tehdit))
	var kukla: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("kukla", {})
	kukla_bedeli = float(kukla.get("kukla_bedeli", kukla_bedeli))
	kukla_gelir_payi = float(kukla.get("gelir_payi", kukla_gelir_payi))
	kukla_gunluk_artis = float(kukla.get("gunluk_artis", kukla_gunluk_artis))
	kukla_yz_olasilik = float(kukla.get("yz_olasilik", kukla_yz_olasilik))


static func anahtar(a: String, b: String) -> String:
	return "%s|%s" % [a, b] if a < b else "%s|%s" % [b, a]


# --- Sorgular --------------------------------------------------------------------------

func pakt_var_mi(a: String, b: String) -> bool:
	return paktlar.has(anahtar(a, b))


func muttefik_mi(a: String, b: String) -> bool:
	return a != b and ittifaklar.has(anahtar(a, b))


func muttefikleri(ulke_id: String) -> Array:
	return _muttefik_dizini.get(ulke_id, [])


## Paktın kalan günü (pakt yoksa 0).
func pakt_kalan_gun(a: String, b: String, su_anki_saat: int) -> int:
	if not pakt_var_mi(a, b):
		return 0
	return maxi(1, ceili((paktlar[anahtar(a, b)] - su_anki_saat) / 24.0))


## a, b'ye savaş ilan edebilir mi (diplomasi açısından): a kukla değilse, paktları ya da
## ittifakları yoksa ve aralarında ateşkes sürmüyorsa.
func savas_ilan_edilebilir_mi(a: String, b: String, su_anki_saat: int) -> bool:
	return not kukla_mi(a) and not pakt_var_mi(a, b) and not muttefik_mi(a, b) and ateskes_kalan_gun(a, b, su_anki_saat) == 0


## Son barıştan sonraki ateşkesin kalan günü (ateşkes yoksa 0).
func ateskes_kalan_gun(a: String, b: String, su_anki_saat: int) -> int:
	var bitis: int = int(son_savaslar.get(anahtar(a, b), -1))
	if bitis < 0:
		return 0
	return maxi(0, ceili((bitis + ateskes_gun * 24 - su_anki_saat) / 24.0))


## Ülkenin bütün tümenlerinin toplam gücü (gün başında temizlenen önbellekle).
func guc(oyun: Oyun, ulke_id: String) -> float:
	if _guc_onbellegi.is_empty():
		for birlik: Birlik in oyun.birlikler:
			_guc_onbellegi[birlik.sahip] = _guc_onbellegi.get(birlik.sahip, 0.0) + birlik.guc
		_guc_onbellegi[""] = 0.0
	return _guc_onbellegi.get(ulke_id, 0.0)


## a'nın b'ye yakınlığı (−100…+100) ve gerekçeleri: [[metin, puan], …].
func yakinlik_gerekceleri(oyun: Oyun, a: String, b: String, su_anki_saat: int) -> Array:
	var sonuc: Array = []
	if not oyun.ticaret.anlasma(a, b).is_empty():
		sonuc.append(["Ticaret anlaşması", puan_ticaret])
	if pakt_var_mi(a, b):
		sonuc.append(["Saldırmazlık paktı", puan_pakt])
	if muttefik_mi(a, b):
		sonuc.append(["İttifak", puan_ittifak])
	var ortak: int = 0
	for dusman: Variant in (oyun._ulke_savaslari.get(a, {}) as Dictionary):
		if dusman != b and oyun.savasta_mi(b, str(dusman)):
			ortak += 1
	if ortak > 0:
		sonuc.append(["Ortak düşman" if ortak == 1 else Dil.m("Ortak düşman (%d)") % ortak, puan_ortak_dusman * ortak])
	if oyun.ticaret.ambargo_uyguluyor_mu(a, b) or oyun.ticaret.ambargo_uyguluyor_mu(b, a):
		sonuc.append(["Ambargo", puan_ambargo])
	var son_savas: int = int(son_savaslar.get(anahtar(a, b), -1))
	if son_savas >= 0 and su_anki_saat - son_savas < savas_hafizasi_gun * 24:
		sonuc.append(["Yakın zamanda savaştınız", puan_savas_hafizasi])
	if guc(oyun, b) > tehdit_guc_orani * maxf(guc(oyun, a), 1.0) and oyun.dunya.ulkeler_komsu_mu(a, b):
		sonuc.append(["Güçlü komşu (tehdit)", puan_tehdit])
	return sonuc


func yakinlik(oyun: Oyun, a: String, b: String, su_anki_saat: int) -> float:
	var toplam: float = 0.0
	for gerekce: Array in yakinlik_gerekceleri(oyun, a, b, su_anki_saat):
		toplam += float(gerekce[1])
	return clampf(toplam, -100.0, 100.0)


# --- Anlaşmalar ------------------------------------------------------------------------

func _gecerli_cift_mi(oyun: Oyun, a: String, b: String) -> bool:
	return a != b and oyun.dunya.ulkenin_bolge_sayisi(a) > 0 and oyun.dunya.ulkenin_bolge_sayisi(b) > 0 \
			and not oyun.savasta_mi(a, b) and oyun.seferde_mi(a) and oyun.seferde_mi(b)


func pakt_yapilabilir_mi(oyun: Oyun, a: String, b: String) -> bool:
	return _gecerli_cift_mi(oyun, a, b) and not pakt_var_mi(a, b)


func ittifak_kurulabilir_mi(oyun: Oyun, a: String, b: String) -> bool:
	return _gecerli_cift_mi(oyun, a, b) and not muttefik_mi(a, b) and not kukla_mi(a) and not kukla_mi(b) \
			and ittifak_sayisi(a) < azami_muttefik and ittifak_sayisi(b) < azami_muttefik


## Kukla ilişkileri dışındaki ittifak sayısı (ittifak sınırı bununla denetlenir).
func ittifak_sayisi(ulke_id: String) -> int:
	var sayi: int = 0
	for m: Variant in muttefikleri(ulke_id):
		if not _kukla_ciftimi(ulke_id, str(m)):
			sayi += 1
	return sayi


func pakt_yap(oyun: Oyun, a: String, b: String, su_anki_saat: int) -> bool:
	if not pakt_yapilabilir_mi(oyun, a, b):
		return false
	paktlar[anahtar(a, b)] = su_anki_saat + pakt_suresi_gun * 24
	_teklifleri_temizle(a, b)
	oyun.diplomasi_degisti.emit()
	return true


func ittifak_kur(oyun: Oyun, a: String, b: String) -> bool:
	if not ittifak_kurulabilir_mi(oyun, a, b):
		return false
	ittifaklar[anahtar(a, b)] = true
	_dizini_kur()
	_teklifleri_temizle(a, b)
	# Senaryonun oyun kurulurken dağıttığı ittifaklar haber değildir.
	if oyun.simdiki_saat > 0:
		oyun.haberler.ekle(oyun, Haberler.ITTIFAK, Dil.m("%s ile %s ittifak kurdu.") % [oyun.dunya.ulkeler[a].ad,
				oyun.dunya.ulkeler[b].ad], oyun.dunya.ulkeler[a].baskent_bolgesi, [a, b], oyun.simdiki_saat)
	oyun.diplomasi_degisti.emit()
	return true


func ittifaktan_cik(oyun: Oyun, a: String, b: String) -> bool:
	if not muttefik_mi(a, b):
		return false
	if _kukla_ciftimi(a, b):
		kuklayi_birak(oyun, b if efendisi(b) == a else a)
		return true
	ittifaklar.erase(anahtar(a, b))
	_dizini_kur()
	oyun.diplomasi_degisti.emit()
	return true


# --- Kukla devletler (TASARIM 8l) ------------------------------------------------------

func kukla_mi(ulke_id: String) -> bool:
	return kuklalar.has(ulke_id)


## Kuklanın efendisi; kukla değilse boş.
func efendisi(ulke_id: String) -> String:
	return str((kuklalar.get(ulke_id, {}) as Dictionary).get("efendi", ""))


## Ülkenin kuklaları (sıralı).
func kuklalari(efendi: String) -> Array[String]:
	var sonuc: Array[String] = []
	for k: String in kuklalar:
		if kuklalar[k]["efendi"] == efendi:
			sonuc.append(k)
	sonuc.sort()
	return sonuc


func bagimsizlik(ulke_id: String) -> float:
	return float((kuklalar.get(ulke_id, {}) as Dictionary).get("bagimsizlik", 0.0))


func _kukla_ciftimi(a: String, b: String) -> bool:
	return efendisi(a) == b or efendisi(b) == a


## `efendi`, `kukla`yı kukla edinebilir mi: ikisi de kukla değilse ve `kukla`nın kuklası yoksa.
func kukla_yapilabilir_mi(efendi: String, kukla: String) -> bool:
	return efendi != kukla and not kukla_mi(efendi) and not kukla_mi(kukla) and kuklalari(kukla).is_empty()


## `kukla`yı `efendi`nin kuklası yapar: kuklanın başka ittifakları düşer, ikisi müttefik olur.
func kukla_yap(oyun: Oyun, efendi: String, kukla: String) -> bool:
	if not kukla_yapilabilir_mi(efendi, kukla):
		return false
	for k: String in ittifaklar.keys():
		if k.split("|").has(kukla):
			ittifaklar.erase(k)
	ittifaklar[anahtar(efendi, kukla)] = true
	kuklalar[kukla] = {"efendi": efendi, "bagimsizlik": 0.0}
	_dizini_kur()
	_teklifleri_temizle(efendi, kukla)
	oyun.diplomasi_degisti.emit()
	return true


## Kukla ilişkisini (ve ittifakı) bitirir.
func kuklayi_birak(oyun: Oyun, kukla: String) -> void:
	var efendi: String = efendisi(kukla)
	if efendi == "":
		return
	kuklalar.erase(kukla)
	ittifaklar.erase(anahtar(efendi, kukla))
	_dizini_kur()
	oyun.diplomasi_degisti.emit()


## Gün başında kuklaların bağımsızlık isteği artar; 100 olan bağımsızlığını ilan eder.
func _kuklalari_isle(oyun: Oyun, su_anki_saat: int) -> void:
	for kukla: String in kuklalar.keys():
		var efendi: String = efendisi(kukla)
		var oran: float = clampf(guc(oyun, kukla) / maxf(1.0, guc(oyun, efendi)) * 2.0, 0.5, 3.0)
		kuklalar[kukla]["bagimsizlik"] = minf(100.0, bagimsizlik(kukla) + kukla_gunluk_artis * oran)
		if bagimsizlik(kukla) < 100.0:
			continue
		kuklayi_birak(oyun, kukla)
		var k_ulke: Ulke = oyun.dunya.ulkeler[kukla]
		var e_ulke: Ulke = oyun.dunya.ulkeler[efendi]
		oyun.haberler.ekle(oyun, Haberler.BARIS, Dil.m("%s, %s karşısında bağımsızlığını ilan etti.") % [k_ulke.ad, e_ulke.ad],
				k_ulke.baskent_bolgesi, [kukla, efendi], su_anki_saat)
		if efendi == oyun.oyuncu_ulkesi:
			oyun.bildirim_gonder.emit(Dil.m("Kuklan %s bağımsızlığını ilan etti.") % k_ulke.ad, k_ulke.baskent_bolgesi)


func _dizini_kur() -> void:
	_muttefik_dizini = {}
	for k: String in ittifaklar:
		var taraflar: PackedStringArray = k.split("|")
		for i: int in 2:
			if not _muttefik_dizini.has(taraflar[i]):
				_muttefik_dizini[taraflar[i]] = []
			_muttefik_dizini[taraflar[i]].append(taraflar[1 - i])


# --- Savaş ve barış --------------------------------------------------------------------

## `saldiran`, `hedef`e savaş ilan etti: hedefin, saldırganla savaşa girecek müttefikleri
## (saldırganla paktı, ittifakı ya da zaten savaşı olmayanlar). Savaşa sokmak Oyun'un işidir.
func savasa_girecek_muttefikler(oyun: Oyun, saldiran: String, hedef: String) -> Array[String]:
	var sonuc: Array[String] = []
	for muttefik: Variant in muttefikleri(hedef):
		var m: String = str(muttefik)
		if m == saldiran or oyun.dunya.ulkenin_bolge_sayisi(m) == 0:
			continue
		if pakt_var_mi(m, saldiran) or muttefik_mi(m, saldiran) or oyun.savasta_mi(m, saldiran):
			continue
		sonuc.append(m)
	return sonuc


## Barış yapıldı: hafızaya yazılır; ateşkes buradan sayılır (bkz. ateskes_kalan_gun).
func baris_yapildi(a: String, b: String, su_anki_saat: int) -> void:
	son_savaslar[anahtar(a, b)] = su_anki_saat


## Teslim olan ülkenin paktları, ittifakları, kukla ilişkileri ve teklifleri düşer.
func ulke_yok_oldu(oyun: Oyun, ulke_id: String) -> void:
	for k: String in kuklalar.keys():
		if k == ulke_id or kuklalar[k]["efendi"] == ulke_id:
			kuklalar.erase(k)
	for k: String in paktlar.keys():
		if k.split("|").has(ulke_id):
			paktlar.erase(k)
	for k: String in ittifaklar.keys():
		if k.split("|").has(ulke_id):
			ittifaklar.erase(k)
	_dizini_kur()
	for t: Dictionary in teklifler.duplicate():
		if t["kimden"] == ulke_id or t["kime"] == ulke_id:
			teklifler.erase(t)
	oyun.diplomasi_degisti.emit()


## Gün başında: süresi dolan paktlar ve teklifler düşer; güç önbelleği temizlenir.
func gunu_isle(oyun: Oyun, su_anki_saat: int) -> void:
	_guc_onbellegi = {}
	_kuklalari_isle(oyun, su_anki_saat)
	var degisti: bool = false
	for k: String in paktlar.keys():
		if paktlar[k] <= su_anki_saat:
			paktlar.erase(k)
			degisti = true
			var taraflar: PackedStringArray = k.split("|")
			if oyun.oyuncu_ulkesi != "" and taraflar.has(oyun.oyuncu_ulkesi):
				var karsi: String = taraflar[1] if taraflar[0] == oyun.oyuncu_ulkesi else taraflar[0]
				if oyun.dunya.ulkeler.has(karsi):
					oyun.bildirim_gonder.emit(Dil.m("%s ile saldırmazlık paktının süresi doldu.") % oyun.dunya.ulkeler[karsi].ad,
							oyun.dunya.ulkeler[karsi].baskent_bolgesi)
	for t: Dictionary in teklifler.duplicate():
		if int(t["bitis_saati"]) <= su_anki_saat:
			teklifler.erase(t)
			reddedilenler[str(t["kimden"])] = su_anki_saat + ret_bekleme_gun * 24
			degisti = true
	if degisti:
		oyun.diplomasi_degisti.emit()


# --- Teklifler -------------------------------------------------------------------------

## Yapay zekâ `kime` olarak `kimden`in teklifini kabul eder mi (bkz. TASARIM 8a)?
func teklifi_degerlendir(oyun: Oyun, kimden: String, kime: String, tur: String, su_anki_saat: int) -> bool:
	var puan: float = yakinlik(oyun, kime, kimden, su_anki_saat)
	if tur == PAKT:
		return pakt_yapilabilir_mi(oyun, kimden, kime) and puan >= pakt_esigi
	if not ittifak_kurulabilir_mi(oyun, kimden, kime) or puan < ittifak_esigi:
		return false
	# Kendi savaştığı biriyle müttefik olan ülkeyle ittifak kurmaz.
	for muttefik: Variant in muttefikleri(kimden):
		if oyun.savasta_mi(kime, str(muttefik)):
			return false
	return true


## Teklif: hedef oyuncuysa bekleyen tekliflere girer ("teklif"); değilse yapay zekâ hemen
## yanıtlar ("kabul" / "red").
func teklif_et(oyun: Oyun, kimden: String, kime: String, tur: String, su_anki_saat: int) -> String:
	if tur == PAKT and not pakt_yapilabilir_mi(oyun, kimden, kime):
		return "red"
	if tur == ITTIFAK and not ittifak_kurulabilir_mi(oyun, kimden, kime):
		return "red"
	if kime == oyun.oyuncu_ulkesi and not oyun.yz_oyuncuyu_yonetsin:
		for t: Dictionary in teklifler:
			if t["kimden"] == kimden and t["kime"] == kime and t["tur"] == tur:
				return "teklif"
		teklifler.append({"kimden": kimden, "kime": kime, "tur": tur,
			"bitis_saati": su_anki_saat + teklif_suresi_gun * 24})
		oyun.diplomasi_teklifi_geldi.emit(kimden, tur)
		return "teklif"
	if not teklifi_degerlendir(oyun, kimden, kime, tur, su_anki_saat):
		return "red"
	var tamam: bool = pakt_yap(oyun, kimden, kime, su_anki_saat) if tur == PAKT else ittifak_kur(oyun, kimden, kime)
	return "kabul" if tamam else "red"


## Oyuncu bekleyen bir teklife yanıt verir; kabul edip anlaşma yapılırsa true.
func teklifi_yanitla(oyun: Oyun, kimden: String, tur: String, kabul: bool, su_anki_saat: int) -> bool:
	var bulunan: Dictionary = {}
	for t: Dictionary in teklifler:
		if t["kimden"] == kimden and t["kime"] == oyun.oyuncu_ulkesi and t["tur"] == tur:
			bulunan = t
			break
	if bulunan.is_empty():
		return false
	teklifler.erase(bulunan)
	if not kabul:
		reddedilenler[kimden] = su_anki_saat + ret_bekleme_gun * 24
		oyun.diplomasi_degisti.emit()
		return false
	if tur == PAKT:
		return pakt_yap(oyun, kimden, oyun.oyuncu_ulkesi, su_anki_saat)
	return ittifak_kur(oyun, kimden, oyun.oyuncu_ulkesi)


func _teklifleri_temizle(a: String, b: String) -> void:
	for t: Dictionary in teklifler.duplicate():
		if (t["kimden"] == a and t["kime"] == b) or (t["kimden"] == b and t["kime"] == a):
			teklifler.erase(t)


func _oyuncuya_teklif_edilebilir(ulke_id: String, su_anki_saat: int) -> bool:
	if int(reddedilenler.get(ulke_id, -1)) > su_anki_saat:
		return false
	for t: Dictionary in teklifler:
		if t["kimden"] == ulke_id:
			return false
	return teklifler.size() < oyuncuya_azami_teklif


# --- Yapay zekâ ------------------------------------------------------------------------

## Günde bir düşünmede `yz_teklif_olasiligi` zarla: yakınlığı en yüksek (eşiği geçen) adaya
## ittifak; bulamazsa kendisinden `yz_pakt_guc_orani` kat güçlü, paktsız bir komşuya pakt.
## Adaylar: kara komşuları ve savaştığı ülkelerle savaşanlar (ortak düşman).
func yz_dusun(oyun: Oyun, ulke_id: String, su_anki_saat: int, zar: float) -> void:
	if zar >= yz_teklif_olasiligi:
		return
	var adaylar: Dictionary[String, bool] = {}
	for komsu: String in oyun.ticaret._kara_komsulari(oyun, ulke_id):
		adaylar[komsu] = true
	for dusman: Variant in (oyun._ulke_savaslari.get(ulke_id, {}) as Dictionary):
		for o: Variant in (oyun._ulke_savaslari.get(str(dusman), {}) as Dictionary):
			if str(o) != ulke_id:
				adaylar[str(o)] = true
	var oyuncuya_kapali: bool = not _oyuncuya_teklif_edilebilir(ulke_id, su_anki_saat)
	if muttefikleri(ulke_id).size() < azami_muttefik:
		var en_iyi: String = ""
		var en_iyi_puan: float = ittifak_esigi - 0.001
		for aday: String in adaylar:
			if aday == oyun.oyuncu_ulkesi and oyuncuya_kapali:
				continue
			if not ittifak_kurulabilir_mi(oyun, ulke_id, aday):
				continue
			var puan: float = yakinlik(oyun, ulke_id, aday, su_anki_saat)
			if puan > en_iyi_puan:
				en_iyi_puan = puan
				en_iyi = aday
		if en_iyi != "" and teklif_et(oyun, ulke_id, en_iyi, ITTIFAK, su_anki_saat) != "red":
			return
	var kendi: float = maxf(guc(oyun, ulke_id), 1.0)
	var tehdit: String = ""
	var tehdit_gucu: float = kendi * yz_pakt_guc_orani
	for komsu: String in oyun.ticaret._kara_komsulari(oyun, ulke_id):
		if komsu == oyun.oyuncu_ulkesi and oyuncuya_kapali:
			continue
		if not pakt_yapilabilir_mi(oyun, ulke_id, komsu) or muttefik_mi(ulke_id, komsu):
			continue
		var g: float = guc(oyun, komsu)
		if g > tehdit_gucu:
			tehdit_gucu = g
			tehdit = komsu
	if tehdit != "":
		teklif_et(oyun, ulke_id, tehdit, PAKT, su_anki_saat)


# --- Kayıt -----------------------------------------------------------------------------

func kayit_verisi() -> Dictionary:
	return {"paktlar": paktlar, "ittifaklar": ittifaklar.keys(), "son_savaslar": son_savaslar,
		"teklifler": teklifler, "reddedilenler": reddedilenler, "kuklalar": kuklalar}


func kayittan_yukle(veri: Dictionary) -> void:
	paktlar = {}
	var p: Dictionary = veri.get("paktlar", {})
	for k: String in p:
		paktlar[k] = int(p[k])
	ittifaklar = {}
	for k: Variant in (veri.get("ittifaklar", []) as Array):
		ittifaklar[str(k)] = true
	_dizini_kur()
	son_savaslar = {}
	var s: Dictionary = veri.get("son_savaslar", {})
	for k: String in s:
		son_savaslar[k] = int(s[k])
	teklifler = []
	for t: Dictionary in (veri.get("teklifler", []) as Array):
		teklifler.append({"kimden": str(t.get("kimden", "")), "kime": str(t.get("kime", "")),
			"tur": str(t.get("tur", PAKT)), "bitis_saati": int(t.get("bitis_saati", 0))})
	kuklalar = {}
	var kv: Dictionary = veri.get("kuklalar", {})
	for k: String in kv:
		var d: Dictionary = kv[k]
		kuklalar[k] = {"efendi": str(d.get("efendi", "")), "bagimsizlik": clampf(float(d.get("bagimsizlik", 0.0)), 0.0, 100.0)}
	reddedilenler = {}
	var r: Dictionary = veri.get("reddedilenler", {})
	for k: String in r:
		reddedilenler[k] = int(r[k])
