class_name HavaKuvvetleri
extends RefCounted
## Hava kuvvetleri (TASARIM.md 8f-1): kanatlar, menzil, görev (destek, bombardıman), hava
## muharebesi ve üstünlük, yapay zekâ. Kanatları tutar; işlevler `oyun` alır (Oyun'u saklamaz).
## Sayılar data/balance.json → "hava".

const DENGE_DOSYASI: String = "res://data/balance.json"

var maliyet: float = 150.0
var sure_saat: int = 192
var bakim: float = 1.5
var baslangic_gucu: float = 100.0
var menzil: float = 150.0
var destek_orani: float = 0.15
var azami_destek: float = 2.0
var bombardiman: float = 0.75
var saatlik_kayip_orani: float = 0.05
var cekilme_esigi: float = 0.25
var asgari_guc: float = 5.0
var takviye: float = 5.0
var yz_azami_kanat: int = 2
var yz_kanat_olasiligi: float = 0.15

var kanatlar: Array[Kanat] = []
## Toplam hava muharebesi sayısı (uzun koşu raporu için).
var muharebe_sayisi: int = 0
## Süren hava muharebeleri: bölge id'si -> son çarpışma saati (yeni başlayanı bildirmek için).
var muharebeler: Dictionary[String, int] = {}

## Bölge id'si -> {sahip: görevli kanatların toplam gücü}; ülke -> boştaki kanatların toplam
## gücü. Kanatlar değişince (bkz. _degisti) yeniden kurulur.
var _bolge_dizini: Dictionary[String, Dictionary] = {}
var _bostakiler: Dictionary[String, float] = {}
var _dizin_gecerli: bool = false


func _init() -> void:
	var ayar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("hava", {})
	maliyet = float(ayar.get("maliyet", maliyet))
	sure_saat = int(ayar.get("sure_saat", sure_saat))
	bakim = float(ayar.get("bakim", bakim))
	baslangic_gucu = float(ayar.get("baslangic_gucu", baslangic_gucu))
	menzil = float(ayar.get("menzil", menzil))
	destek_orani = float(ayar.get("destek_orani", destek_orani))
	azami_destek = float(ayar.get("azami_destek", azami_destek))
	bombardiman = float(ayar.get("bombardiman", bombardiman))
	saatlik_kayip_orani = float(ayar.get("saatlik_kayip_orani", saatlik_kayip_orani))
	cekilme_esigi = float(ayar.get("cekilme_esigi", cekilme_esigi))
	asgari_guc = float(ayar.get("asgari_guc", asgari_guc))
	takviye = float(ayar.get("takviye", takviye))
	yz_azami_kanat = int(ayar.get("yz_azami_kanat", yz_azami_kanat))
	yz_kanat_olasiligi = float(ayar.get("yz_kanat_olasiligi", yz_kanat_olasiligi))


# --- Sorgular --------------------------------------------------------------------------

func ulkenin_kanatlari(ulke_id: String) -> Array[Kanat]:
	var sonuc: Array[Kanat] = []
	for k: Kanat in kanatlar:
		if k.sahip == ulke_id:
			sonuc.append(k)
	return sonuc


func bostaki_kanatlar(ulke_id: String) -> Array[Kanat]:
	var sonuc: Array[Kanat] = []
	for k: Kanat in kanatlar:
		if k.sahip == ulke_id and k.bosta_mi():
			sonuc.append(k)
	return sonuc


## Bölgeye görevli kanatlar: {sahip: toplam güç}.
func bolgedeki_guc(bolge_id: String) -> Dictionary:
	_dizini_kur()
	return _bolge_dizini.get(bolge_id, {})


## Bölge, ülkenin kendi bölgelerinden birine menzil içinde mi?
func menzilde_mi(oyun: Oyun, ulke_id: String, bolge_id: String) -> bool:
	var hedef: Bolge = oyun.dunya.bolgeler.get(bolge_id)
	if hedef == null:
		return false
	if hedef.sahip == ulke_id:
		return true
	var sinir: float = menzil * menzil
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
		if bolge.etiket.distance_squared_to(hedef.etiket) <= sinir:
			return true
	return false


