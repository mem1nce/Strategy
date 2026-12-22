extends RefCounted
## Kayıt yuvaları (TASARIM.md 11, 14b D4). Çalıştırıcının sınama kayıt dosyasından türeyen
## yuvalara yazar; oyuncunun gerçek kaydına dokunmaz.


func _temizle(onceki: String) -> void:
	for yuva: int in range(1, KayitYoneticisi.YUVA_SAYISI + 1):
		KayitYoneticisi.kayit_dosyasi = KayitYoneticisi.yuva_dosyasi(yuva)
		KayitYoneticisi.sil()
	KayitYoneticisi.kayit_dosyasi = onceki


func sina_yuva_dosyalari_kokten_turer() -> String:
	var onceki: String = KayitYoneticisi.kayit_dosyasi
	KayitYoneticisi.kayit_dosyasi = "user://sinama_kayit.json"
	var bir: String = KayitYoneticisi.yuva_dosyasi(1)
	var iki: String = KayitYoneticisi.yuva_dosyasi(2)
	KayitYoneticisi.yuvayi_sec(3)
	var uc: String = KayitYoneticisi.kayit_dosyasi
	var tekrar_bir: String = KayitYoneticisi.yuva_dosyasi(1)
	KayitYoneticisi.kayit_dosyasi = onceki
	if bir != "user://sinama_kayit.json" or iki != "user://sinama_kayit_2.json" or uc != "user://sinama_kayit_3.json":
		return "Yuva dosyaları kökten türemeli (%s, %s, %s)." % [bir, iki, uc]
	if tekrar_bir != bir:
		return "3. yuvadan 1. yuvanın dosyası yeniden bulunmalı (%s)." % tekrar_bir
	return ""


func sina_yuvalar_birbirinden_ayri() -> String:
	var onceki: String = KayitYoneticisi.kayit_dosyasi
	KayitYoneticisi.kayit_dosyasi = "user://sinama_kayit.json"
	_temizle(KayitYoneticisi.kayit_dosyasi)
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.oyuncuyu_sec("FIN")
	KayitYoneticisi.yuvayi_sec(2)
	KayitYoneticisi.kaydet(oyun, {"toplam_saat": 240})
	var bos_bir: Dictionary = KayitYoneticisi.yuva_ozeti(1)
	var dolu_iki: Dictionary = KayitYoneticisi.yuva_ozeti(2)
	KayitYoneticisi.yuvayi_sec(1)
	var birde_kayit: bool = KayitYoneticisi.kayit_var_mi()
	KayitYoneticisi.yuvayi_sec(2)
	var yuklenen: Dictionary = KayitYoneticisi.yukle()
	_temizle("user://sinama_kayit.json")
	KayitYoneticisi.kayit_dosyasi = onceki
	if not bool(bos_bir["bos"]) or birde_kayit:
		return "2. yuvaya kayıt 1. yuvayı doldurmamalı."
	if bool(dolu_iki["bos"]) or str(dolu_iki["ulke"]) != "FIN" or int(dolu_iki["saat"]) != 240 or bool(dolu_iki["eski"]):
		return "2. yuvanın özeti ülkeyi ve saati vermeli: %s" % str(dolu_iki)
	if yuklenen.is_empty() or str((yuklenen["oyun_verisi"] as Dictionary).get("oyuncu_ulkesi", "")) != "FIN":
		return "Seçili yuvadan kayıt yüklenmeli."
	return ""


## Kendi kurduğu ülkeyle oynayanın kayıt kartında ülkenin adı ve bayrağı görünsün diye özet tanımı verir.
func sina_ozet_kendi_ulkeyi_verir() -> String:
	var onceki: String = KayitYoneticisi.kayit_dosyasi
	KayitYoneticisi.kayit_dosyasi = "user://sinama_kayit.json"
	_temizle(KayitYoneticisi.kayit_dosyasi)
	var once_bos: bool = not KayitYoneticisi.hic_kayit_var_mi()
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.duzen.ozel_ulkeyi_tanimla(oyun, "Anka Devleti", HaritaDuzeni.renkler()[0], {"desen": "dikey", "renkler": ["ffffff"]})
	oyun.duzen.boya(oyun, "TUR_1", HaritaDuzeni.ID, false)
	oyun.oyuncuyu_sec(HaritaDuzeni.ID)
	KayitYoneticisi.yuvayi_sec(3)
	KayitYoneticisi.kaydet(oyun, {"toplam_saat": 0})
	var ozet: Dictionary = KayitYoneticisi.yuva_ozeti(3)
	var sonra_var: bool = KayitYoneticisi.hic_kayit_var_mi()
	_temizle("user://sinama_kayit.json")
	KayitYoneticisi.kayit_dosyasi = onceki
	if not once_bos or not sonra_var:
		return "hic_kayit_var_mi yalnızca bir yuvada kayıt varken doğru olmalı."
	if str((ozet["kendi_ulke"] as Dictionary).get("ad", "")) != "Anka Devleti":
		return "Özet kendi ülkenin adını vermeli: %s" % str(ozet)
	return ""
