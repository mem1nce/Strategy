class_name Donanma
extends RefCounted
## Deniz kuvvetleri (TASARIM.md 8b): filolar, deniz yolunda hareket, deniz muharebesi, abluka
## ve yapay zekânın donanma kararları. Sayılar data/balance.json → "donanma".
##
## Oyun'a başvuru tutmaz (Oyun bunu tuttuğu için döngü olurdu); işlevler oyunu parametre alır.

const DENGE_DOSYASI: String = "res://data/balance.json"

var maliyet: float = 120.0
var sure_saat: int = 240
var bakim: float = 1.2
var baslangic_gucu: float = 100.0
## Deniz yolu uzunluğu (harita birimi) başına saat.
var saat_birim_basi: float = 0.25
var saatlik_kayip_orani: float = 0.05
var cekilme_esigi: float = 0.25
var asgari_guc: float = 5.0
var yz_azami_filo: int = 3
var yz_savas_filo_olasiligi: float = 0.15
var yz_baris_filo_olasiligi: float = 0.0
## YZ filoları, hedefteki düşman filolarından bu kat güçlüyse ablukaya gider.
var yz_saldiri_esigi: float = 1.2
## Ticaret rotalarının kullandığı abluka görüntüsü bu kadar günde bir yenilenir (filolar her gün
## yer değiştirdikçe rotalar sürekli yeniden hesaplanmasın).
var abluka_guncelleme_gun: int = 7
var _gun_sayaci: int = 0

var filolar: Array[Filo] = []
## Gün başında alınan abluka görüntüsü: ülke -> {kıyı bölgesi: true} (ticaret rotaları bunu kullanır).
var ablukalar: Dictionary[String, Dictionary] = {}
## Bu oyunda yaşanan deniz muharebesi sayısı (bilgi; uzun koşu raporu).
var muharebe_sayisi: int = 0
## Muharebe süren kıyı bölgesi -> son muharebe saati (yeni başlayanı ayırt etmek ve çizmek için).
var muharebeler: Dictionary[String, int] = {}
## Saat içinde hesaplanmış abluka bölgeleri: ülke -> {bölge: true}. Her saat ve filolar değişince
## temizlenir (tümenlerin yol aramasında sık sorulur).
var _abluka_onbellegi: Dictionary[String, Dictionary] = {}


func _init() -> void:
	var ayar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("donanma", {})
	maliyet = float(ayar.get("maliyet", maliyet))
	sure_saat = int(ayar.get("sure_saat", sure_saat))
	bakim = float(ayar.get("bakim", bakim))
	baslangic_gucu = float(ayar.get("baslangic_gucu", baslangic_gucu))
	saat_birim_basi = float(ayar.get("saat_birim_basi", saat_birim_basi))
	saatlik_kayip_orani = float(ayar.get("saatlik_kayip_orani", saatlik_kayip_orani))
	cekilme_esigi = float(ayar.get("cekilme_esigi", cekilme_esigi))
	asgari_guc = float(ayar.get("asgari_guc", asgari_guc))
	yz_azami_filo = int(ayar.get("yz_azami_filo", yz_azami_filo))
	yz_savas_filo_olasiligi = float(ayar.get("yz_savas_filo_olasiligi", yz_savas_filo_olasiligi))
	yz_baris_filo_olasiligi = float(ayar.get("yz_baris_filo_olasiligi", yz_baris_filo_olasiligi))
	yz_saldiri_esigi = float(ayar.get("yz_saldiri_esigi", yz_saldiri_esigi))
	abluka_guncelleme_gun = maxi(1, int(ayar.get("abluka_guncelleme_gun", abluka_guncelleme_gun)))


# --- Sorgular --------------------------------------------------------------------------

func ulkenin_filolari(ulke_id: String) -> Array[Filo]:
	var sonuc: Array[Filo] = []
	for filo: Filo in filolar:
		if filo.sahip == ulke_id:
			sonuc.append(filo)
	return sonuc


## Kıyı bölgesinde duran (yürümeyen) filolar.
func bolgedeki_filolar(bolge_id: String) -> Array[Filo]:
	var sonuc: Array[Filo] = []
	for filo: Filo in filolar:
		if filo.bolge_id == bolge_id and not filo.yuruyor_mu():
			sonuc.append(filo)
	return sonuc