## Ülke bu bölgeye görev verebilir mi: kendi, müttefik ya da savaştığı ülkenin bölgesi ve menzilde.
func gorev_verilebilir_mi(oyun: Oyun, ulke_id: String, bolge_id: String) -> bool:
	var bolge: Bolge = oyun.dunya.bolgeler.get(bolge_id)
	if bolge == null:
		return false
	var uygun: bool = bolge.sahip == ulke_id or oyun.diplomasi.muttefik_mi(ulke_id, bolge.sahip) \
			or oyun.savasta_mi(ulke_id, bolge.sahip)
	return uygun and menzilde_mi(oyun, ulke_id, bolge_id)


## Bir ülkenin bu bölgedeki kara muharebesinde verdiği hasarın çarpanı (TASARIM 8f-1, destek).
func destek_carpani(oyun: Oyun, ulke_id: String, bolge: Bolge) -> float:
	if kanatlar.is_empty():
		return 1.0
	_dizini_kur()
	var buradakiler: Dictionary = _bolge_dizini.get(bolge.id, {})
	# Hava üstünlüğü: savaştığı bir ülkenin görevli kanadı varsa destek yok.
	for sahip: String in buradakiler:
		if sahip != ulke_id and oyun.savasta_mi(ulke_id, sahip):
			return 1.0
	var guc: float = float(buradakiler.get(ulke_id, 0.0))
	if bolge.sahip == ulke_id:
		guc += _bostakiler.get(ulke_id, 0.0)
	if guc <= 0.0:
		return 1.0
	return 1.0 + destek_orani * minf(azami_destek, guc / 100.0)


## Bölge bombalanıyor mu: savaştığı bir ülkenin görevli kanadı var, sahibinin ya da müttefikinin yok.
func bombalaniyor_mu(oyun: Oyun, bolge: Bolge) -> bool:
	if kanatlar.is_empty():
		return false
	_dizini_kur()
	var buradakiler: Dictionary = _bolge_dizini.get(bolge.id, {})
	if buradakiler.is_empty():
		return false
	var saldiran: bool = false
	for sahip: String in buradakiler:
		if sahip == bolge.sahip or oyun.diplomasi.muttefik_mi(sahip, bolge.sahip):
			return false
		if oyun.savasta_mi(sahip, bolge.sahip):
			saldiran = true
	return saldiran


# --- Değişiklikler ---------------------------------------------------------------------

func kanat_ekle(sahip: String, guc: float = -1.0) -> Kanat:
	var k: Kanat = Kanat.new()
	k.sahip = sahip
	k.guc = baslangic_gucu if guc < 0.0 else guc
	kanatlar.append(k)
	_dizin_gecerli = false
	return k


func terhis_et(oyun: Oyun, kanat: Kanat) -> void:
	kanatlar.erase(kanat)
	_degisti(oyun)


## Boştaki bir kanadı bölgeye gönderir (en güçlüsünü). Olmazsa false.
func gorev_ver(oyun: Oyun, ulke_id: String, bolge_id: String) -> bool:
	if not gorev_verilebilir_mi(oyun, ulke_id, bolge_id):
		return false
	var secilen: Kanat = null
	for k: Kanat in bostaki_kanatlar(ulke_id):
		if secilen == null or k.guc > secilen.guc:
			secilen = k
	if secilen == null:
		return false
	secilen.gorev_bolge_id = bolge_id
	_degisti(oyun)
	return true


## Ülkenin bu bölgedeki bütün kanatlarını boşa çeker; çekilen sayıyı döndürür.
func geri_cagir(oyun: Oyun, ulke_id: String, bolge_id: String) -> int:
	var sayi: int = 0
	for k: Kanat in kanatlar:
		if k.sahip == ulke_id and k.gorev_bolge_id == bolge_id:
			k.gorev_bolge_id = ""
			sayi += 1
	if sayi > 0:
		_degisti(oyun)
	return sayi


