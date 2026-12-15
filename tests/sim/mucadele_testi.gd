extends RefCounted
## Mücadeleler (TASARIM.md 5c).


## Sınama tanımı: tanımlara geçici olarak eklenir (veri dosyası değişse de sınamalar bozulmasın).
func _tanim_ekle(t: Dictionary) -> void:
	for eski: Dictionary in Mucadele.tanimlar():
		if eski["id"] == t["id"]:
			Mucadele.tanimlar().erase(eski)
			break
	Mucadele.tanimlar().append(t)


func _bolge_tanimi() -> Dictionary:
	return {"id": "_sina_bolge", "ad": "Sınama", "aciklama": "", "simge": "alan", "ulke": "TUR",
		"senaryo": "serbest", "zorluk": "normal", "sure_gun": 100, "olcu": "bolge", "yildizlar": [16, 18, 20]}


func _kayip_tanimi() -> Dictionary:
	return {"id": "_sina_kayip", "ad": "Sınama", "aciklama": "", "simge": "tahkimat", "ulke": "TUR",
		"senaryo": "serbest", "zorluk": "normal", "sure_gun": 100, "olcu": "kayip", "yildizlar": [3, 1, 0],
		"savas": ["GRC", "BGR"]}


func _oyun(t: Dictionary) -> Oyun:
	Mucadele.en_iyiler = {}
	_tanim_ekle(t)
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	oyun.mucadele.baslat(oyun, str(t["id"]), 0)
	return oyun


## Oyuncunun bölgelerini `sayi` tane olacak şekilde değiştirir (fazlası komşu ülkeden alınır).
func _bolge_sayisini_ayarla(oyun: Oyun, sayi: int) -> void:
	var oyuncu: String = oyun.oyuncu_ulkesi
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		if oyun.dunya.ulkenin_bolge_sayisi(oyuncu) >= sayi:
			return
		if bolge.sahip != oyuncu and bolge.sahip in ["SYR", "IRQ", "IRN", "GEO", "ARM"]:
			bolge.sahip = oyuncu


func sina_veri_dosyasi_gecerli() -> String:
	var dunya: Dunya = Dunya.yukle()
	var tanimlar: Array[Dictionary] = Mucadele.tanimlar()
	var sayi: int = 0
	for t: Dictionary in tanimlar:
		var id: String = str(t.get("id", ""))
		if id.begins_with("_"):
			continue
		sayi += 1
		for alan: String in ["ad", "aciklama", "simge", "ulke", "senaryo", "zorluk", "sure_gun", "olcu", "yildizlar"]:
			if not t.has(alan):
				return "%s: %s alanı yok." % [id, alan]
		if not dunya.ulkeler.has(str(t["ulke"])):
			return "%s: ülke haritada yok (%s)." % [id, t["ulke"]]
		if Senaryo.tanim(str(t["senaryo"])).is_empty():
			return "%s: senaryo yok (%s)." % [id, t["senaryo"]]
		if Zorluk.tanim(str(t["zorluk"])).is_empty():
			return "%s: zorluk yok (%s)." % [id, t["zorluk"]]
		if not FileAccess.file_exists("res://art/icons/%s.svg" % str(t["simge"])):
			return "%s: simge bulunamadı (%s)." % [id, t["simge"]]
		if not str(t["olcu"]) in Mucadele.OLCULER:
			return "%s: bilinmeyen ölçü %s." % [id, t["olcu"]]
		if int(t["sure_gun"]) <= 0:
			return "%s: süre olumlu olmalı." % id
		var esikler: Array = t["yildizlar"]
		if esikler.size() != Mucadele.YILDIZ_SAYISI:
			return "%s: üç yıldız eşiği olmalı." % id
		var cok_iyi: bool = Mucadele.cok_iyi_mi(str(t["olcu"]))
		for i: int in range(1, esikler.size()):
			if (cok_iyi and float(esikler[i]) <= float(esikler[i - 1])) or (not cok_iyi and float(esikler[i]) >= float(esikler[i - 1])):
				return "%s: eşikler zorlaşacak sırada olmalı." % id
		if t["olcu"] == "bolge" and int(esikler[0]) <= (dunya.ulkeler[str(t["ulke"])] as Ulke).baslangic_bolgeleri.size():
			return "%s: bir yıldız için büyümek gerekmeli." % id
		if t["olcu"] == "guc_sirasi" and int(esikler[esikler.size() - 1]) < 1:
			return "%s: güç sırası 1'den küçük olamaz." % id
		if t["olcu"] == "alinan":
			var dusman_bolgesi: int = 0
			for dusman: Variant in (t.get("savas", []) as Array):
				dusman_bolgesi += (dunya.ulkeler[str(dusman)] as Ulke).baslangic_bolgeleri.size()
			if int(esikler[esikler.size() - 1]) > dusman_bolgesi:
				return "%s: düşmanın o kadar bölgesi yok (%d)." % [id, dusman_bolgesi]
		# Bir pakette satılan her mücadele tam sürümde de olmalı (TASARIM 14a).
		if not Magaza.paketi("mucadele", id).is_empty() and not _tam_surum_acar(id):
			return "%s: pakette ama tam sürümde değil." % id
		for dusman: Variant in (t.get("savas", []) as Array):
			if not dunya.ulkeler.has(str(dusman)) or not dunya.ulkeler_komsu_mu(str(dusman), str(t["ulke"])):
				return "%s: savaş ülkesi haritada yok ya da komşu değil: %s." % [id, dusman]
		if int(t.get("savas_gun", 0)) >= int(t["sure_gun"]):
			return "%s: savaş süre dolmadan başlamalı." % id
	if sayi < 2:
		return "En az iki mücadele olmalı, %d var." % sayi
	return ""


