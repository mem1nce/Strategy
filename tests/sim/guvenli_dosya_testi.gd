extends RefCounted
## Güvenli dosya yazma (TASARIM.md 11): yarıda kalan yazma eski dosyayı bozmaz.

const YOL: String = "user://sinama_guvenli.json"


func sina_yazar_ve_gecici_birakmaz() -> String:
	var tamam: bool = GuvenliDosya.yaz(YOL, "bir") and GuvenliDosya.yaz(YOL, "iki")
	var icerik: String = FileAccess.get_file_as_string(YOL)
	var gecici_kaldi: bool = FileAccess.file_exists(YOL + GuvenliDosya.GECICI_UZANTI)
	DirAccess.remove_absolute(YOL)
	if not tamam or icerik != "iki":
		return "Yeni metin eskisinin yerine geçmeli: %s" % icerik
	return "Geçici dosya kalmamalı." if gecici_kaldi else ""


func sina_yarim_yazma_eskiyi_bozmaz() -> String:
	GuvenliDosya.yaz(YOL, "eski")
	# Oyun, yazmanın ortasında kapatılmış gibi: yalnızca geçici dosya yarım.
	var yarim: FileAccess = FileAccess.open(YOL + GuvenliDosya.GECICI_UZANTI, FileAccess.WRITE)
	yarim.store_string("yen")
	yarim.close()
	var icerik: String = FileAccess.get_file_as_string(YOL)
	var sonra: bool = GuvenliDosya.yaz(YOL, "yeni") and FileAccess.get_file_as_string(YOL) == "yeni"
	DirAccess.remove_absolute(YOL)
	if icerik != "eski":
		return "Yarım yazma eski dosyayı bozmamalı."
	return "" if sonra else "Yarım kalmış geçici dosya sonraki yazmayı engellememeli."
