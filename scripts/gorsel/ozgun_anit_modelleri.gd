class_name OzgunAnitModelleri
extends OzgunBinaModeli
## Özgün binalardan anıtlar: tapınaklar, camiler, kiliseler, kaleler, kuleler, köprüler (TASARIM.md 8p).
## Her işlev bir kalıptır; adı data/national.json → "bina" → "gorunum" → "kalip"ta geçer.


# --- Asya ---------------------------------------------------------------------------

## Karlı dağın önünde, konik külahlı taş manastır.
func _manastir() -> void:
	var tas: Color = _renk(0, Color("#B98A6E"))
	var cati: Color = _renk(1, Color("#8C5E4A"))
	DogaModelleri.dag(_t, Vector3(-0.62, 0.0, -0.5), 1.5, Color("#8A8F98"), true)
	DogaModelleri.dag(_t, Vector3(0.7, 0.0, -0.62), 1.0, Color("#7D838C"), true)
	_blok(tas.darkened(0.15), 1.5, 0.12, 1.0, 0.15, 0.2)
	_blok(tas, 1.05, 0.5, 0.42, 0.15, 0.2, 0.12)
	_blok(tas, 0.42, 0.5, 0.9, 0.15, 0.2, 0.12)
	_t.cati(cati, Vector3(1.1, 0.2, 0.48), Vector3(0.15, 0.62, 0.2))
	_t.cati(cati, Vector3(0.96, 0.2, 0.48), Vector3(0.15, 0.62, 0.2), Vector3(0.0, PI * 0.5, 0.0))
	_boru(tas, 0.22, 0.22, 0.42, 0.15, 0.2, 0.72, 12)
	_koni(cati, 0.27, 0.42, 0.15, 0.2, 1.14, 12)
	_t.cubuk(YALDIZ, Vector3(0.15, 1.54, 0.2), Vector3(0.15, 1.74, 0.2), 0.03)
	_t.cubuk(YALDIZ, Vector3(0.08, 1.67, 0.2), Vector3(0.22, 1.67, 0.2), 0.03)
	_kemerli(KOYU, 0.15, 0.32, 0.15, 0.66, 0.12)
	_pencereler(3, -0.3, 0.6, 0.42, 0.38, 0.06, 0.14, KOYU)
	_blok(tas, 0.28, 0.7, 0.28, 0.85, 0.5)
	_koni(cati, 0.22, 0.3, 0.85, 0.5, 0.7, 8)
	_kemerli(KOYU, 0.12, 0.2, 0.85, 0.65, 0.42)


## Dzong: içe eğimli beyaz duvarlar, kızıl kuşak, yaldızlı kat kat çatı.
func _dzong() -> void:
	var kusak: Color = _renk(1, Color("#8E2F2A"))
	DogaModelleri.dag(_t, Vector3(0.62, 0.0, -0.58), 1.35, Color("#7C8C84"), true)
	_kesik(BEYAZ, 1.62, 1.5, 0.62, -0.1, 0.1)
	_blok(kusak, 1.52, 0.12, 1.52, -0.1, 0.1, 0.62)
	_pencereler(7, -0.8, 0.6, 0.875, 0.3, 0.09, 0.18, AHSAP)
	_kemerli(KOYU, 0.2, 0.34, -0.1, 0.9)
	_sacakli(_renk(2, Color("#D8A23A")), 1.75, 1.75, 0.16, -0.1, 0.1, 0.74)
	_blok(BEYAZ, 0.72, 0.36, 0.72, -0.1, 0.1, 0.86)
	_blok(kusak, 0.74, 0.1, 0.74, -0.1, 0.1, 1.18)
	_pencereler(3, -0.42, 0.22, 0.47, 0.95, 0.09, 0.16, AHSAP)
	_sacakli(_renk(2, Color("#D8A23A")), 1.02, 1.02, 0.2, -0.1, 0.1, 1.28)
	_koni(YALDIZ, 0.05, 0.22, -0.1, 0.1, 1.5, 6)


## Tepelerin üstünden kıvrılan sur ve gözcü kuleleri.
func _cin_suru() -> void:
	var tas: Color = _renk(0, Color("#B3A184"))
	for t: Array in [[-0.75, -0.25, 0.62, 0.5], [0.0, -0.1, 0.8, 0.72], [0.72, 0.2, 0.62, 0.42],
			[-0.4, 0.45, 0.45, 0.22], [0.5, -0.55, 0.45, 0.4]]:
		_koni(Color("#5F8A48"), float(t[2]), float(t[3]), float(t[0]), float(t[1]), 0.0, 9)
	var noktalar: Array[Vector3] = [Vector3(-1.08, 0.16, 0.22), Vector3(-0.72, 0.42, -0.12), Vector3(-0.34, 0.5, 0.06),
			Vector3(0.02, 0.68, -0.1), Vector3(0.38, 0.46, 0.1), Vector3(0.72, 0.4, 0.18), Vector3(1.08, 0.14, 0.42)]
	for i: int in noktalar.size() - 1:
		var a: Vector3 = noktalar[i]
		var b: Vector3 = noktalar[i + 1]
		var yatay: Vector2 = Vector2(b.x - a.x, b.z - a.z)
		var aci: float = -atan2(yatay.y, yatay.x)
		var egim: float = atan2(b.y - a.y, yatay.length())
		var orta: Vector3 = (a + b) * 0.5
		_t.it(orta, Vector3(0.0, aci, 0.0))
		_t.it(Vector3.ZERO, Vector3(0.0, 0.0, egim))
		_t.kutu(tas, Vector3(a.distance_to(b) * 1.06, 0.3, 0.22), Vector3.ZERO)
		for yan: float in [-0.095, 0.095]:
			for d: int in 4:
				_t.kutu(tas.lightened(0.08), Vector3(0.07, 0.08, 0.04),
						Vector3((d - 1.5) * a.distance_to(b) * 0.25, 0.18, yan))
		_t.cek()
		_t.cek()
	for i: int in [1, 3, 5]:
		var k: Vector3 = noktalar[i]
		_kesik(tas, 0.36, 0.32, 0.5, k.x, k.z, k.y - 0.12)
		_disler(tas.lightened(0.08), Vector2(k.x - 0.15, k.z + 0.14), Vector2(k.x + 0.15, k.z + 0.14), k.y + 0.38, 3,
				0.07)
		_sacakli(Color("#7A4A36"), 0.32, 0.32, 0.13, k.x, k.z, k.y + 0.42)
		_kemerli(KOYU, 0.09, 0.15, k.x, k.z + 0.175, k.y + 0.08)


func _kale() -> void:
	var tas: Color = _renk(0, Color("#B7A585"))
	match _tip:
		"venedik":
			# Deniz kıyısında yuvarlak köşe kuleleri olan alçak kale.
			_deniz(0.52)
			_blok(tas, 1.5, 0.5, 1.0, 0.0, -0.1)
			_disler(tas, Vector2(-0.72, 0.36), Vector2(0.72, 0.36), 0.5, 9)
			for k: Vector2 in [Vector2(-0.75, 0.36), Vector2(0.75, 0.36), Vector2(-0.75, -0.55), Vector2(0.75, -0.55)]:
				_kule(tas.lightened(0.05), tas, 0.27, 0.62, k.x, k.y, 0.0, 0.0)
			_blok(tas.lightened(0.05), 0.46, 0.72, 0.26, 0.0, 0.42)
			_kemerli(KOYU, 0.2, 0.36, 0.0, 0.56)
			_t.kutu(BEYAZ, Vector3(0.2, 0.15, 0.03), Vector3(0.0, 0.56, 0.56))
			_blok(tas, 0.5, 0.86, 0.4, -0.2, -0.3)
			_disler(tas, Vector2(-0.43, -0.12), Vector2(0.03, -0.12), 0.86, 4)
			DogaModelleri.palmiye(_t, Vector3(0.98, 0.0, 0.1), 0.8)
		"tambur":
			# Tek büyük yuvarlak kule ve kerpiç avlu.
			_boru(tas, 0.62, 0.56, 1.05, -0.3, -0.15, 0.0, 16)
			_boru(tas.lightened(0.06), 0.6, 0.6, 0.12, -0.3, -0.15, 0.98, 16)
			for i: int in 14:
				var a: float = TAU * i / 14.0
				_t.kutu(tas.lightened(0.06), Vector3(0.1, 0.13, 0.1),
						Vector3(-0.3 + cos(a) * 0.55, 1.16, -0.15 + sin(a) * 0.55), Vector3(0.0, -a, 0.0))
			_blok(tas.darkened(0.06), 1.0, 0.46, 0.8, 0.5, 0.2)
			_disler(tas, Vector2(0.02, 0.57), Vector2(0.98, 0.57), 0.46, 6)
			_kemerli(AHSAP, 0.2, 0.32, 0.5, 0.61)
			_kule(tas, tas, 0.18, 0.62, 0.96, 0.56, 0.0, 0.0)
			_kemerli(KOYU, 0.12, 0.2, -0.16, 0.42, 0.5)
			DogaModelleri.palmiye(_t, Vector3(-0.92, 0.0, 0.6), 0.95)
			DogaModelleri.palmiye(_t, Vector3(0.95, 0.0, -0.5), 1.05)
		"hoyuk":
			# Eğimli yığma tepenin üstünde hisar ve kemerli köprüsü.
			_boru(Color("#C9AE7E"), 0.95, 0.62, 0.52, 0.0, -0.1, 0.0, 18)
			_boru(tas, 0.6, 0.58, 0.26, 0.0, -0.1, 0.52, 14)
			for i: int in 12:
				var a: float = TAU * i / 12.0
				_t.kutu(tas, Vector3(0.09, 0.1, 0.09), Vector3(cos(a) * 0.57, 0.83, -0.1 + sin(a) * 0.57),
						Vector3(0.0, -a, 0.0))
			for k: Vector2 in [Vector2(-0.5, 0.18), Vector2(0.5, 0.18), Vector2(-0.4, -0.46), Vector2(0.4, -0.46)]:
				_blok(tas.lightened(0.06), 0.18, 0.46, 0.18, k.x, k.y, 0.52)
			_blok(tas.lightened(0.04), 0.34, 0.5, 0.3, 0.0, -0.2, 0.7)
			_minare(tas.lightened(0.1), Color("#6B7F6A"), -0.2, -0.3, 0.7, 0.045, 0.72)
			_blok(tas, 0.2, 0.62, 0.2, 0.0, 0.76)
			_disler(tas, Vector2(-0.09, 0.85), Vector2(0.09, 0.85), 0.62, 2, 0.08)
			_t.cubuk(tas, Vector3(0.0, 0.5, 0.72), Vector3(0.0, 0.76, 0.36), 0.2)
			_kemerli(KOYU, 0.11, 0.2, 0.0, 0.868)
			_kemerli(KOYU, 0.14, 0.24, 0.0, 0.5, 0.54)
		"surlu":
			# İki nehrin birleştiği burunda surlu şehir kalesi.
			_deniz(0.5)
			_t.kutu(SU, Vector3(0.36, 0.03, 1.4), Vector3(0.97, 0.0, -0.18))
			_blok(tas, 1.6, 0.42, 1.05, -0.2, -0.15)
			_blok(CIM, 1.4, 0.03, 0.85, -0.2, -0.15, 0.42)
			_disler(tas, Vector2(-1.0, 0.34), Vector2(0.6, 0.34), 0.42, 10)
			for k: Vector2 in [Vector2(-0.98, 0.34), Vector2(0.58, 0.34), Vector2(0.58, -0.66)]:
				_kule(tas, KIREMIT, 0.18, 0.62, k.x, k.y, 0.0, 0.24)
			for x: float in [-0.42, -0.02]:
				_kule(tas.lightened(0.06), KIREMIT, 0.15, 0.82, x, 0.36, 0.0, 0.26)
			_blok(tas, 0.26, 0.6, 0.2, -0.22, 0.34)
			_kemerli(KOYU, 0.16, 0.3, -0.22, 0.45)
			_blok(BEYAZ, 0.22, 0.95, 0.22, 0.22, -0.3, 0.42)
			_koni(Color("#5E7F72"), 0.19, 0.3, 0.22, -0.3, 1.37, 8)
			DogaModelleri.agac(_t, Vector3(-0.68, 0.42, -0.3), 0.6, Color("#5C8A3C"))
		"tugla":
			# Kıyıdaki tuğla tabya ve topları.
			_deniz(0.42)
			_blok(_renk(0, TUGLA), 1.7, 0.36, 0.95, -0.05, -0.14)
			_blok(Color("#C9B694"), 1.4, 0.03, 0.7, -0.05, -0.14, 0.36)
			for i: int in 5:
				_blok(_renk(0, TUGLA), 0.2, 0.16, 0.16, -0.78 + i * 0.36, 0.26, 0.36)
			for i: int in 4:
				var x: float = -0.6 + i * 0.36
				_t.silindir(KOYU, 0.06, 0.045, 0.36, Vector3(x, 0.45, 0.36), Vector3(PI * 0.5 - 0.1, 0.0, 0.0), 8)
				_kemerli(KOYU, 0.11, 0.18, x, 0.34, 0.05)
			_ev(BEYAZ, KIREMIT, 0.5, 0.26, 0.34, 0.18, -0.1, -0.32, 0.38)
			_t.cubuk(AHSAP, Vector3(0.6, 0.36, -0.3), Vector3(0.6, 1.3, -0.3), 0.04)
			_t.kutu(_renk(1, Color("#3F8A4B")), Vector3(0.36, 0.22, 0.02), Vector3(0.79, 1.18, -0.3))
			_yelkenli(AHSAP, BEYAZ, 0.62, 0.66, 0.62, 0.2)
			DogaModelleri.palmiye(_t, Vector3(-0.96, 0.0, -0.62), 1.05)
		_:
			# "yildiz": kayalık burunda kat kat sur, köşelerinde kubbeli gözcü kulübeleri, fener.
			_deniz(0.44)
			_t.kutu(SU, Vector3(0.4, 0.03, 1.3), Vector3(0.95, 0.0, -0.2))
			_kesik(Color("#8E8064"), 1.72, 1.45, 0.24, -0.16, -0.14)
			_kesik(tas, 1.42, 1.32, 0.4, -0.16, -0.14, 0.24)
			_kesik(tas.lightened(0.05), 0.92, 0.86, 0.34, -0.26, -0.24, 0.64)
			for k: Vector2 in [Vector2(-0.8, 0.5), Vector2(0.48, 0.5), Vector2(0.48, -0.78)]:
				_boru(tas.lightened(0.1), 0.1, 0.1, 0.2, k.x, k.y, 0.62, 8)
				_t.kubbe(tas.lightened(0.1), 0.115, Vector3(k.x, 0.82, k.y), Vector3(1.0, 1.1, 1.0))
			_pencereler(4, -0.7, 0.4, 0.53, 0.38, 0.09, 0.1, KOYU)
			_disler(tas, Vector2(-0.68, 0.18), Vector2(0.16, 0.18), 0.98, 5)
			_boru(BEYAZ, 0.1, 0.08, 0.44, -0.3, -0.24, 0.98, 10)
			_boru(CAM, 0.08, 0.08, 0.1, -0.3, -0.24, 1.42, 8)
			_koni(KOYU, 0.11, 0.12, -0.3, -0.24, 1.52, 8)


