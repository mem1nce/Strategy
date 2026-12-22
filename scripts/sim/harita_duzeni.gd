class_name HaritaDuzeni
extends RefCounted
## Serbest mod ve kendi ülken (TASARIM.md 5f): oyun başlamadan bölgelerin ev sahibini değiştirir ve
## oyuncunun kendi ülkesini (`ID`) kurar. Ayarlar data/custom_country.json'da. Durumu (kendi ülkenin
## tanımı ve düzenlenmiş bölgeler) kayıtta saklanır; yüklemede her şey bundan yeniden hesaplanır.

const AYAR_DOSYASI: String = "res://data/custom_country.json"
## Kendi ülkenin kodu (gerçek bir ülke koduyla çakışmaz).
const ID: String = "OZL"

static var _ayarlar: Dictionary = {}

## Kendi ülkenin tanımı: {"ad", "renk" (renk metni), "bayrak" ({"desen", "renkler"})}; boşsa yok.
var ozel: Dictionary = {}
## Düzenlenmiş bölgeler: bölge id'si -> yeni ev sahibi (yalnızca özgün ülkesinden farklı olanlar).
var bolgeler: Dictionary[String, String] = {}
## "Geri al" yığını: [bölge id'si, eski ev sahibi]. Kayda girmez.
var _geri: Array[Array] = []


static func ayarlar() -> Dictionary:
	if _ayarlar.is_empty():
		_ayarlar = VeriOkuyucu.sozluk_oku(AYAR_DOSYASI)
	return _ayarlar


## Seçilebilir renkler (harita rengi ve bayrak şeritleri).
static func renkler() -> Array[Color]:
	var sonuc: Array[Color] = []
	for metin: Variant in (ayarlar().get("renkler", []) as Array):
		sonuc.append(Color(str(metin)))
	return sonuc


## Kendi ülkenin bayrağında seçilebilen renkler: temel renkler, Bayrak atölyesi açıksa ek renkler de.
static func bayrak_renkleri() -> Array[Color]:
	var sonuc: Array[Color] = renkler()
	if Magaza.acik_mi("renk", "ek_renkler"):
		for metin: Variant in (ayarlar().get("ek_renkler", []) as Array):
			sonuc.append(Color(str(metin)))
	return sonuc


## Bayrak desenleri: {"id", "ad", "renk_sayisi"}.
static func desenler() -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for d: Variant in (ayarlar().get("desenler", []) as Array):
		sonuc.append(d as Dictionary)
	return sonuc


static func desen(desen_id: String) -> Dictionary:
	for d: Dictionary in desenler():
		if str(d.get("id", "")) == desen_id:
			return d
	return {}


static func desen_acik_mi(desen_id: String) -> bool:
	return Magaza.acik_mi("desen", desen_id)


## Bayrağın deseni; eski kayıtlarda desen yerine "yon" (yatay / dikey) yazar.
static func bayrak_deseni(bayrak: Dictionary) -> String:
	return str(bayrak.get("desen", bayrak.get("yon", "yatay")))


static func ucretsiz_azami_bolge() -> int:
	return int(ayarlar().get("ucretsiz_azami_bolge", 8))


## Harita düzenlendi mi (en az bir bölgenin ev sahibi değişti)?
func var_mi() -> bool:
	return not bolgeler.is_empty()


## Geri alınacak bir adım var mı?
func geri_alinabilir_mi() -> bool:
	return not _geri.is_empty()


## Kendi ülkeni kurar ya da günceller (ad, harita rengi, bayrak). Ad boşsa varsayılan ad; uzunsa kesilir.
func ozel_ulkeyi_tanimla(oyun: Oyun, ad: String, renk: Color, bayrak: Dictionary) -> Ulke:
	var temiz: String = ad.strip_edges().left(int(ayarlar().get("ad_azami_harf", 24)))
	if temiz == "":
		temiz = Dil.m(str(ayarlar().get("varsayilan_ad", "Yeni Devlet")))
	ozel = {"ad": temiz, "renk": renk.to_html(false), "bayrak": bayrak.duplicate(true)}
	return _ozel_ulkeyi_kur(oyun)


func _ozel_ulkeyi_kur(oyun: Oyun) -> Ulke:
	var ulke: Ulke = oyun.dunya.ulkeler.get(ID)
	if ulke == null:
		ulke = Ulke.new()
		ulke.id = ID
		ulke.kita = Sefer.kitasi(oyun.sefer)
		oyun.dunya.ulkeler[ID] = ulke
		oyun.dunya.ulke_listesi.append(ulke)
	ulke.ad = str(ozel.get("ad", ""))
	ulke.ozel_renk = Color(str(ozel.get("renk", "#2E86C1")))
	ulke.ozel_bayrak = ozel.get("bayrak", {})
	return ulke


