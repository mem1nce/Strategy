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
	for id: String in ["serbest", "buyuk_kriz", "silahlanma", "ates_cemberi", "ittifaklar"]:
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
