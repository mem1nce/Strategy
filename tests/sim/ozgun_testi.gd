extends RefCounted
## Özgün birimler ve binalar (TASARIM.md 8p): veri, başlangıç dağıtımı, kurma ve sınır, özellikler,
## bina katkıları, geliştirme, el değiştirme, YZ, kendi ülken ve kayıt.


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	return oyun


## Özgün biriminin özelliği `ozellik` olan ilk ülke.
func _ozellikli(oyun: Oyun, ozellik: String) -> String:
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if Ozgun.birim_ozelligi(ulke.id) == ozellik:
			return ulke.id
	return ""


## Özgün binasının etkisi `etki` olan ilk ülke.
func _etkili(oyun: Oyun, etki: String) -> String:
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if Ozgun.bina_etkisi(ulke.id) == etki:
			return ulke.id
	return ""


func _tumen(oyun: Oyun, sahip: String, bolge_id: String, ozgun: bool, tur: String = "") -> Birlik:
	var birlik: Birlik = Birlik.new()
	birlik.sahip = sahip
	birlik.ozgun = ozgun
	birlik.tur = tur if tur != "" else (Ozgun.birim_turu(sahip) if ozgun else BirlikTurleri.VARSAYILAN)
	birlik.bolge_id = bolge_id
	birlik.guc = 100.0
	oyun.birlikler.append(birlik)
	return birlik


func _baskent(oyun: Oyun, ulke_id: String) -> String:
	return oyun.dunya.ulkeler[ulke_id].baskent_bolgesi


## Arazisi `arazi` olan ilk bölge ("duz", "dag", "col").
func _arazili(oyun: Oyun, arazi: String) -> Bolge:
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		if oyun.dunya.arazi_turu(bolge.id) == arazi:
			return bolge
	return null


# --- Veri -----------------------------------------------------------------------

func sina_her_ulkenin_kendine_ozgu_birimi_ve_binasi_var() -> String:
	var dunya: Dunya = Dunya.yukle()
	var idler: Array[String] = [HaritaDuzeni.ID]
	for ulke: Ulke in dunya.ulke_listesi:
		idler.append(ulke.id)
	var gorulen: Dictionary[String, String] = {}
	for id: String in idler:
		var birim: Dictionary = Ozgun.birim(id)
		var bina: Dictionary = Ozgun.bina(id)
		if birim.is_empty() or bina.is_empty():
			return "%s için özgün birim ya da bina yok." % id
		if not BirlikTurleri.gecerli_mi(str(birim["tur"])):
			return "%s: bilinmeyen tür '%s'." % [id, birim["tur"]]
		if not Ozgun.OZELLIKLER.has(str(birim["ozellik"])) or Ozgun.ozellik_metni(str(birim["ozellik"])) == "":
			return "%s: bilinmeyen özellik '%s'." % [id, birim["ozellik"]]
		if not Ozgun.ETKILER.has(str(bina["etki"])) or Ozgun.etki_metni(str(bina["etki"])) == "":
			return "%s: bilinmeyen etki '%s'." % [id, bina["etki"]]
		if bina.has("bolge") and (not dunya.bolgeler.has(str(bina["bolge"])) or dunya.bolgeler[str(bina["bolge"])].koken != id):
			return "%s: bina kendi bölgesinde değil (%s)." % [id, bina["bolge"]]
		for anahtar: String in ["birim adı " + str(birim["ad"]), "bina adı " + str(bina["ad"]),
				"birim görünümü " + JSON.stringify(birim["gorunum"]), "bina görünümü " + JSON.stringify(bina["gorunum"])]:
			if gorulen.has(anahtar):
				return "%s ile %s aynı: %s." % [id, gorulen[anahtar], anahtar]
			gorulen[anahtar] = id
	return ""


func sina_gorunum_tanimlari_cizilebilir() -> String:
	var idler: Array[String] = [HaritaDuzeni.ID]
	for ulke: Ulke in Dunya.yukle().ulke_listesi:
		idler.append(ulke.id)
	for id: String in idler:
		var g: Dictionary = Ozgun.birim_gorunumu(id)
		if not OzgunBirimModeli.KALIPLAR.has(str(g.get("kalip", ""))):
			return "%s: bilinmeyen birim kalıbı '%s'." % [id, g.get("kalip", "")]
		for alan: Array in [["bas", OzgunBirimModeli.BASLIKLAR], ["silah", OzgunBirimModeli.SILAHLAR],
				["silah2", OzgunBirimModeli.SILAHLAR], ["zemin", OzgunBirimModeli.ZEMINLER.keys()]]:
			if g.has(alan[0]) and not (alan[1] as Array).has(str(g[alan[0]])):
				return "%s: bilinmeyen %s '%s'." % [id, alan[0], g[alan[0]]]
		for alan: Array in [["ek", OzgunBirimModeli.EKLER], ["esya", OzgunBirimModeli.ESYALAR]]:
			for ad: Variant in (g.get(alan[0], []) as Array):
				if not (alan[1] as Array).has(str(ad)):
					return "%s: bilinmeyen %s '%s'." % [id, alan[0], ad]
		var b: Dictionary = Ozgun.bina_gorunumu(id)
		if not OzgunModeller.bina_kalibi_var_mi(str(b.get("kalip", ""))):
			return "%s: bilinmeyen bina kalıbı '%s'." % [id, b.get("kalip", "")]
	return ""


func sina_petrol_ve_maden_binalari_ureten_ulkelerde() -> String:
	var oyun: Oyun = _oyun()
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		var etki: String = Ozgun.bina_etkisi(ulke.id)
		if not Piyasa.KAYNAKLAR.has(etki):
			continue
		var toplam: float = 0.0
		for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke.id):
			toplam += oyun.ekonomi.piyasa.bolgenin_uretimi(oyun, bolge, etki, 0)
		if toplam <= 0.0:
			return "%s: %s binası var ama hiç %s üretmiyor." % [ulke.ad, etki, etki]
	return ""


