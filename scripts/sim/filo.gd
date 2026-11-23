class_name Filo
extends RefCounted
## Tek bir filo: belirli bir ülkeye ait, bir kıyı bölgesinin açığında duran deniz birliği
## (bkz. TASARIM.md 8b, Donanma). Güç 0-100 arasıdır; deniz muharebesi bunu azaltır.

var sahip: String = ""
## Açığında durduğu kıyı bölgesi.
var bolge_id: String = ""
var guc: float = 0.0
## Yürüyorsa gideceği kıyı bölgesi; durağansa boştur.
var hedef_bolge_id: String = ""
## Yürüyorsa vardığı ve yola çıktığı an (Zaman.toplam_saat cinsinden); durağansa -1.
var varis_saati: int = -1
var cikis_saati: int = -1
## Yürüyorsa deniz yolu (harita noktaları; çizim için).
var yol: PackedVector2Array = PackedVector2Array()


func yuruyor_mu() -> bool:
	return hedef_bolge_id != ""
