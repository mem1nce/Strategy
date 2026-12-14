class_name Kanat
extends RefCounted
## Tek bir hava kanadı (bkz. TASARIM.md 8f-1, HavaKuvvetleri). Haritada dolaşmaz: ya boştadır
## (ülkenin üslerinde) ya da bir görev bölgesindedir. Güç 0-100 arasıdır.

var sahip: String = ""
var guc: float = 0.0
## Görev bölgesi; boştaysa boş metin.
var gorev_bolge_id: String = ""


func bosta_mi() -> bool:
	return gorev_bolge_id == ""