# --- Özgün birim ----------------------------------------------------------------

func sina_her_ulke_baskentinde_bir_ozgun_tumenle_baslar() -> String:
	var oyun: Oyun = _oyun()
	var sayilar: Dictionary[String, int] = {}
	for birlik: Birlik in oyun.birlikler:
		if not birlik.ozgun:
			continue
		sayilar[birlik.sahip] = sayilar.get(birlik.sahip, 0) + 1
		if birlik.bolge_id != _baskent(oyun, birlik.sahip):
			return "%s özgün tümeni başkentte başlamalı (%s)." % [birlik.sahip, birlik.bolge_id]
		if birlik.tur != Ozgun.birim_turu(birlik.sahip):
			return "%s özgün tümeni %s olmalı (%s)." % [birlik.sahip, Ozgun.birim_turu(birlik.sahip), birlik.tur]
		if not is_equal_approx(birlik.tecrube, Ozgun.baslangic_tecrubesi(birlik)):
			return "%s özgün tümeninin başlangıç tecrübesi yanlış (%.0f)." % [birlik.sahip, birlik.tecrube]
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if int(sayilar.get(ulke.id, 0)) != 1:
			return "%s bir özgün tümenle başlamalı (%d)." % [ulke.ad, int(sayilar.get(ulke.id, 0))]
	return ""


func sina_ozgun_tumen_kurulur() -> String:
	var oyun: Oyun = _oyun()
	oyun.oyuncuyu_sec("TUR")
	oyun.hazineler["TUR"] = 1000.0
	var bolge_id: String = _baskent(oyun, "TUR")
	var tur: String = Ozgun.birim_turu("TUR")
	var maliyet: float = oyun.tumen_maliyeti(Ozgun.SECIM, "TUR")
	if not is_equal_approx(maliyet, oyun.tumen_maliyeti(tur, "TUR") * Ozgun.maliyet_carpani()):
		return "Özgün tümen türünün %.1f katı olmalı (%.1f)." % [Ozgun.maliyet_carpani(), maliyet]
	if not oyun.tumen_sirala("TUR", bolge_id, Ozgun.SECIM):
		return "Özgün tümen sıralanabilmeli."
	if not is_equal_approx(oyun.hazineler["TUR"], 1000.0 - maliyet):
		return "Bedel hazineden düşmeli."
	var is_: InsaIsi = (oyun.insa_kuyruklari["TUR"] as Array).back()
	if not is_.ozgun or is_.birlik_turu != tur or is_.kalan_saat != roundi(BirlikTurleri.sure_saat(tur) * Ozgun.sure_carpani()):
		return "İş özgün, türü %s ve süresi uzun olmalı (%s, %s, %d)." % [tur, is_.ozgun, is_.birlik_turu,
				is_.kalan_saat]
	var bildirimler: Array[String] = []
	oyun.bildirim_gonder.connect(func(metin: String, _konum: String) -> void: bildirimler.append(metin))
	var once: int = Ozgun.sayi(oyun, "TUR")
	for saat: int in is_.kalan_saat:
		oyun._insa_islerini_isle()
	var yeni: Birlik = oyun.birlikler.back()
	if not yeni.ozgun or yeni.tur != tur or yeni.bolge_id != bolge_id:
		return "İş bitince özgün tümen doğmalı."
	if Ozgun.sayi(oyun, "TUR") != once:
		return "Kuyruktaki ve kurulan tümen bir kez sayılmalı (%d, %d)." % [once, Ozgun.sayi(oyun, "TUR")]
	if bildirimler.is_empty() or not bildirimler.back().contains(Ozgun.birim_adi("TUR")):
		return "Bildirimde birimin adı geçmeli (%s)." % [bildirimler]
	return ""


func sina_ozgun_tumen_sinirlidir() -> String:
	var oyun: Oyun = _oyun()
	var kucuk: String = ""
	var buyuk: String = ""
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		var bolge_sayisi: int = oyun.dunya.ulkenin_bolge_sayisi(ulke.id)
		if bolge_sayisi == 1:
			kucuk = ulke.id
		if buyuk == "" or bolge_sayisi > oyun.dunya.ulkenin_bolge_sayisi(buyuk):
			buyuk = ulke.id
	var taban: int = int(Ozgun._sayi("birim", "taban_sinir", 0.0))
	if Ozgun.sinir(oyun, kucuk) != taban or Ozgun.sinir(oyun, buyuk) != int(Ozgun._sayi("birim", "azami_sinir", 0.0)):
		return "Sınır tek bölgelide %d, en büyükte azami olmalı (%d, %d)." % [taban, Ozgun.sinir(oyun, kucuk),
				Ozgun.sinir(oyun, buyuk)]
	oyun.hazineler[kucuk] = 10000.0
	oyun.insan_gucu.havuzlar[kucuk] = 1000000.0
	while Ozgun.sayi(oyun, kucuk) < taban:
		if not oyun.tumen_sirala(kucuk, _baskent(oyun, kucuk), Ozgun.SECIM):
			return "Sınır dolmadan özgün tümen kurulabilmeli."
	var hazine: float = oyun.hazineler[kucuk]
	if oyun.tumen_sirala(kucuk, _baskent(oyun, kucuk), Ozgun.SECIM) or oyun.hazineler[kucuk] != hazine:
		return "Sınır dolunca özgün tümen kurulmamalı, para düşmemeli."
	if not oyun.tumen_sirala(kucuk, _baskent(oyun, kucuk), "piyade"):
		return "Sınır yalnızca özgün tümeni durdurmalı."
	return ""


