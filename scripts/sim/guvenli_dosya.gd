class_name GuvenliDosya
extends RefCounted
## user:// altındaki dosyaları güvenle yazar (TASARIM.md 11). Metin önce geçici dosyaya yazılır, tamamlanınca
## asıl dosyanın yerine geçer. Telefon oyunu yazarken kapatırsa eski dosya olduğu gibi kalır.

const GECICI_UZANTI: String = ".yeni"


## Yazılabildiyse true. Yazılamazsa eski dosyaya dokunulmaz.
static func yaz(yol: String, metin: String) -> bool:
	var gecici: String = yol + GECICI_UZANTI
	var dosya: FileAccess = FileAccess.open(gecici, FileAccess.WRITE)
	if dosya == null:
		push_error("Dosya yazılamadı: %s (hata %d)" % [gecici, FileAccess.get_open_error()])
		return false
	dosya.store_string(metin)
	dosya.flush()
	var hata: Error = dosya.get_error()
	dosya.close()
	if hata == OK:
		hata = DirAccess.rename_absolute(gecici, yol)
	if hata != OK:
		push_error("Dosya yazılamadı: %s (hata %d)" % [yol, hata])
		DirAccess.remove_absolute(gecici)
		return false
	return true
