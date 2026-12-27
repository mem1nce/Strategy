extends RefCounted
## Senaryolar (TASARIM.md 5a) ve müzik ayarı (10d).


func _oyun(senaryo: String) -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun._rng.seed = 5
	Senaryo.uygula(oyun, senaryo)
	return oyun


func sina_butun_senaryolar_tanimli() -> String:
	var idler: Array[String] = []
	for t: Dictionary in Senaryo.tanimlar():
		idler.append(str(t["id"]))
		if str(t.get("ad", "")) == "" or str(t.get("aciklama", "")) == "":
			return "Senaryonun adı ve açıklaması olmalı: %s" % t["id"]
	for id: String in ["serbest", "buyuk_kriz", "silahlanma", "ates_cemberi", "ittifaklar", "altin_cag", "kirilgan_baris", "devler"]:
		if not idler.has(id):
			return "%s senaryosu tanımlı olmalı." % id
	if idler[0] != Senaryo.VARSAYILAN:
		return "İlk senaryo serbest oyun olmalı."
	return ""


func sina_serbest_oyun_degismez() -> String:
	var duz: Oyun = Oyun.new(Dunya.yukle())
	var oyun: Oyun = _oyun("serbest")
	if oyun._savaslar.size() != 0 or oyun.birlikler.size() != duz.birlikler.size() \
			or not is_equal_approx(oyun.hazineler["TUR"], duz.hazineler["TUR"]):
		return "Serbest oyun başlangıcı değiştirmemeli."
	return ""


func sina_buyuk_kriz() -> String:
	var duz: Oyun = Oyun.new(Dunya.yukle())
	var oyun: Oyun = _oyun("buyuk_kriz")
	if not is_equal_approx(oyun.hazineler["TUR"], duz.hazineler["TUR"] * 0.5):
		return "Hazineler yarıya inmeli."
	if not is_equal_approx(oyun.istikrar.deger("BRA"), 50.0):
		return "İstikrar 50'den başlamalı."
	if oyun.ekonomi.olaylar.suren.get("id", "") != "petrol_krizi":
		return "Petrol krizi başlamalı."
	if oyun.senaryo != "buyuk_kriz":
		return "Oyun senaryosunu bilmeli."
	return ""


func sina_silahlanma() -> String:
	var duz: Oyun = Oyun.new(Dunya.yukle())
	var oyun: Oyun = _oyun("silahlanma")
	var once: int = 0
	var sonra: int = 0
	for b: Birlik in duz.birlikler:
		if b.sahip == "TUR":
			once += 1
	for b: Birlik in oyun.birlikler:
		if b.sahip == "TUR":
			sonra += 1
	if sonra != once + roundi(once * 0.5) or not is_equal_approx(oyun.hazineler["TUR"], duz.hazineler["TUR"] * 2.0):
		return "Türkiye'nin ordusu ×1,5 (%d -> %d), hazinesi ×2 olmalı." % [once, sonra]
	return ""


func sina_ates_cemberi() -> String:
	var oyun: Oyun = _oyun("ates_cemberi")
	if oyun._savaslar.size() != 12:
		return "12 savaş olmalı: %d" % oyun._savaslar.size()
	var sayac: Dictionary = {}
	for anahtar: String in oyun._savaslar:
		var t: PackedStringArray = anahtar.split("|")
		if not oyun.dunya.ulkeler_komsu_mu(t[0], t[1]):
			return "Savaşan çift komşu olmalı: %s" % anahtar
		for u: String in t:
			sayac[u] = int(sayac.get(u, 0)) + 1
			if sayac[u] > 1:
				return "Bir ülke en çok bir savaşta başlamalı: %s" % u
	# Aynı tohum aynı savaşları verir.
	var ikinci: Oyun = _oyun("ates_cemberi")
	if ikinci._savaslar.keys() != oyun._savaslar.keys():
		return "Aynı tohum aynı savaşları seçmeli."
	return ""


func sina_ittifaklar_dunyasi() -> String:
	var oyun: Oyun = _oyun("ittifaklar")
	if oyun.diplomasi.ittifaklar.size() < 40:
		return "Çok sayıda ittifak kurulmalı: %d" % oyun.diplomasi.ittifaklar.size()
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if oyun.diplomasi.muttefikleri(ulke.id).size() > oyun.diplomasi.azami_muttefik:
			return "%s ittifak sınırını aşmamalı." % ulke.id
	return ""