func sina_bolunen_ozgun_tumen_siniri_asmaz() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = "LUX"
	var asil: Birlik = null
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == ulke_id and birlik.ozgun:
			asil = birlik
	for i: int in 4:
		oyun.yariya_ayir([asil])
	if Ozgun.sayi(oyun, ulke_id) != Ozgun.sinir(oyun, ulke_id):
		return "Bölünen tümenlerden ancak sınır kadarı özgün kalmalı (%d / %d)." % [Ozgun.sayi(oyun, ulke_id),
				Ozgun.sinir(oyun, ulke_id)]
	return ""


## Özgün tümenin aynı türden sıradan tümene göre verdiği hasarın oranı.
func _hasar_orani(oyun: Oyun, ulke_id: String, bolge: Bolge, saldiriyor: bool, denizden: bool = false,
		nehirden: bool = false, hedef_tur: String = "") -> float:
	var hedef: Birlik = _tumen(oyun, "ISL" if ulke_id != "ISL" else "IRL", bolge.id, false, hedef_tur)
	var hasarlar: Array[float] = []
	for ozgun: bool in [false, true]:
		var birlik: Birlik = _tumen(oyun, ulke_id, bolge.id, ozgun, Ozgun.birim_turu(ulke_id))
		birlik.son_adim_deniz_mi = denizden
		birlik.son_adim_nehir_mi = nehirden
		hasarlar.append(oyun._verilen_hasar([birlik], [hedef], saldiriyor, bolge))
	return hasarlar[1] / hasarlar[0]


func sina_muharebe_ozellikleri() -> String:
	var oyun: Oyun = _oyun()
	var ortak: float = 1.0 + Ozgun.guc_payi()
	var duz: Bolge = _arazili(oyun, "duz")
	var degerler: Dictionary = Ozgun._ozellik_degerleri
	# [özellik, bölge, saldırıyor, denizden, nehirden, beklenen ek çarpan]
	var durumlar: Array[Array] = [
		["dag", _arazili(oyun, "dag"), true, false, false, 1.0 + float(degerler["dag"])],
		["dag", duz, true, false, false, 1.0],
		["col", _arazili(oyun, "col"), false, false, false, 1.0 + float(degerler["col"])],
		["col", duz, false, false, false, 1.0],
		["vurucu", duz, true, false, false, 1.0 + float(degerler["vurucu"])],
		["vurucu", duz, false, false, false, 1.0],
		["savunan", duz, false, false, false, 1.0 + float(degerler["savunan"])],
		["savunan", duz, true, false, false, 1.0],
		["kiyi", duz, true, true, false, 1.0 / oyun._deniz_cezasi],
		["kiyi", duz, true, false, true, 1.0 / oyun._nehir_cezasi],
		["kiyi", duz, true, false, false, 1.0],
		["tutumlu", duz, true, false, false, 1.0],
	]
	for d: Array in durumlar:
		var ulke_id: String = _ozellikli(oyun, d[0])
		var bonus: float = UlkeBonuslari.deger(ulke_id, "deniz_saldirisi") if d[3] else 0.0
		var beklenen: float = ortak * (float(d[5]) if bonus == 0.0 else 1.0 / minf(1.0, oyun._deniz_cezasi + bonus))
		var oran: float = _hasar_orani(oyun, ulke_id, d[1], d[2], d[3], d[4])
		if absf(oran - beklenen) > 0.001:
			return "%s (%s): çarpan %.3f olmalı, %.3f." % [d[0], ulke_id, beklenen, oran]
	# Yurt: yalnızca ev sahibi olduğu bölgeyi savunurken.
	var yurtlu: String = _ozellikli(oyun, "yurt")
	var evi: Bolge = oyun.dunya.bolgeler[_baskent(oyun, yurtlu)]
	if absf(_hasar_orani(oyun, yurtlu, evi, false) - ortak * (1.0 + float(degerler["yurt"]))) > 0.001 \
			or absf(_hasar_orani(oyun, yurtlu, duz if duz.sahip != yurtlu else _arazili(oyun, "dag"), false)
					- ortak) > 0.001:
		return "Yurt özelliği yalnızca kendi toprağında çalışmalı."
	# Kuşatma: tahkimat seviyesi başına.
	duz.tahkimat = 2
	if absf(_hasar_orani(oyun, _ozellikli(oyun, "kusatma"), duz, true)
			- ortak * (1.0 + 2.0 * float(degerler["kusatma"]))) > 0.001:
		return "Kuşatma özelliği tahkimat seviyesi başına artmalı."
	duz.tahkimat = 0
	# Avcı: üstün olduğu türe karşı pay büyür.
	var avci: String = _ozellikli(oyun, "avci")
	var bonus_pay: float = BirlikTurleri.ustunluk_bonusu()
	var av: String = BirlikTurleri.yener(Ozgun.birim_turu(avci))
	if absf(_hasar_orani(oyun, avci, duz, true, false, false, av)
			- ortak * (1.0 + bonus_pay + float(degerler["avci"])) / (1.0 + bonus_pay)) > 0.001:
		return "Avcı özelliği üstün olduğu türe karşı çalışmalı."
	if absf(_hasar_orani(oyun, avci, duz, true, false, false, Ozgun.birim_turu(avci)) - ortak) > 0.001:
		return "Avcı özelliği öteki türlere karşı çalışmamalı."
	return ""