## Bölge fırçanın ülkesine verilebilir mi? Verilebilirse boş metin, yoksa nedeni.
## `serbest`: serbest mod açık mı (başka ülkeyle boyama ve sınırsız kendi ülken).
func boyanabilir_mi(oyun: Oyun, bolge_id: String, firca: String, serbest: bool) -> String:
	var bolge: Bolge = oyun.dunya.bolgeler.get(bolge_id)
	if bolge == null or not oyun.dunya.ulkeler.has(firca):
		return "Önce bir fırça seç."
	if oyun.oyuncu_secildi_mi():
		return "Harita yalnızca oyun başlamadan düzenlenir."
	if bolge.sahip == firca:
		return ""  # Zaten onun; bir şey yapılmaz.
	if not oyun.seferde_mi(bolge.sahip) or (firca != ID and not oyun.seferde_mi(firca)):
		return "Bu bölge seferin dışında."
	if oyun.dunya.ulkenin_bolge_sayisi(bolge.sahip) <= 1:
		return "Bir ülkenin son bölgesi alınamaz."
	if not serbest:
		if firca != ID:
			return "Başka ülkelerin sınırlarını değiştirmek serbest modla açılır."
		if oyun.dunya.ulkenin_bolge_sayisi(ID) >= ucretsiz_azami_bolge():
			return Dil.m("Ücretsiz sürümde kendi ülken en çok %d bölge alır.") % ucretsiz_azami_bolge()
	return ""


## Bölgeyi fırçanın ülkesine verir (geri alınabilir). Verilemezse nedenini döndürür.
func boya(oyun: Oyun, bolge_id: String, firca: String, serbest: bool) -> String:
	var neden: String = boyanabilir_mi(oyun, bolge_id, firca, serbest)
	var bolge: Bolge = oyun.dunya.bolgeler.get(bolge_id)
	if neden != "" or bolge.sahip == firca:
		return neden
	var eski: String = bolge.ev_sahibi
	_geri.append([bolge_id, eski])
	_ata(oyun, bolge, firca)
	_ulkeleri_yenile(oyun, [eski, firca])
	return ""


## Son boyamayı geri alır.
func geri_al(oyun: Oyun) -> bool:
	if _geri.is_empty():
		return false
	var adim: Array = _geri.pop_back()
	var bolge: Bolge = oyun.dunya.bolgeler.get(str(adim[0]))
	if bolge == null:
		return false
	var simdiki: String = bolge.ev_sahibi
	_ata(oyun, bolge, str(adim[1]))
	_ulkeleri_yenile(oyun, [simdiki, str(adim[1])])
	return true


## Düzenleme bitti: geri alma yığını boşalır; bölgesi kalmayan kendi ülken silinir.
func bitir(oyun: Oyun) -> void:
	_geri.clear()
	var ulke: Ulke = oyun.dunya.ulkeler.get(ID)
	if ulke != null and oyun.dunya.ulkenin_bolge_sayisi(ID) == 0:
		oyun.dunya.ulkeler.erase(ID)
		oyun.dunya.ulke_listesi.erase(ulke)
		oyun.hazineler.erase(ID)
		ozel = {}
	# Başkentler değişmiş olabilir: özgün binalar ve birimler (eşit başlangıçta birim yok) yeniden dağıtılır.
	oyun.ozgun.kur(oyun.dunya)
	if oyun.kural_degeri("esit_baslangic") <= 0.0:
		Ozgun.baslangicta_dagit(oyun.dunya, oyun.birlikler)


## Bölgenin sahibi ve ev sahibi `ulke_id` olur; içindeki tümenler de ona geçer.
func _ata(oyun: Oyun, bolge: Bolge, ulke_id: String) -> void:
	var eski: String = bolge.sahip
	bolge.ev_sahibi = ulke_id
	bolge.sahip = ulke_id
	bolge.isyan = 0.0
	if ulke_id == bolge.koken:
		bolgeler.erase(bolge.id)
	else:
		bolgeler[bolge.id] = ulke_id
	for birlik: Birlik in oyun.birlikler:
		if birlik.bolge_id == bolge.id and birlik.sahip == eski:
			birlik.sahip = ulke_id
	oyun._dizini_gecersiz_kil()
	oyun._ulke_birlik_bolgelerini_hesapla()