## Üst üste kare teraslar, çan biçimli küçük stupalar.
func _borobudur() -> void:
	var tas: Color = _renk(0, Color("#8D877C"))
	for i: int in 4:
		_blok(tas.lightened(i * 0.03), 1.76 - i * 0.3, 0.16, 1.62 - i * 0.3, 0.0, 0.0, i * 0.16)
	for i: int in 2:
		_boru(tas.lightened(0.14), 0.4 - i * 0.13, 0.4 - i * 0.13, 0.1, 0.0, 0.0, 0.64 + i * 0.1, 16)
	for halka: Array in [[0.33, 10, 0.74], [0.2, 6, 0.84]]:
		for i: int in int(halka[1]):
			var a: float = TAU * i / int(halka[1])
			_t.kubbe(tas.lightened(0.05), 0.065, Vector3(cos(a) * float(halka[0]), float(halka[2]),
					sin(a) * float(halka[0])), Vector3(1.0, 1.3, 1.0))
	_t.kubbe(tas.lightened(0.08), 0.19, Vector3(0.0, 0.84, 0.0), Vector3(1.0, 1.25, 1.0))
	_koni(tas, 0.05, 0.3, 0.0, 0.0, 1.06, 8)
	for i: int in 4:
		var y: float = i * 0.16
		for k: int in 6:
			_t.kubbe(tas.darkened(0.08), 0.05, Vector3(-0.7 + k * 0.28 + i * 0.03, y + 0.16, 0.76 - i * 0.15),
					Vector3(1.0, 1.3, 1.0))
		_blok(tas.darkened(0.2), 0.2, 0.1, 0.12, 0.0, 0.83 - i * 0.15, y)
	DogaModelleri.palmiye(_t, Vector3(-1.0, 0.0, 0.66), 0.85)
	DogaModelleri.palmiye(_t, Vector3(1.0, 0.0, 0.5), 1.0)


## Beyaz mermer türbe: soğan kubbe, dört minare, önünde havuz.
func _tac_mahal() -> void:
	_blok(Color("#C9775A"), 2.2, 0.06, 1.3, 0.0, -0.18)
	_blok(BEYAZ, 1.7, 0.12, 1.1, 0.0, -0.24, 0.06)
	_blok(BEYAZ, 0.86, 0.56, 0.74, 0.0, -0.26, 0.18)
	_blok(BEYAZ, 0.4, 0.66, 0.78, 0.0, -0.26, 0.18)
	_kemerli(Color("#B9B6C4"), 0.24, 0.48, 0.0, 0.14, 0.2)
	for x: float in [-0.32, 0.32]:
		_kemerli(Color("#B9B6C4"), 0.13, 0.22, x, 0.12, 0.2)
		_kemerli(Color("#B9B6C4"), 0.13, 0.22, x, 0.12, 0.46)
		_kubbe(BEYAZ, 0.12, x, -0.08, 0.74, 1.1, 0.06)
		_kubbe(BEYAZ, 0.12, x, -0.44, 0.74, 1.1, 0.06)
	_boru(BEYAZ, 0.24, 0.24, 0.16, 0.0, -0.26, 0.84, 14)
	_t.kure(BEYAZ, 0.31, Vector3(0.0, 1.22, -0.26), Vector3(1.0, 1.0, 1.0))
	_koni(BEYAZ, 0.2, 0.3, 0.0, -0.26, 1.42, 12)
	_koni(YALDIZ, 0.03, 0.2, 0.0, -0.26, 1.7, 6)
	for k: Vector2 in [Vector2(-0.8, 0.22), Vector2(0.8, 0.22), Vector2(-0.8, -0.7), Vector2(0.8, -0.7)]:
		_boru(BEYAZ, 0.065, 0.05, 1.05, k.x, k.y, 0.18, 8)
		_boru(BEYAZ, 0.085, 0.085, 0.04, k.x, k.y, 0.82, 8)
		_t.kubbe(BEYAZ, 0.075, Vector3(k.x, 1.23, k.y), Vector3(1.0, 1.3, 1.0))
	_blok(SU, 0.26, 0.03, 0.4, 0.0, 0.66)
	for x: float in [-0.3, 0.3]:
		for z: float in [0.55, 0.76]:
			_koni(Color("#4E7F42"), 0.07, 0.26, x, z, 0.0, 7)


## Turkuaz taçkapılı, çift minareli mavi kubbeli cami.
func _iran_camii() -> void:
	var mavi: Color = _renk(0, Color("#2F8FA8"))
	var kum: Color = _renk(1, Color("#D3B27F"))
	_blok(kum.darkened(0.1), 2.0, 0.08, 1.5, 0.0, 0.0)
	_blok(kum, 1.6, 0.42, 0.9, 0.0, -0.2, 0.08)
	for i: int in 4:
		for yan: float in [-1.0, 1.0]:
			_kemerli(mavi.darkened(0.2), 0.1, 0.26, yan * (0.34 + i * 0.135), 0.26, 0.12)
	_blok(mavi, 1.62, 0.07, 0.92, 0.0, -0.2, 0.5)
	_blok(mavi, 0.52, 0.86, 0.22, 0.0, 0.26, 0.08)
	_kemerli(Color("#1E5E78"), 0.34, 0.66, 0.0, 0.375, 0.08)
	_kemerli(kum, 0.16, 0.3, 0.0, 0.385, 0.08)
	_t.kutu(YALDIZ, Vector3(0.5, 0.05, 0.02), Vector3(0.0, 0.86, 0.38))
	for x: float in [-0.31, 0.31]:
		_boru(mavi, 0.055, 0.045, 0.95, x, 0.26, 0.5, 8)
		_boru(kum, 0.08, 0.08, 0.08, x, 0.26, 1.32, 8)
		_koni(mavi, 0.05, 0.12, x, 0.26, 1.45, 8)
	_boru(kum, 0.33, 0.33, 0.24, 0.0, -0.3, 0.5, 14)
	_boru(mavi.darkened(0.2), 0.335, 0.335, 0.07, 0.0, -0.3, 0.62, 14)
	_t.kure(mavi, 0.36, Vector3(0.0, 0.94, -0.3), Vector3(1.0, 0.95, 1.0))
	_koni(mavi, 0.24, 0.34, 0.0, -0.3, 1.18, 12)
	_koni(YALDIZ, 0.03, 0.18, 0.0, -0.3, 1.5, 6)
	_blok(SU, 0.6, 0.03, 0.24, 0.0, 0.66, 0.08)


## Dıştan dolanan rampasıyla sarmal minare.
func _sarmal() -> void:
	var renk: Color = _renk(0, Color("#D0AC74"))
	_blok(renk, 1.02, 0.18, 1.02, 0.1, -0.1)
	_blok(renk.lightened(0.04), 0.9, 0.12, 0.9, 0.1, -0.1, 0.18)
	var y: float = 0.3
	for kat: int in 5:
		var r: float = 0.42 - kat * 0.075
		_boru(renk.lightened(kat * 0.02), r, r - 0.02, 0.3, 0.1, -0.1, y, 14)
		for i: int in 14:
			var a: float = TAU * i / 14.0
			_t.kutu(renk.lightened(0.16), Vector3(0.09, 0.05, r * 0.5),
					Vector3(0.1 + cos(a) * (r + 0.02), y + 0.02 + 0.3 * i / 14.0, -0.1 + sin(a) * (r + 0.02)),
					Vector3(0.0, -a, 0.0))
		y += 0.3
	_boru(renk.lightened(0.1), 0.1, 0.09, 0.18, 0.1, -0.1, y, 10)
	_blok(renk.darkened(0.08), 0.12, 0.34, 1.5, -0.98, 0.0)
	_blok(renk.darkened(0.08), 1.9, 0.34, 0.1, 0.0, -0.78)
	for i: int in 5:
		_boru(renk.darkened(0.04), 0.09, 0.08, 0.38, -0.92, -0.7 + i * 0.36, 0.0, 8)
	DogaModelleri.palmiye(_t, Vector3(0.86, 0.0, 0.56), 1.0)
	DogaModelleri.palmiye(_t, Vector3(-0.56, 0.0, 0.62), 0.85)


## Gül rengi kayaya oyulmuş iki katlı tapınak yüzü.
func _petra() -> void:
	var kaya: Color = _renk(0, Color("#B8674A"))
	var yuz: Color = _renk(1, Color("#D98E6B"))
	_t.silindir(kaya, 0.7, 0.5, 1.75, Vector3(-0.66, 0.87, -0.42), Vector3(0.0, 0.3, 0.0), 6)
	_t.silindir(kaya.darkened(0.1), 0.66, 0.46, 1.55, Vector3(0.7, 0.77, -0.44), Vector3(0.0, 0.7, 0.0), 6)
	_blok(kaya.lightened(0.04), 1.5, 1.7, 0.6, 0.0, -0.4)
	_blok(yuz, 0.98, 1.44, 0.12, 0.0, -0.08)
	_blok(yuz.lightened(0.08), 1.1, 0.07, 0.24, 0.0, -0.02)
	_sutunlar(yuz.lightened(0.12), 6, -0.43, 0.43, 0.05, 0.62, 0.045, 0.07)
	_blok(yuz.lightened(0.06), 1.06, 0.09, 0.2, 0.0, 0.02, 0.69)
	_t.cati(yuz.lightened(0.06), Vector3(0.62, 0.12, 0.18), Vector3(0.0, 0.78, 0.02), Vector3.ZERO)
	_blok(KOYU, 0.17, 0.42, 0.03, 0.0, -0.01, 0.07)
	# Üst katta ortada yuvarlak köşk, yanlarda yarım alınlıklar.
	_boru(yuz.lightened(0.1), 0.15, 0.15, 0.34, 0.0, 0.0, 0.9, 10)
	_koni(yuz.lightened(0.14), 0.19, 0.16, 0.0, 0.0, 1.24, 10)
	_t.kure(yuz.lightened(0.18), 0.05, Vector3(0.0, 1.44, 0.0))
	for x: float in [-0.36, 0.36]:
		_sutunlar(yuz.lightened(0.12), 2, x - 0.09, x + 0.09, 0.0, 0.34, 0.035, 0.9)
		_blok(yuz.lightened(0.06), 0.3, 0.07, 0.14, x, 0.0, 1.24)
		_t.kutu(yuz.lightened(0.06), Vector3(0.24, 0.05, 0.14), Vector3(x, 1.36, 0.0),
				Vector3(0.0, 0.0, signf(x) * -0.5))
	DogaModelleri.kaya(_t, Vector3(-0.86, 0.0, 0.42), 0.36, kaya)
	DogaModelleri.kaya(_t, Vector3(0.92, 0.0, 0.5), 0.3, kaya)


## Taş kaide üstünde kat kat beyaz hisar.
func _beyaz_kale() -> void:
	var cati: Color = _renk(1, Color("#5E6B78"))
	_gol(0.0, 0.4, 1.05, 0.42)
	_kesik(Color("#A9A193"), 1.34, 1.02, 0.42, 0.0, -0.18)
	var katlar: Array[Array] = [[0.92, 0.32, 0.42], [0.74, 0.28, 0.86], [0.54, 0.26, 1.24]]
	for k: Array in katlar:
		_blok(BEYAZ, float(k[0]), float(k[1]), float(k[0]) * 0.86, 0.0, -0.18, float(k[2]))
		_pencereler(4, -float(k[0]) * 0.42, float(k[0]) * 0.42, -0.18 + float(k[0]) * 0.43 + 0.005, float(k[2]) + 0.1,
				0.06, 0.12, KOYU)
		_sacakli(cati, float(k[0]) * 1.3, float(k[0]) * 1.14, 0.16, 0.0, -0.18, float(k[2]) + float(k[1]))
	_t.cati(BEYAZ, Vector3(0.24, 0.17, 0.3), Vector3(0.0, 0.8, 0.24), Vector3(0.0, PI * 0.5, 0.0))
	for x: float in [-0.13, 0.13]:
		_t.cubuk(YALDIZ, Vector3(x, 1.68, -0.18), Vector3(x * 1.3, 1.8, -0.18), 0.04)
	for a: Vector3 in [Vector3(-0.92, 0.0, -0.3), Vector3(0.95, 0.0, -0.4), Vector3(0.84, 0.0, 0.1)]:
		_boru(AHSAP, 0.03, 0.025, 0.24, a.x, a.z, 0.0, 6)
		_t.kure(Color("#F2B8C6"), 0.19, a + Vector3(0.0, 0.36, 0.0))
		_t.kure(Color("#F7CDD7"), 0.13, a + Vector3(0.1, 0.48, 0.05))


## Lotus biçimli beş kule ve hendek.
func _angkor() -> void:
	var tas: Color = _renk(0, Color("#9A8F7C"))
	_t.kutu(SU, Vector3(2.28, 0.02, 1.76), Vector3.ZERO)
	_blok(CIM, 1.86, 0.06, 1.4, 0.0, -0.06)
	_blok(tas, 0.24, 0.1, 0.5, 0.0, 0.66)
	_blok(tas, 1.6, 0.2, 1.1, 0.0, -0.1, 0.05)
	_blok(tas.lightened(0.05), 1.1, 0.24, 0.8, 0.0, -0.12, 0.25)
	_blok(tas.lightened(0.08), 0.74, 0.22, 0.56, 0.0, -0.12, 0.49)
	_pencereler(9, -0.76, 0.76, 0.455, 0.1, 0.05, 0.1, KOYU)
	_pencereler(6, -0.5, 0.5, 0.285, 0.31, 0.05, 0.11, KOYU)
	_kemerli(KOYU, 0.13, 0.17, 0.0, 0.46, 0.05)
	for k: Array in [[0.0, -0.12, 0.17, 0.9, 0.71], [-0.38, 0.1, 0.12, 0.6, 0.49], [0.38, 0.1, 0.12, 0.6, 0.49],
			[-0.38, -0.34, 0.12, 0.6, 0.49], [0.38, -0.34, 0.12, 0.6, 0.49]]:
		var boy: float = float(k[3])
		for i: int in 5:
			var r: float = float(k[2]) * [1.0, 1.02, 0.86, 0.6, 0.32][i]
			_boru(tas.lightened(0.04 * (i % 2)), r, r * 0.86, boy / 5.0 * 1.02, float(k[0]), float(k[1]),
					float(k[4]) + boy / 5.0 * i, 8)
		_koni(tas, 0.04, 0.12, float(k[0]), float(k[1]), float(k[4]) + boy, 6)
	DogaModelleri.palmiye(_t, Vector3(-0.84, 0.03, 0.5), 0.95)
	DogaModelleri.palmiye(_t, Vector3(0.84, 0.03, 0.42), 1.05)


