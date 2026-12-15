class_name Titresim
extends RefCounted
## Telefonda önemli olaylarda kısa titreşim (TASARIM 10d, "His ve geri bildirim"). Ayarlar'da
## kapatılabilir; bilgisayarda bir şey yapmaz.

## Süreler (milisaniye).
const KISA: int = 40
const ORTA: int = 90
const UZUN: int = 220


static func titret(sure_ms: int) -> void:
	if not Ayarlar.titresim or not OS.has_feature("mobile"):
		return
	Input.vibrate_handheld(sure_ms)
