extends SceneTree
## Mücadele ölçümü (TASARIM.md 5c): oyuncunun ülkesini yapay zekânın yönettiği mücadele koşuları;
## ülke ve yıldız eşikleri bu ölçümlere göre seçilir. Sınama takımından ayrıdır (uzun sürer).
##
## Bir mücadele:   Godot --headless --path . --script res://tests/mucadele_olc.gd -- --mucadele dayan --tohumlar 1,2,3
## Aday deneme:    ... -- --ulke HUN --gun 1095 [--olcu gelir --senaryo buyuk_kriz]
##                  [--savas ARG,BRA --savas-gun 90 --barissiz 365] --tohumlar 1,2
## Oyuncu davranışı: varsayılan yapay zekâ yönetir; `--saldirgan` ayrıca barıştayken en zayıf
## komşusuna savaş açar (bkz. HedefOnerisi; etkin bir oyuncunun kaba taklidi); `--pasif` hiçbir şey
## yapmaz. Her koşu için başlangıç ve son bölge sayısı, kayıp, ölçünün değeri (başta, çeyreklerde, en
## iyisi ve sonda), teslim ve (mücadeleyse) yıldız yazılır.


## Ölçümler oyuncunun en iyi yıldızlarına dokunmaz.
const OLCUM_DOSYASI: String = "user://olcum_mucadeleler.json"


func _init() -> void:
	Mucadele.dosya = OLCUM_DOSYASI
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	var tohumlar: Array[int] = []
	for parca: String in _arguman(argumanlar, "--tohumlar", "1").split(","):
		tohumlar.append(int(parca))
	var mucadele_id: String = _arguman(argumanlar, "--mucadele", "")
	var tanim: Dictionary = {}
	if mucadele_id != "":
		tanim = Mucadele.tanim(mucadele_id).duplicate()
		if tanim.is_empty():
			print("Bilinmeyen mücadele: %s" % mucadele_id)
			quit(1)
			return
	else:
		var olcu: String = _arguman(argumanlar, "--olcu", "bolge")
		tanim = {"id": "_olcum", "ulke": _arguman(argumanlar, "--ulke", "HUN"), "olcu": olcu,
			"senaryo": _arguman(argumanlar, "--senaryo", "serbest"),
			"sure_gun": int(_arguman(argumanlar, "--gun", "1825")), "yildizlar": [0, 0, 999999] if Mucadele.cok_iyi_mi(olcu) else [999999, 999999, 999999], "barissiz_gun": int(_arguman(argumanlar, "--barissiz", "0")), "savas_gun": int(_arguman(argumanlar, "--savas-gun", "0")),
			"savas": Array(_arguman(argumanlar, "--savas", "").split(",", false))}
	var davranis: String = "saldirgan" if argumanlar.has("--saldirgan") else ("pasif" if argumanlar.has("--pasif") else "yz")
	for tohum: int in tohumlar:
		_kos(tanim, tohum, davranis)
	if FileAccess.file_exists(OLCUM_DOSYASI):
		DirAccess.remove_absolute(OLCUM_DOSYASI)
	quit(0)


func _arguman(argumanlar: PackedStringArray, ad: String, varsayilan: String) -> String:
	var sira: int = argumanlar.find(ad)
	return argumanlar[sira + 1] if sira != -1 and sira + 1 < argumanlar.size() else varsayilan


func _kos(tanim: Dictionary, tohum: int, davranis: String) -> void:
	var baslangic_ms: int = Time.get_ticks_msec()
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun._rng.seed = tohum
	oyun.yz_oyuncuyu_yonetsin = davranis != "pasif"
	# Ölçüm tanımı dosyada yoksa geçici olarak tanımlara eklenir.
	if Mucadele.tanim(str(tanim["id"])).is_empty():
		Mucadele.tanimlar().append(tanim)
	var mucadele: Mucadele = oyun.mucadele
	mucadele.baslat(oyun, str(tanim["id"]), 0)
	var ulke_id: String = oyun.oyuncu_ulkesi
	var bas_bolge: int = oyun.dunya.ulkenin_bolge_sayisi(ulke_id)
	var en_cok: int = bas_bolge
	var bas_deger: float = mucadele.olc(oyun)
	var cok_iyi: bool = Mucadele.cok_iyi_mi(str(tanim["olcu"]))
	var en_iyi_deger: float = bas_deger
	var bitis: Array[int] = [-1, -1]
	oyun.mucadele_bitti.connect(func(yildiz: int) -> void:
		bitis[0] = yildiz
		bitis[1] = floori(oyun.simdiki_saat / 24.0))
	var son_saat: int = int(tanim["sure_gun"]) * 24
	var teslim: Array[bool] = [false]
	var ara: Array[String] = []
	oyun.oyun_kaybedildi.connect(func() -> void: teslim[0] = true)
	for saat: int in range(1, son_saat + 1):
		oyun.saat_ilerledi(saat)
		if saat % 24 == 0:
			oyun.gun_basladi(saat)
			if davranis == "saldirgan" and not oyun._ulkenin_savasta_mi(ulke_id):
				var hedef: String = HedefOnerisi.bolge(oyun, ulke_id, saat)
				if hedef != "":
					oyun.savas_ilan_et(ulke_id, oyun.dunya.bolgeler[hedef].sahip, saat)
			en_cok = maxi(en_cok, oyun.dunya.ulkenin_bolge_sayisi(ulke_id))
			var deger: float = mucadele.olc(oyun)
			en_iyi_deger = maxf(en_iyi_deger, deger) if cok_iyi else minf(en_iyi_deger, deger)
			var gun: int = floori(saat / 24.0)
			if gun % maxi(1, floori(int(tanim["sure_gun"]) / 4.0)) == 0 and saat < son_saat:
				ara.append("%d. gün: %d bölge, kayıp %d, %s %s" % [gun, oyun.dunya.ulkenin_bolge_sayisi(ulke_id),
						_kayip(oyun, mucadele, ulke_id), tanim["olcu"], str(mucadele.olc(oyun))])
			if teslim[0]:
				break
	var kayip: int = _kayip(oyun, mucadele, ulke_id)
	print("%s %s tohum %d: bölge %d -> %d (en çok %d), kayıp %d, %s %s -> %s (en iyi %s), teslim %s, yıldız %d (gün %d), %.0f sn" % [
		davranis, ulke_id, tohum, bas_bolge, oyun.dunya.ulkenin_bolge_sayisi(ulke_id), en_cok, kayip,
		tanim["olcu"], str(bas_deger), str(mucadele.olc(oyun)), str(en_iyi_deger),
		"evet" if teslim[0] else "hayır", bitis[0], bitis[1], (Time.get_ticks_msec() - baslangic_ms) / 1000.0])
	print("    " + " | ".join(PackedStringArray(ara)))


func _kayip(oyun: Oyun, mucadele: Mucadele, ulke_id: String) -> int:
	var sayi: int = 0
	for bolge_id: String in mucadele.baslangic_bolgeleri:
		if oyun.dunya.bolgeler[bolge_id].sahip != ulke_id:
			sayi += 1
	return sayi