func _stupa() -> void:
	match _tip:
		"goz":
			# Beyaz kubbe, gözlü kule ve dua bayrakları.
			for i: int in 3:
				_blok(BEYAZ, 1.72 - i * 0.24, 0.1, 1.5 - i * 0.2, 0.0, 0.0, i * 0.1)
			_t.kubbe(BEYAZ, 0.62, Vector3(0.0, 0.3, 0.0), Vector3(1.0, 0.78, 1.0))
			_t.halka(YALDIZ, 0.56, 0.03, Vector3(0.0, 0.48, 0.0))
			_blok(YALDIZ, 0.27, 0.24, 0.27, 0.0, 0.0, 0.76)
			for y: float in [0.0]:
				for x: float in [-0.065, 0.065]:
					_t.kutu(BEYAZ, Vector3(0.08, 0.055, 0.02), Vector3(x, 0.9, 0.14))
					_t.kutu(Color("#2C5F9E"), Vector3(0.035, 0.05, 0.02), Vector3(x, 0.895, 0.146))
				_t.kutu(Color("#C0392B"), Vector3(0.02, 0.07, 0.02), Vector3(0.0, 0.85, 0.146))
			for i: int in 6:
				_blok(YALDIZ.darkened(0.06 * (i % 2)), 0.24 - i * 0.032, 0.07, 0.24 - i * 0.032, 0.0, 0.0,
						1.0 + i * 0.07)
			_koni(YALDIZ, 0.1, 0.18, 0.0, 0.0, 1.46, 8)
			var bayraklar: Array[Color] = [Color("#2F6DB0"), Color("#F2EEE4"), Color("#C0392B"), Color("#3E9A58"),
					Color("#F0C24B")]
			for yan: float in [-1.0, 1.0]:
				var uc: Vector3 = Vector3(yan * 1.02, 0.12, 0.62)
				_t.cubuk(AHSAP, Vector3(0.0, 1.5, 0.0), uc, 0.012)
				for i: int in 7:
					_t.kutu(bayraklar[i % 5], Vector3(0.09, 0.075, 0.012),
							Vector3(0.0, 1.5, 0.0).lerp(uc, 0.16 + i * 0.12) + Vector3(0.0, -0.04, 0.0),
							Vector3(0.0, yan * -0.5, 0.0))
		"kare":
			# Kare tabanlı, uzun boyunlu yaldızlı stupa ve çevresinde küçükleri.
			_blok(BEYAZ, 2.0, 0.16, 1.5, 0.0, 0.0)
			_disler(YALDIZ, Vector2(-0.96, 0.7), Vector2(0.96, 0.7), 0.16, 11, 0.07)
			_blok(YALDIZ, 1.24, 0.18, 1.0, 0.0, -0.04, 0.16)
			for i: int in 7:
				_koni(YALDIZ, 0.07, 0.3, -0.54 + i * 0.18, 0.4, 0.34, 6)
				_koni(YALDIZ, 0.07, 0.3, -0.54 + i * 0.18, -0.48, 0.34, 6)
			_kesik(YALDIZ, 0.84, 0.5, 0.36, 0.0, -0.04, 0.34)
			_kesik(YALDIZ.lightened(0.08), 0.42, 0.34, 0.26, 0.0, -0.04, 0.7)
			_kesik(YALDIZ, 0.44, 0.14, 0.44, 0.0, -0.04, 0.96)
			_kesik(YALDIZ.lightened(0.1), 0.16, 0.02, 0.44, 0.0, -0.04, 1.4)
			_ev(BEYAZ, _renk(1, Color("#A8402F")), 0.36, 0.2, 0.2, 0.16, 0.0, 0.68, 0.0)
		_:
			# "altin": çan biçimli büyük pagoda, eteğinde kırmızı çatılı köşkler.
			_blok(BEYAZ, 2.1, 0.1, 1.6, 0.0, 0.0)
			_boru(YALDIZ, 0.74, 0.6, 0.2, 0.0, 0.0, 0.1, 8)
			_boru(YALDIZ.lightened(0.05), 0.56, 0.44, 0.2, 0.0, 0.0, 0.3, 8)
			_boru(YALDIZ, 0.42, 0.3, 0.26, 0.0, 0.0, 0.5, 14)
			_boru(YALDIZ.lightened(0.06), 0.3, 0.13, 0.36, 0.0, 0.0, 0.76, 14)
			for i: int in 4:
				_boru(YALDIZ, 0.14 - i * 0.02, 0.12 - i * 0.02, 0.06, 0.0, 0.0, 1.12 + i * 0.06, 10)
			_koni(YALDIZ.lightened(0.1), 0.07, 0.5, 0.0, 0.0, 1.36, 8)
			_t.kure(BEYAZ, 0.035, Vector3(0.0, 1.88, 0.0))
			for i: int in 12:
				var a: float = TAU * i / 12.0
				_koni(YALDIZ, 0.07, 0.26, cos(a) * 0.84, sin(a) * 0.68, 0.1, 6)
			for x: float in [-0.82, 0.82]:
				_blok(BEYAZ, 0.3, 0.2, 0.24, x, 0.6, 0.1)
				_sacakli(_renk(1, Color("#A8402F")), 0.46, 0.4, 0.16, x, 0.6, 0.3)
				_koni(YALDIZ, 0.05, 0.22, x, 0.6, 0.46, 6)


func _tapinak() -> void:
	var mermer: Color = _renk(0, Color("#E6DCC6"))
	if _tip == "akropol":
		# Kayalığın üstünde sütunlu tapınak.
		_t.it(Vector3(0.0, 0.0, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.78))
		_boru(Color("#A08D70"), 1.08, 0.94, 0.42, 0.0, 0.0, 0.0, 11)
		_t.cek()
		for i: int in 3:
			_blok(mermer.darkened(0.05), 1.4 - i * 0.06, 0.05, 0.86 - i * 0.06, 0.0, -0.04, 0.42 + i * 0.05)
		_blok(mermer.darkened(0.18), 0.92, 0.5, 0.42, 0.0, -0.04, 0.57)
		_sutunlar(mermer, 8, -0.58, 0.58, 0.28, 0.52, 0.045, 0.57)
		_sutunlar(mermer, 8, -0.58, 0.58, -0.36, 0.52, 0.045, 0.57)
		for z: float in [-0.15, 0.07]:
			for x: float in [-0.58, 0.58]:
				_boru(mermer, 0.045, 0.04, 0.52, x, z, 0.57, 8)
		_blok(mermer, 1.32, 0.12, 0.78, 0.0, -0.04, 1.09)
		_t.kutu(Color("#4F76A3"), Vector3(1.2, 0.05, 0.02), Vector3(0.0, 1.15, 0.355))
		_t.cati(mermer.darkened(0.06), Vector3(1.38, 0.24, 0.84), Vector3(0.0, 1.21, -0.04))
		for x: float in [-0.95, 0.98]:
			_koni(Color("#4E7F42"), 0.09, 0.36, x, 0.62, 0.0, 7)
		return
	# "harabe": yüksek kaide üstünde ayakta kalan dev sütunlar.
	_blok(mermer.darkened(0.12), 1.9, 0.2, 1.2, 0.0, -0.1)
	_blok(mermer.darkened(0.06), 1.7, 0.12, 1.0, 0.0, -0.12, 0.2)
	for i: int in 4:
		_blok(mermer.darkened(0.08), 0.6, 0.05, 0.1, 0.45, 0.42 + i * 0.09, 0.27 - i * 0.07)
	_sutunlar(mermer, 6, -0.7, 0.42, -0.4, 1.08, 0.085, 0.32)
	_blok(mermer, 1.34, 0.17, 0.24, -0.14, -0.4, 1.4)
	_t.kutu(YALDIZ.darkened(0.2), Vector3(1.24, 0.05, 0.02), Vector3(-0.14, 1.48, -0.275))
	_boru(mermer, 0.085, 0.075, 0.62, 0.7, -0.1, 0.32, 8)
	_boru(mermer, 0.085, 0.08, 0.36, -0.68, 0.24, 0.32, 8)
	_t.silindir(mermer, 0.08, 0.08, 0.5, Vector3(-0.1, 0.4, 0.2), Vector3(0.0, 0.5, PI * 0.5), 8)
	_blok(mermer.darkened(0.05), 0.22, 0.16, 0.2, 0.75, 0.62, 0.0, 0.5)
	DogaModelleri.sedir(_t, Vector3(-0.92, 0.0, 0.55), 0.85)


## Kızıl kumtaşı cami: üç beyaz kubbe, köşelerde minareler.
func _cami() -> void:
	var kizil: Color = _renk(0, Color("#B25A43"))
	_blok(kizil.lightened(0.18), 2.1, 0.1, 1.6, 0.0, 0.0)
	_blok(kizil, 1.36, 0.5, 0.56, 0.0, -0.36, 0.1)
	_blok(kizil, 0.44, 0.7, 0.62, 0.0, -0.34, 0.1)
	_kemerli(BEYAZ, 0.28, 0.52, 0.0, -0.02, 0.1)
	_kemerli(KOYU, 0.16, 0.34, 0.0, -0.01, 0.1)
	for x: float in [-0.5, -0.33, 0.33, 0.5]:
		_kemerli(BEYAZ, 0.12, 0.3, x, -0.075, 0.1)
	_kubbe(BEYAZ, 0.27, 0.0, -0.38, 0.8, 1.05, 0.1)
	for x: float in [-0.48, 0.48]:
		_kubbe(BEYAZ, 0.2, x, -0.38, 0.6, 1.05, 0.08)
	for k: Vector2 in [Vector2(-0.9, -0.66), Vector2(0.9, -0.66), Vector2(-0.9, 0.62), Vector2(0.9, 0.62)]:
		_boru(kizil, 0.1, 0.08, 1.2, k.x, k.y, 0.1, 8)
		_boru(kizil.lightened(0.1), 0.12, 0.12, 0.05, k.x, k.y, 0.74, 8)
		_boru(BEYAZ, 0.07, 0.07, 0.1, k.x, k.y, 1.3, 8)
		_t.kubbe(BEYAZ, 0.09, Vector3(k.x, 1.4, k.y), Vector3(1.0, 1.2, 1.0))
	for z: float in [-0.02]:
		_blok(kizil, 0.06, 0.26, 1.2, -0.92, z, 0.1)
		_blok(kizil, 0.06, 0.26, 1.2, 0.92, z, 0.1)
	_blok(SU, 0.34, 0.03, 0.34, 0.0, 0.36, 0.1)