func _tam_surum_acar(mucadele_id: String) -> bool:
	for u: Dictionary in Magaza.urunler():
		if u["id"] == "tam_surum":
			return ((u.get("acar", {}) as Dictionary).get("mucadele", []) as Array).has(mucadele_id)
	return false


func sina_baslangic_ulkeyi_secer_ve_savaslari_acar() -> String:
	var oyun: Oyun = _oyun(_kayip_tanimi())
	if oyun.oyuncu_ulkesi != "TUR":
		return "Oyuncunun ülkesi mücadelenin ülkesi olmalı."
	if not oyun.mucadele.suruyor_mu():
		return "Mücadele sürmeli."
	if not oyun.savasta_mi("GRC", "TUR") or not oyun.savasta_mi("BGR", "TUR"):
		return "Tanımdaki ülkeler başta savaşta olmalı."
	if oyun.mucadele.baslangic_bolgeleri.size() != oyun.dunya.ulkenin_bolge_sayisi("TUR"):
		return "Başlangıç bölgeleri saklanmalı."
	if oyun.savas_sisi:
		return "Mücadelede savaş sisi kapalı olmalı."
	var ikinci: Oyun = Oyun.new(Dunya.yukle())
	if ikinci.mucadele.baslat(ikinci, "_yok_boyle_mucadele", 0) or ikinci.oyuncu_secildi_mi():
		return "Bilinmeyen mücadele hiçbir şey yapmamalı."
	return ""


func sina_yildiz_hesabi() -> String:
	var cok: Dictionary = _bolge_tanimi()
	var beklenen: Dictionary = {15: 0, 16: 1, 17: 1, 18: 2, 19: 2, 20: 3, 25: 3}
	for deger: int in beklenen:
		if Mucadele.yildiz_hesapla(cok, deger) != beklenen[deger]:
			return "bolge %d: %d yıldız beklenirdi, %d." % [deger, beklenen[deger], Mucadele.yildiz_hesapla(cok, deger)]
	var az: Dictionary = _kayip_tanimi()
	beklenen = {0: 3, 1: 2, 2: 1, 3: 1, 4: 0}
	for deger: int in beklenen:
		if Mucadele.yildiz_hesapla(az, deger) != beklenen[deger]:
			return "kayip %d: %d yıldız beklenirdi, %d." % [deger, beklenen[deger], Mucadele.yildiz_hesapla(az, deger)]
	return ""


