class_name Odeme
extends RefCounted
## Ödeme sağlayıcısı (TASARIM.md 10e-2). Bu temel sınıf hiçbir şey satmaz: yayın sürümünde
## gerçek sağlayıcı yokken kullanılır, mağaza kapalı görünür. Sonuçlar eşzamansız gelebilir.

enum Durum { TAMAM, IPTAL, HATA }

## Bir satın alım sonuçlandı.
signal sonuc(urun_id: String, durum: Durum)
## Geri yükleme bitti; `sayi` sahip olunan ürün sayısıdır.
signal geri_yuklendi(sayi: int)


func hazir_mi() -> bool:
	return false


## Gerçek para çekmeyen deneme sağlayıcısı mı?
func deneme_mi() -> bool:
	return false


## Ürünün mağazadan gelen, para birimiyle yazılmış fiyatı (bilinmiyorsa boş).
func fiyat(_urun_id: String) -> String:
	return ""


func satin_al(urun_id: String) -> void:
	sonuc.emit(urun_id, Durum.HATA)


func geri_yukle() -> void:
	geri_yuklendi.emit(Magaza.sahip_olunanlar.size())