## Nehir kıyısında, çini kaplı sivri kule ve dört küçüğü.
func _prang() -> void:
	var tas: Color = _renk(0, Color("#DAD2C0"))
	var cini: Array[Color] = [Color("#C98A7A"), Color("#8FB0A0"), Color("#D9B45A")]
	_deniz(0.62)
	_blok(tas.darkened(0.12), 1.8, 0.14, 1.36, 0.0, -0.1)
	for k: Array in [[0.0, -0.12, 0.48, 1.5], [-0.62, 0.28, 0.2, 0.66], [0.62, 0.28, 0.2, 0.66],
			[-0.62, -0.52, 0.2, 0.66], [0.62, -0.52, 0.2, 0.66]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var r: float = float(k[2])
		var boy: float = float(k[3])
		for i: int in 4:
			var ra: float = r * [1.0, 0.8, 0.6, 0.46][i]
			_boru(tas if i % 2 == 0 else cini[i % 3].lightened(0.2), ra, ra * 0.9, boy * 0.13, x, z,
					0.14 + boy * 0.13 * i, 8)
			_boru(cini[(i + 1) % 3], ra * 1.04, ra * 1.04, 0.03, x, z, 0.14 + boy * 0.13 * i, 8)
		_boru(tas.lightened(0.04), r * 0.38, r * 0.3, boy * 0.26, x, z, 0.14 + boy * 0.52, 10)
		_t.kubbe(tas, r * 0.3, Vector3(x, 0.14 + boy * 0.78, z), Vector3(1.0, 1.5, 1.0))
		_koni(YALDIZ, r * 0.07, boy * 0.16, x, z, 0.12 + boy * 0.78 + r * 0.45, 6)
	_blok(tas.lightened(0.05), 0.16, 0.34, 0.3, 0.0, 0.32, 0.14)
	_tekne(Color("#8C4B2E"), 0.55, 0.76, 0.6, 0.1)


## Tek turkuaz kubbeli, tuğla kübik türbe.
func _turbe() -> void:
	var tugla: Color = _renk(0, Color("#C99F67"))
	var kubbe: Color = _renk(1, Color("#3C9FA6"))
	_blok(tugla.darkened(0.12), 1.5, 0.1, 1.3, 0.0, -0.05)
	_blok(tugla, 1.02, 0.78, 0.98, 0.0, -0.08, 0.1)
	_blok(tugla.lightened(0.06), 1.08, 0.2, 1.04, 0.0, -0.08, 0.78)
	for i: int in 6:
		_kemerli(KOYU, 0.1, 0.15, -0.44 + i * 0.176, 0.445, 0.8)
		_kemerli_yan(KOYU, 0.1, 0.15, 0.545, -0.5 + i * 0.17, 0.8)
	_kemerli(tugla.darkened(0.3), 0.32, 0.52, 0.0, 0.415, 0.1)
	_kemerli(KOYU, 0.18, 0.34, 0.0, 0.425, 0.1)
	_boru(tugla, 0.44, 0.42, 0.14, 0.0, -0.08, 0.98, 14)
	_t.kubbe(kubbe, 0.43, Vector3(0.0, 1.12, -0.08), Vector3(1.0, 1.15, 1.0))
	_koni(YALDIZ, 0.04, 0.2, 0.0, -0.08, 1.6, 6)
	for d: Array in [[-0.95, 0.5, 0.34], [-0.95, 0.1, 0.22], [0.98, -0.45, 0.4], [0.98, 0.0, 0.2]]:
		_blok(tugla.darkened(0.08), 0.14, float(d[2]), 0.34, float(d[0]), float(d[1]))
	_t.cubuk(tugla.darkened(0.08), Vector3(0.62, 0.06, 0.66), Vector3(1.0, 0.06, 0.56), 0.12)


## Meydana bakan üç medrese: çinili taçkapılar, turkuaz kubbeler, kalın minareler.
func _medrese() -> void:
	var kum: Color = _renk(0, Color("#D2AE76"))
	var cini: Color = _renk(1, Color("#2F86A8"))
	_blok(Color("#D9C9A6"), 2.2, 0.05, 1.7, 0.0, 0.0)
	_blok(kum, 0.92, 0.46, 0.5, 0.0, -0.52, 0.05)
	_blok(cini, 0.52, 0.9, 0.18, 0.0, -0.24, 0.05)
	_kemerli(kum.darkened(0.25), 0.34, 0.68, 0.0, -0.145, 0.05)
	_kemerli(KOYU, 0.15, 0.3, 0.0, -0.135, 0.05)
	_boru(kum, 0.19, 0.19, 0.14, -0.3, -0.56, 0.5, 12)
	_t.kubbe(cini.lightened(0.15), 0.22, Vector3(-0.3, 0.64, -0.56), Vector3(1.0, 1.25, 1.0))
	_boru(kum, 0.19, 0.19, 0.14, 0.3, -0.56, 0.5, 12)
	_t.kubbe(cini.lightened(0.15), 0.22, Vector3(0.3, 0.64, -0.56), Vector3(1.0, 1.25, 1.0))
	for yan: float in [-1.0, 1.0]:
		_blok(kum, 0.4, 0.44, 1.0, yan * 0.82, 0.02, 0.05)
		_blok(cini, 0.16, 0.8, 0.46, yan * 0.64, 0.05, 0.05)
		_kemerli_yan(kum.darkened(0.25), 0.3, 0.6, yan * 0.55, 0.05, 0.05)
		for z: float in [-0.44, 0.52]:
			_boru(kum, 0.09, 0.075, 1.12, yan * 0.72, z, 0.05, 8)
			_boru(cini, 0.093, 0.09, 0.12, yan * 0.72, z, 0.4, 8)
			_boru(cini, 0.1, 0.1, 0.08, yan * 0.72, z, 1.12, 8)
	_t.kubbe(cini.lightened(0.15), 0.2, Vector3(0.9, 0.49, -0.1), Vector3(1.0, 1.2, 1.0))


## Taş kaide üstünde sarı çatılı saray kapısı, önünde nilüferli havuz.
func _imparator_kapisi() -> void:
	var cati: Color = _renk(1, Color("#D9A93A"))
	_deniz(0.52, Color("#5D9C8C"))
	for k: Vector2 in [Vector2(-0.7, 0.7), Vector2(0.4, 0.62), Vector2(0.8, 0.76)]:
		_t.silindir(Color("#5FA05A"), 0.09, 0.09, 0.02, Vector3(k.x, 0.03, k.y))
		_t.kure(Color("#F2A6BC"), 0.035, Vector3(k.x + 0.03, 0.06, k.y))
	_blok(_renk(0, Color("#9C9482")), 1.5, 0.46, 0.62, 0.0, -0.1)
	for yan: float in [-1.0, 1.0]:
		_blok(_renk(0, Color("#9C9482")), 0.32, 0.46, 0.86, yan * 0.74, 0.02)
		_sacakli(cati, 0.5, 0.62, 0.14, yan * 0.74, 0.1, 0.72)
		_sutunlar(Color("#9E3428"), 2, yan * 0.74 - 0.12, yan * 0.74 + 0.12, 0.3, 0.26, 0.025, 0.46)
		_sutunlar(Color("#9E3428"), 2, yan * 0.74 - 0.12, yan * 0.74 + 0.12, -0.1, 0.26, 0.025, 0.46)
	for x: float in [-0.28, 0.0, 0.28]:
		_blok(KOYU, 0.14, 0.3, 0.03, x, 0.215)
	_sutunlar(Color("#9E3428"), 6, -0.5, 0.5, 0.12, 0.3, 0.028, 0.46)
	_blok(Color("#7C2E24"), 0.9, 0.26, 0.3, 0.0, -0.14, 0.46)
	_sacakli(cati, 1.24, 0.72, 0.16, 0.0, -0.12, 0.74)
	_blok(Color("#7C2E24"), 0.6, 0.18, 0.26, 0.0, -0.14, 0.92)
	_sacakli(cati, 0.86, 0.52, 0.18, 0.0, -0.14, 1.08)
	_kesik(_renk(0, Color("#9C9482")), 0.3, 0.24, 0.36, -0.86, -0.66)
	_t.cubuk(BEYAZ, Vector3(-0.86, 0.36, -0.66), Vector3(-0.86, 1.55, -0.66), 0.04)
	_t.kutu(Color("#D9342B"), Vector3(0.4, 0.25, 0.02), Vector3(-0.65, 1.42, -0.66))
	_t.kutu(YALDIZ, Vector3(0.09, 0.09, 0.03), Vector3(-0.65, 1.42, -0.66), Vector3(0.0, 0.0, PI * 0.25))


# --- Afrika -------------------------------------------------------------------------

## Kerpiç cami, kütüphane ya da minare: duvarlardan ahşap kirişler çıkar.
func _kerpic() -> void:
	var kerpic: Color = _renk(0, KERPIC)
	match _tip:
		"minare":
			_blok(kerpic, 1.7, 0.3, 1.1, 0.1, -0.12)
			_disler(kerpic, Vector2(-0.72, 0.42), Vector2(0.92, 0.42), 0.3, 8, 0.1)
			for i: int in 4:
				_kemerli(KOYU, 0.1, 0.18, 0.0 + i * 0.25, 0.435)
			_kesik(kerpic.lightened(0.05), 0.62, 0.3, 1.42, -0.34, -0.1, 0.3)
			for i: int in 6:
				var y: float = 0.5 + i * 0.2
				var en: float = lerpf(0.31, 0.16, i / 6.0)
				for k: float in [-0.5, 0.5]:
					_t.kutu(AHSAP, Vector3(en * 2.0 + 0.2, 0.03, 0.03), Vector3(-0.34, y, -0.1 + k * en * 0.9))
					_t.kutu(AHSAP, Vector3(0.03, 0.03, en * 2.0 + 0.2), Vector3(-0.34 + k * en * 0.9, y, -0.1))
			_koni(kerpic, 0.07, 0.14, -0.34, -0.1, 1.72, 6)
			DogaModelleri.palmiye(_t, Vector3(0.95, 0.0, 0.62), 0.85)
		"kutuphane":
			_blok(kerpic, 1.6, 0.42, 0.9, 0.15, -0.2)
			_disler(kerpic, Vector2(-0.62, 0.23), Vector2(0.92, 0.23), 0.42, 7, 0.1)
			_kesik(kerpic.lightened(0.05), 0.72, 0.34, 0.92, -0.4, -0.1, 0.2)
			_koni(kerpic, 0.1, 0.2, -0.4, -0.1, 1.12, 8)
			for i: int in 4:
				_t.kutu(AHSAP, Vector3(0.86 - i * 0.1, 0.03, 0.03), Vector3(-0.4, 0.5 + i * 0.16, 0.12 - i * 0.03))
			for i: int in 3:
				_blok(AHSAP, 0.14, 0.26, 0.03, 0.14 + i * 0.28, 0.255)
				_t.kutu(YALDIZ, Vector3(0.04, 0.04, 0.03), Vector3(0.14 + i * 0.28, 0.14, 0.27))
			# Avluda açık duran el yazması.
			_blok(AHSAP, 0.36, 0.12, 0.26, 0.45, 0.6)
			for yan: float in [-1.0, 1.0]:
				_t.kutu(Color("#F3E6C4"), Vector3(0.22, 0.03, 0.26), Vector3(0.45 + yan * 0.105, 0.175, 0.6),
						Vector3(0.0, 0.0, yan * 0.25))
				_t.kutu(Color("#8A5A34"), Vector3(0.24, 0.02, 0.28), Vector3(0.45 + yan * 0.105, 0.15, 0.6),
						Vector3(0.0, 0.0, yan * 0.25))
			_t.silindir(Color("#EFDDB2"), 0.045, 0.045, 0.3, Vector3(0.0, 0.05, 0.64), Vector3(0.0, 0.6, PI * 0.5), 8)
			_t.silindir(Color("#EFDDB2"), 0.045, 0.045, 0.3, Vector3(0.1, 0.05, 0.74), Vector3(0.0, 0.4, PI * 0.5), 8)
			DogaModelleri.palmiye(_t, Vector3(-0.95, 0.0, 0.6), 0.95)
		_:
			# "ulu": ön yüzünde sivri payandalar ve üç kule.
			_blok(kerpic, 1.76, 0.46, 1.0, 0.0, -0.22)
			for i: int in 5:
				for z: float in [-0.62, -0.3, 0.0]:
					_koni(kerpic.darkened(0.06), 0.07, 0.16, -0.72 + i * 0.36, z, 0.46, 6)
			for i: int in 9:
				var x: float = -0.82 + i * 0.205
				_koni(kerpic.lightened(0.05), 0.085, 0.86, x, 0.29, 0.0, 6)
			for x: float in [-0.55, 0.0, 0.55]:
				var boy: float = 1.3 if x == 0.0 else 1.08
				_kesik(kerpic.lightened(0.04), 0.34, 0.18, boy, x, 0.22)
				_koni(BEYAZ, 0.055, 0.12, x, 0.22, boy, 6)
				for i: int in 4:
					_t.kutu(AHSAP, Vector3(0.46 - i * 0.04, 0.03, 0.03), Vector3(x, 0.38 + i * 0.2, 0.3 - i * 0.015))
					_t.kutu(AHSAP, Vector3(0.03, 0.03, 0.44 - i * 0.04), Vector3(x + 0.1, 0.44 + i * 0.2, 0.24))
			_kemerli(KOYU, 0.13, 0.26, 0.275, 0.33)
			_kemerli(KOYU, 0.13, 0.26, -0.275, 0.33)
			DogaModelleri.agac(_t, Vector3(0.95, 0.0, 0.62), 0.85, Color("#6B9440"))


func _piramit() -> void:
	var tas: Color = _renk(0, Color("#D8B878"))
	if _tip == "meroe":
		# Dik ve ince piramitler, önlerinde kapı şapelleri.
		for k: Array in [[-0.55, -0.35, 0.62, 1.05], [0.2, -0.45, 0.74, 1.3], [0.85, -0.2, 0.5, 0.85],
				[-0.2, 0.3, 0.5, 0.82], [0.55, 0.42, 0.42, 0.66], [-0.85, 0.45, 0.38, 0.5]]:
			var en: float = float(k[2])
			var boy: float = float(k[3])
			_kesik(tas, en, 0.03 if en > 0.4 else en * 0.55, boy if en > 0.4 else boy * 0.6, float(k[0]), float(k[1]))
			for i: int in 5:
				var t: float = (i + 1) / 7.0
				if en > 0.4:
					_blok(tas.darkened(0.08), en * (1.0 - t) + 0.012, 0.012, en * (1.0 - t) + 0.012, float(k[0]),
							float(k[1]), boy * t)
			_blok(tas.darkened(0.1), en * 0.34, 0.22, en * 0.3, float(k[0]), float(k[1]) + en * 0.5)
			_blok(KOYU, en * 0.13, 0.15, 0.02, float(k[0]), float(k[1]) + en * 0.655)
		return
	# "buyuk": üç büyük piramit ve önlerinde yatan aslan heykeli.
	for k: Array in [[-0.42, -0.32, 1.12, 0.94], [0.52, -0.42, 0.86, 0.74], [0.96, 0.12, 0.42, 0.36]]:
		_kesik(tas, float(k[2]), 0.02, float(k[3]), float(k[0]), float(k[1]))
		for i: int in 6:
			var t: float = (i + 1) / 8.0
			_blok(tas.darkened(0.07), float(k[2]) * (1.0 - t) + 0.012, 0.012, float(k[2]) * (1.0 - t) + 0.012,
					float(k[0]), float(k[1]), float(k[3]) * t)
	_kesik(BEYAZ, 0.3, 0.02, 0.25, -0.42, -0.32, 0.7)
	var kum: Color = tas.darkened(0.12)
	_blok(kum, 0.62, 0.2, 0.24, 0.12, 0.52)
	_blok(kum, 0.5, 0.09, 0.09, 0.56, 0.44)
	_blok(kum, 0.5, 0.09, 0.09, 0.56, 0.6)
	_t.kure(kum.lightened(0.05), 0.13, Vector3(0.4, 0.36, 0.52))
	_blok(YALDIZ.darkened(0.15), 0.1, 0.26, 0.3, 0.33, 0.52, 0.2)
	DogaModelleri.palmiye(_t, Vector3(-0.92, 0.0, 0.6), 0.9)


## Yerin içine, haç planlı oyulmuş kaya kilise.
func _lalibela() -> void:
	var kaya: Color = _renk(0, Color("#B0654A"))
	_blok(kaya.lightened(0.08), 2.26, 0.5, 0.34, 0.0, -0.7)
	_blok(kaya.lightened(0.08), 0.36, 0.5, 1.74, -0.94, 0.0)
	_blok(kaya.lightened(0.04), 0.36, 0.5, 1.1, 0.94, -0.3)
	_blok(kaya.darkened(0.25), 1.52, 0.03, 1.4, 0.0, 0.16)
	for i: int in 4:
		_blok(kaya.lightened(0.02), 0.3, 0.12 * (4 - i), 0.12, 0.62, 0.82 - i * 0.12)
	var renk: Color = kaya.lightened(0.12)
	_blok(renk, 1.0, 0.72, 0.36, -0.1, 0.02)
	_blok(renk, 0.36, 0.72, 1.0, -0.1, 0.02)
	for i: int in 3:
		var o: float = 1.0 - i * 0.26
		_blok(kaya.lightened(0.26), o * 1.02, 0.025, 0.36 * (1.0 - i * 0.2), -0.1, 0.02, 0.72 + i * 0.012)
		_blok(kaya.lightened(0.26 - i * 0.07), 0.36 * (1.0 - i * 0.2), 0.026, o * 1.02, -0.1, 0.02, 0.72 + i * 0.012)
	for y: float in [0.12, 0.42]:
		_kemerli(KOYU, 0.1, 0.18, -0.1, 0.535, y)
		_kemerli(KOYU, 0.09, 0.16, -0.45, 0.215, y)
		_kemerli(KOYU, 0.09, 0.16, 0.25, 0.215, y)
		_kemerli_yan(KOYU, 0.1, 0.18, 0.415, 0.02, y)
	DogaModelleri.agac(_t, Vector3(-0.94, 0.5, -0.68), 0.55, Color("#6F8F45"))
	DogaModelleri.agac(_t, Vector3(0.9, 0.5, -0.62), 0.45, Color("#6F8F45"))


## Dikili kızıl taş çemberleri.
func _tas_cember() -> void:
	var tas: Color = _renk(0, Color("#A8694A"))
	for c: Array in [[-0.35, -0.1, 0.52, 11], [0.68, 0.32, 0.32, 8]]:
		for i: int in int(c[3]):
			var a: float = TAU * i / int(c[3])
			var boy: float = 0.42 + 0.12 * ((i * 7) % 4) / 3.0
			_boru(tas.lightened(0.05 * (i % 3)), 0.085, 0.075, boy, float(c[0]) + cos(a) * float(c[2]),
					float(c[1]) + sin(a) * float(c[2]) * 0.85, 0.0, 7)
			if i % 3 == 0:
				_t.kure(tas.lightened(0.2), 0.05, Vector3(float(c[0]) + cos(a) * float(c[2]), boy + 0.03,
						float(c[1]) + sin(a) * float(c[2]) * 0.85))
	_boru(tas, 0.1, 0.09, 0.66, -0.35, -0.1, 0.0, 7)
	_boru(tas.lightened(0.06), 0.09, 0.08, 0.5, 0.2, -0.62, 0.0, 7)
	DogaModelleri.baobab(_t, Vector3(0.8, 0.0, -0.5), 1.15)
	DogaModelleri.agac(_t, Vector3(-0.98, 0.0, 0.62), 0.6, Color("#7D9A48"))


## Kemerli oval arena; bir yanı yıkık. "col" çeşidi çöldedir ve daha çok ayaktadır.
func _arena() -> void:
	var tas: Color = _renk(0, Color("#D9C6A0"))
	var colde: bool = _tip == "col"
	_t.it(Vector3(0.0, 0.0, -0.02), Vector3.ZERO, Vector3(1.0, 1.0, 0.78))
	_t.silindir(tas.darkened(0.22), 0.94, 0.94, 0.05, Vector3(0.0, 0.025, 0.0), Vector3.ZERO, 26)
	_t.silindir(Color("#DDBE82"), 0.42, 0.42, 0.06, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, 20)
	for i: int in 3:
		_t.silindir(tas.darkened(0.1 - i * 0.03), 0.5 + i * 0.11, 0.5 + i * 0.11, 0.1 + i * 0.14,
				Vector3(0.0, 0.05 + i * 0.07 - 0.02, 0.0), Vector3.ZERO, 22)
	_t.silindir(Color("#DDBE82"), 0.4, 0.4, 0.02, Vector3(0.0, 0.18, 0.0), Vector3.ZERO, 20)
	const DILIM_SAYISI: int = 26
	for i: int in DILIM_SAYISI:
		var a: float = TAU * i / DILIM_SAYISI
		# Yıkık yan alçaktır.
		var kat: int = 2 if i > 2 and i < 11 else (4 if i > 14 and i < 25 else 3)
		if colde:
			kat = 1 if i > 6 and i < 10 else 3
		var x: float = cos(a) * 0.9
		var z: float = sin(a) * 0.9
		for k: int in kat:
			_t.kutu(tas.lightened(0.03 * (k % 2)), Vector3(0.13, 0.26, 0.08),
					Vector3(cos(a - 0.12) * 0.9, 0.13 + k * 0.26, sin(a - 0.12) * 0.9), Vector3(0.0, -a, 0.0))
			_t.kutu(tas, Vector3(0.14, 0.07, 0.24), Vector3(x, 0.235 + k * 0.26, z), Vector3(0.0, -a, 0.0))
			_t.kutu(KOYU if k < 3 else tas.darkened(0.05), Vector3(0.03, 0.2, 0.16),
					Vector3(cos(a) * 0.85, 0.11 + k * 0.26, sin(a) * 0.85), Vector3(0.0, -a, 0.0))
	_t.cek()
	if colde:
		DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, 0.62), 0.95)
		DogaModelleri.palmiye(_t, Vector3(1.0, 0.0, 0.6), 0.85)
	else:
		for k: Array in [[-0.98, 0.66, 0.72], [1.0, 0.62, 0.8], [1.0, -0.66, 0.7]]:
			_boru(AHSAP, 0.03, 0.025, float(k[2]) * 0.6, float(k[0]), float(k[1]), 0.0, 6)
			_t.kure(Color("#4F7F42"), float(k[2]) * 0.26, Vector3(float(k[0]), float(k[2]) * 0.66, float(k[1])),
					Vector3(1.0, 0.45, 1.0))