## Bölge filo kurmaya uygun mu: sahibinin, limanı (≥ 1) olan bir kıyı bölgesi.
func filo_kurulabilir_mi(oyun: Oyun, ulke_id: String, bolge_id: String) -> bool:
	var bolge: Bolge = oyun.dunya.bolgeler.get(bolge_id)
	return bolge != null and bolge.sahip == ulke_id and bolge.liman >= 1 and oyun.ticaret.kiyi_bolgeleri.has(bolge_id)


## Ülke -> en iyi üssü; gün başında temizlenir.
var _us_onbellegi: Dictionary[String, String] = {}


## Ülkenin, limanı olan kendi kıyı bölgelerinden en iyisi (en yüksek liman, eşitse en kalabalık).
func en_iyi_us(oyun: Oyun, ulke_id: String) -> String:
	if _us_onbellegi.has(ulke_id):
		return _us_onbellegi[ulke_id]
	var sonuc: String = _en_iyi_usu_bul(oyun, ulke_id)
	_us_onbellegi[ulke_id] = sonuc
	return sonuc


func _en_iyi_usu_bul(oyun: Oyun, ulke_id: String) -> String:
	var secilen: Bolge = null
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
		if bolge.liman < 1 or not oyun.ticaret.kiyi_bolgeleri.has(bolge.id):
			continue
		if secilen == null or bolge.liman > secilen.liman or (bolge.liman == secilen.liman and bolge.nufus > secilen.nufus):
			secilen = bolge
	return secilen.id if secilen != null else ""


## Ülke için ablukadaki kıyı bölgeleri: orada duran, ülkeyle savaştaki filoların gücü ülkenin
## kendi filolarınınkinden büyükse. {bölge id'si: true}
func abluka_bolgeleri(oyun: Oyun, ulke_id: String) -> Dictionary[String, bool]:
	if _abluka_onbellegi.has(ulke_id):
		return _abluka_onbellegi[ulke_id]
	var sonuc: Dictionary[String, bool] = {}
	if filolar.is_empty():
		return sonuc
	var dusman: Dictionary[String, float] = {}
	var dost: Dictionary[String, float] = {}
	for filo: Filo in filolar:
		if filo.yuruyor_mu():
			continue
		if filo.sahip == ulke_id:
			dost[filo.bolge_id] = dost.get(filo.bolge_id, 0.0) + filo.guc
		elif oyun.savasta_mi(filo.sahip, ulke_id):
			dusman[filo.bolge_id] = dusman.get(filo.bolge_id, 0.0) + filo.guc
	for bolge_id: String in dusman:
		if dusman[bolge_id] > dost.get(bolge_id, 0.0):
			sonuc[bolge_id] = true
	_abluka_onbellegi[ulke_id] = sonuc
	return sonuc


## Filonun geçemeyeceği geçitler: kontrol edenlerinden biri sahibiyle savaşta olanlar ve olayla
## kapananlar.
func kapali_gecitler(oyun: Oyun, ulke_id: String, su_anki_saat: int) -> Array[String]:
	var sonuc: Array[String] = []
	for gecit: Dictionary in oyun.ticaret.gecitler:
		var gecit_id: String = gecit["id"]
		if int(oyun.ticaret.kapali_gecitler.get(gecit_id, -1)) > su_anki_saat:
			sonuc.append(gecit_id)
			continue
		for sahip: String in oyun.ticaret.gecit_sahipleri(oyun, gecit_id):
			if sahip != ulke_id and oyun.savasta_mi(sahip, ulke_id):
				sonuc.append(gecit_id)
				break
	return sonuc


# --- Kurma ve hareket ------------------------------------------------------------------

func filo_ekle(sahip: String, bolge_id: String, guc: float = -1.0) -> Filo:
	var filo: Filo = Filo.new()
	filo.sahip = sahip
	filo.bolge_id = bolge_id
	filo.guc = baslangic_gucu if guc < 0.0 else guc
	filolar.append(filo)
	_abluka_onbellegi = {}
	return filo