func _degisti(oyun: Oyun) -> void:
	_dizin_gecerli = false
	oyun.kanatlar_degisti.emit()


func _dizini_kur() -> void:
	if _dizin_gecerli:
		return
	_bolge_dizini = {}
	_bostakiler = {}
	for k: Kanat in kanatlar:
		if k.bosta_mi():
			_bostakiler[k.sahip] = _bostakiler.get(k.sahip, 0.0) + k.guc
		else:
			var d: Dictionary = _bolge_dizini.get_or_add(k.gorev_bolge_id, {})
			d[k.sahip] = float(d.get(k.sahip, 0.0)) + k.guc
	_dizin_gecerli = true


# --- Saat ve gün -----------------------------------------------------------------------

## Her saat: aynı bölgede birbiriyle savaşan ülkelerin görevli kanatları çarpışır.
func saati_isle(oyun: Oyun, su_anki_saat: int) -> void:
	if kanatlar.is_empty():
		return
	_dizini_kur()
	var degisti: bool = false
	for bolge_id: String in _bolge_dizini.keys():
		var guc: Dictionary = _bolge_dizini[bolge_id]
		if guc.size() < 2:
			continue
		var karsi: Dictionary[String, float] = {}
		for a: String in guc:
			var toplam: float = 0.0
			for b: String in guc:
				if a != b and oyun.savasta_mi(a, b):
					toplam += float(guc[b])
			if toplam > 0.0:
				karsi[a] = toplam
		if karsi.is_empty():
			continue
		degisti = true
		if int(muharebeler.get(bolge_id, -10)) < su_anki_saat - 1:
			muharebe_sayisi += 1
			if oyun.oyuncu_ulkesi in karsi:
				oyun.bildirim_gonder.emit(Dil.m("%s üzerinde hava muharebesi başladı.") % oyun.dunya.bolgeler[bolge_id].ad, bolge_id)
		muharebeler[bolge_id] = su_anki_saat
		var buradakiler: Array[Kanat] = []
		for k: Kanat in kanatlar:
			if k.gorev_bolge_id == bolge_id:
				buradakiler.append(k)
		for sahip: String in karsi:
			var oran: float = minf(1.0, saatlik_kayip_orani * karsi[sahip] / maxf(float(guc[sahip]), 0.001))
			for k: Kanat in buradakiler:
				if k.sahip == sahip:
					k.guc -= k.guc * oran
		for k: Kanat in buradakiler:
			if k.guc < asgari_guc:
				kanatlar.erase(k)
		# Karşısının `cekilme_esigi` katından zayıf düşen taraf üsse (boşa) döner.
		for sahip: String in karsi:
			var kalan: float = 0.0
			for k: Kanat in buradakiler:
				if k.sahip == sahip and kanatlar.has(k):
					kalan += k.guc
			if kalan < cekilme_esigi * karsi[sahip]:
				for k: Kanat in buradakiler:
					if k.sahip == sahip:
						k.gorev_bolge_id = ""
	for bolge_id: String in muharebeler.keys():
		if muharebeler[bolge_id] < su_anki_saat - 1:
			muharebeler.erase(bolge_id)
	if degisti:
		_degisti(oyun)


## Gün başında: boştaki kanatlar güç toplar; geçersizleşen görevler (barış, menzil dışı) biter.
func gunu_isle(oyun: Oyun) -> void:
	if kanatlar.is_empty():
		return
	var degisti: bool = false
	for k: Kanat in kanatlar:
		if k.bosta_mi():
			k.guc = minf(100.0, k.guc + takviye)
		elif not gorev_verilebilir_mi(oyun, k.sahip, k.gorev_bolge_id):
			k.gorev_bolge_id = ""
			degisti = true
	_dizin_gecerli = false
	if degisti:
		oyun.kanatlar_degisti.emit()


