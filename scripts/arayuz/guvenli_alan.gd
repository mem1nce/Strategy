class_name GuvenliAlan
extends RefCounted
## Telefonun çentik ve yuvarlak köşelerinin dışında kalan güvenli alan (TASARIM.md 4).


## Güvenli alanın dışında kalan pay (sol, üst, sağ, alt), arayüzün biriminde. Güvenli alan
## yalnızca telefonda anlamlıdır; bilgisayarda bütün pencere güvenlidir.
static func bosluklar(gorunum: Viewport) -> Vector4:
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var pencere: Vector2 = Vector2(DisplayServer.window_get_size())
	var guvenli: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	if pencere.x <= 0.0 or pencere.y <= 0.0 or guvenli.size.x <= 0.0 or guvenli.size.y <= 0.0:
		return Vector4.ZERO
	# Güvenli alan gerçek ekran pikseliyle gelir; arayüzün birimine çevrilir.
	var olcek: Vector2 = gorunum.get_visible_rect().size / pencere
	return Vector4(maxf(0.0, guvenli.position.x) * olcek.x, maxf(0.0, guvenli.position.y) * olcek.y,
			maxf(0.0, pencere.x - guvenli.end.x) * olcek.x, maxf(0.0, pencere.y - guvenli.end.y) * olcek.y)