func sina_dayanikli_az_kayip_verir() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _ozellikli(oyun, "dayanikli")
	var kayiplar: Array[float] = []
	for ozgun: bool in [false, true]:
		var birlik: Birlik = _tumen(oyun, ulke_id, _baskent(oyun, ulke_id), ozgun)
		oyun._hasar_uygula([birlik], 10.0)
		kayiplar.append(100.0 - birlik.guc)
	if absf(kayiplar[1] / kayiplar[0] - (1.0 - float(Ozgun._ozellik_degerleri["dayanikli"]))) > 0.001:
		return "Dayanıklı tümen daha az kayıp vermeli (%.2f, %.2f)." % [kayiplar[0], kayiplar[1]]
	return ""


func sina_hizli_tumen_erken_varir() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _ozellikli(oyun, "hizli")
	var baskent: String = _baskent(oyun, ulke_id)
	var komsu: String = oyun.dunya.bolgeler[baskent].kara_komsulari[0]
	var yol: Array[String] = [baskent, komsu]
	var sureler: Array[int] = []
	var tur: String = Ozgun.birim_turu(ulke_id)
	for ozgun: bool in [false, true]:
		var birlik: Birlik = _tumen(oyun, ulke_id, baskent, ozgun, tur)
		oyun._yola_cikar([birlik], yol, 0)
		sureler.append(birlik.varis_saati)
	if absf(sureler[1] - sureler[0] / (1.0 + float(Ozgun._ozellik_degerleri["hizli"]))) > 1.0:
		return "Hızlı tümen erken varmalı (%d -> %d saat)." % [sureler[0], sureler[1]]
	# Karışık yığın en yavaşının hızıyla gider.
	var karisik: Array[Birlik] = [_tumen(oyun, ulke_id, baskent, true), _tumen(oyun, ulke_id, baskent, false, tur)]
	oyun._yola_cikar(karisik, yol, 0)
	if karisik[0].varis_saati != sureler[0]:
		return "Karışık yığın en yavaşının hızıyla gitmeli (%d)." % karisik[0].varis_saati
	return ""


func sina_tutumlu_tumenin_bakimi_ucuz() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _ozellikli(oyun, "tutumlu")
	var tur: String = Ozgun.birim_turu(ulke_id)
	var pay: float = 1.0 - float(Ozgun._ozellik_degerleri["tutumlu"])
	if not is_equal_approx(oyun.ekonomi.yeni_tumen_bakimi(oyun, ulke_id, Ozgun.SECIM),
			oyun.ekonomi.yeni_tumen_bakimi(oyun, ulke_id, tur) * pay):
		return "Kurulacak tutumlu tümenin bakımı %.2f katı olmalı." % pay
	oyun.birlikler.clear()
	var birlik: Birlik = _tumen(oyun, ulke_id, _baskent(oyun, ulke_id), false, tur)
	var bakimlar: Array[float] = []
	for ozgun: bool in [false, true]:
		birlik.ozgun = ozgun
		oyun.ekonomi.gunu_isle(oyun, 24)
		bakimlar.append(float(oyun.ekonomi.kalemler[ulke_id]["bakim"]))
		if not is_equal_approx(bakimlar.back(), oyun.ekonomi.ulke_bakimi(oyun, ulke_id)):
			return "Günlük bakım ile bakım tahmini aynı olmalı."
	if not is_equal_approx(bakimlar[1], bakimlar[0] * pay):
		return "Tutumlu tümenin bakımı %.2f katı olmalı (%.3f, %.3f)." % [pay, bakimlar[0], bakimlar[1]]
	return ""


func sina_kidemli_tumen_tecrubeli_kurulur() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _ozellikli(oyun, "kidemli")
	oyun.hazineler[ulke_id] = 1000.0
	oyun.insan_gucu.havuzlar[ulke_id] = 1000000.0
	if not oyun.tumen_sirala(ulke_id, _baskent(oyun, ulke_id), Ozgun.SECIM):
		return "Özgün tümen sıralanabilmeli."
	for saat: int in (oyun.insa_kuyruklari[ulke_id].back() as InsaIsi).kalan_saat:
		oyun._insa_islerini_isle()
	var beklenen: float = float(Ozgun._ozellik_degerleri["kidemli"]) + oyun.ozgun.deger(ulke_id, "tecrube")
	if not is_equal_approx(oyun.birlikler.back().tecrube, beklenen):
		return "Kıdemli tümen %.0f tecrübeyle kurulmalı (%.0f)." % [beklenen, oyun.birlikler.back().tecrube]
	return ""


func sina_cabuk_tumen_hizli_toparlanir() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _ozellikli(oyun, "cabuk")
	oyun.birlikler.clear()
	oyun.insan_gucu.havuzlar[ulke_id] = 1000000.0
	var siradan: Birlik = _tumen(oyun, ulke_id, _baskent(oyun, ulke_id), false)
	var ozgun: Birlik = _tumen(oyun, ulke_id, _baskent(oyun, ulke_id), true)
	siradan.guc = 50.0
	ozgun.guc = 50.0
	oyun.insan_gucu.gunu_isle(oyun)
	if not is_equal_approx(ozgun.guc - 50.0, (siradan.guc - 50.0) * float(Ozgun._ozellik_degerleri["cabuk"])):
		return "Çabuk tümenin takviyesi katlanmalı (%.1f, %.1f)." % [siradan.guc - 50.0, ozgun.guc - 50.0]
	return ""


func sina_kendine_yeten_tumen_ikmalsiz_erimez() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _ozellikli(oyun, "kendine_yeter")
	var uzak: String = ""
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		var deneme: Birlik = Birlik.new()
		deneme.sahip = ulke_id
		deneme.bolge_id = bolge.id
		if not oyun.ikmalli_mi(deneme):
			uzak = bolge.id
			break
	var siradan: Birlik = _tumen(oyun, ulke_id, uzak, false)
	var ozgun: Birlik = _tumen(oyun, ulke_id, uzak, true)
	oyun._ikmali_isle()
	if siradan.guc >= 100.0 or ozgun.guc != 100.0:
		return "İkmalsiz kalınca yalnızca sıradan tümen erimeli (%.1f, %.1f)." % [siradan.guc, ozgun.guc]
	return ""


