class_name DenemeOdeme
extends Odeme
## Para çekmeden hemen onaylayan ödeme. Yalnızca hata ayıklama derlemesinde kurulur
## (bkz. Magaza.baslat).


func hazir_mi() -> bool:
	return OS.is_debug_build()


func deneme_mi() -> bool:
	return true


func fiyat(_urun_id: String) -> String:
	return Dil.m("Deneme")


func satin_al(urun_id: String) -> void:
	if not hazir_mi():
		super(urun_id)
		return
	Magaza.sahiplik_ver(urun_id)
	sonuc.emit(urun_id, Durum.TAMAM)


func geri_yukle() -> void:
	Magaza.yukle()
	super()


## Bütün deneme satın alımlarını siler (kilitler yeniden sınanabilsin).
func sifirla() -> void:
	Magaza.sahip_olunanlar = {}
	Magaza.kaydet()