## Filoları deniz yoluyla verilen kıyı bölgesine yürütür (hepsi aynı bölgeden). Hedef kıyı
## değilse ya da yol yoksa (ör. düşmanın tuttuğu geçit) false döner.
func filolari_yurut(oyun: Oyun, liste: Array[Filo], hedef_bolge_id: String, su_anki_saat: int) -> bool:
	if liste.is_empty() or not oyun.ticaret.kiyi_bolgeleri.has(hedef_bolge_id):
		return false
	var kaynak: String = liste[0].bolge_id
	if kaynak == hedef_bolge_id:
		return false
	var rota: Dictionary = oyun.ticaret.ag.rota_bul(kaynak, hedef_bolge_id, [],
			kapali_gecitler(oyun, liste[0].sahip, su_anki_saat))
	# Sorguda yalnızca başlangıç ve bitiş bölgesinin kara düğümü açıktır: yol karadan geçemez.
	if rota.is_empty():
		return false
	var varis: int = su_anki_saat + maxi(1, roundi(float(rota["uzunluk"]) * saat_birim_basi))
	var yol: PackedVector2Array = PackedVector2Array(rota.get("yol", []))
	_abluka_onbellegi = {}
	for filo: Filo in liste:
		filo.hedef_bolge_id = hedef_bolge_id
		filo.varis_saati = varis
		filo.cikis_saati = su_anki_saat
		filo.yol = yol
	oyun.filolar_degisti.emit()
	return true


## Filoları yarıya ayırır (tek filoda gücü böler); ayrılan yarıyı döndürür.
func yariya_ayir(liste: Array[Filo]) -> Array[Filo]:
	var ayrilan: Array[Filo] = []
	if liste.is_empty():
		return ayrilan
	if liste.size() == 1:
		var tek: Filo = liste[0]
		if tek.guc < asgari_guc * 2.0:
			return ayrilan
		tek.guc *= 0.5
		ayrilan.append(filo_ekle(tek.sahip, tek.bolge_id, tek.guc))
		return ayrilan
	@warning_ignore("integer_division")
	for i: int in liste.size() / 2:
		ayrilan.append(liste[i])
	return ayrilan


func terhis_et(oyun: Oyun, liste: Array[Filo]) -> int:
	var sayi: int = 0
	for filo: Filo in liste:
		if filolar.has(filo):
			filolar.erase(filo)
			sayi += 1
	if sayi > 0:
		_abluka_onbellegi = {}
		oyun.filolar_degisti.emit()
	return sayi


# --- Saat ve gün -----------------------------------------------------------------------

## Her saat: varan filolar yerine geçer; aynı kıyıda savaştaki ülkelerin filoları çarpışır.
func saati_isle(oyun: Oyun, su_anki_saat: int) -> void:
	_abluka_onbellegi = {}
	if filolar.is_empty():
		return
	for bolge_id: String in muharebeler.keys():
		if muharebeler[bolge_id] < su_anki_saat - 1:
			muharebeler.erase(bolge_id)
	var degisti: bool = false
	var bolgeler: Dictionary[String, Array] = {}
	for filo: Filo in filolar:
		if filo.yuruyor_mu() and su_anki_saat >= filo.varis_saati:
			filo.bolge_id = filo.hedef_bolge_id
			filo.hedef_bolge_id = ""
			filo.varis_saati = -1
			filo.yol = PackedVector2Array()
			degisti = true
		if not filo.yuruyor_mu():
			if not bolgeler.has(filo.bolge_id):
				bolgeler[filo.bolge_id] = []
			bolgeler[filo.bolge_id].append(filo)
	for bolge_id: String in bolgeler:
		var buradakiler: Array = bolgeler[bolge_id]
		if buradakiler.size() > 1 and _muharebe(oyun, bolge_id, buradakiler, su_anki_saat):
			degisti = true
	if degisti:
		oyun.filolar_degisti.emit()