## Teslim olan ülkenin kanatları silinir.
func ulke_yok_oldu(oyun: Oyun, ulke_id: String) -> void:
	var kalanlar: Array[Kanat] = []
	for k: Kanat in kanatlar:
		if k.sahip != ulke_id:
			kalanlar.append(k)
	if kalanlar.size() != kanatlar.size():
		kanatlar = kalanlar
		_degisti(oyun)


# --- Yapay zekâ ------------------------------------------------------------------------

## Seyrek kararlarda: savaşta zarla kanat kurar, boştaki kanatları önce kendi muharebelerine
## (destek), yoksa menzildeki en çok sanayili düşman bölgesine (bombardıman) gönderir. Barışta
## görevleri bitirir.
func yz_dusun(oyun: Oyun, ulke_id: String, zar: float) -> void:
	var kendi: Array[Kanat] = ulkenin_kanatlari(ulke_id)
	var savasta: bool = oyun._ulkenin_savasta_mi(ulke_id)
	if not savasta:
		for k: Kanat in kendi:
			if not k.bosta_mi():
				k.gorev_bolge_id = ""
				_dizin_gecerli = false
		return
	if kendi.size() < yz_azami_kanat and zar < yz_kanat_olasiligi and oyun.hazineler.get(ulke_id, 0.0) >= maliyet:
		var gelir: float = oyun.ekonomi.gunluk_gelir(oyun, ulke_id)
		var ulke: Ulke = oyun.dunya.ulkeler.get(ulke_id)
		if ulke != null and oyun.ekonomi.net(oyun, ulke_id) - bakim >= oyun._yz_uretim_net_payi * gelir:
			oyun.kanat_sirala(ulke_id, ulke.baskent_bolgesi)
	var bostakiler: Array[Kanat] = bostaki_kanatlar(ulke_id)
	if bostakiler.is_empty():
		return
	var hedef: String = _yz_hedef(oyun, ulke_id)
	if hedef == "":
		return
	for k: Kanat in bostakiler:
		k.gorev_bolge_id = hedef
	_degisti(oyun)


func _yz_hedef(oyun: Oyun, ulke_id: String) -> String:
	# Önce kendi tümenlerinin muharebe ettiği (bölgesinde düşman tümeni de olan) menzildeki bölge.
	var dizin: Dictionary[String, Array] = oyun._bolgelere_gore_birlikler()
	for bolge_id: String in dizin:
		var kendi_var: bool = false
		var dusman_var: bool = false
		for birlik: Birlik in (dizin[bolge_id] as Array):
			if birlik.sahip == ulke_id:
				kendi_var = true
			elif oyun.savasta_mi(ulke_id, birlik.sahip):
				dusman_var = true
		if kendi_var and dusman_var and gorev_verilebilir_mi(oyun, ulke_id, bolge_id):
			return bolge_id
	# Yoksa menzildeki en çok sanayili düşman bölgesi.
	var secilen: String = ""
	var en_cok: float = -1.0
	for dusman: Variant in (oyun._ulke_savaslari.get(ulke_id, {}) as Dictionary):
		for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(str(dusman)):
			var sanayi: float = bolge.taban_sanayi + bolge.fabrika_sanayisi
			if sanayi > en_cok and menzilde_mi(oyun, ulke_id, bolge.id):
				en_cok = sanayi
				secilen = bolge.id
	return secilen


# --- Kayıt -----------------------------------------------------------------------------

func kayit_verisi() -> Array:
	var veri: Array = []
	for k: Kanat in kanatlar:
		veri.append({"sahip": k.sahip, "guc": k.guc, "gorev_bolge_id": k.gorev_bolge_id})
	return veri


func kayittan_yukle(oyun: Oyun, veri: Array) -> void:
	kanatlar = []
	for v: Dictionary in veri:
		var k: Kanat = kanat_ekle(str(v.get("sahip", "")), float(v.get("guc", baslangic_gucu)))
		var gorev: String = str(v.get("gorev_bolge_id", ""))
		k.gorev_bolge_id = gorev if oyun.dunya.bolgeler.has(gorev) else ""
	_dizin_gecerli = false