func sina_duzen_birimi_isyani_hizli_bastirir() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _ozellikli(oyun, "duzen")
	var bolge: Bolge = oyun.dunya.bolgeler["ISL_1"]
	bolge.sahip = ulke_id
	var birlik: Birlik = _tumen(oyun, ulke_id, bolge.id, false)
	var dususler: Array[float] = []
	for ozgun: bool in [false, true]:
		birlik.ozgun = ozgun
		bolge.isyan = 90.0
		oyun.istikrar.gunu_isle(oyun, 24, func() -> float: return 1.0)
		dususler.append(90.0 - bolge.isyan)
	if not is_equal_approx(dususler[1], dususler[0] * float(Ozgun._ozellik_degerleri["duzen"])):
		return "Düzen birimi isyanı hızlı bastırmalı (%.0f, %.0f)." % [dususler[0], dususler[1]]
	return ""


# --- Özgün bina -----------------------------------------------------------------

func sina_binalar_yerlerinde_ve_birinci_seviyede() -> String:
	var oyun: Oyun = _oyun()
	if oyun.ozgun.bina_bolgeleri().size() != oyun.dunya.ulke_listesi.size():
		return "Her ülkenin bir binası olmalı (%d)." % oyun.ozgun.bina_bolgeleri().size()
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		var yer: Bolge = oyun.ozgun.bina_yeri(ulke.id)
		if yer == null or yer.sahip != ulke.id or yer.ozgun_bina != ulke.id or yer.ozgun_seviye != 1:
			return "%s binası kendi bölgesinde, 1. seviyede başlamalı." % ulke.ad
	return ""


func sina_bina_katkilari_uygulanir() -> String:
	var oyun: Oyun = _oyun()
	for etki: String in Ozgun.ETKILER:
		var ulke_id: String = _etkili(oyun, etki)
		var yer: Bolge = oyun.ozgun.bina_yeri(ulke_id)
		var olculer: Array[float] = []
		for seviye: int in [0, 3]:
			yer.ozgun_seviye = seviye
			oyun.ozgun.seviye_degisti()
			olculer.append(_olc(oyun, etki, ulke_id))
		yer.ozgun_seviye = 1
		oyun.ozgun.seviye_degisti()
		var d: float = float(Ozgun._etki_degerleri[etki]) * 3.0
		var beklenen: float = 0.0
		match etki:
			"istikrar", "tecrube", "takviye":
				beklenen = olculer[0] + d
			"gelir", "ticaret", "insan_gucu", "savunma", "petrol", "maden":
				beklenen = olculer[0] * (1.0 + d)
			"hiz":
				beklenen = olculer[0] / (1.0 + d)
			_:
				beklenen = olculer[0] * (1.0 - d)
		var pay: float = 1.0 if etki in ["hiz", "tumen_suresi", "insaat"] else maxf(0.001, absf(beklenen) * 0.001)
		if olculer[0] == olculer[1] or absf(olculer[1] - beklenen) > pay:
			return "%s (%s): %.3f -> %.3f, beklenen %.3f." % [etki, ulke_id, olculer[0], olculer[1], beklenen]
	return ""


## Etkinin uygulandığı hesabın bugünkü değeri.
func _olc(oyun: Oyun, etki: String, ulke_id: String) -> float:
	var baskent: String = _baskent(oyun, ulke_id)
	match etki:
		"gelir":
			return oyun.ulkenin_geliri(ulke_id, 0)
		"ticaret":
			var sanayiler: Dictionary[String, float] = Piyasa._ham_sanayiler(oyun, 0)
			return float((oyun.ticaret.gunu_isle(oyun, 0, sanayiler)[ulke_id] as Dictionary)["ticaret"])
		"istikrar":
			return float(oyun.istikrar.hedef_ayrintisi(oyun, ulke_id)["hedef"])
		"arastirma":
			return oyun.arastirma_sure_carpani(ulke_id)
		"insan_gucu":
			return oyun.insan_gucu.sinir(oyun, ulke_id)
		"savunma":
			var savunan: Birlik = _tumen(oyun, ulke_id, baskent, false)
			return oyun._verilen_hasar([savunan], [_tumen(oyun, "ISL", baskent, false)], false,
					oyun.dunya.bolgeler[baskent])
		"tumen_maliyeti":
			return oyun.tumen_maliyeti("piyade", ulke_id)
		"tumen_suresi":
			return float(oyun.tumen_suresi("zirhli", ulke_id))
		"tecrube":
			oyun.hazineler[ulke_id] = 1000.0
			oyun.insan_gucu.havuzlar[ulke_id] = 1000000.0
			oyun.tumen_sirala(ulke_id, baskent, "piyade")
			for saat: int in (oyun.insa_kuyruklari[ulke_id].back() as InsaIsi).kalan_saat:
				oyun._insa_islerini_isle()
			return oyun.birlikler.back().tecrube
		"bakim":
			return oyun.ekonomi.ulke_bakimi(oyun, ulke_id)
		"fabrika":
			return oyun.fabrika_maliyeti(ulke_id)
		"hiz":
			var birlik: Birlik = _tumen(oyun, ulke_id, baskent, false)
			var yol: Array[String] = [baskent, oyun.dunya.bolgeler[baskent].kara_komsulari[0]]
			oyun._yola_cikar([birlik], yol, 0)
			return float(birlik.varis_saati)
		"petrol", "maden":
			var toplam: float = 0.0
			for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
				toplam += oyun.ekonomi.piyasa.bolgenin_uretimi(oyun, bolge, etki, 0)
			return toplam
		"filo":
			return oyun.filo_maliyeti(ulke_id)
		"takviye":
			var yarali: Birlik = _tumen(oyun, ulke_id, baskent, false)
			yarali.guc = 50.0
			oyun.insan_gucu.havuzlar[ulke_id] = 1000000.0
			oyun.insan_gucu.gunu_isle(oyun)
			return yarali.guc - 50.0
		"insaat":
			return float(oyun.insaat_suresi(ulke_id, 1000))
	return 0.0