func sina_sure_dolunca_biter() -> String:
	var oyun: Oyun = _oyun(_bolge_tanimi())
	var sonuc: Array[int] = []
	oyun.mucadele_bitti.connect(func(y: int) -> void: sonuc.append(y))
	_bolge_sayisini_ayarla(oyun, 18)
	oyun.gun_basladi(99 * 24)
	if not sonuc.is_empty():
		return "Süre dolmadan bitmemeli."
	if oyun.mucadele.kalan_gun(99 * 24) != 1:
		return "1 gün kalmalı, %d." % oyun.mucadele.kalan_gun(99 * 24)
	oyun.gun_basladi(100 * 24)
	if sonuc != [2]:
		return "Süre dolunca 2 yıldızla bitmeli: %s" % [sonuc]
	oyun.gun_basladi(101 * 24)
	if sonuc.size() != 1:
		return "Mücadele bir kez bitmeli."
	if Mucadele.en_iyi("_sina_bolge") != 2:
		return "En iyi sonuç yazılmalı."
	return ""


func sina_ucuncu_esige_erken_ulasinca_biter() -> String:
	var oyun: Oyun = _oyun(_bolge_tanimi())
	var sonuc: Array[int] = []
	oyun.mucadele_bitti.connect(func(y: int) -> void: sonuc.append(y))
	_bolge_sayisini_ayarla(oyun, 20)
	oyun.gun_basladi(10 * 24)
	if sonuc != [3]:
		return "Üçüncü eşiğe ulaşınca hemen 3 yıldızla bitmeli: %s" % [sonuc]
	return ""


func sina_kayip_olcusu_erken_bitmez() -> String:
	var oyun: Oyun = _oyun(_kayip_tanimi())
	var sonuc: Array[int] = []
	oyun.mucadele_bitti.connect(func(y: int) -> void: sonuc.append(y))
	oyun.gun_basladi(10 * 24)
	if not sonuc.is_empty():
		return "Az iyi ölçüde süre dolmadan bitmemeli."
	var kaybedilen: String = oyun.mucadele.baslangic_bolgeleri[0]
	oyun.dunya.bolgeler[kaybedilen].sahip = "GRC"
	if oyun.mucadele.olc(oyun) != 1:
		return "Bir bölge kaybı sayılmalı."
	# Oyunun öteki günlük kuralları (isyan, tümenler) bölgeyi geri verebilir; burada yalnızca
	# mücadelenin hesabı sınanır.
	var yildiz: int = oyun.mucadele.gunu_isle(oyun, 100 * 24)
	if yildiz != 2 or Mucadele.en_iyi("_sina_kayip") != 2:
		return "1 kayıpla 2 yıldız beklenirdi: %d" % yildiz
	return ""


func sina_teslimde_sifir_yildiz_ve_zafer_denetlenmez() -> String:
	var oyun: Oyun = _oyun(_bolge_tanimi())
	var sonuc: Array[int] = []
	var kayip: Array[bool] = [false]
	var zafer: Array[bool] = [false]
	oyun.mucadele_bitti.connect(func(y: int) -> void: sonuc.append(y))
	oyun.oyun_kaybedildi.connect(func() -> void: kayip[0] = true)
	oyun.oyun_kazanildi.connect(func() -> void: zafer[0] = true)
	# Kıtadaki bütün bölgeler oyuncuya geçse de mücadelede kıta zaferi gelmez.
	var kita: String = oyun.dunya.ulkeler["TUR"].kita
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		if oyun.dunya.ulkeler[bolge.ev_sahibi].kita == kita:
			bolge.sahip = "TUR"
	oyun._zaferi_kontrol_et()
	if zafer[0]:
		return "Mücadelede kıta zaferi denetlenmemeli."
	var oyun2: Oyun = _oyun(_kayip_tanimi())
	oyun2.mucadele_bitti.connect(func(y: int) -> void: sonuc.append(y))
	oyun2.oyun_kaybedildi.connect(func() -> void: kayip[0] = true)
	# Başkent en son: teslim, başkent düşünce denetlenir.
	var baskent: String = oyun2.dunya.ulkeler["TUR"].baskent_bolgesi
	for bolge: Bolge in oyun2.dunya.ulkenin_bolgeleri("TUR"):
		if bolge.id != baskent:
			oyun2._bolgeyi_devret(bolge, "GRC", 24)
	oyun2._bolgeyi_devret(oyun2.dunya.bolgeler[baskent], "GRC", 24)
	if sonuc != [0] or not kayip[0]:
		return "Teslimde 0 yıldızla bitmeli ve kaybetme de yayılmalı: %s %s" % [sonuc, kayip[0]]
	return ""