## Kuru taş duvarlı büyük çevrili alan ve konik kule.
func _zimbabve() -> void:
	var tas: Color = _renk(0, Color("#9C9488"))
	for i: int in 22:
		var a: float = -0.35 + TAU * 0.86 * i / 22.0
		var x: float = cos(a) * 0.88
		var z: float = sin(a) * 0.62 - 0.05
		_t.kutu(tas.darkened(0.04 * (i % 3)), Vector3(0.18, 0.52, 0.27), Vector3(x, 0.26, z), Vector3(0.0, -a, 0.0))
		_t.kutu(tas.lightened(0.12), Vector3(0.19, 0.05, 0.27), Vector3(x, 0.47, z), Vector3(0.0, -a, 0.0))
	for i: int in 9:
		var a: float = PI * 0.9 + 1.7 * i / 9.0
		_t.kutu(tas, Vector3(0.12, 0.36, 0.19), Vector3(cos(a) * 0.5 + 0.05, 0.18, sin(a) * 0.36 - 0.02),
				Vector3(0.0, -a, 0.0))
	_boru(tas.lightened(0.04), 0.23, 0.13, 0.96, -0.3, -0.18, 0.0, 14)
	for i: int in 5:
		_boru(tas.darkened(0.08), 0.222 - i * 0.018, 0.222 - i * 0.018, 0.014, -0.3, -0.18, 0.14 + i * 0.16, 14)
	# Sabuntaşı kuş.
	_boru(Color("#7F8C7A"), 0.05, 0.04, 0.5, 0.42, 0.1, 0.0, 6)
	_t.kure(Color("#7F8C7A"), 0.08, Vector3(0.42, 0.58, 0.1), Vector3(0.8, 1.4, 0.8))
	_t.kutu(Color("#7F8C7A"), Vector3(0.14, 0.06, 0.05), Vector3(0.46, 0.7, 0.1), Vector3(0.0, 0.0, -0.3))
	DogaModelleri.agac(_t, Vector3(0.95, 0.0, 0.62), 0.8, Color("#6F8F45"))
	DogaModelleri.kaya(_t, Vector3(-1.0, 0.0, 0.66), 0.3, Color("#8A8378"))


# --- Avrupa -------------------------------------------------------------------------

func _opera() -> void:
	if _tip == "amazon":
		# Pembe tiyatro, renkli çinili kubbe.
		var pembe: Color = _renk(0, Color("#E2A08E"))
		_blok(BEYAZ, 1.9, 0.1, 1.4, 0.0, -0.05)
		_blok(pembe, 1.5, 0.62, 0.96, 0.0, -0.12, 0.1)
		_blok(BEYAZ, 1.56, 0.06, 1.02, 0.0, -0.12, 0.38)
		_blok(BEYAZ, 1.56, 0.07, 1.02, 0.0, -0.12, 0.7)
		_pencereler(6, -0.7, 0.7, 0.37, 0.16, 0.1, 0.18, BEYAZ)
		_pencereler(6, -0.7, 0.7, 0.37, 0.48, 0.1, 0.17, BEYAZ)
		_blok(pembe, 0.62, 0.7, 0.2, 0.0, 0.42, 0.1)
		_sutunlar(BEYAZ, 4, -0.24, 0.24, 0.55, 0.28, 0.03, 0.1)
		_blok(BEYAZ, 0.66, 0.05, 0.3, 0.0, 0.48, 0.38)
		_sutunlar(BEYAZ, 4, -0.24, 0.24, 0.55, 0.28, 0.025, 0.43)
		_t.cati(BEYAZ, Vector3(0.24, 0.17, 0.68), Vector3(0.0, 0.8, 0.44), Vector3(0.0, PI * 0.5, 0.0))
		_boru(BEYAZ, 0.4, 0.4, 0.16, 0.0, -0.16, 0.77, 16)
		var cini: Array[Color] = [Color("#3E9A58"), YALDIZ, Color("#2F6DB0")]
		for i: int in 4:
			_t.kubbe(cini[i % 3], 0.43 - i * 0.075, Vector3(0.0, 0.93 + i * 0.09, -0.16), Vector3(1.0, 0.85, 1.0))
		_boru(BEYAZ, 0.07, 0.07, 0.1, 0.0, -0.16, 1.32, 8)
		_koni(YALDIZ, 0.08, 0.16, 0.0, -0.16, 1.42, 8)
		DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, 0.62), 0.95)
		DogaModelleri.palmiye(_t, Vector3(0.98, 0.0, 0.6), 1.05)
		return
	# "viyana": kemerli galeri, yeşil bakır çatı.
	var tas: Color = _renk(0, Color("#DCCFB4"))
	var bakir: Color = _renk(1, Color("#7FA594"))
	_blok(tas.darkened(0.08), 2.0, 0.07, 1.4, 0.0, -0.05)
	_blok(tas, 1.8, 0.5, 0.9, 0.0, -0.14, 0.07)
	_blok(tas.lightened(0.05), 1.06, 0.62, 0.3, 0.0, 0.4, 0.07)
	for i: int in 5:
		_kemerli(KOYU, 0.15, 0.24, -0.4 + i * 0.2, 0.555, 0.07)
		_kemerli(CAM, 0.14, 0.25, -0.4 + i * 0.2, 0.555, 0.39)
	_pencereler(3, 0.55, 0.9, 0.315, 0.18, 0.08, 0.15)
	_pencereler(3, -0.9, -0.55, 0.315, 0.18, 0.08, 0.15)
	_blok(tas.lightened(0.1), 1.12, 0.05, 0.36, 0.0, 0.4, 0.69)
	for x: float in [-0.5, 0.5]:
		_t.kure(Color("#6E8F80"), 0.075, Vector3(x, 0.84, 0.46), Vector3(1.3, 1.0, 0.7))
	_blok(tas, 1.0, 0.42, 0.74, 0.0, -0.16, 0.57)
	_kesik(bakir, 1.12, 0.84, 0.3, 0.0, -0.16, 0.99)
	_blok(bakir.lightened(0.1), 0.72, 0.05, 0.5, 0.0, -0.16, 1.29)
	for x: float in [-0.72, 0.72]:
		_kesik(bakir, 0.46, 0.34, 0.16, x, -0.14, 0.57)
	_boru(TAS, 0.14, 0.16, 0.07, 0.86, 0.66, 0.0, 10)
	_boru(SU, 0.11, 0.11, 0.03, 0.86, 0.66, 0.06, 10)


## Meydanda sivri evler ve sekizgen taçlı çan kulesi.
func _can_kulesi() -> void:
	var tugla: Color = _renk(0, Color("#B7794F"))
	_blok(Color("#A39C90"), 2.2, 0.03, 1.7, 0.0, 0.0)
	_blok(tugla, 1.02, 0.56, 0.6, 0.05, -0.32)
	_t.cati(Color("#5C6672"), Vector3(1.06, 0.26, 0.64), Vector3(0.05, 0.56, -0.32))
	_pencereler(6, -0.42, 0.52, -0.01, 0.3, 0.07, 0.15)
	_blok(tugla.lightened(0.05), 0.44, 0.94, 0.44, 0.05, -0.2)
	_blok(tugla.lightened(0.1), 0.38, 0.5, 0.38, 0.05, -0.2, 0.94)
	for x: float in [-0.1, 0.2]:
		_kemerli(KOYU, 0.09, 0.34, x * 0.7 + 0.03, -0.005, 1.0)
	_t.silindir(BEYAZ, 0.09, 0.09, 0.03, Vector3(0.05, 0.82, 0.03), Vector3(PI * 0.5, 0.0, 0.0), 12)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_koni(tugla.lightened(0.1), 0.045, 0.22, 0.05 + sx * 0.17, -0.2 + sz * 0.17, 1.44, 6)
	_boru(tugla.lightened(0.14), 0.16, 0.13, 0.42, 0.05, -0.2, 1.44, 8)
	_disler(tugla.lightened(0.14), Vector2(-0.06, -0.08), Vector2(0.16, -0.08), 1.86, 3, 0.05)
	_kemerli(KOYU, 0.15, 0.26, 0.05, 0.03)
	for e: Array in [[-0.88, Color("#C9553F")], [-0.6, Color("#D9B45A")], [0.72, Color("#7FA594")],
			[0.98, Color("#B0654A")]]:
		_basamakli_ev(e[1], float(e[0]), 0.3, 0.26, 0.5)
	_boru(KOYU, 0.02, 0.02, 0.3, 0.1, 0.62, 0.0, 6)
	_t.kure(YALDIZ, 0.05, Vector3(0.1, 0.33, 0.62))


## Basamaklı alınlıklı dar ev.
func _basamakli_ev(renk: Color, x: float, z: float, en: float, boy: float) -> void:
	_blok(renk, en, boy, 0.4, x, z)
	for i: int in 3:
		_blok(renk, en * (0.8 - i * 0.26), 0.09, 0.1, x, z + 0.15, boy + i * 0.09)
	_t.cati(Color("#7C4A36"), Vector3(0.36, 0.24, en), Vector3(x, boy, z - 0.02), Vector3(0.0, PI * 0.5, 0.0))
	_pencereler(2, x - en * 0.42, x + en * 0.42, z + 0.205, boy * 0.55, 0.06, 0.12, BEYAZ)
	_blok(KOYU, 0.08, 0.16, 0.03, x, z + 0.2)


## Gökbilim saati ve iki sivri kuleli kilise.
func _saat_kulesi() -> void:
	var tas: Color = _renk(0, Color("#B9A98A"))
	_blok(Color("#A39C90"), 2.2, 0.03, 1.7, 0.0, 0.0)
	# Arkada ikiz sivri kuleler.
	for x: float in [0.42, 0.92]:
		_blok(Color("#8D8474"), 0.27, 0.86, 0.27, x, -0.5)
		_koni(Color("#3E4650"), 0.2, 0.62, x, -0.5, 0.86, 8)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_koni(Color("#3E4650"), 0.04, 0.24, x + sx * 0.12, -0.5 + sz * 0.12, 0.86, 6)
		_koni(YALDIZ, 0.025, 0.12, x, -0.5, 1.46, 6)
	_blok(Color("#A89C86"), 0.76, 0.5, 0.5, 0.67, -0.4)
	_t.cati(Color("#8E4B36"), Vector3(0.5, 0.34, 0.3), Vector3(0.67, 0.5, -0.38), Vector3(0.0, PI * 0.5, 0.0))
	# Saat kulesi.
	_blok(tas, 0.6, 1.24, 0.6, -0.34, 0.0)
	_blok(tas.lightened(0.06), 0.66, 0.06, 0.66, -0.34, 0.0, 1.18)
	_kesik(Color("#3E4650"), 0.62, 0.1, 0.52, -0.34, 0.0, 1.24)
	for sx: float in [-1.0, 1.0]:
		_koni(Color("#3E4650"), 0.06, 0.24, -0.34 + sx * 0.28, 0.28, 1.24, 6)
	for y: float in [0.72, 0.32]:
		_t.silindir(YALDIZ, 0.215, 0.215, 0.03, Vector3(-0.34, y, 0.305), Vector3(PI * 0.5, 0.0, 0.0), 18)
		_t.silindir(Color("#24476E") if y > 0.5 else BEYAZ, 0.18, 0.18, 0.04, Vector3(-0.34, y, 0.31),
				Vector3(PI * 0.5, 0.0, 0.0), 18)
		_t.silindir(Color("#C9775A") if y > 0.5 else YALDIZ, 0.09, 0.09, 0.05, Vector3(-0.34, y - 0.02, 0.315),
				Vector3(PI * 0.5, 0.0, 0.0), 14)
	_t.cubuk(YALDIZ, Vector3(-0.34, 0.72, 0.35), Vector3(-0.22, 0.84, 0.35), 0.025)
	_t.cubuk(YALDIZ, Vector3(-0.34, 0.72, 0.35), Vector3(-0.38, 0.57, 0.35), 0.025)
	_blok(tas.darkened(0.1), 0.6, 0.62, 0.5, -0.88, -0.05)
	_t.cati(Color("#8E4B36"), Vector3(0.5, 0.28, 0.6), Vector3(-0.88, 0.62, -0.05), Vector3(0.0, PI * 0.5, 0.0))
	_pencereler(2, -1.1, -0.68, 0.205, 0.3, 0.1, 0.18)


