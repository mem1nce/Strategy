extends RefCounted
## Günün mücadelesini sınar: tarihten aynı tanım, günden güne çeşitlilik, havuzun geçerliliği,
## "kazanilan" ölçüsü ve kayıttan yükleme (TASARIM 5c-1).


func sina_ayni_tarih_ayni_tanim() -> String:
	var a: Dictionary = Mucadele.gunluk_tanim("2026-12-16")
	var b: Dictionary = Mucadele.tanim(Mucadele.GUNLUK_ONEKI + "2026-12-16")
	if a.is_empty() or a != b:
		return "Aynı tarih aynı tanımı vermeli."
	if Mucadele.tarih_tohumu("2026-12-16") != 3156285075:
		return "Tohum her cihazda aynı olmalı (FNV-1a): %d." % Mucadele.tarih_tohumu("2026-12-16")
	if not Mucadele.bugunku_gunluk_id().begins_with(Mucadele.GUNLUK_ONEKI):
		return "Bugünün id'si önekle başlamalı."
	if not Mucadele.gunluk_tanim("bozuk").is_empty():
		return "Bozuk tarih boş tanım vermeli."
	return ""


func sina_gunler_cesitlenir_ve_havuz_gecerli() -> String:
	var dunya: Dunya = Dunya.yukle()
	var ulkeler: Dictionary = {}
	var baslangic: int = Takvim.tarihten_unix("2026-01-01")
	for gun: int in 30:
		var tarih: String = Time.get_date_string_from_unix_time(baslangic + gun * 86400)
		var t: Dictionary = Mucadele.gunluk_tanim(tarih)
		if not dunya.ulkeler.has(str(t["ulke"])) or dunya.ulkenin_bolge_sayisi(str(t["ulke"])) == 0:
			return "%s: havuzdaki ülke haritada yok (%s)." % [tarih, t["ulke"]]
		if not Zorluk.tanim(str(t["zorluk"])).size() > 0:
			return "%s: zorluk geçersiz (%s)." % [tarih, t["zorluk"]]
		ulkeler[t["ulke"]] = true
	if ulkeler.size() < 8:
		return "30 günde en az 8 farklı ülke çıkmalı (%d)." % ulkeler.size()
	return ""


func sina_kazanilan_olcusu_ve_kayit() -> String:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	var id: String = Mucadele.GUNLUK_ONEKI + "2026-12-16"
	if not oyun.mucadele.baslat(oyun, id, 0):
		return "Günlük mücadele başlamalı."
	var oyuncu: String = oyun.oyuncu_ulkesi
	if oyun.mucadele.olc(oyun) != 0.0:
		return "Başta kazanılan 0 olmalı."
	# Komşu iki yabancı bölgeyi oyuncuya ver.
	var verilen: int = 0
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(oyuncu):
		for komsu_id: String in bolge.kara_komsulari:
			var komsu: Bolge = oyun.dunya.bolgeler[komsu_id]
			if komsu.sahip != oyuncu and verilen < 2:
				oyun._bolgeyi_devret(komsu, oyuncu, 0)
				verilen += 1
	if oyun.mucadele.olc(oyun) != float(verilen):
		return "Kazanılan %d olmalı (%.0f)." % [verilen, oyun.mucadele.olc(oyun)]
	var yeni: Mucadele = Mucadele.new()
	yeni.kayittan_yukle(JSON.parse_string(JSON.stringify(oyun.mucadele.kayit_verisi())))
	if yeni.id != id or Mucadele.tanim(yeni.id).is_empty():
		return "Günlük mücadele kayıttan geri gelmeli."
	return ""