func sina_en_iyi_yalnizca_artar_ve_kalici() -> String:
	Mucadele.en_iyiler = {}
	if not Mucadele.sonucu_yaz("_sina_kalici", 2):
		return "İlk sonuç yazılmalı."
	if Mucadele.sonucu_yaz("_sina_kalici", 1) or Mucadele.en_iyi("_sina_kalici") != 2:
		return "Daha kötü sonuç yazılmamalı."
	Mucadele.sonucu_yaz("_sina_kalici", 3)
	Mucadele.en_iyiler = {}
	Mucadele.yukle()
	if Mucadele.en_iyi("_sina_kalici") != 3:
		return "En iyi sonuç dosyadan okunmalı."
	var f: FileAccess = FileAccess.open(Mucadele.dosya, FileAccess.WRITE)
	f.store_string("{bozuk")
	f.close()
	Mucadele.yukle()
	if not Mucadele.en_iyiler.is_empty():
		return "Bozuk dosyada hiç sonuç olmamalı."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun(_kayip_tanimi())
	oyun.dunya.bolgeler[oyun.mucadele.baslangic_bolgeleri[0]].sahip = "GRC"
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.mucadele.id != "_sina_kayip" or not yeni.mucadele.suruyor_mu():
		return "Mücadele kayıttan gelmeli."
	if yeni.mucadele.baslangic_bolgeleri != oyun.mucadele.baslangic_bolgeleri:
		return "Başlangıç bölgeleri kayıttan gelmeli."
	if yeni.mucadele.olc(yeni) != 1:
		return "Kayıttan sonra kayıp 1 olmalı, %d." % yeni.mucadele.olc(yeni)
	var normal: Oyun = Oyun.new(Dunya.yukle())
	normal.oyuncuyu_sec("TUR")
	var normal_veri: Dictionary = JSON.parse_string(JSON.stringify(normal.kaydet_icin_veri()))
	var normal_yeni: Oyun = Oyun.new(Dunya.yukle())
	normal_yeni.kayittan_yukle(normal_veri)
	if normal_yeni.mucadele.var_mi():
		return "Normal oyun kayıttan mücadele olarak gelmemeli."
	return ""


func sina_ozet() -> String:
	var oyun: Oyun = _oyun(_bolge_tanimi())
	_bolge_sayisini_ayarla(oyun, 17)
	var ozet: Dictionary = oyun.mucadele.ozet(oyun, 40 * 24)
	if int(ozet.get("deger", -1)) != 17 or int(ozet.get("yildiz", -1)) != 1 or int(ozet.get("esik", -1)) != 18:
		return "Özet: 17 bölge, 1 yıldız, sıradaki eşik 18 olmalı: %s" % ozet
	if int(ozet.get("kalan_gun", -1)) != 60:
		return "60 gün kalmalı: %s" % ozet
	return ""


func sina_barissiz_gunlerde_baris_yapilamaz() -> String:
	var t: Dictionary = _kayip_tanimi()
	t["barissiz_gun"] = 30
	var oyun: Oyun = _oyun(t)
	# Oyuncu en ağır şartı (tazminat ve bölge vermeyi) önerse de reddedilir; iki yönde de.
	var sart: Dictionary = oyun.baris.sart_ozeti(oyun, "TUR", "GRC", -30, -3, 24)
	if bool(sart["kabul"]) or str(sart["engel"]) == "":
		return "Barışsız günlerde şart reddedilmeli ve nedeni yazmalı."
	if oyun.baris_teklif_et("TUR", "GRC", 24, -30, -3) or oyun.baris_teklif_et("GRC", "TUR", 24, 30, 3):
		return "Barışsız günlerde barış yapılmamalı."
	if not oyun.baris.yz_teklifi(oyun, "GRC", "TUR", 24).is_empty() and bool(oyun.baris.yz_teklifi(oyun, "GRC", "TUR", 24).get("kabul", false)):
		return "Yapay zekâ da barışsız günlerde barış bulamamalı."
	if str(oyun.baris.sart_ozeti(oyun, "TUR", "GRC", -30, -3, 30 * 24)["engel"]) != "":
		return "Süre dolunca engel kalkmalı."
	# Başta savaş açmayan bir ülkeyle barış yasağı yok.
	oyun._savasa_gir("SYR", "TUR", 24)
	if str(oyun.baris.sart_ozeti(oyun, "TUR", "SYR", 0, 0, 24)["engel"]) != "":
		return "Yasak yalnızca başta savaş açan ülkeler için olmalı."
	return ""


