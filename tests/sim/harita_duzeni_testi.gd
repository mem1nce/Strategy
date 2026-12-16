extends RefCounted
## Serbest mod ve kendi ülken (TASARIM.md 5f).

const BAYRAK: Dictionary = {"yon": "dikey", "renkler": ["#c0392b", "#f4f1e8", "#2e86c1"]}


func _oyun() -> Oyun:
	return Oyun.new(Dunya.yukle())


func _kendi_ulken(oyun: Oyun) -> Ulke:
	return oyun.duzen.ozel_ulkeyi_tanimla(oyun, "  Deneme Cumhuriyeti  ", Color("#16a085"), BAYRAK)


func sina_ayarlar_gecerli() -> String:
	if HaritaDuzeni.renkler().size() != 8:
		return "Sekiz renk olmalı."
	if HaritaDuzeni.ucretsiz_azami_bolge() < 1:
		return "Ücretsiz bölge sınırı en az 1 olmalı."
	if str(Magaza.paketi("ozellik", "serbest_mod").get("id", "")) != "serbest_mod":
		return "Serbest mod kendi ürünüyle açılmalı."
	return ""


func sina_kendi_ulken_kurulur_ve_bolge_alir() -> String:
	var oyun: Oyun = _oyun()
	var tur: Ulke = oyun.dunya.ulkeler["TUR"]
	var tur_nufus: int = tur.nufus
	var baskent: String = tur.baskent_bolgesi
	var ulke: Ulke = _kendi_ulken(oyun)
	if ulke.ad != "Deneme Cumhuriyeti" or ulke.id != HaritaDuzeni.ID or ulke.ozel_renk != Color("#16a085"):
		return "Kendi ülkenin adı (kırpılmış), kodu ve rengi tanımdan gelmeli: %s" % ulke.ad
	var bolge: Bolge = oyun.dunya.bolgeler[baskent]
	var sanayi: float = oyun.bolge_sanayisi(bolge, 0)
	var tumenler: int = oyun.bolgedeki_birlikler(baskent).size()
	var neden: String = oyun.duzen.boya(oyun, baskent, HaritaDuzeni.ID, false)
	if neden != "":
		return "Başkent boyanabilmeli: %s" % neden
	if bolge.sahip != HaritaDuzeni.ID or bolge.ev_sahibi != HaritaDuzeni.ID:
		return "Bölgenin sahibi ve ev sahibi kendi ülken olmalı."
	if oyun.bolgedeki_birlikler(baskent).size() != tumenler or tumenler == 0:
		return "Bölgedeki tümenler kendi ülkene geçmeli."
	for birlik: Birlik in oyun.bolgedeki_birlikler(baskent):
		if birlik.sahip != HaritaDuzeni.ID:
			return "Tümenin sahibi kendi ülken olmalı."
	oyun.dunya.bolgeler[baskent].taban_sanayi = -1.0
	if not is_equal_approx(oyun.bolge_sanayisi(bolge, 0), sanayi):
		return "Bölgenin sanayisi değişmemeli."
	if tur.baskent_bolgesi == baskent or not oyun.dunya.bolgeler[tur.baskent_bolgesi].baskent:
		return "Türkiye'nin başkenti başka bölgeye geçmeli."
	if ulke.baskent_bolgesi != baskent or not bolge.baskent:
		return "Kendi ülkenin başkenti tek bölgesi olmalı."
	if tur.nufus + ulke.nufus != tur_nufus:
		return "Nüfus iki ülke arasında bölünmeli."
	if ulke.kita != "Asya" or float(oyun.hazineler.get(HaritaDuzeni.ID, 0.0)) <= 0.0:
		return "Kendi ülkenin kıtası Asya, hazinesi artı olmalı."
	if not oyun.oyuncuyu_sec(HaritaDuzeni.ID):
		return "Kendi ülkenle oynanabilmeli."
	if not oyun.duzen.var_mi():
		return "Harita düzenlenmiş sayılmalı (başarım açılmaz)."
	return ""