func sina_bina_gelistirilir() -> String:
	var oyun: Oyun = _oyun()
	oyun.oyuncuyu_sec("TUR")
	var yer: Bolge = oyun.ozgun.bina_yeri("TUR")
	oyun.hazineler["TUR"] = 0.0
	if oyun.ozgun_bina_sirala("TUR", yer.id):
		return "Hazine yetmezken geliştirilmemeli."
	oyun.hazineler["TUR"] = 100000.0
	for seviye: int in range(2, Ozgun.bina_azami_seviye() + 1):
		var bedel: float = Ozgun.gelistirme_bedeli(oyun, "TUR", seviye)
		var once: float = oyun.hazineler["TUR"]
		if not oyun.ozgun_bina_sirala("TUR", yer.id):
			return "%d. seviye sıralanabilmeli." % seviye
		if not is_equal_approx(once - oyun.hazineler["TUR"], bedel) or bedel <= 0.0:
			return "%d. seviyenin bedeli (%.0f) hazineden düşmeli." % [seviye, bedel]
	if oyun.ozgun_bina_sirala("TUR", yer.id):
		return "Kuyruktakilerle birlikte en yüksek seviye aşılmamalı."
	if oyun.ozgun_bina_sirala("TUR", "TUR_2" if yer.id != "TUR_2" else "TUR_3"):
		return "Binası olmayan bölgede geliştirilecek bir şey yok."
	if oyun.ozgun_bina_sirala("TUR", oyun.ozgun.bina_yeri("GRC").id):
		return "Başkasının binası geliştirilmemeli."
	var katki_once: float = oyun.ozgun.deger("TUR", Ozgun.bina_etkisi("TUR"))
	for saat: int in Ozgun.gelistirme_suresi(2) + Ozgun.gelistirme_suresi(3):
		oyun._insa_islerini_isle()
	if yer.ozgun_seviye != Ozgun.bina_azami_seviye():
		return "İşler bitince seviye %d olmalı (%d)." % [Ozgun.bina_azami_seviye(), yer.ozgun_seviye]
	if not is_equal_approx(oyun.ozgun.deger("TUR", Ozgun.bina_etkisi("TUR")), katki_once * Ozgun.bina_azami_seviye()):
		return "Katkı seviyeyle çoğalmalı."
	return ""


func sina_sehri_alan_binanin_katkisini_da_alir() -> String:
	var oyun: Oyun = _oyun()
	var ulke_id: String = _etkili(oyun, "gelir")
	var alan: String = "TUR" if ulke_id != "TUR" else "GRC"
	var yer: Bolge = oyun.ozgun.bina_yeri(ulke_id)
	yer.ozgun_seviye = 3
	oyun.ozgun.seviye_degisti()
	var birim_deger: float = float(Ozgun._etki_degerleri["gelir"])
	var alanin: float = oyun.ozgun.deger(alan, "gelir")
	oyun._bolgeyi_devret(yer, alan, 0)
	if yer.ozgun_seviye != 2:
		return "El değiştiren bina bir seviye düşmeli (%d)." % yer.ozgun_seviye
	if oyun.ozgun.deger(ulke_id, "gelir") != 0.0 \
			or not is_equal_approx(oyun.ozgun.deger(alan, "gelir"), alanin + birim_deger * 2.0):
		return "Katkı yeni sahibe geçmeli (%.3f, %.3f)." % [oyun.ozgun.deger(ulke_id, "gelir"),
				oyun.ozgun.deger(alan, "gelir")]
	for i: int in 3:
		oyun._bolgeyi_devret(yer, ulke_id if i % 2 == 0 else alan, 0)
	if yer.ozgun_seviye != 1:
		return "Bina yıkılmamalı, en az 1. seviyede kalmalı (%d)." % yer.ozgun_seviye
	# Aynı etkiden çok bina toplayan ülkenin katkısı sınırlıdır.
	for bolge: Bolge in oyun.ozgun.bina_bolgeleri():
		if Ozgun.bina_etkisi(bolge.ozgun_bina) == "gelir":
			bolge.sahip = alan
			bolge.ozgun_seviye = 3
	oyun.ozgun.seviye_degisti()
	var tavan: float = birim_deger * Ozgun.bina_azami_seviye() * Ozgun._sayi("bina", "azami_kat", 0.0)
	if not is_equal_approx(oyun.ozgun.deger(alan, "gelir"), tavan):
		return "Toplam katkı %.2f'de durmalı (%.2f)." % [tavan, oyun.ozgun.deger(alan, "gelir")]
	return ""


# --- Yapay zekâ, kendi ülken, kayıt -----------------------------------------------

func sina_yz_ozgun_birim_kurar_ve_binasini_gelistirir() -> String:
	var oyun: Oyun = _oyun()
	var eski_birim: Dictionary = (Ozgun._ayar["birim"] as Dictionary).duplicate()
	var eski_bina: Dictionary = (Ozgun._ayar["bina"] as Dictionary).duplicate()
	Ozgun._ayar["birim"]["yz_olasilik"] = 1.0
	Ozgun._ayar["bina"]["yz_olasilik"] = 1.0
	var hata: String = _yz_dene(oyun)
	Ozgun._ayar["birim"] = eski_birim
	Ozgun._ayar["bina"] = eski_bina
	return hata