func sina_senaryo_paketi_2() -> String:
	var duz: Oyun = Oyun.new(Dunya.yukle())
	var altin: Oyun = _oyun("altin_cag")
	if not is_equal_approx(altin.hazineler["TUR"], duz.hazineler["TUR"] * 3.0) or not is_equal_approx(altin.istikrar.deger("BRA"), 90.0) \
			or altin.ekonomi.olaylar.suren.get("id", "") != "ticaret_patlamasi" or altin._savaslar.size() != 0:
		return "Altın çağ: hazine ×3, istikrar 90, ticaret patlaması, savaş yok."
	var kirilgan: Oyun = _oyun("kirilgan_baris")
	if kirilgan._savaslar.size() != 6 or not is_equal_approx(kirilgan.istikrar.deger("BRA"), 40.0) \
			or kirilgan.ekonomi.olaylar.suren.get("id", "") != "kuresel_durgunluk":
		return "Kırılgan barış: 6 savaş (%d), istikrar 40, durgunluk." % kirilgan._savaslar.size()
	var devler: Oyun = _oyun("devler")
	var ilk: Array[Dictionary] = duz.guc_siralamasi()
	var buyuk: String = str(ilk[0]["ulke_id"])
	var kucuk: String = str(ilk[20]["ulke_id"])
	if not is_equal_approx(devler.hazineler[buyuk], duz.hazineler[buyuk] * 2.0) \
			or not is_equal_approx(devler.hazineler[kucuk], duz.hazineler[kucuk]):
		return "Devler çağı: yalnızca ilk 8 ülkenin hazinesi ×2 olmalı."
	if _tumen_sayisi(devler, buyuk) != 2 * _tumen_sayisi(duz, buyuk) or _tumen_sayisi(devler, kucuk) != _tumen_sayisi(duz, kucuk):
		return "Devler çağı: yalnızca ilk 8 ülkenin ordusu ×2 olmalı."
	Magaza.sahip_olunanlar = {}
	var hata: String = ""
	if Magaza.acik_mi("senaryo", "devler") or str(Magaza.paketi("senaryo", "devler").get("id", "")) != "senaryo_paketi_2":
		hata = "Devler çağı Senaryo paketi 2 ile açılmalı."
	Magaza.sahip_olunanlar = {"tam_surum": true}
	if hata == "" and not Magaza.acik_mi("senaryo", "altin_cag"):
		hata = "Tam sürüm yeni senaryoları açmalı."
	Magaza.sahip_olunanlar = {}
	return hata


func sina_senaryo_paketi_3() -> String:
	var duz: Oyun = Oyun.new(Dunya.yukle())
	var bloklar: Oyun = _oyun("bloklar")
	if bloklar.diplomasi.ittifaklar.is_empty() or not is_equal_approx(bloklar.hazineler["TUR"], duz.hazineler["TUR"] * 1.5) \
			or bloklar.birlikler.size() <= duz.birlikler.size():
		return "Bloklar çağı: ittifaklar, hazine ×1,5 ve daha büyük ordular."
	var firtina: Oyun = _oyun("firtina")
	if firtina._savaslar.size() != 20 or firtina.ekonomi.olaylar.suren.get("id", "") != "petrol_krizi":
		return "Büyük fırtına: 20 savaş (%d) ve petrol krizi." % firtina._savaslar.size()
	var kucukler: Oyun = _oyun("kucukler")
	var sira: Array[Dictionary] = duz.guc_siralamasi()
	var buyuk: String = str(sira[0]["ulke_id"])
	var kucuk: String = str(sira[-1]["ulke_id"])
	if not is_equal_approx(kucukler.hazineler[kucuk], duz.hazineler[kucuk] * 3.0) \
			or not is_equal_approx(kucukler.hazineler[buyuk], duz.hazineler[buyuk]) \
			or _tumen_sayisi(kucukler, buyuk) != _tumen_sayisi(duz, buyuk) \
			or _tumen_sayisi(kucukler, kucuk) != 2 * _tumen_sayisi(duz, kucuk):
		return "Küçüklerin çağı: yalnızca en zayıf 120 ülke güçlenmeli."
	return ""


func _tumen_sayisi(oyun: Oyun, ulke_id: String) -> int:
	var sayi: int = 0
	for b: Birlik in oyun.birlikler:
		if b.sahip == ulke_id:
			sayi += 1
	return sayi


func sina_senaryo_kayitta_korunur() -> String:
	var oyun: Oyun = _oyun("ates_cemberi")
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.senaryo != "ates_cemberi" or yeni._savaslar.size() != 12:
		return "Senaryo ve savaşları kayıtta korunmalı."
	return ""


func sina_muzik_ayari_kalici() -> String:
	Ayarlar.muzik_acik = false
	Ayarlar.kaydet()
	Ayarlar.muzik_acik = true
	Ayarlar.yukle()
	var kapali: bool = not Ayarlar.muzik_acik
	Ayarlar.muzik_acik = true
	Ayarlar.kaydet()
	return "" if kapali else "Müzik ayarı kaydedilip geri okunmalı."


func sina_muzik_parcalari_dongulu() -> String:
	# Her ses paketinin her parçası (TASARIM 10e-3).
	for paket: Dictionary in SesPaketleri.tanimlar():
		var klasor: String = str(paket.get("muzik", "res://music"))
		for ad: String in MuzikYoneticisi.PARCALAR:
			var akis: AudioStreamWAV = load(klasor.path_join(MuzikYoneticisi.PARCALAR[ad])) as AudioStreamWAV
			if akis == null or akis.loop_mode != AudioStreamWAV.LOOP_FORWARD:
				return "%s paketinin %s parçası döngülü içe aktarılmalı." % [paket["id"], ad]
	# Ses yöneticisi Zaman autoload'ına bağlı olduğu için burada yüklenmez; dosyalara bakılır.
	for ad: String in ["peace", "naval", "unrest", "mission", "achievement", "surrender"]:
		if load("res://sounds/%s.wav" % ad) == null:
			return "%s sesi yüklenmeli." % ad
	return ""