## Bir kıyıdaki filolar arasında bir saatlik deniz muharebesi; muharebe olduysa true.
func _muharebe(oyun: Oyun, bolge_id: String, buradakiler: Array, su_anki_saat: int) -> bool:
	var guc: Dictionary[String, float] = {}
	for filo: Filo in buradakiler:
		guc[filo.sahip] = guc.get(filo.sahip, 0.0) + filo.guc
	if guc.size() < 2:
		return false
	# Her ülkenin karşısındaki (savaştığı) toplam güç.
	var karsi: Dictionary[String, float] = {}
	for a: String in guc:
		var toplam: float = 0.0
		for b: String in guc:
			if a != b and oyun.savasta_mi(a, b):
				toplam += guc[b]
		if toplam > 0.0:
			karsi[a] = toplam
	if karsi.is_empty():
		return false
	if int(muharebeler.get(bolge_id, -10)) < su_anki_saat - 1:
		muharebe_sayisi += 1
		oyun.deniz_muharebesi_basladi.emit(bolge_id)
	muharebeler[bolge_id] = su_anki_saat
	for sahip: String in karsi:
		var kayip: float = saatlik_kayip_orani * karsi[sahip]
		var oran: float = minf(1.0, kayip / maxf(guc[sahip], 0.001))
		for filo: Filo in buradakiler:
			if filo.sahip == sahip:
				filo.guc -= filo.guc * oran
	for filo: Filo in buradakiler:
		if filo.guc < asgari_guc:
			filolar.erase(filo)
	# Karşısının `cekilme_esigi` katından zayıf düşen taraf en yakın kendi limanına çekilir.
	for sahip: String in karsi:
		var kalan: float = 0.0
		var kendi: Array[Filo] = []
		for filo: Filo in buradakiler:
			if filo.sahip == sahip and filolar.has(filo):
				kalan += filo.guc
				kendi.append(filo)
		if kendi.is_empty() or kalan >= cekilme_esigi * karsi[sahip]:
			continue
		var us: String = _en_yakin_us(oyun, sahip, bolge_id)
		if us == "" or not filolari_yurut(oyun, kendi, us, su_anki_saat):
			for filo: Filo in kendi:
				filolar.erase(filo)
	return true


func _en_yakin_us(oyun: Oyun, ulke_id: String, bolge_id: String) -> String:
	var konum: Vector2 = oyun.dunya.bolgeler[bolge_id].konum
	var secilen: String = ""
	var en_yakin: float = INF
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
		if bolge.id == bolge_id or bolge.liman < 1 or not oyun.ticaret.kiyi_bolgeleri.has(bolge.id):
			continue
		var uzaklik: float = konum.distance_squared_to(bolge.konum)
		if uzaklik < en_yakin:
			en_yakin = uzaklik
			secilen = bolge.id
	return secilen


## Gün başında (`abluka_guncelleme_gun` günde bir): abluka görüntüsü yenilenir; değişen ülkelerin
## ticaret rotaları yeniden hesaplanacak.
func gunu_isle(oyun: Oyun) -> void:
	_us_onbellegi = {}
	_gun_sayaci += 1
	if (_gun_sayaci - 1) % abluka_guncelleme_gun != 0:
		return
	var yeni: Dictionary[String, Dictionary] = {}
	var sahipler: Dictionary[String, bool] = {}
	for filo: Filo in filolar:
		sahipler[filo.sahip] = true
	# Yalnızca filosu olan ülkelerin düşmanları ablukada olabilir.
	for sahip: String in sahipler:
		for dusman: Variant in (oyun._ulke_savaslari.get(sahip, {}) as Dictionary):
			var d: String = str(dusman)
			if not yeni.has(d):
				var bolgeler: Dictionary[String, bool] = abluka_bolgeleri(oyun, d)
				if not bolgeler.is_empty():
					yeni[d] = bolgeler
	for ulke_id: String in yeni:
		if yeni[ulke_id] != ablukalar.get(ulke_id, {}):
			oyun.ticaret.iliskiler_degisti(ulke_id, ulke_id)
	for ulke_id: String in ablukalar:
		if not yeni.has(ulke_id):
			oyun.ticaret.iliskiler_degisti(ulke_id, ulke_id)
	ablukalar = yeni


## Teslim olan ülkenin filoları batar (silinir).
func ulke_yok_oldu(oyun: Oyun, ulke_id: String) -> void:
	var kalanlar: Array[Filo] = []
	for filo: Filo in filolar:
		if filo.sahip != ulke_id:
			kalanlar.append(filo)
	if kalanlar.size() != filolar.size():
		filolar = kalanlar
		_abluka_onbellegi = {}
		oyun.filolar_degisti.emit()


# --- Yapay zekâ ------------------------------------------------------------------------