func sina_sinirlar() -> String:
	var oyun: Oyun = _oyun()
	_kendi_ulken(oyun)
	var tur: Ulke = oyun.dunya.ulkeler["TUR"]
	var azami: int = HaritaDuzeni.ucretsiz_azami_bolge()
	for i: int in azami:
		var neden: String = oyun.duzen.boya(oyun, tur.baslangic_bolgeleri[i], HaritaDuzeni.ID, false)
		if neden != "":
			return "%d. bölge boyanabilmeli: %s" % [i + 1, neden]
	if oyun.duzen.boya(oyun, tur.baslangic_bolgeleri[azami], HaritaDuzeni.ID, false) == "":
		return "Ücretsiz sürümde sınırdan fazla bölge alınmamalı."
	if oyun.duzen.boya(oyun, tur.baslangic_bolgeleri[azami], HaritaDuzeni.ID, true) != "":
		return "Serbest modda sınır olmamalı."
	if oyun.duzen.boya(oyun, "GRC_1", "TUR", false) == "":
		return "Serbest mod yokken başka ülkeyle boyanmamalı."
	# Tek bölgeli bir ülke bul: son bölgesi alınamaz.
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if oyun.dunya.ulkenin_bolge_sayisi(ulke.id) == 1:
			var son: String = oyun.dunya.ulkenin_bolgeleri(ulke.id)[0].id
			if oyun.duzen.boya(oyun, son, HaritaDuzeni.ID, true) == "":
				return "Bir ülkenin son bölgesi alınmamalı: %s." % ulke.id
			break
	var sefer: Oyun = _oyun()
	Sefer.uygula(sefer, "avrupa")
	_kendi_ulken(sefer)
	if sefer.duzen.boya(sefer, "TUR_1", HaritaDuzeni.ID, true) == "" and not sefer.seferde_mi("TUR"):
		return "Seferin dışındaki bölge boyanmamalı."
	if sefer.duzen.boya(sefer, "USA_1", HaritaDuzeni.ID, true) == "":
		return "Avrupa seferinde ABD bölgesi boyanmamalı."
	return ""


func sina_geri_al_ve_bitir() -> String:
	var oyun: Oyun = _oyun()
	_kendi_ulken(oyun)
	var tur: Ulke = oyun.dunya.ulkeler["TUR"]
	var baskent: String = tur.baskent_bolgesi
	oyun.duzen.boya(oyun, baskent, HaritaDuzeni.ID, false)
	oyun.duzen.boya(oyun, "GRC_1", "TUR", true)
	if not oyun.duzen.geri_al(oyun) or oyun.dunya.bolgeler["GRC_1"].sahip != "GRC":
		return "Geri al son boyamayı kaldırmalı."
	oyun.duzen.geri_al(oyun)
	if oyun.dunya.bolgeler[baskent].ev_sahibi != "TUR" or tur.baskent_bolgesi != baskent:
		return "Geri alınca Türkiye başkentini geri almalı."
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == HaritaDuzeni.ID:
			return "Geri alınca tümenler eski sahibine dönmeli."
	if oyun.duzen.var_mi() or oyun.duzen.geri_alinabilir_mi():
		return "Her şey geri alınınca düzen boş olmalı."
	oyun.duzen.bitir(oyun)
	if oyun.dunya.ulkeler.has(HaritaDuzeni.ID):
		return "Bölgesi olmayan kendi ülken silinmeli."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	_kendi_ulken(oyun)
	var tur: Ulke = oyun.dunya.ulkeler["TUR"]
	var alinanlar: Array[String] = [tur.baskent_bolgesi, tur.baslangic_bolgeleri[1], tur.baslangic_bolgeleri[2]]
	for bolge_id: String in alinanlar:
		oyun.duzen.boya(oyun, bolge_id, HaritaDuzeni.ID, false)
	oyun.duzen.boya(oyun, "GRC_1", "TUR", true)
	oyun.duzen.bitir(oyun)
	oyun.oyuncuyu_sec(HaritaDuzeni.ID)
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	var ulke: Ulke = yeni.dunya.ulkeler.get(HaritaDuzeni.ID)
	if ulke == null or ulke.ad != "Deneme Cumhuriyeti" or ulke.ozel_bayrak.get("yon", "") != "dikey":
		return "Kendi ülken kayıttan gelmeli."
	if yeni.oyuncu_ulkesi != HaritaDuzeni.ID or yeni.dunya.ulkenin_bolge_sayisi(HaritaDuzeni.ID) != 3:
		return "Oyuncu kendi ülkesiyle ve üç bölgesiyle yüklenmeli."
	for bolge_id: String in alinanlar:
		if yeni.dunya.bolgeler[bolge_id].ev_sahibi != HaritaDuzeni.ID:
			return "Bölgenin ev sahibi kayıttan gelmeli: %s." % bolge_id
	if yeni.dunya.bolgeler["GRC_1"].sahip != "TUR" or yeni.dunya.bolgeler["GRC_1"].ev_sahibi != "TUR":
		return "Serbest moddaki boyama kayıttan gelmeli."
	if yeni.dunya.ulkeler["TUR"].baskent_bolgesi != oyun.dunya.ulkeler["TUR"].baskent_bolgesi:
		return "Türkiye'nin yeni başkenti aynı olmalı."
	if not is_equal_approx(float(yeni.hazineler[HaritaDuzeni.ID]), float(oyun.hazineler[HaritaDuzeni.ID])):
		return "Kendi ülkenin hazinesi kayıttan gelmeli."
	return ""