func _yz_dene(oyun: Oyun) -> String:
	var ulke_id: String = "ISL"  # Kara komşusu yok: ordusu hiçbir zaman "yeterli" sayılmaz.
	oyun._yz_fabrika_olasiligi = 0.0
	oyun._yz_uretim_net_payi = -100.0
	oyun.hazineler[ulke_id] = 100000.0
	oyun.insan_gucu.havuzlar[ulke_id] = 10000000.0
	oyun._yz_ozgun_bina_dusun(ulke_id)
	var kuyruk: Array = oyun.insa_kuyruklari.get(ulke_id, [])
	if kuyruk.size() != 1 or (kuyruk[0] as InsaIsi).tur != InsaIsi.Tur.OZGUN_BINA:
		return "Zengin ve barıştaki YZ özgün binasını geliştirmeli."
	for i: int in 200:
		oyun.insa_kuyruklari[ulke_id] = oyun.insa_kuyruklari[ulke_id].filter(func(is_: InsaIsi) -> bool: return is_.ozgun)
		if Ozgun.sayi(oyun, ulke_id) >= Ozgun.sinir(oyun, ulke_id):
			break
		oyun._baristaki_ulke_dusun(ulke_id, 0)
	if Ozgun.sayi(oyun, ulke_id) != Ozgun.sinir(oyun, ulke_id):
		return "YZ sınırına kadar özgün tümen kurmalı (%d)." % Ozgun.sayi(oyun, ulke_id)
	# Sınır dolunca beklettiği özgün tümen yerine aynı türden sıradan tümen kurar (takılıp kalmaz).
	oyun._yz_bekleyen_tur[ulke_id] = Ozgun.SECIM
	var once: int = oyun.kuyruktaki_is_sayisi(ulke_id)
	oyun._baristaki_ulke_dusun(ulke_id, 0)
	if oyun.kuyruktaki_is_sayisi(ulke_id) != once + 1 or (oyun.insa_kuyruklari[ulke_id].back() as InsaIsi).ozgun:
		return "Sınırı dolan YZ sıradan tümen kurmayı sürdürmeli."
	return ""


## Sıradan savunana yeten yığın, aynı bölgedeki özgün savunana saldırmaz: YZ onun gerçek gücünü sayar.
func sina_yz_savunan_ozgun_tumeni_hesaba_katar() -> String:
	for ozgun: bool in [false, true]:
		var oyun: Oyun = _oyun()
		oyun.birlikler.clear()
		var hedef: Bolge = oyun.dunya.bolgeler[_baskent(oyun, "GRC")]
		var kaynak: String = ""
		for komsu: Bolge in oyun.dunya.bolgenin_komsulari(hedef.id):
			if komsu.sahip == "TUR" and not komsu.baskent and not oyun.dunya.nehirli_mi(komsu.id, hedef.id):
				kaynak = komsu.id
		if kaynak == "":
			return "Yunan başkentine komşu Türk bölgesi yok, sınama kurulamadı."
		oyun._savasa_gir("TUR", "GRC", 0)
		# Öteki Yunan bölgeleri çok güçlü: yığının tek olası hedefi başkent.
		for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
			if bolge != hedef:
				_tumen(oyun, "GRC", bolge.id, false).guc = 100000.0
		_tumen(oyun, "GRC", hedef.id, ozgun)
		var saldiran: Birlik = _tumen(oyun, "TUR", kaynak, false)
		saldiran.guc = 100.0 * oyun._yz_saldiri_esigi * oyun.arazi_savunma_carpani(hedef.id) * 1.05
		oyun._savastaki_ulke_dusun("TUR", 0)
		if (saldiran.hedef_bolge_id == hedef.id) == ozgun:
			return "Yığın %s savunana %s." % ["özgün" if ozgun else "sıradan", "saldırmamalı" if ozgun else "saldırmalı"]
	return ""


func sina_kendi_ulkenin_de_birimi_ve_binasi_var() -> String:
	var oyun: Oyun = _oyun()
	oyun.duzen.ozel_ulkeyi_tanimla(oyun, "Deneme", Color.RED, {})
	# Başkenti ve binası olmayan iki bölge.
	var alinacak: Array[String] = []
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if bolge.ozgun_bina == "" and not bolge.baskent and alinacak.size() < 2:
			alinacak.append(bolge.id)
	for bolge_id: String in alinacak:
		var neden: String = oyun.duzen.boya(oyun, bolge_id, HaritaDuzeni.ID, true)
		if neden != "":
			return "Bölge boyanamadı: %s" % neden
	_tumen(oyun, HaritaDuzeni.ID, alinacak[0], false)
	_tumen(oyun, HaritaDuzeni.ID, alinacak[1], false)
	oyun.duzen.bitir(oyun)
	var baskent: Bolge = oyun.dunya.bolgeler[_baskent(oyun, HaritaDuzeni.ID)]
	if baskent.ozgun_bina != HaritaDuzeni.ID \
			or oyun.ozgun.deger(HaritaDuzeni.ID, Ozgun.bina_etkisi(HaritaDuzeni.ID)) <= 0.0:
		return "Kendi ülkenin başkentine özgün binası dikilmeli."
	if Ozgun.sayi(oyun, HaritaDuzeni.ID) != 1 or Ozgun.sayi(oyun, "TUR") != 1:
		return "Kendi ülken de bir özgün tümenle başlamalı (%d, TUR %d)." % [Ozgun.sayi(oyun, HaritaDuzeni.ID),
				Ozgun.sayi(oyun, "TUR")]
	# Kayıttan yüklenince bina yine oradadır.
	baskent.ozgun_seviye = 2
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	var yeni_baskent: Bolge = yeni.dunya.bolgeler[baskent.id]
	if yeni_baskent.ozgun_bina != HaritaDuzeni.ID or yeni_baskent.ozgun_seviye != 2 \
			or Ozgun.sayi(yeni, HaritaDuzeni.ID) != 1:
		return "Kendi ülkenin binası ve birimi kayıttan geri gelmeli."
	return ""