## Günde bir: filo kurar (savaşta zarla, savaştığı ülkelerden birinin kıyısı ya da filosu
## varsa; barışta `yz_baris_filo_olasiligi` ile tek filoya kadar), savaşta filolarını abluka ya
## da savunma için yürütür; barışta bir filodan fazlasını terhis eder (bakım tasarrufu).
func yz_dusun(oyun: Oyun, ulke_id: String, su_anki_saat: int, zar: float) -> void:
	var kendi: Array[Filo] = ulkenin_filolari(ulke_id)
	var savaslari: Dictionary = oyun._ulke_savaslari.get(ulke_id, {})
	if kendi.is_empty() and savaslari.is_empty() and yz_baris_filo_olasiligi <= 0.0:
		return
	var us: String = en_iyi_us(oyun, ulke_id)
	if us == "":
		return
	var dusmanlar: Array[String] = []
	for dusman: Variant in (oyun._ulke_savaslari.get(ulke_id, {}) as Dictionary):
		var d: String = str(dusman)
		if en_iyi_us(oyun, d) != "" or not ulkenin_filolari(d).is_empty():
			dusmanlar.append(d)
	var savasta: bool = not dusmanlar.is_empty()
	if not savasta and kendi.size() > 1:
		terhis_et(oyun, kendi.slice(1))
		kendi = kendi.slice(0, 1)
	var sinir: int = yz_azami_filo if savasta else 1
	var olasilik: float = yz_savas_filo_olasiligi if savasta else yz_baris_filo_olasiligi
	if kendi.size() < sinir and zar < olasilik and oyun.hazineler.get(ulke_id, 0.0) >= oyun.filo_maliyeti(ulke_id):
		var gelir: float = oyun.ekonomi.gunluk_gelir(oyun, ulke_id)
		if oyun.ekonomi.net(oyun, ulke_id) - bakim >= oyun._yz_uretim_net_payi * gelir:
			oyun.filo_sirala(ulke_id, us)
	var duranlar: Array[Filo] = []
	var toplam: float = 0.0
	for filo: Filo in kendi:
		if not filo.yuruyor_mu():
			duranlar.append(filo)
			toplam += filo.guc
	if duranlar.is_empty():
		return
	var hedef: String = us
	if savasta:
		# En zayıf savunulan düşman limanı: oradaki düşman filolarının gücü bizimkinin altındaysa.
		var en_iyi_fark: float = 0.0
		for d: String in dusmanlar:
			var liman: String = en_iyi_us(oyun, d)
			if liman == "":
				continue
			var orada: float = 0.0
			for filo: Filo in bolgedeki_filolar(liman):
				if filo.sahip == d:
					orada += filo.guc
			if toplam >= yz_saldiri_esigi * orada and toplam - orada > en_iyi_fark:
				en_iyi_fark = toplam - orada
				hedef = liman
	# Hepsi bir arada gider (dağınık filo kolay batar).
	var gidecekler: Array[Filo] = []
	for filo: Filo in duranlar:
		if filo.bolge_id != hedef:
			gidecekler.append(filo)
	var gruplar: Dictionary[String, Array] = {}
	for filo: Filo in gidecekler:
		if not gruplar.has(filo.bolge_id):
			gruplar[filo.bolge_id] = []
		gruplar[filo.bolge_id].append(filo)
	for bolge_id: String in gruplar:
		var grup: Array[Filo] = []
		grup.assign(gruplar[bolge_id])
		filolari_yurut(oyun, grup, hedef, su_anki_saat)


# --- Kayıt -----------------------------------------------------------------------------

func kayit_verisi() -> Array:
	var veri: Array = []
	for filo: Filo in filolar:
		veri.append({"sahip": filo.sahip, "bolge_id": filo.bolge_id, "guc": filo.guc,
			"hedef_bolge_id": filo.hedef_bolge_id, "varis_saati": filo.varis_saati,
			"cikis_saati": filo.cikis_saati})
	return veri


func kayittan_yukle(oyun: Oyun, veri: Array) -> void:
	filolar = []
	for f: Dictionary in veri:
		var bolge_id: String = str(f.get("bolge_id", ""))
		if not oyun.dunya.bolgeler.has(bolge_id):
			continue
		var filo: Filo = filo_ekle(str(f.get("sahip", "")), bolge_id, float(f.get("guc", baslangic_gucu)))
		var hedef: String = str(f.get("hedef_bolge_id", ""))
		if hedef != "" and oyun.dunya.bolgeler.has(hedef):
			filo.hedef_bolge_id = hedef
			filo.varis_saati = int(f.get("varis_saati", -1))
			filo.cikis_saati = int(f.get("cikis_saati", -1))
			var rota: Dictionary = oyun.ticaret.ag.rota_bul(bolge_id, hedef, [], [])
			filo.yol = PackedVector2Array(rota.get("yol", []))
	ablukalar = {}