func sina_hazirlik_suresinden_sonra_savas_baslar() -> String:
	var t: Dictionary = _kayip_tanimi()
	t["savas_gun"] = 30
	t["barissiz_gun"] = 10
	var oyun: Oyun = _oyun(t)
	if oyun.savasta_mi("GRC", "TUR") or oyun.mucadele.savaslar_basladi:
		return "Hazırlıkta savaş olmamalı."
	if int(oyun.mucadele.ozet(oyun, 5 * 24)["savasa_kalan_gun"]) != 25:
		return "Savaşa 25 gün kalmalı: %s" % oyun.mucadele.ozet(oyun, 5 * 24)
	if oyun.mucadele.baris_yasak_mi(oyun, "TUR", "GRC", 5 * 24):
		return "Savaş başlamadan barış yasağı işlememeli."
	# Hazırlıkta kurulan pakt savaşı önlemez.
	oyun.diplomasi.paktlar[Diplomasi.anahtar("TUR", "GRC")] = 999999
	oyun.mucadele.gunu_isle(oyun, 29 * 24)
	if oyun.savasta_mi("GRC", "TUR"):
		return "Gününden önce savaş başlamamalı."
	oyun.mucadele.gunu_isle(oyun, 30 * 24)
	if not oyun.savasta_mi("GRC", "TUR") or not oyun.savasta_mi("BGR", "TUR"):
		return "30. gün savaş başlamalı (pakt olsa da)."
	if oyun.diplomasi.pakt_var_mi("TUR", "GRC"):
		return "Savaş başlayınca pakt düşmeli."
	if int(oyun.mucadele.ozet(oyun, 30 * 24)["savasa_kalan_gun"]) != 0:
		return "Savaş başlayınca geri sayım bitmeli."
	# Barış yasağı savaşın başından sayılır.
	if not oyun.mucadele.baris_yasak_mi(oyun, "TUR", "GRC", 35 * 24):
		return "Savaştan 5 gün sonra barış yasak olmalı."
	if oyun.mucadele.baris_yasak_mi(oyun, "TUR", "GRC", 40 * 24):
		return "Savaştan 10 gün sonra barış serbest olmalı."
	# Kayıttan sonra savaşlar yeniden açılmaz.
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if not yeni.mucadele.savaslar_basladi:
		return "Savaşların başladığı kayıttan gelmeli."
	return ""


func _olcu_tanimi(olcu: String, esikler: Array, savas: Array = []) -> Dictionary:
	return {"id": "_sina_" + olcu, "ad": "Sınama", "aciklama": "", "simge": "alan", "ulke": "TUR",
		"senaryo": "serbest", "zorluk": "normal", "sure_gun": 100, "olcu": olcu, "yildizlar": esikler,
		"savas": savas}


func sina_gelir_olcusu() -> String:
	var oyun: Oyun = _oyun(_olcu_tanimi("gelir", [30.0, 40.0, 50.0]))
	oyun.gun_basladi(24)
	var beklenen: float = snappedf(oyun.ekonomi.gunluk_gelir(oyun, "TUR"), 0.1)
	if not is_equal_approx(oyun.mucadele.olc(oyun), beklenen):
		return "Gelir ölçüsü günlük gelir olmalı: %s, beklenen %s." % [oyun.mucadele.olc(oyun), beklenen]
	if Mucadele.yildiz_hesapla(oyun.mucadele.tanim("_sina_gelir"), 45.0) != 2:
		return "45 gelir iki yıldız etmeli."
	var ozet: Dictionary = oyun.mucadele.ozet(oyun, 24)
	if not is_equal_approx(float(ozet["esik"]), 30.0):
		return "Gelirde sıradaki eşik 30 olmalı, %s." % ozet["esik"]
	if MucadeleGostergesi.hedef_metni(ozet).find("30") == -1:
		return "Gösterge eşiği yazmalı: %s" % MucadeleGostergesi.hedef_metni(ozet)
	return ""