## Ormanlı yamaçta ince kuleli masal şatosu.
func _masal_sato() -> void:
	var cati: Color = _renk(1, Color("#4A6E9A"))
	_koni(Color("#7C8A72"), 0.98, 0.62, 0.0, -0.08, 0.0, 9)
	_boru(Color("#8E8A80"), 0.62, 0.5, 0.42, 0.0, -0.05, 0.0, 9)
	_blok(BEYAZ, 0.84, 0.5, 0.36, 0.06, -0.1, 0.4)
	_t.cati(cati, Vector3(0.88, 0.26, 0.42), Vector3(0.06, 0.9, -0.1))
	_pencereler(5, -0.3, 0.42, 0.085, 0.56, 0.06, 0.2)
	_kule(BEYAZ, cati, 0.13, 1.02, -0.4, -0.06, 0.4, 0.44)
	_kule(BEYAZ, cati, 0.09, 1.3, 0.3, -0.24, 0.4, 0.4)
	_kule(BEYAZ, cati, 0.075, 0.74, 0.5, 0.06, 0.4, 0.3)
	_kule(BEYAZ, cati, 0.07, 0.62, -0.14, 0.1, 0.4, 0.28)
	_blok(Color("#C98A6A"), 0.26, 0.34, 0.22, -0.52, 0.24, 0.26)
	_t.cati(cati, Vector3(0.28, 0.14, 0.26), Vector3(-0.52, 0.6, 0.24))
	_kemerli(KOYU, 0.12, 0.2, -0.52, 0.355, 0.27)
	for k: Array in [[-0.96, 0.1, 0.6], [-0.86, 0.55, 0.7], [-0.4, 0.68, 0.55], [0.2, 0.66, 0.6], [0.66, 0.5, 0.72],
			[0.95, 0.1, 0.62], [0.92, -0.5, 0.7], [-0.9, -0.5, 0.66]]:
		DogaModelleri.cam(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#3E6B45"))


## Kızıl saray: kare kuleler, revaklı avlu ve havuz.
func _elhamra() -> void:
	var kizil: Color = _renk(0, Color("#C2744E"))
	_kesik(Color("#7C8F58"), 2.1, 1.75, 0.2, 0.0, -0.1)
	_blok(kizil, 1.7, 0.4, 0.95, 0.0, -0.2, 0.2)
	_blok(Color("#D9C39A"), 0.74, 0.03, 0.6, 0.3, -0.12, 0.6)
	_blok(SU, 0.16, 0.035, 0.44, 0.3, -0.12, 0.6)
	for k: Array in [[-0.62, -0.1, 0.46, 0.92], [0.76, 0.12, 0.3, 0.66], [-0.05, 0.26, 0.26, 0.54],
			[0.78, -0.55, 0.3, 0.74]]:
		_blok(kizil.lightened(0.05), float(k[2]), float(k[3]), float(k[2]), float(k[0]), float(k[1]), 0.2)
		_disler(kizil.lightened(0.05), Vector2(float(k[0]) - float(k[2]) * 0.45, float(k[1]) + float(k[2]) * 0.42),
				Vector2(float(k[0]) + float(k[2]) * 0.45, float(k[1]) + float(k[2]) * 0.42), 0.2 + float(k[3]), 3, 0.07)
		_kemerli(KOYU, 0.09, 0.16, float(k[0]), float(k[1]) + float(k[2]) * 0.5 + 0.005, 0.2 + float(k[3]) * 0.6)
	_t.cati(Color("#9E5A3E"), Vector3(0.52, 0.16, 0.36), Vector3(0.24, 0.6, -0.52))
	for i: int in 5:
		_kemerli(BEYAZ, 0.09, 0.2, 0.18 + i * 0.12, 0.28, 0.3)
	_blok(kizil.darkened(0.08), 0.24, 0.32, 0.24, -0.98, 0.42)
	for k: Array in [[-0.55, 0.66, 0.5], [-0.25, 0.74, 0.42], [0.25, 0.7, 0.5], [0.6, 0.66, 0.42], [1.0, 0.5, 0.5]]:
		_koni(Color("#3F6B3C"), 0.08, float(k[2]), float(k[0]), float(k[1]), 0.0, 7)


## Kırmızı külahlı kulelerle kesilen şehir suru.
func _kuleli_sur() -> void:
	var tas: Color = _renk(0, Color("#B5AD9C"))
	var cati: Color = _renk(1, Color("#C0503A"))
	_blok(tas, 2.1, 0.56, 0.16, 0.0, 0.18)
	_blok(AHSAP, 2.1, 0.03, 0.26, 0.0, 0.1, 0.5)
	_disler(tas, Vector2(-1.04, 0.24), Vector2(1.04, 0.24), 0.56, 14, 0.08)
	for k: Array in [[-0.85, 0.2, 0.22, 0.8, 0.42], [-0.28, 0.2, 0.17, 0.94, 0.4], [0.28, 0.2, 0.17, 0.94, 0.4],
			[0.86, 0.2, 0.25, 0.7, 0.46]]:
		_kule(tas.lightened(0.04), cati, float(k[2]), float(k[3]), float(k[0]), float(k[1]), 0.0, float(k[4]))
		_kemerli(KOYU, 0.07, 0.13, float(k[0]), float(k[1]) + float(k[2]) * 0.98, float(k[3]) * 0.62)
	_kemerli(KOYU, 0.2, 0.34, 0.0, 0.275)
	for e: Array in [[-0.7, -0.42, Color("#E3C27A")], [-0.3, -0.5, Color("#DDE3DF")], [0.12, -0.44, Color("#D89A7C")],
			[0.92, -0.46, Color("#C9D4C0")]]:
		_ev(e[2], cati.darkened(0.1), 0.34, 0.34, 0.34, 0.24, float(e[0]), float(e[1]))
	_blok(BEYAZ, 0.22, 0.86, 0.22, 0.52, -0.5)
	_koni(Color("#5B7F74"), 0.17, 0.82, 0.52, -0.5, 0.86, 8)


## Dört ayaklı demir kafes kule.
func _demir_kule() -> void:
	var demir: Color = _renk(0, Color("#8A6A4C"))
	_blok(CIM.lightened(0.08), 0.5, 0.02, 1.7, 0.0, 0.0)
	var katlar: Array[Array] = [[0.0, 0.52], [0.42, 0.33], [0.82, 0.19], [1.4, 0.085], [1.86, 0.03]]
	for i: int in katlar.size() - 1:
		var y0: float = katlar[i][0]
		var y1: float = katlar[i + 1][0]
		var r0: float = katlar[i][1]
		var r1: float = katlar[i + 1][1]
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_t.cubuk(demir, Vector3(sx * r0, y0, sz * r0), Vector3(sx * r1, y1, sz * r1), 0.13 - i * 0.03)
		if i < 3:
			for yuz: Array in [[Vector3(-1, 0, 1), Vector3(1, 0, 1)], [Vector3(1, 0, 1), Vector3(1, 0, -1)]]:
				var a: Vector3 = yuz[0]
				var b: Vector3 = yuz[1]
				_t.cubuk(demir.lightened(0.1), a * r0 + Vector3(0, y0, 0), b * r1 + Vector3(0, y1, 0), 0.03)
				_t.cubuk(demir.lightened(0.1), b * r0 + Vector3(0, y0, 0), a * r1 + Vector3(0, y1, 0), 0.03)
	_blok(demir.darkened(0.1), 0.78, 0.06, 0.78, 0.0, 0.0, 0.4)
	_blok(demir.darkened(0.1), 0.46, 0.05, 0.46, 0.0, 0.0, 0.8)
	_blok(demir.darkened(0.1), 0.22, 0.05, 0.22, 0.0, 0.0, 1.38)
	for i: int in 7:
		var a: float = PI * i / 6.0
		_t.kutu(demir.lightened(0.05), Vector3(0.05, 0.12, 0.05), Vector3(cos(a) * 0.4, 0.05 + sin(a) * 0.3, 0.5),
				Vector3(0.0, 0.0, a))
	_t.cubuk(demir, Vector3(0.0, 1.8, 0.0), Vector3(0.0, 2.05, 0.0), 0.025)
	for x: float in [-0.92, 0.92]:
		for z: float in [-0.55, 0.0, 0.55]:
			DogaModelleri.agac(_t, Vector3(x, 0.0, z), 0.52, Color("#5C8A3C"))


## Tepe üstünde soğan kubbeli gözlem odası, zaman topu ve başlangıç çizgisi.
func _rasathane() -> void:
	var tugla: Color = _renk(0, Color("#A8583F"))
	_t.it(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.8))
	_boru(CIM, 1.1, 0.88, 0.22, 0.0, 0.0, 0.0, 16)
	_t.cek()
	_blok(tugla, 0.72, 0.6, 0.56, -0.32, -0.16, 0.22)
	_blok(BEYAZ, 0.78, 0.06, 0.62, -0.32, -0.16, 0.8)
	_pencereler(3, -0.62, -0.02, 0.125, 0.34, 0.1, 0.26, BEYAZ)
	for x: float in [-0.62, -0.02]:
		_blok(tugla, 0.18, 0.82, 0.18, x, 0.06, 0.22)
		_t.kubbe(Color("#4A555F"), 0.12, Vector3(x, 1.04, 0.06), Vector3(1.0, 1.1, 1.0))
	_t.cubuk(BEYAZ, Vector3(-0.62, 1.12, 0.06), Vector3(-0.62, 1.52, 0.06), 0.03)
	_t.kure(Color("#C0392B"), 0.09, Vector3(-0.62, 1.4, 0.06))
	_boru(tugla, 0.33, 0.32, 0.46, 0.5, -0.14, 0.22, 14)
	_boru(BEYAZ, 0.35, 0.35, 0.06, 0.5, -0.14, 0.66, 14)
	_t.kure(Color("#8FA6A0"), 0.37, Vector3(0.5, 0.88, -0.14), Vector3(1.0, 0.95, 1.0))
	_t.kutu(KOYU, Vector3(0.09, 0.4, 0.05), Vector3(0.5, 1.02, 0.17), Vector3(-0.5, 0.0, 0.0))
	_t.cubuk(YALDIZ, Vector3(0.5, 0.96, 0.06), Vector3(0.5, 1.3, 0.42), 0.07)
	_blok(YALDIZ, 0.035, 0.012, 0.62, 0.1, 0.42, 0.22)
	DogaModelleri.agac(_t, Vector3(-0.98, 0.0, 0.62), 0.7, Color("#5C8A3C"))
	DogaModelleri.agac(_t, Vector3(0.98, 0.0, 0.58), 0.6, Color("#4F7F42"))


## Denize uzanan surlu liman şehri: kiremit çatılar.
func _sahil_sehri() -> void:
	var tas: Color = _renk(0, Color("#D3C6A8"))
	_deniz(0.4)
	_t.kutu(SU, Vector3(0.34, 0.03, 1.3), Vector3(0.98, 0.0, -0.24))
	_blok(tas, 1.7, 0.4, 0.12, -0.18, 0.38)
	_blok(tas, 0.12, 0.4, 1.1, 0.66, -0.14)
	_disler(tas, Vector2(-1.0, 0.41), Vector2(0.62, 0.41), 0.4, 11, 0.08)
	_disler(tas, Vector2(0.69, 0.3), Vector2(0.69, -0.64), 0.4, 7, 0.08)
	_kule(tas.lightened(0.05), tas, 0.2, 0.62, 0.66, 0.38, 0.0, 0.0)
	_kule(tas.lightened(0.05), tas, 0.26, 0.76, -0.92, 0.0, 0.0, 0.0)
	_kule(tas.lightened(0.05), tas, 0.16, 0.56, -0.2, 0.4, 0.0, 0.0)
	for k: Array in [[-0.55, 0.16, 0.0], [-0.2, 0.14, 0.0], [0.18, 0.16, 0.0], [0.44, 0.0, 1.57], [-0.56, -0.2, 0.0],
			[-0.18, -0.24, 0.0], [0.2, -0.22, 0.0], [-0.5, -0.56, 0.0], [-0.1, -0.6, 0.0], [0.32, -0.58, 0.0]]:
		_ev(BEYAZ.darkened(0.04), KIREMIT, 0.3, 0.26, 0.24, 0.13, float(k[0]), float(k[1]), 0.0, float(k[2]))
	_blok(tas.lightened(0.08), 0.15, 0.82, 0.15, 0.02, -0.02)
	_t.kubbe(Color("#7D8C94"), 0.1, Vector3(0.02, 0.82, -0.02), Vector3(1.0, 1.3, 1.0))
	_blok(tas, 0.5, 0.14, 0.14, 0.82, 0.62)
	_yelkenli(AHSAP, BEYAZ, -0.55, 0.68, 0.62, 0.15)