func sina_kendi_ulkenin_baskentinde_baska_bina_varsa() -> String:
	var oyun: Oyun = _oyun()
	oyun.duzen.ozel_ulkeyi_tanimla(oyun, "Deneme", Color.RED, {})
	# Türkiye'nin binasının durduğu şehir (en kalabalığı) ve binası olmayan iki bölgesi.
	var alinacak: Array[Bolge] = [oyun.ozgun.bina_yeri("TUR")]
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if bolge.ozgun_bina == "" and not bolge.baskent and alinacak.size() < 3:
			alinacak.append(bolge)
	for bolge: Bolge in alinacak:
		oyun.duzen.boya(oyun, bolge.id, HaritaDuzeni.ID, true)
	oyun.duzen.bitir(oyun)
	if not alinacak[0].baskent or alinacak[0].ozgun_bina != "TUR":
		return "Başkentteki bina yerinde kalmalı."
	var beklenen: Bolge = alinacak[1] if alinacak[1].nufus > alinacak[2].nufus else alinacak[2]
	if oyun.ozgun.bina_yeri(HaritaDuzeni.ID) != beklenen or oyun.ozgun.elindekiler(HaritaDuzeni.ID).size() != 2:
		return "Kendi ülkenin binası, binası olmayan en kalabalık bölgesine dikilmeli."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	oyun.oyuncuyu_sec("TUR")
	oyun.hazineler["TUR"] = 10000.0
	oyun.ozgun.bina_yeri("TUR").ozgun_seviye = 2
	oyun.tumen_sirala("TUR", _baskent(oyun, "TUR"), Ozgun.SECIM)
	oyun.ozgun_bina_sirala("TUR", oyun.ozgun.bina_yeri("TUR").id)
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.ozgun.bina_yeri("TUR").ozgun_seviye != 2 or yeni.ozgun.bina_yeri("GRC").ozgun_seviye != 1:
		return "Bina seviyeleri kayıttan geri gelmeli."
	if not is_equal_approx(yeni.ozgun.deger("TUR", Ozgun.bina_etkisi("TUR")),
			2.0 * float(Ozgun._etki_degerleri[Ozgun.bina_etkisi("TUR")])):
		return "Yüklenen binanın katkısı işlemeli."
	if Ozgun.sayi(yeni, "TUR") != Ozgun.sayi(oyun, "TUR") or Ozgun.sayi(yeni, "TUR") != 2:
		return "Özgün tümenler ve kuyruktaki özgün iş geri gelmeli (%d)." % Ozgun.sayi(yeni, "TUR")
	var kuyruk: Array = yeni.insa_kuyruklari["TUR"]
	if not (kuyruk[0] as InsaIsi).ozgun or (kuyruk[1] as InsaIsi).tur != InsaIsi.Tur.OZGUN_BINA:
		return "Kuyruktaki işler geri gelmeli."
	return ""


func sina_eski_kayit_acilir() -> String:
	var oyun: Oyun = _oyun()
	oyun.oyuncuyu_sec("TUR")
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	# Bu sürümden önceki kayıtlarda özgün alanlar yoktu.
	for b: Dictionary in (veri["birlikler"] as Array):
		b.erase("ozgun")
	for b: Dictionary in (veri["bolgeler"] as Array):
		b.erase("ozgun_seviye")
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.birlikler.size() != oyun.birlikler.size() or Ozgun.sayi(yeni, "TUR") != 0:
		return "Eski kayıttaki tümenler sıradan sayılmalı."
	if yeni.ozgun.bina_yeri("TUR").ozgun_seviye != 1:
		return "Eski kayıtta binalar 1. seviyede olmalı."
	yeni.hazineler["TUR"] = 1000.0
	if not yeni.tumen_sirala("TUR", _baskent(yeni, "TUR"), Ozgun.SECIM):
		return "Eski kayıtta da özgün tümen kurulabilmeli."
	return ""


func sina_esit_baslangicta_ozgun_tumen_yok() -> String:
	var oyun: Oyun = _oyun()
	OzelKurallar.uygula(oyun, {"esit_baslangic": "acik"})
	if oyun.kural_degeri("esit_baslangic") <= 0.0:
		return "Eşit başlangıç kuralı uygulanamadı."
	oyun.duzen.bitir(oyun)
	for birlik: Birlik in oyun.birlikler:
		if birlik.ozgun:
			return "Eşit başlangıçta kimse özgün tümenle başlamamalı (%s)." % birlik.sahip
	return ""


func sina_adlar_ingilizceye_cevrilir() -> String:
	var ceviri: Dictionary = VeriOkuyucu.sozluk_oku("res://data/translation_en.json")
	var metinler: Dictionary = ceviri.get("metinler", ceviri)
	var idler: Array[String] = [HaritaDuzeni.ID]
	for ulke: Ulke in Dunya.yukle().ulke_listesi:
		idler.append(ulke.id)
	for id: String in idler:
		for ad: String in [Ozgun.birim_adi(id), Ozgun.bina_adi(id)]:
			if not metinler.has(ad) or str(metinler[ad]) == "":
				return "%s: '%s' adının İngilizcesi yok." % [id, ad]
	return ""