func sina_bayrak_desenleri() -> String:
	var desenler: Array[Dictionary] = HaritaDuzeni.desenler()
	var gorulen: Dictionary = {}
	for d: Dictionary in desenler:
		var id: String = str(d.get("id", ""))
		if id == "" or gorulen.has(id) or str(d.get("ad", "")) == "":
			return "Desen kimliği ya da adı eksik ya da yinelenmiş: %s." % id
		if int(d.get("renk_sayisi", 0)) < 2 or int(d.get("renk_sayisi", 0)) > 3:
			return "%s: renk sayısı 2-3 olmalı." % id
		gorulen[id] = true
	if not gorulen.has("yatay") or not gorulen.has("dikey"):
		return "Yatay ve dikey desen olmalı (eski kayıtlar)."
	if HaritaDuzeni.bayrak_deseni(BAYRAK) != "dikey" or HaritaDuzeni.bayrak_deseni({"desen": "hac"}) != "hac":
		return "Eski kayıttaki yön desen sayılmalı."
	var hata: String = ""
	Magaza.sahip_olunanlar = {}
	if not HaritaDuzeni.desen_acik_mi("yatay") or not HaritaDuzeni.desen_acik_mi("dikey"):
		hata = "Şerit desenleri ücretsiz olmalı."
	elif HaritaDuzeni.desen_acik_mi("yildiz"):
		hata = "Yıldız deseni atölyesiz kilitli olmalı."
	elif HaritaDuzeni.bayrak_renkleri().size() != HaritaDuzeni.renkler().size():
		hata = "Atölyesiz yalnızca temel renkler olmalı."
	for urun: String in ["bayrak_atolyesi", "tam_surum"]:
		if hata != "":
			break
		Magaza.sahip_olunanlar = {urun: true}
		for d: Dictionary in desenler:
			if not HaritaDuzeni.desen_acik_mi(str(d["id"])):
				hata = "%s %s desenini açmalı." % [urun, d["id"]]
		var ek: int = (HaritaDuzeni.ayarlar().get("ek_renkler", []) as Array).size()
		if ek == 0 or HaritaDuzeni.bayrak_renkleri().size() != HaritaDuzeni.renkler().size() + ek:
			hata = "%s ek renkleri açmalı." % urun
	Magaza.sahip_olunanlar = {}
	return hata
