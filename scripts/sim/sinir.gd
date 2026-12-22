class_name Sinir
extends RefCounted
## İki bölge arasındaki (ya da bir bölge ile deniz arasındaki) kesintisiz sınır çizgisi.
##
## Sınırın türü saklanmaz; iki yanındaki bölgelerin o anki sahibine bakılarak anlaşılır.
## Böylece bir bölge el değiştirince ülke sınırı kendiliğinden yer değiştirir.
##
## Çizginin noktaları Geometri'nin çizgi ağındadır: kıyıysa `yakin["kiyi"]`, değilse
## `yakin["kara_siniri"]` listesinin `parca`. ağında, `ilk` köşeden başlayan `adet` köşe.

## Çizginin bir yanındaki bölgenin id'si ve Dunya.bolge_listesi'ndeki sırası.
var a: String = ""
var a_sira: int = -1
## Öbür yanındaki bölge. Kıyı çizgilerinde boş ve -1'dir.
var b: String = ""
var b_sira: int = -1
var parca: int = 0
var ilk: int = 0
var adet: int = 0


func kiyi_mi() -> bool:
	return b_sira < 0


## Bu sınır verilen bölgeye değiyor mu?
func bolgeye_degiyor_mu(bolge_id: String) -> bool:
	return a == bolge_id or b == bolge_id