## Ülkelerin nüfusu, GSYH'si, başkenti (ve kendi ülkenin kıtası, kutusu, hazinesi) ev sahipliğine göre.
func _ulkeleri_yenile(oyun: Oyun, idler: Array) -> void:
	var dunya: Dunya = oyun.dunya
	for ulke_id: Variant in idler:
		var ulke: Ulke = dunya.ulkeler.get(str(ulke_id))
		if ulke == null:
			continue
		var evler: Array[Bolge] = []
		for bolge: Bolge in dunya.bolge_listesi:
			if bolge.ev_sahibi == ulke.id:
				evler.append(bolge)
		var nufus: int = 0
		var gsyh: float = 0.0
		var en_kalabalik: Bolge = null
		var kitalar: Dictionary[String, int] = {}
		for bolge: Bolge in evler:
			nufus += bolge.nufus
			var koken: Ulke = dunya.ulkeler.get(bolge.koken)
			if koken != null and koken.ozgun_nufus > 0:
				gsyh += float(koken.ozgun_gsyh) * float(bolge.nufus) / float(koken.ozgun_nufus)
				kitalar[koken.kita] = int(kitalar.get(koken.kita, 0)) + 1
			if en_kalabalik == null or bolge.nufus > en_kalabalik.nufus:
				en_kalabalik = bolge
		ulke.nufus = nufus
		ulke.gsyh_milyon_dolar = roundi(gsyh)
		# Başkent: özgün başkent evdeyse o, değilse şimdiki başkent evdeyse o, yoksa en kalabalık bölge.
		var baskent: String = ""
		for aday: String in [ulke.ozgun_baskent, ulke.baskent_bolgesi]:
			if baskent == "" and aday != "" and dunya.bolgeler.has(aday) and dunya.bolgeler[aday].ev_sahibi == ulke.id:
				baskent = aday
		if baskent == "" and en_kalabalik != null:
			baskent = en_kalabalik.id
		ulke.baskent_bolgesi = baskent
		for bolge: Bolge in evler:
			bolge.baskent = bolge.id == baskent
		if ulke.id == ID:
			_ozel_ulke_olculeri(oyun, ulke, evler, kitalar)


func _ozel_ulke_olculeri(oyun: Oyun, ulke: Ulke, evler: Array[Bolge], kitalar: Dictionary[String, int]) -> void:
	var en_cok: int = 0
	for kita: String in kitalar:
		if kitalar[kita] > en_cok:
			en_cok = kitalar[kita]
			ulke.kita = kita
	var kutu: Rect2 = Rect2()
	for i: int in evler.size():
		kutu = evler[i].sinir_kutusu() if i == 0 else kutu.merge(evler[i].sinir_kutusu())
	ulke.anakara_kutusu = kutu
	if oyun.dunya.bolgeler.has(ulke.baskent_bolgesi):
		ulke.etiket = oyun.dunya.bolgeler[ulke.baskent_bolgesi].etiket
	oyun.hazineler[ID] = oyun.ekonomi.baslangic_gun_geliri * oyun.ulkenin_geliri(ID, 0)


## Başkentler boyama sırasına bağlı olabildiği için, özgün başkentinde olmayanlar da yazılır.
func kayit_verisi(oyun: Oyun) -> Dictionary:
	var baskentler: Dictionary = {}
	if var_mi():
		for ulke: Ulke in oyun.dunya.ulke_listesi:
			if ulke.baskent_bolgesi != ulke.ozgun_baskent:
				baskentler[ulke.id] = ulke.baskent_bolgesi
	return {"ozel": ozel, "bolgeler": bolgeler, "baskentler": baskentler}


## Kayıttaki düzeni taze dünyaya uygular (Oyun.kayittan_yukle'nin başında). Bilinmeyen bölge ve
## ülkeler atlanır.
func kayittan_yukle(oyun: Oyun, veri: Dictionary) -> void:
	ozel = {}
	bolgeler = {}
	_geri.clear()
	var ozel_veri: Dictionary = veri.get("ozel", {})
	if not ozel_veri.is_empty():
		ozel = ozel_veri.duplicate(true)
		_ozel_ulkeyi_kur(oyun)
	var etkilenen: Dictionary[String, bool] = {}
	var kayitli: Dictionary = veri.get("bolgeler", {})
	for bolge_id: Variant in kayitli:
		var bolge: Bolge = oyun.dunya.bolgeler.get(str(bolge_id))
		var ulke_id: String = str(kayitli[bolge_id])
		if bolge == null or not oyun.dunya.ulkeler.has(ulke_id):
			continue
		etkilenen[bolge.ev_sahibi] = true
		etkilenen[ulke_id] = true
		_ata(oyun, bolge, ulke_id)
	# _ulkeleri_yenile, hâlâ ülkenin olan başkenti korur.
	var baskentler: Dictionary = veri.get("baskentler", {})
	for ulke_id: Variant in baskentler:
		if oyun.dunya.ulkeler.has(str(ulke_id)):
			oyun.dunya.ulkeler[str(ulke_id)].baskent_bolgesi = str(baskentler[ulke_id])
			etkilenen[str(ulke_id)] = true
	_ulkeleri_yenile(oyun, etkilenen.keys())
	oyun.ozgun.kur(oyun.dunya)