func sina_guc_sirasi_olcusu() -> String:
	var oyun: Oyun = _oyun(_olcu_tanimi("guc_sirasi", [40, 20, 1]))
	var sira: int = -1
	var siralama: Array[Dictionary] = oyun.guc_siralamasi()
	for i: int in siralama.size():
		if siralama[i]["ulke_id"] == "TUR":
			sira = i + 1
	if int(oyun.mucadele.olc(oyun)) != sira:
		return "Güç sırası %d olmalı, %d." % [sira, int(oyun.mucadele.olc(oyun))]
	if Mucadele.cok_iyi_mi("guc_sirasi"):
		return "Güç sırasında az olan iyi olmalı."
	# Ordu büyüyünce sıra birinciliğe çıkar; ölçü erken bitirmez, süre dolunca 3 yıldız verir.
	var baskent: String = (oyun.dunya.ulkeler["TUR"] as Ulke).baskent_bolgesi
	for i: int in 200:
		var birlik: Birlik = Birlik.new()
		birlik.sahip = "TUR"
		birlik.bolge_id = baskent
		birlik.guc = 100.0
		oyun.birlikler.append(birlik)
	oyun._dizini_gecersiz_kil()
	if int(oyun.mucadele.olc(oyun)) != 1:
		return "200 tümenle birinci olmalı, %d." % int(oyun.mucadele.olc(oyun))
	if oyun.mucadele.gunu_isle(oyun, 24) != -1:
		return "Güç sırası süre dolmadan bitirmemeli."
	var ozet: Dictionary = oyun.mucadele.ozet(oyun, 24)
	if int(ozet["yildiz"]) != 3 or int(ozet["esik"]) != 1:
		return "Özette 3 yıldız ve eşik 1 olmalı: %s" % ozet
	if oyun.mucadele.gunu_isle(oyun, 100 * 24) != 3:
		return "Süre dolunca 3 yıldız vermeli."
	return ""


func sina_alinan_olcusu_erken_biter() -> String:
	var oyun: Oyun = _oyun(_olcu_tanimi("alinan", [1, 2, 3], ["GRC"]))
	if int(oyun.mucadele.olc(oyun)) != 0:
		return "Başta alınan bölge 0 olmalı."
	var yunan: PackedStringArray = (oyun.dunya.ulkeler["GRC"] as Ulke).baslangic_bolgeleri
	oyun.dunya.bolgeler[yunan[0]].sahip = "TUR"
	oyun.dunya.bolgeler[yunan[1]].sahip = "BGR"
	if int(oyun.mucadele.olc(oyun)) != 1:
		return "Yalnızca oyuncunun aldığı sayılmalı, %d." % int(oyun.mucadele.olc(oyun))
	if oyun.mucadele.gunu_isle(oyun, 24) != -1:
		return "Bir bölgeyle bitmemeli."
	oyun.dunya.bolgeler[yunan[1]].sahip = "TUR"
	oyun.dunya.bolgeler[yunan[2]].sahip = "TUR"
	if oyun.mucadele.gunu_isle(oyun, 48) != 3:
		return "Üçüncü eşiğe ulaşınca 3 yıldızla erken bitmeli."
	return ""


func sina_paket_mucadeleleri_kilitli() -> String:
	var paketli: Array[String] = []
	for t: Dictionary in Mucadele.tanimlar():
		var paket: Dictionary = Magaza.paketi("mucadele", str(t["id"]))
		if not paket.is_empty():
			if paket["id"] == "tam_surum":
				return "%s: en dar paket tam sürüm olmamalı." % t["id"]
			paketli.append(str(t["id"]))
	if paketli.is_empty():
		return "Paketli mücadele yok."
	Magaza.sahip_olunanlar = {}
	if Magaza.acik_mi("mucadele", paketli[0]):
		return "Alınmamış paketin mücadelesi kilitli olmalı."
	if not Magaza.acik_mi("mucadele", "kucuk_ulke") or not Magaza.acik_mi("mucadele", "dayan"):
		return "Ücretsiz mücadeleler açık olmalı."
	Magaza.sahip_olunanlar = {"tam_surum": true}
	var hata: String = ""
	for id: String in paketli:
		if not Magaza.acik_mi("mucadele", id):
			hata = "Tam sürüm %s'i açmalı." % id
	Magaza.sahip_olunanlar = {}
	return hata