## Taş çan kulesi, küçük kilise ve kelt haçları.
func _yuvarlak_kule() -> void:
	var tas: Color = _renk(0, Color("#9A978C"))
	_boru(tas, 0.21, 0.15, 1.5, -0.3, -0.28, 0.0, 14)
	_koni(tas.lightened(0.08), 0.18, 0.34, -0.3, -0.28, 1.5, 14)
	for i: int in 4:
		_kemerli(KOYU, 0.05, 0.1, -0.3 + 0.012 * i, -0.1 - i * 0.012, 0.4 + i * 0.3)
	_ev(tas.lightened(0.04), Color("#6D6A62"), 0.76, 0.32, 0.44, 0.3, 0.46, -0.2)
	_boru(tas, 0.08, 0.07, 0.34, 0.26, -0.2, 0.56, 10)
	_koni(tas.lightened(0.08), 0.09, 0.14, 0.26, -0.2, 0.9, 10)
	for k: Array in [[-0.72, 0.4, 0.62], [0.12, 0.52, 0.5], [0.68, 0.56, 0.44], [-0.24, 0.66, 0.34]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var o: float = float(k[2])
		_blok(tas.lightened(0.1), 0.2 * o, 0.1 * o, 0.14 * o, x, z)
		_blok(tas.lightened(0.1), 0.1 * o, 0.9 * o, 0.07 * o, x, z)
		_blok(tas.lightened(0.1), 0.42 * o, 0.1 * o, 0.07 * o, x, z, 0.58 * o)
		_t.halka(tas.lightened(0.14), 0.14 * o, 0.035 * o, Vector3(x, 0.63 * o, z), Vector3(PI * 0.5, 0.0, 0.0))
	_blok(tas.darkened(0.1), 2.1, 0.1, 0.09, 0.0, 0.8)
	DogaModelleri.agac(_t, Vector3(0.95, 0.0, -0.6), 0.85, Color("#4E8A40"))
	DogaModelleri.agac(_t, Vector3(-0.92, 0.0, -0.5), 0.75, Color("#5C9A48"))
	DogaModelleri.koyun(_t, Vector3(-0.86, 0.0, 0.66), 0.55)


## Göl ortasında kızıl tuğlalı ada kalesi ve ahşap köprüsü.
func _ada_kalesi() -> void:
	var tugla: Color = _renk(0, Color("#B4553C"))
	_t.kutu(SU, Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
	_t.it(Vector3(0.1, 0.0, -0.12), Vector3.ZERO, Vector3(1.0, 1.0, 0.72))
	_boru(CIM, 0.92, 0.88, 0.07, 0.0, 0.0, 0.0, 16)
	_t.cek()
	_blok(Color("#A39C90"), 1.26, 0.12, 0.84, 0.1, -0.14, 0.06)
	_blok(tugla, 1.2, 0.3, 0.78, 0.1, -0.14, 0.16)
	for k: Vector2 in [Vector2(-0.48, 0.22), Vector2(0.68, 0.22), Vector2(-0.48, -0.5), Vector2(0.68, -0.5)]:
		_kule(tugla.lightened(0.05), Color("#C9643F"), 0.16, 0.56, k.x, k.y, 0.06, 0.32)
	_blok(tugla, 0.52, 0.62, 0.44, 0.28, -0.3, 0.16)
	_t.cati(Color("#C9643F"), Vector3(0.56, 0.34, 0.48), Vector3(0.28, 0.78, -0.3))
	_blok(tugla.lightened(0.05), 0.24, 0.98, 0.24, -0.08, -0.3, 0.16)
	_kesik(Color("#C9643F"), 0.3, 0.03, 0.34, -0.08, -0.3, 1.14)
	_kemerli(KOYU, 0.16, 0.24, 0.1, 0.255, 0.1)
	_pencereler(3, 0.08, 0.5, -0.075, 0.5, 0.06, 0.14)
	for i: int in 6:
		_blok(AHSAP, 0.16, 0.03, 0.08, 0.1, 0.34 + i * 0.09, 0.1)
	for z: float in [0.42, 0.62, 0.8]:
		for x: float in [0.02, 0.18]:
			_blok(AHSAP, 0.03, 0.2, 0.03, x, z)
	DogaModelleri.agac(_t, Vector3(0.88, 0.05, 0.12), 0.46, Color("#5C8A3C"))
	_yelkenli(AHSAP, BEYAZ, -0.72, 0.6, 0.56, 0.3)


## Ejder başlı, kat kat kiremitli direkli kilise.
func _stavkirke() -> void:
	var ahsap: Color = _renk(0, Color("#5F4230"))
	var cati: Color = _renk(1, Color("#3F3029"))
	DogaModelleri.dag(_t, Vector3(0.75, 0.0, -0.6), 1.2, Color("#7F8892"), true)
	_blok(Color("#8E8A80"), 1.3, 0.07, 1.0, -0.05, 0.05)
	_blok(ahsap, 1.12, 0.24, 0.8, -0.05, 0.05, 0.07)
	_kesik(cati, 1.3, 0.72, 0.24, -0.05, 0.05, 0.31)
	_blok(ahsap.lightened(0.06), 0.66, 0.24, 0.5, -0.05, 0.05, 0.5)
	_t.cati(cati, Vector3(0.78, 0.36, 0.66), Vector3(-0.05, 0.72, 0.05), Vector3(0.0, PI * 0.5, 0.0))
	_t.cati(cati, Vector3(0.78, 0.3, 0.5), Vector3(-0.05, 0.72, 0.05))
	_blok(ahsap, 0.26, 0.2, 0.26, -0.05, 0.05, 1.02)
	_kesik(cati, 0.36, 0.2, 0.16, -0.05, 0.05, 1.22)
	_blok(ahsap, 0.16, 0.12, 0.16, -0.05, 0.05, 1.36)
	_koni(cati, 0.15, 0.46, -0.05, 0.05, 1.48, 4)
	for yan: float in [-1.0, 1.0]:
		_t.cubuk(YALDIZ, Vector3(-0.05, 1.06, 0.05 + yan * 0.36), Vector3(-0.05, 1.24, 0.05 + yan * 0.5), 0.04)
		_t.cubuk(YALDIZ, Vector3(-0.05 + yan * 0.36, 1.0, 0.05), Vector3(-0.05 + yan * 0.52, 1.16, 0.05), 0.04)
	_t.cati(cati, Vector3(0.26, 0.22, 0.34), Vector3(-0.05, 0.36, 0.52), Vector3(0.0, PI * 0.5, 0.0))
	_kemerli(KOYU, 0.14, 0.24, -0.05, 0.665, 0.07)
	_blok(ahsap, 0.3, 0.26, 0.2, -0.05, 0.55, 0.07)
	_pencereler(5, -0.56, 0.46, 0.455, 0.16, 0.05, 0.1, YALDIZ)
	DogaModelleri.cam(_t, Vector3(-0.92, 0.0, -0.4), 0.95, Color("#355E3D"), true)
	DogaModelleri.cam(_t, Vector3(-0.98, 0.0, 0.42), 0.7, Color("#3E6B45"), true)
	DogaModelleri.cam(_t, Vector3(0.88, 0.0, 0.46), 0.75, Color("#355E3D"), true)


## Nehir ağzında beyaz gözcü kulesi ve tabyası.
func _belem() -> void:
	var tas: Color = _renk(0, Color("#EBE0C8"))
	_t.kutu(SU, Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
	_blok(Color("#DDBE82"), 0.5, 0.06, 1.7, -0.9, 0.0)
	_boru(tas, 0.6, 0.56, 0.32, 0.36, 0.0, 0.0, 6)
	_blok(tas, 0.72, 0.32, 0.92, 0.0, 0.0)
	for k: Vector2 in [Vector2(0.92, 0.0), Vector2(0.62, 0.5), Vector2(0.62, -0.5), Vector2(-0.32, 0.46),
			Vector2(-0.32, -0.46)]:
		_boru(tas.lightened(0.05), 0.08, 0.08, 0.22, k.x, k.y, 0.24, 8)
		_t.kubbe(tas.lightened(0.05), 0.1, Vector3(k.x, 0.46, k.y), Vector3(1.0, 1.3, 1.0))
	_disler(tas, Vector2(-0.28, 0.46), Vector2(0.58, 0.5), 0.32, 7, 0.07)
	_blok(tas, 0.56, 1.02, 0.56, -0.12, 0.0, 0.28)
	_blok(tas.lightened(0.06), 0.62, 0.05, 0.62, -0.12, 0.0, 0.94)
	_blok(tas.lightened(0.04), 0.42, 0.3, 0.42, -0.12, 0.0, 1.28)
	_disler(tas, Vector2(-0.31, 0.19), Vector2(0.07, 0.19), 1.58, 4, 0.06)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_boru(tas.lightened(0.05), 0.06, 0.06, 0.24, -0.12 + sx * 0.28, sz * 0.28, 1.12, 8)
			_t.kubbe(tas.lightened(0.05), 0.075, Vector3(-0.12 + sx * 0.28, 1.36, sz * 0.28), Vector3(1.0, 1.4, 1.0))
	for i: int in 4:
		_kemerli(KOYU, 0.075, 0.18, -0.3 + i * 0.12, 0.29, 0.66)
	_t.kutu(Color("#B33A32"), Vector3(0.05, 0.14, 0.02), Vector3(-0.12, 1.1, 0.29))
	_t.kutu(Color("#B33A32"), Vector3(0.12, 0.05, 0.02), Vector3(-0.12, 1.11, 0.29))
	_yelkenli(AHSAP, Color("#F2EEE4"), 0.66, 0.72, 0.62, 0.2)


## Kayanın tepesinde sivri kuleli Karpat şatosu.
func _karpat_sato() -> void:
	var duvar: Color = _renk(0, Color("#E3D7BF"))
	var cati: Color = _renk(1, Color("#A5482F"))
	_t.silindir(Color("#7C766C"), 0.82, 0.56, 0.62, Vector3(0.05, 0.31, -0.1), Vector3(0.0, 0.3, 0.0), 7)
	_t.silindir(Color("#8A8478"), 0.5, 0.3, 0.4, Vector3(-0.6, 0.2, 0.2), Vector3(0.0, 0.9, 0.0), 6)
	_blok(duvar, 0.74, 0.44, 0.44, 0.0, -0.1, 0.56)
	_t.cati(cati, Vector3(0.8, 0.3, 0.52), Vector3(0.0, 1.0, -0.1))
	_blok(duvar.lightened(0.04), 0.27, 0.74, 0.27, -0.38, 0.04, 0.56)
	_kesik(cati, 0.36, 0.02, 0.46, -0.38, 0.04, 1.3)
	_kule(duvar.lightened(0.04), cati, 0.14, 0.62, 0.4, 0.08, 0.52, 0.42)
	_blok(duvar, 0.2, 0.52, 0.2, 0.32, -0.36, 0.56)
	_kesik(cati, 0.28, 0.02, 0.36, 0.32, -0.36, 1.08)
	_pencereler(3, -0.2, 0.26, 0.125, 0.76, 0.06, 0.13, KOYU)
	_pencereler(1, -0.44, -0.32, 0.18, 0.96, 0.07, 0.14, KOYU)
	for i: int in 6:
		_blok(Color("#A39C90"), 0.2, 0.07 * (6 - i), 0.09, 0.05, 0.42 + i * 0.075)
	for k: Array in [[-0.95, -0.5, 0.95], [-0.95, 0.55, 0.72], [-0.4, 0.68, 0.6], [0.55, 0.62, 0.66],
			[0.92, 0.3, 0.85], [0.95, -0.35, 1.0], [0.6, -0.68, 0.8]]:
		DogaModelleri.cam(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#2F5538"))


## Her kubbesi başka renkte soğan kubbeli katedral.
func _soganli() -> void:
	var tugla: Color = _renk(0, Color("#A8483A"))
	_blok(Color("#A39C90"), 2.1, 0.05, 1.6, 0.0, 0.0)
	_blok(BEYAZ, 1.3, 0.14, 1.06, 0.0, -0.05, 0.05)
	_blok(tugla, 1.16, 0.26, 0.92, 0.0, -0.05, 0.19)
	for i: int in 6:
		_kemerli(BEYAZ, 0.11, 0.18, -0.48 + i * 0.19, 0.415, 0.2)
	_boru(tugla, 0.19, 0.17, 0.62, 0.0, -0.05, 0.45, 8)
	_koni(tugla.lightened(0.08), 0.19, 0.5, 0.0, -0.05, 1.07, 8)
	_sogan(YALDIZ, 0.085, 0.0, -0.05, 1.5)
	var kuleler: Array[Array] = [[-0.42, 0.24, 0.36, Color("#3E8A5C")], [0.42, 0.24, 0.42, Color("#2F6DB0")],
			[-0.42, -0.36, 0.42, Color("#C9553F")], [0.42, -0.36, 0.34, Color("#3E9A96")],
			[0.0, 0.34, 0.24, Color("#D9A441")], [-0.56, -0.05, 0.24, Color("#8A63A8")],
			[0.56, -0.05, 0.26, Color("#5E9A58")]]
	for k: Array in kuleler:
		_boru(tugla.lightened(0.05), 0.13, 0.12, float(k[2]), float(k[0]), float(k[1]), 0.45, 8)
		_boru(BEYAZ, 0.135, 0.135, 0.04, float(k[0]), float(k[1]), 0.45 + float(k[2]) * 0.5, 8)
		_sogan(k[3], 0.145, float(k[0]), float(k[1]), 0.45 + float(k[2]))
	_t.cati(Color("#4F7F6A"), Vector3(0.26, 0.2, 0.26), Vector3(0.0, 0.34, 0.56), Vector3(0.0, PI * 0.5, 0.0))
	_blok(BEYAZ, 0.24, 0.3, 0.24, 0.0, 0.56, 0.05)
	_kemerli(KOYU, 0.13, 0.22, 0.0, 0.685, 0.05)


## Dağ gölünün ortasındaki adada sivri kuleli kilise.
func _ada_kilisesi() -> void:
	DogaModelleri.dag(_t, Vector3(-0.72, 0.0, -0.62), 1.05, Color("#7F8892"), true)
	DogaModelleri.dag(_t, Vector3(0.05, 0.0, -0.7), 0.8, Color("#6E7A74"), true)
	DogaModelleri.dag(_t, Vector3(0.8, 0.0, -0.62), 1.2, Color("#7F8892"), true)
	_t.kutu(_renk(1, Color("#4FA3B8")), Vector3(2.3, 0.03, 1.36), Vector3(0.0, 0.0, 0.21))
	_t.it(Vector3(0.0, 0.0, 0.16), Vector3.ZERO, Vector3(1.0, 1.0, 0.7))
	_boru(Color("#8E8A80"), 0.62, 0.58, 0.09, 0.0, 0.0, 0.0, 14)
	_boru(CIM, 0.57, 0.5, 0.08, 0.0, 0.0, 0.08, 14)
	_t.cek()
	_ev(BEYAZ, Color("#8E4B36"), 0.46, 0.26, 0.28, 0.18, 0.08, 0.1, 0.15)
	_blok(BEYAZ, 0.16, 0.74, 0.16, -0.24, 0.1, 0.15)
	_koni(Color("#4A555F"), 0.13, 0.4, -0.24, 0.1, 0.89, 8)
	_koni(YALDIZ, 0.02, 0.1, -0.24, 0.1, 1.27, 6)
	_kemerli(KOYU, 0.07, 0.14, -0.24, 0.185, 0.62)
	for i: int in 5:
		_blok(Color("#C9C2B2"), 0.16, 0.035 * (5 - i), 0.06, 0.02, 0.36 + i * 0.06)
	for k: Array in [[-0.42, 0.18, 0.46], [0.42, 0.14, 0.5], [0.34, 0.36, 0.36], [-0.3, 0.38, 0.36]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.12, float(k[1])), float(k[2]), Color("#4E7F42"))
	_tekne(AHSAP, 0.72, 0.6, 0.5, 0.4)
	_t.cati(Color("#C9553F"), Vector3(0.18, 0.08, 0.14), Vector3(0.72, 0.16, 0.6), Vector3(0.0, 0.4, 0.0))


## Dağ yamacına tırmanan surların dibinde koy kasabası.
func _kotor() -> void:
	var tas: Color = _renk(0, Color("#C2B79C"))
	_t.silindir(Color("#6F7B70"), 0.95, 0.12, 1.4, Vector3(0.15, 0.7, -0.42), Vector3(0.0, 0.3, 0.0), 7)
	_t.silindir(Color("#647066"), 0.6, 0.08, 0.95, Vector3(-0.72, 0.47, -0.5), Vector3(0.0, 0.8, 0.0), 7)
	_deniz(0.5, Color("#3F8AA6"))
	var yol: Array[Vector3] = [Vector3(-0.7, 0.14, 0.3), Vector3(-0.35, 0.5, -0.02), Vector3(0.12, 0.6, 0.0),
			Vector3(-0.05, 0.92, -0.18), Vector3(0.3, 1.02, -0.18)]
	for i: int in yol.size() - 1:
		_t.cubuk(tas.lightened(0.05), yol[i], yol[i + 1], 0.1)
		_blok(tas.lightened(0.08), 0.13, 0.2, 0.13, yol[i + 1].x, yol[i + 1].z, yol[i + 1].y - 0.06)
	_blok(tas, 0.26, 0.26, 0.2, 0.3, -0.2, 1.0)
	_disler(tas, Vector2(0.18, -0.12), Vector2(0.42, -0.12), 1.26, 3, 0.06)
	_blok(tas, 1.5, 0.22, 0.09, 0.0, 0.48)
	_disler(tas, Vector2(-0.72, 0.5), Vector2(0.72, 0.5), 0.22, 10, 0.06)
	for k: Array in [[-0.5, 0.28], [0.32, 0.3], [0.62, 0.26], [0.88, 0.1]]:
		_ev(BEYAZ.darkened(0.05), KIREMIT, 0.28, 0.22, 0.22, 0.12, float(k[0]), float(k[1]))
	for x: float in [-0.2, 0.02]:
		_blok(tas.lightened(0.1), 0.13, 0.56, 0.13, x, 0.3)
		_kesik(KIREMIT, 0.16, 0.04, 0.12, x, 0.3, 0.56)
	_yelkenli(Color("#2F4A6B"), BEYAZ, 0.62, 0.72, 0.56, 0.2)


func _kopru() -> void:
	var tas: Color = _renk(0, Color("#D2C6AC"))
	_t.kutu(_renk(1, Color("#3F9A8C")), Vector3(2.3, 0.03, 0.8), Vector3(0.0, 0.0, 0.12))
	if _tip == "cok":
		# Çok gözlü alçak taş köprü ve gözcü mihrabı.
		for i: int in 5:
			var x: float = -0.88 + i * 0.44
			_blok(tas, 0.13, 0.3, 0.42, x, 0.12)
			_koni(tas.darkened(0.08), 0.12, 0.2, x, 0.38, 0.0, 4)
		for i: int in 9:
			var x: float = -1.0 + i * 0.25
			var y: float = 0.3 + 0.12 * (1.0 - absf(x))
			_blok(tas.lightened(0.04), 0.27, 0.14, 0.42, x, 0.12, y)
			for yan: float in [-0.18, 0.18]:
				_blok(tas.darkened(0.06), 0.27, 0.09, 0.05, x, 0.12 + yan, y + 0.14)
		_blok(tas.lightened(0.08), 0.22, 0.32, 0.1, 0.0, -0.1, 0.5)
		_kemerli(KOYU, 0.1, 0.2, 0.0, -0.045, 0.54)
		for e: Array in [[-0.85, -0.55, Color("#E3C27A")], [-0.4, -0.6, Color("#DDE3DF")],
				[0.45, -0.58, Color("#D89A7C")], [0.88, -0.55, Color("#DDE3DF")]]:
			_ev(e[2], KIREMIT, 0.36, 0.3, 0.3, 0.16, float(e[0]), float(e[1]))
		_minare(BEYAZ, Color("#6C7680"), 0.05, -0.62, 1.05, 0.05)
		_t.kubbe(Color("#8A97A0"), 0.18, Vector3(-0.1, 0.28, -0.6), Vector3(1.0, 0.8, 1.0))
		_blok(BEYAZ, 0.34, 0.28, 0.3, -0.1, -0.6)
		return
	# "tek": tek kemerli hilal köprü ve iki başındaki taş kuleler.
	const PARCA: int = 13
	for i: int in PARCA:
		var t: float = float(i) / (PARCA - 1)
		var x: float = lerpf(-0.72, 0.72, t)
		var y: float = 0.5 + 0.34 * sin(PI * t)
		_t.kutu(tas.lightened(0.04 * (i % 2)), Vector3(0.15, 0.13, 0.3), Vector3(x, y, 0.1),
				Vector3(0.0, 0.0, 0.46 * cos(PI * t)))
		for yan: float in [-0.13, 0.13]:
			_t.kutu(tas.darkened(0.05), Vector3(0.15, 0.08, 0.04), Vector3(x, y + 0.1, 0.1 + yan),
					Vector3(0.0, 0.0, 0.46 * cos(PI * t)))
		var a: float = PI * t
		_t.kutu(tas.darkened(0.08), Vector3(0.1, 0.2, 0.3), Vector3(-cos(a) * 0.62, 0.1 + sin(a) * 0.62, 0.1),
				Vector3(0.0, 0.0, PI * 0.5 - a))
	for yan: float in [-1.0, 1.0]:
		_blok(Color("#8F8A7C"), 0.46, 0.46, 1.2, yan * 0.92, 0.0)
		_blok(tas, 0.27, 0.62, 0.3, yan * 0.86, 0.1, 0.4)
		_kesik(Color("#9A9284"), 0.34, 0.1, 0.16, yan * 0.86, 0.1, 1.02)
		_kemerli(KOYU, 0.08, 0.14, yan * 0.86, 0.255, 0.72)
		_ev(BEYAZ, Color("#8C8578"), 0.32, 0.24, 0.28, 0.16, yan * 0.92, -0.42, 0.46)
	_minare(BEYAZ, Color("#6C7680"), -0.42, -0.66, 1.15, 0.05)
	_blok(BEYAZ, 0.36, 0.34, 0.3, -0.12, -0.66)
	_t.kubbe(Color("#8A97A0"), 0.18, Vector3(-0.12, 0.34, -0.66), Vector3(1.0, 0.85, 1.0))
	DogaModelleri.agac(_t, Vector3(0.42, 0.0, -0.62), 0.7, Color("#4E7F42"))


# --- Oyuncunun kurduğu ülke -----------------------------------------------------------

## Kuruluş anıtı: basamaklı meydanda dikilitaş, yanan meşale, bayrak direkleri ve havuz.
func _kurulus() -> void:
	var tas: Color = _renk(0, Color("#E4DCC8"))
	_blok(Color("#C9BFA8"), 2.0, 0.05, 1.5, 0.0, 0.0)
	for i: int in 3:
		_blok(tas.darkened(0.03 * (3 - i)), 1.1 - 0.24 * i, 0.08, 1.0 - 0.22 * i, 0.0, -0.18, 0.05 + 0.08 * i)
	_kesik(tas, 0.36, 0.3, 0.22, 0.0, -0.18, 0.29)
	_kesik(tas.lightened(0.05), 0.24, 0.15, 1.05, 0.0, -0.18, 0.51)
	_kesik(YALDIZ, 0.15, 0.0, 0.16, 0.0, -0.18, 1.56)
	_t.halka(YALDIZ, 0.1, 0.03, Vector3(0.0, 0.4, -0.01), Vector3(PI * 0.5, 0.0, 0.0))
	# Meşale.
	_boru(Color("#6C5A40"), 0.05, 0.09, 0.12, 0.0, 0.4, 0.05)
	_koni(Color("#F2A03D"), 0.07, 0.17, 0.0, 0.4, 0.17, 6)
	_koni(Color("#F7D774"), 0.04, 0.11, 0.0, 0.42, 0.17, 6)
	# Havuzlar ve çiçek tarhları.
	for yan: float in [-1.0, 1.0]:
		_blok(SU, 0.5, 0.03, 0.42, yan * 0.62, 0.46, 0.05)
		for i: int in 3:
			_blok([Color("#C8493F"), Color("#E3B341"), Color("#C8493F")][i], 0.5, 0.05, 0.05, yan * 0.62,
					0.18 - 0.09 * i, 0.05)
		# Bayrak direkleri.
		for i: int in 3:
			var x: float = yan * (0.46 + 0.22 * i)
			_boru(CELIK, 0.016, 0.012, 0.86 - 0.08 * i, x, -0.52, 0.05, 5)
			_blok([YALDIZ, BEYAZ, Color("#B8433A")][i], 0.17, 0.12, 0.015, x + 0.09, -0.52, 0.74 - 0.08 * i)
		DogaModelleri.agac(_t, Vector3(yan * 0.98, 0.0, -0.74), 0.55, Color("#4E7F42"))


# --- Amerika ------------------------------------------------------------------------

## Basamaklı piramitler: "gunes" geniş ve alçak, "tikal" dik ve taçlı, "caracol" üstünde üç tapınaklı.
func _basamakli() -> void:
	var tas: Color = _renk(0, Color("#B8AC92"))
	match _tip:
		"tikal":
			for i: int in 7:
				var en: float = 1.12 - i * 0.12
				_kesik(tas.lightened(0.03 * (i % 2)), en, en - 0.07, 0.165, 0.0, -0.14, i * 0.165)
			for i: int in 11:
				_blok(tas.lightened(0.16), 0.24, 0.105 * (i + 1), 0.056, 0.0, 0.52 - i * 0.055)
			_blok(tas.lightened(0.05), 0.36, 0.22, 0.28, 0.0, -0.16, 1.155)
			_blok(KOYU, 0.09, 0.14, 0.03, 0.0, -0.015, 1.155)
			_kesik(_renk(1, Color("#A8604A")), 0.34, 0.2, 0.42, 0.0, -0.18, 1.375)
		"caracol":
			_blok(tas.darkened(0.08), 1.7, 0.24, 1.1, 0.0, -0.2)
			_blok(tas, 1.36, 0.24, 0.86, 0.0, -0.26, 0.24)
			_blok(tas.lightened(0.04), 0.96, 0.24, 0.62, 0.0, -0.3, 0.48)
			for i: int in 8:
				_blok(tas.lightened(0.14), 0.42, 0.09 * (i + 1), 0.07, 0.0, 0.44 - i * 0.07)
			_blok(tas.lightened(0.1), 0.4, 0.26, 0.26, 0.0, -0.34, 0.72)
			_blok(KOYU, 0.1, 0.16, 0.03, 0.0, -0.2, 0.72)
			_kesik(tas, 0.36, 0.24, 0.2, 0.0, -0.36, 0.98)
			for x: float in [-0.56, 0.56]:
				_blok(tas.lightened(0.08), 0.28, 0.2, 0.22, x, -0.3, 0.48)
				_blok(KOYU, 0.07, 0.12, 0.03, x, -0.18, 0.48)
				_kesik(tas, 0.26, 0.18, 0.12, x, -0.3, 0.68)
		_:
			for i: int in 4:
				var en: float = 1.72 - i * 0.36
				_kesik(tas.lightened(0.03 * (i % 2)), en, en - 0.2, 0.23, 0.0, -0.06, i * 0.23)
			for i: int in 9:
				_blok(tas.lightened(0.16), 0.3, 0.102 * (i + 1), 0.085, 0.0, 0.8 - i * 0.078)
			_blok(tas.darkened(0.1), 0.34, 0.07, 0.34, 0.0, -0.06, 0.92)
			for x: float in [-0.86, 0.86]:
				_kesik(tas.darkened(0.05), 0.34, 0.24, 0.12, x, 0.66)
				_kesik(tas, 0.22, 0.14, 0.12, x, 0.66, 0.12)
			DogaModelleri.kaktus(_t, Vector3(-1.0, 0.0, -0.62), 0.7)
			DogaModelleri.kaktus(_t, Vector3(1.02, 0.0, -0.55), 0.85)
			return
	for k: Array in [[-0.95, 0.4, 0.85], [0.95, 0.35, 0.95], [-0.88, -0.6, 1.05], [0.9, -0.55, 1.0], [-0.6, 0.72, 0.6],
			[0.66, 0.7, 0.62]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#3F7A3C"))


## Dağın sivri burnunda gemi pruvası gibi yükselen kale.
func _dag_burnu() -> void:
	var tas: Color = _renk(0, Color("#A08B6E"))
	_t.silindir(Color("#5F8A4A"), 1.05, 0.52, 0.72, Vector3(-0.05, 0.36, -0.12), Vector3(0.0, 0.2, 0.0), 9)
	_t.silindir(Color("#527A40"), 0.55, 0.16, 0.45, Vector3(0.75, 0.22, 0.35), Vector3(0.0, 0.5, 0.0), 7)
	_blok(tas, 0.9, 0.56, 0.5, -0.12, -0.14, 0.62)
	_t.silindir(tas.lightened(0.04), 0.36, 0.33, 0.66, Vector3(0.42, 0.95, -0.14), Vector3(0.0, 0.0, 0.0), 4)
	_kule(tas.lightened(0.05), tas, 0.2, 0.72, -0.56, 0.06, 0.58, 0.0)
	_disler(tas.lightened(0.06), Vector2(-0.36, 0.1), Vector2(0.3, 0.1), 1.18, 5, 0.09)
	for i: int in 4:
		_kemerli(KOYU, 0.09, 0.14, -0.3 + i * 0.19, 0.115, 0.74)
		_kemerli(KOYU, 0.09, 0.14, -0.3 + i * 0.19, 0.115, 0.96)
	for x: float in [-0.2, 0.05]:
		_t.silindir(KOYU, 0.035, 0.03, 0.22, Vector3(x, 1.24, 0.14), Vector3(PI * 0.5, 0.0, 0.0), 8)
	DogaModelleri.palmiye(_t, Vector3(-0.96, 0.0, 0.62), 0.9)
	DogaModelleri.agac(_t, Vector3(0.98, 0.0, -0.55), 0.8, Color("#4E8A40"))


## Bembeyaz barok katedral: alçak çan kuleleri, çatısında kubbeler.
func _beyaz_katedral() -> void:
	_blok(Color("#C9C0AE"), 2.0, 0.07, 1.5, 0.0, 0.0)
	_blok(BEYAZ, 1.24, 0.6, 1.0, 0.0, -0.14, 0.07)
	_blok(BEYAZ.darkened(0.04), 1.3, 0.05, 1.06, 0.0, -0.14, 0.62)
	for x: float in [-0.52, 0.52]:
		_blok(BEYAZ, 0.36, 0.72, 0.36, x, 0.34, 0.07)
		_blok(BEYAZ, 0.28, 0.26, 0.28, x, 0.34, 0.79)
		_kemerli(KOYU, 0.11, 0.2, x, 0.485, 0.81)
		_t.kubbe(BEYAZ.darkened(0.03), 0.15, Vector3(x, 1.05, 0.34), Vector3(1.0, 0.9, 1.0))
		_koni(YALDIZ, 0.02, 0.12, x, 0.34, 1.17, 6)
		_sutunlar(BEYAZ.darkened(0.06), 2, x - 0.12, x + 0.12, 0.54, 0.5, 0.03, 0.07)
	_blok(BEYAZ, 0.6, 0.78, 0.2, 0.0, 0.38, 0.07)
	_t.cati(BEYAZ, Vector3(0.2, 0.2, 0.62), Vector3(0.0, 0.85, 0.38), Vector3(0.0, PI * 0.5, 0.0))
	_kemerli(AHSAP, 0.18, 0.36, 0.0, 0.485, 0.07)
	_kemerli(CAM, 0.12, 0.2, 0.0, 0.485, 0.52)
	for k: Vector2 in [Vector2(-0.38, -0.3), Vector2(0.0, -0.3), Vector2(0.38, -0.3), Vector2(-0.38, -0.02),
			Vector2(0.38, -0.02)]:
		_t.kubbe(BEYAZ.darkened(0.03), 0.13, Vector3(k.x, 0.67, k.y), Vector3(1.0, 0.8, 1.0))
	_boru(BEYAZ, 0.2, 0.2, 0.14, 0.0, -0.12, 0.67, 12)
	_t.kubbe(BEYAZ.darkened(0.03), 0.22, Vector3(0.0, 0.81, -0.12), Vector3(1.0, 0.95, 1.0))
	_koni(YALDIZ, 0.03, 0.14, 0.0, -0.12, 1.0, 6)
	DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, 0.62), 0.95)
	DogaModelleri.palmiye(_t, Vector3(0.98, 0.0, 0.62), 0.95)


## İki katlı kemerli revaklarıyla nehir kıyısında taş saray.
func _alcazar() -> void:
	var tas: Color = _renk(0, Color("#D8C29A"))
	_deniz(0.62)
	_blok(tas.darkened(0.1), 1.9, 0.1, 1.2, 0.0, -0.12)
	for yan: float in [-1.0, 1.0]:
		_blok(tas, 0.46, 0.78, 0.8, yan * 0.66, -0.16, 0.1)
		_pencereler(1, yan * 0.66 - 0.1, yan * 0.66 + 0.1, 0.245, 0.28, 0.12, 0.17, AHSAP)
		_pencereler(1, yan * 0.66 - 0.1, yan * 0.66 + 0.1, 0.245, 0.6, 0.12, 0.17, AHSAP)
		_blok(tas.lightened(0.08), 0.5, 0.05, 0.84, yan * 0.66, -0.16, 0.86)
	_blok(tas.darkened(0.04), 0.9, 0.78, 0.6, 0.0, -0.26, 0.1)
	for i: int in 5:
		_kemerli(KOYU, 0.13, 0.28, -0.32 + i * 0.16, 0.05, 0.12)
		_kemerli(KOYU, 0.13, 0.28, -0.32 + i * 0.16, 0.05, 0.5)
	_sutunlar(tas.lightened(0.1), 6, -0.4, 0.4, 0.12, 0.28, 0.022, 0.1)
	_sutunlar(tas.lightened(0.1), 6, -0.4, 0.4, 0.12, 0.28, 0.022, 0.49)
	_blok(tas.lightened(0.06), 0.88, 0.07, 0.2, 0.0, 0.1, 0.42)
	_blok(tas.lightened(0.06), 0.88, 0.07, 0.2, 0.0, 0.1, 0.81)
	_blok(KIREMIT, 0.92, 0.05, 0.86, 0.0, -0.16, 0.88)
	DogaModelleri.palmiye(_t, Vector3(-1.0, 0.0, 0.5), 1.0)
	DogaModelleri.palmiye(_t, Vector3(1.0, 0.0, 0.46), 1.1)
	_yelkenli(AHSAP, BEYAZ, 0.3, 0.77, 0.5, 0.1)


## Sarı-gri boyalı, ikiz kuleli dev ahşap katedral.
func _ahsap_katedral() -> void:
	var sari: Color = _renk(0, Color("#E6C66A"))
	var gri: Color = _renk(1, Color("#6E7F8C"))
	_blok(sari, 0.72, 0.56, 1.0, 0.0, -0.22)
	_t.cati(gri, Vector3(1.04, 0.36, 0.78), Vector3(0.0, 0.56, -0.22), Vector3(0.0, PI * 0.5, 0.0))
	for z: float in [-0.5, -0.22, 0.06]:
		_kemerli_yan(BEYAZ, 0.12, 0.3, 0.37, z, 0.14)
	for x: float in [-0.42, 0.42]:
		_blok(sari, 0.34, 0.92, 0.34, x, 0.34)
		_blok(BEYAZ, 0.37, 0.04, 0.37, x, 0.34, 0.44)
		_blok(BEYAZ, 0.37, 0.05, 0.37, x, 0.34, 0.88)
		_kemerli(gri.darkened(0.2), 0.13, 0.24, x, 0.515, 0.56)
		_kemerli(CAM, 0.12, 0.22, x, 0.515, 0.14)
		_kesik(gri, 0.36, 0.03, 0.62, x, 0.34, 0.93)
		_koni(YALDIZ, 0.02, 0.12, x, 0.34, 1.52, 6)
	_blok(sari, 0.5, 0.7, 0.24, 0.0, 0.34)
	_t.cati(sari, Vector3(0.24, 0.26, 0.5), Vector3(0.0, 0.7, 0.34), Vector3(0.0, PI * 0.5, 0.0))
	_t.silindir(BEYAZ, 0.12, 0.12, 0.03, Vector3(0.0, 0.62, 0.47), Vector3(PI * 0.5, 0.0, 0.0), 14)
	_t.silindir(Color("#A8483A"), 0.08, 0.08, 0.04, Vector3(0.0, 0.62, 0.475), Vector3(PI * 0.5, 0.0, 0.0), 12)
	_kemerli(AHSAP, 0.16, 0.32, 0.0, 0.47)
	DogaModelleri.palmiye(_t, Vector3(-0.96, 0.0, 0.56), 1.1)
	DogaModelleri.palmiye(_t, Vector3(0.96, 0.0, 0.5), 1.0)
	DogaModelleri.agac(_t, Vector3(-0.85, 0.0, -0.5), 0.95, Color("#4E8A40"))
	DogaModelleri.agac(_t, Vector3(0.88, 0.0, -0.55), 0.85, Color("#5C9A48"))
