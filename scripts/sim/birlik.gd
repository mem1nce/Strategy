class_name Birlik
extends RefCounted
## Tek bir tümen: belirli bir ülkeye ait, bir bölgede duran birlik.
##
## Türü piyade, zırhlı ya da topçudur (bkz. BirlikTurleri). Güç 0-100 arasıdır; muharebe
## ve bakım bunu azaltır.

var sahip: String = ""
## "piyade", "zirhli" ya da "topcu" (bkz. BirlikTurleri).
var tur: String = BirlikTurleri.VARSAYILAN
## Ülkesinin özgün birimi mi (bkz. Ozgun, TASARIM 8p)? Türü yine `tur`dur.
var ozgun: bool = false
var bolge_id: String = ""
var guc: float = 0.0
## Tecrübe 0-100 (bkz. Tecrube, TASARIM 8j).
var tecrube: float = 0.0
## Atanmış komutanın id'si (bkz. Komutanlar, TASARIM 8k); 0 ya da eksi: komutan yok.
var komutan_id: int = 0
## Yürüyorsa gideceği bölge; durağansa boştur.
var hedef_bolge_id: String = ""
## Yürüyorsa vardığı an (Zaman.toplam_saat cinsinden); durağansa -1.
var varis_saati: int = -1
## Yürüyorsa yola çıktığı an; harita kutuyu yol boyunca kaydırmak için kullanır.
var cikis_saati: int = -1
## Son emrinin son adımı deniz yoluyla mıydı? Muharebede saldırgan deniz cezası için.
var son_adim_deniz_mi: bool = false
## Son emrinin son adımı nehirli bir sınırı mı geçti? Muharebede saldırgan nehir cezası için.
var son_adim_nehir_mi: bool = false


func yuruyor_mu() -> bool:
	return hedef_bolge_id != ""
