class_name OzgunTesisModelleri
extends OzgunBinaModeli
## Özgün binalardan üretim tesisleri: madenler, barajlar, tarlalar, fabrikalar, limanlar (TASARIM.md 8p).
## Her işlev bir kalıptır; adı data/national.json → "bina" → "gorunum" → "kalip"ta geçer.


# --- Madenler -----------------------------------------------------------------------

## "dag" (galeri ağzı), "acik" (basamaklı ocak), "kule" (kuyu kulesi), "tuz" (yer altı tuz salonu).
## İlk renk cevherin, ikincisi toprağın rengidir.
func _maden() -> void:
	var cevher: Color = _renk(0, Color("#D9A441"))
	var toprak: Color = _renk(1, Color("#A3835C"))
	match _tip:
		"dag":
			DogaModelleri.dag(_t, Vector3(-0.42, 0.0, -0.42), 1.75, toprak, bool(_g.get("karli", false)))
			DogaModelleri.dag(_t, Vector3(0.6, 0.0, -0.56), 1.3, toprak.darkened(0.08), bool(_g.get("karli", false)))
			_t.silindir(toprak, 0.6, 0.36, 0.6, Vector3(-0.3, 0.3, 0.06), Vector3(0.0, 0.3, 0.0), 7)
			_blok(AHSAP, 0.09, 0.42, 0.09, -0.5, 0.56)
			_blok(AHSAP, 0.09, 0.42, 0.09, -0.12, 0.56)
			_blok(AHSAP, 0.54, 0.09, 0.11, -0.31, 0.56, 0.4)
			_blok(KOYU, 0.32, 0.4, 0.05, -0.31, 0.53)
			_ray(-0.31, 0.56, -0.31, 0.86)
			for k: Array in [[-0.72, 0.32, 0.24], [0.02, 0.36, 0.3], [-0.5, 0.1, 0.62], [0.3, -0.1, 0.5]]:
				_kristal(cevher, float(k[0]), float(k[2]) * 0.9, float(k[1]), 0.62)
			_vagon(cevher, -0.31, 0.74, PI * 0.5)
			_yigin(cevher, 0.42, 0.44, 0.26, 0.24)
			_yigin(cevher, 0.82, 0.24, 0.2, 0.18)
			_ev(AHSAP.lightened(0.15), Color("#5C4A3E"), 0.36, 0.22, 0.28, 0.16, 0.8, 0.62)
		"kule":
			_blok(METAL, 0.46, 0.06, 0.46, -0.32, -0.16)
			for sx: float in [-0.17, 0.17]:
				for sz: float in [-0.17, 0.17]:
					_t.cubuk(_renk(2, Color("#B8492F")), Vector3(-0.32 + sx, 0.0, -0.16 + sz),
							Vector3(-0.32 + sx * 0.55, 1.12, -0.16 + sz * 0.55), 0.06)
			for y: float in [0.3, 0.62, 0.92]:
				_blok(_renk(2, Color("#B8492F")), 0.36 - y * 0.16, 0.035, 0.36 - y * 0.16, -0.32, -0.16, y)
			_t.cubuk(_renk(2, Color("#B8492F")), Vector3(-0.32, 1.08, -0.1), Vector3(0.36, 0.1, 0.0), 0.06)
			for z: float in [-0.22, -0.1]:
				_t.halka(KOYU, 0.17, 0.022, Vector3(-0.32, 1.2, z), Vector3(PI * 0.5, 0.0, 0.0))
				for a: int in 3:
					_t.kutu(METAL, Vector3(0.32, 0.015, 0.015), Vector3(-0.32, 1.2, z), Vector3(0.0, 0.0, a * PI / 3.0))
			_ev(Color("#C9BBA0"), METAL, 0.56, 0.34, 0.46, 0.18, 0.46, -0.32)
			_blok(TUGLA, 0.13, 0.86, 0.13, 0.86, -0.5)
			_duman(Color("#C9C6C0"), 0.86, -0.5, 0.96, 0.8)
			# Bant ve cevher yığınları.
			_t.cubuk(METAL, Vector3(-0.12, 0.42, 0.1), Vector3(0.52, 0.66, 0.42), 0.09)
			_t.cubuk(METAL, Vector3(0.44, 0.0, 0.38), Vector3(0.44, 0.6, 0.38), 0.05)
			_yigin(cevher, 0.62, 0.46, 0.34, 0.34)
			match str(_g.get("yaninda", "")):
				"kulce":
					for i: int in 6:
						var kat: int = 0 if i < 3 else (1 if i < 5 else 2)
						var sira: int = i if i < 3 else (i - 3 if i < 5 else 0)
						_kesik(YALDIZ, 0.17, 0.12, 0.09, -0.92 + sira * 0.19 + kat * 0.095, 0.46, kat * 0.09)
				"rulo":
					for i: int in 3:
						_t.halka(cevher.lightened(0.1), 0.12, 0.06, Vector3(-0.86 + i * 0.27, 0.06, 0.48))
						_t.halka(cevher, 0.12, 0.06, Vector3(-0.86 + i * 0.27, 0.17, 0.48))
				_:
					_yigin(cevher.darkened(0.12), -0.72, 0.5, 0.28, 0.24)
			_ray(-1.05, 0.76, 0.3, 0.76)
			for i: int in 3:
				_vagon(cevher, -0.74 + i * 0.36, 0.76, 0.0)
			if bool(_g.get("karli", false)):
				_blok(KAR, 0.6, 0.03, 0.5, 0.46, -0.32, 0.52)
				DogaModelleri.cam(_t, Vector3(-0.95, 0.0, -0.5), 0.95, Color("#355E3D"), true)
				DogaModelleri.cam(_t, Vector3(0.98, 0.0, 0.1), 0.7, Color("#3E6B45"), true)
			else:
				DogaModelleri.agac(_t, Vector3(-0.95, 0.0, -0.5), 0.85, Color("#6F9A48"))
		"tuz":
			# Kesit: üstte kule, altta kristal salon ve avize.
			_blok(toprak, 2.2, 0.72, 1.3, 0.0, -0.22)
			_blok(CIM, 2.2, 0.05, 1.3, 0.0, -0.22, 0.72)
			_blok(cevher.darkened(0.14), 1.66, 0.6, 0.05, 0.0, 0.42, 0.05)
			_blok(cevher.darkened(0.05), 1.7, 0.04, 0.42, 0.0, 0.62)
			for i: int in 5:
				_t.kemer(cevher.darkened(0.3), 0.2, 0.36, Vector3(-0.64 + i * 0.32, 0.08, 0.455))
			for x: float in [-0.78, -0.48, -0.16, 0.16, 0.48, 0.78]:
				_blok(cevher, 0.06, 0.6, 0.06, x, 0.46, 0.05)
			_kristal(cevher, -0.92, 0.0, 0.62, 0.9)
			_kristal(cevher, 0.92, 0.0, 0.66, 1.0)
			_kristal(cevher, 0.66, 0.0, 0.76, 0.6)
			for i: int in 8:
				var a: float = TAU * i / 8.0
				_t.kure(Color("#FFE08A"), 0.024, Vector3(cos(a) * 0.17, 0.42, 0.62 + sin(a) * 0.1))
				_t.kure(Color("#FFE08A"), 0.02, Vector3(cos(a) * 0.09, 0.35, 0.62 + sin(a) * 0.06))
			_t.cubuk(YALDIZ, Vector3(0.0, 0.42, 0.62), Vector3(0.0, 0.7, 0.5), 0.02)
			_ev(Color("#E3D7BF"), KIREMIT, 0.5, 0.28, 0.4, 0.2, -0.56, -0.3, 0.76)
			for sx: float in [-0.13, 0.13]:
				for sz: float in [-0.13, 0.13]:
					_t.cubuk(METAL, Vector3(0.36 + sx, 0.76, -0.26 + sz),
							Vector3(0.36 + sx * 0.5, 1.42, -0.26 + sz * 0.5), 0.05)
			_t.halka(KOYU, 0.13, 0.02, Vector3(0.36, 1.46, -0.24), Vector3(PI * 0.5, 0.0, 0.0))
			DogaModelleri.agac(_t, Vector3(0.9, 0.76, -0.4), 0.55, Color("#5C8A3C"))
		_:
			# "acik": içe doğru alçalan basamaklı ocak, kamyon ve kepçe; "yaninda" ülkeye özgü ayrıntıdır.
			_t.it(Vector3(-0.2, 0.0, -0.12), Vector3.ZERO, Vector3(1.0, 1.0, 0.76))
			for i: int in 4:
				var dis: float = 1.0 - i * 0.2
				var renk: Color = toprak.lightened(0.06 - i * 0.05).lerp(cevher, 0.13 * i)
				_t.cember_duvar(renk, dis - 0.21 if i < 3 else 0.02, dis, 0.46 - i * 0.12, Vector3.ZERO, 20)
			_t.cek()
			for k: Array in [[-0.34, -0.12, 0.6], [-0.04, -0.22, 0.52], [-0.2, 0.06, 0.45]]:
				_kristal(cevher, float(k[0]), 0.1, float(k[1]), float(k[2]))
			_damperli(cevher, Vector3(-0.62, 0.34, 0.12), 0.9, 0.5)
			_damperli(cevher, Vector3(0.56, 0.0, 0.68), -0.15, 0.95)
			_kepce(Vector3(-0.86, 0.0, 0.72), 0.2, 0.8)
			_yigin(cevher, 0.92, -0.52, 0.2, 0.22)
			match str(_g.get("yaninda", "")):
				"gemi":
					_t.kutu(SU, Vector3(0.44, 0.03, 1.78), Vector3(0.93, 0.0, 0.0))
					_blok(Color("#2F4A6B"), 0.24, 0.14, 0.8, 0.96, -0.1)
					_t.kutu(Color("#2F4A6B"), Vector3(0.17, 0.14, 0.17), Vector3(0.96, 0.07, 0.3),
							Vector3(0.0, PI * 0.25, 0.0))
					_blok(BEYAZ, 0.2, 0.22, 0.16, 0.96, -0.4, 0.14)
					for z: float in [-0.18, 0.04, 0.24]:
						_t.kure(cevher, 0.1, Vector3(0.96, 0.15, z), Vector3(1.0, 0.7, 1.0))
				"elmas":
					for k: Array in [[0.9, 0.0, 1.0], [0.72, 0.28, 0.7], [1.0, 0.34, 0.6]]:
						_elmas(Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
				"varil":
					for i: int in 6:
						var x: float = 0.82 + (i % 2) * 0.19
						var z: float = -0.12 + floorf(i / 2.0) * 0.2
						_boru(YALDIZ, 0.08, 0.08, 0.19, x, z, 0.0, 12)
						_boru(KOYU, 0.083, 0.083, 0.03, x, z, 0.08, 12)
				"tren":
					_ray(0.92, -0.8, 0.92, 0.42)
					for i: int in 3:
						_vagon(cevher, 0.92, -0.12 + i * 0.32 - 0.1, PI * 0.5)
				"orman":
					for k: Array in [[0.82, -0.1, 0.95], [1.02, 0.24, 0.8], [-1.0, -0.66, 1.0], [0.62, -0.72, 0.9]]:
						DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#3F7A3C"))
				"kulce":
					# Öküz gönü biçimli bakır külçeler.
					for i: int in 4:
						_t.it(Vector3(0.88, 0.03 + i * 0.05, 0.1), Vector3(0.0, 0.12 * i, 0.0))
						_blok(cevher, 0.24, 0.045, 0.32, 0.0, 0.0)
						for sx: float in [-1.0, 1.0]:
							for sz: float in [-1.0, 1.0]:
								_t.kutu(cevher, Vector3(0.09, 0.045, 0.09), Vector3(sx * 0.13, 0.022, sz * 0.17),
										Vector3(0.0, PI * 0.25, 0.0))
						_t.cek()
					DogaModelleri.agac(_t, Vector3(0.98, 0.0, 0.52), 0.55, Color("#8A9A6A"))


func _elmas(yer: Vector3, o: float) -> void:
	_t.it(yer, Vector3(0.0, 0.3, 0.25), Vector3.ONE * o)
	_t.silindir(Color("#BDEBF7"), 0.02, 0.17, 0.2, Vector3(0.0, 0.12, 0.0), Vector3.ZERO, 8)
	_t.silindir(Color("#E4F8FD"), 0.17, 0.1, 0.08, Vector3(0.0, 0.26, 0.0), Vector3.ZERO, 8)
	_t.cek()


func _kristal(renk: Color, x: float, y: float, z: float, o: float) -> void:
	for k: Array in [[0.0, 0.0, 0.0, 0.3], [0.09, 0.03, -0.35, 0.22], [-0.09, 0.02, 0.4, 0.2]]:
		_t.it(Vector3(x + float(k[0]) * o, y, z + float(k[1]) * o), Vector3(0.0, 0.4, float(k[2])), Vector3.ONE * o)
		_t.silindir(renk.lightened(0.1), 0.06, 0.05, float(k[3]) * 0.7, Vector3(0.0, float(k[3]) * 0.35, 0.0),
				Vector3.ZERO, 5)
		_t.silindir(renk.lightened(0.25), 0.05, 0.0, float(k[3]) * 0.3, Vector3(0.0, float(k[3]) * 0.85, 0.0),
				Vector3.ZERO, 5)
		_t.cek()


func _yigin(renk: Color, x: float, z: float, r: float, boy: float, y: float = 0.0) -> void:
	_koni(renk, r, boy, x, z, y, 9)
	for i: int in 4:
		var a: float = TAU * i / 4.0 + 0.5
		_t.kure(renk.lightened(0.15), r * 0.16, Vector3(x + cos(a) * r * 0.62, y + boy * 0.36, z + sin(a) * r * 0.62))


func _ray(x0: float, z0: float, x1: float, z1: float) -> void:
	var yon: Vector2 = Vector2(x1 - x0, z1 - z0)
	var dik: Vector2 = yon.orthogonal().normalized() * 0.065
	for k: float in [-1.0, 1.0]:
		_t.cubuk(METAL, Vector3(x0 + dik.x * k, 0.025, z0 + dik.y * k), Vector3(x1 + dik.x * k, 0.025, z1 + dik.y * k),
				0.02)
	for i: int in int(yon.length() / 0.12) + 1:
		var n: Vector2 = Vector2(x0, z0) + yon.normalized() * (0.05 + i * 0.12)
		_t.cubuk(AHSAP, Vector3(n.x - dik.x * 1.5, 0.01, n.y - dik.y * 1.5),
				Vector3(n.x + dik.x * 1.5, 0.01, n.y + dik.y * 1.5), 0.03)


func _vagon(yuk: Color, x: float, z: float, donus: float, y: float = 0.03) -> void:
	_t.it(Vector3(x, y, z), Vector3(0.0, donus, 0.0))
	_blok(METAL, 0.28, 0.13, 0.18, 0.0, 0.0, 0.05)
	_blok(yuk, 0.24, 0.05, 0.14, 0.0, 0.0, 0.16)
	_t.kure(yuk, 0.07, Vector3(0.0, 0.19, 0.0), Vector3(1.5, 0.7, 1.0))
	for sx: float in [-0.09, 0.09]:
		_t.silindir(KOYU, 0.045, 0.045, 0.2, Vector3(sx, 0.045, 0.0), Vector3(PI * 0.5, 0.0, 0.0), 8)
	_t.cek()


func _damperli(yuk: Color, yer: Vector3, donus: float, o: float) -> void:
	_t.it(yer, Vector3(0.0, donus, 0.0), Vector3.ONE * o)
	for sx: float in [-0.15, 0.14]:
		for sz: float in [-0.11, 0.11]:
			_t.silindir(KOYU, 0.085, 0.085, 0.08, Vector3(sx, 0.085, sz), Vector3(PI * 0.5, 0.0, 0.0), 10)
	_blok(YALDIZ, 0.46, 0.09, 0.2, 0.0, 0.0, 0.1)
	_blok(YALDIZ, 0.13, 0.15, 0.22, 0.17, 0.0, 0.18)
	_blok(CAM, 0.02, 0.08, 0.18, 0.24, 0.0, 0.23)
	_t.kutu(YALDIZ.darkened(0.12), Vector3(0.32, 0.12, 0.28), Vector3(-0.09, 0.27, 0.0), Vector3(0.0, 0.0, 0.12))
	_t.kure(yuk, 0.12, Vector3(-0.09, 0.33, 0.0), Vector3(1.25, 0.6, 1.0))
	_t.cek()


func _kepce(yer: Vector3, donus: float, o: float) -> void:
	_t.it(yer, Vector3(0.0, donus, 0.0), Vector3.ONE * o)
	for sz: float in [-0.1, 0.1]:
		_blok(KOYU, 0.36, 0.1, 0.08, 0.0, sz)
	_blok(YALDIZ, 0.28, 0.16, 0.24, -0.03, 0.0, 0.11)
	_blok(CAM, 0.1, 0.1, 0.12, 0.06, 0.05, 0.27)
	_t.cubuk(YALDIZ, Vector3(0.08, 0.22, -0.05), Vector3(0.34, 0.5, -0.05), 0.05)
	_t.cubuk(YALDIZ, Vector3(0.34, 0.5, -0.05), Vector3(0.52, 0.2, -0.05), 0.04)
	_blok(METAL, 0.12, 0.1, 0.13, 0.52, -0.05, 0.1)
	_t.cek()


# --- Petrol ve gaz ------------------------------------------------------------------

## Sondaj kuleleri: "deniz" iskeleyle bağlı, "irmak" palmiyeli kıyıda.
func _kuleler() -> void:
	var denizde: bool = _tip != "irmak"
	if denizde:
		_t.kutu(SU.darkened(0.1), Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
		_blok(AHSAP, 2.2, 0.04, 0.16, 0.0, 0.12, 0.12)
		for i: int in 8:
			_blok(AHSAP, 0.04, 0.14, 0.12, -1.0 + i * 0.29, 0.12)
	else:
		_deniz(0.5, Color("#5C93A0"))
	for k: Array in [[-0.68, -0.32, 1.0], [0.06, -0.22, 1.18], [0.72, -0.4, 0.92],
			[-0.3, 0.42 if denizde else 0.26, 0.8]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var o: float = float(k[2])
		var y: float = 0.0
		if denizde:
			for sx: float in [-0.2, 0.2]:
				for sz: float in [-0.16, 0.16]:
					_blok(METAL, 0.045, 0.18, 0.045, x + sx * o, z + sz * o)
			_blok(AHSAP.lightened(0.1), 0.52 * o, 0.04, 0.44 * o, x, z, 0.16)
			y = 0.2
		_sondaj(x, z, y, o)
	if denizde:
		_tekne(Color("#C9553F"), 0.62, 0.62, 0.72, 0.2)
		_blok(BEYAZ, 0.16, 0.12, 0.13, 0.54, 0.62, 0.1)
	else:
		for k: Array in [[0.98, 0.12, 1.1], [-1.0, 0.2, 0.95], [0.42, 0.3, 0.8]]:
			DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
		_boru(BEYAZ, 0.17, 0.17, 0.24, 0.98, -0.46, 0.0, 14)
		_boru(BEYAZ, 0.14, 0.14, 0.2, 0.98, -0.12, 0.0, 14)
		_tekne(METAL, 0.1, 0.72, 0.9, 0.0)


func _sondaj(x: float, z: float, y: float, o: float) -> void:
	var renk: Color = _renk(0, Color("#7F5A3C"))
	for i: int in 4:
		var y0: float = y + i * 0.27 * o
		var y1: float = y0 + 0.27 * o
		var r0: float = (0.17 - i * 0.034) * o
		var r1: float = (0.17 - (i + 1) * 0.034) * o
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_t.cubuk(renk, Vector3(x + sx * r0, y0, z + sz * r0), Vector3(x + sx * r1, y1, z + sz * r1), 0.034)
		_t.cubuk(renk.lightened(0.15), Vector3(x - r0, y0, z + r0), Vector3(x + r1, y1, z + r1), 0.02)
		_t.cubuk(renk.lightened(0.15), Vector3(x + r0, y0, z + r0), Vector3(x + r1, y1, z - r1), 0.02)
		_blok(renk, r1 * 2.3, 0.02, r1 * 2.3, x, z, y1)
	_blok(METAL, 0.13 * o, 0.09 * o, 0.13 * o, x, z, y + 1.08 * o)
	_boru(KOYU, 0.02, 0.02, 1.0 * o, x, z, y, 6)


## Çölde at başı pompalar, boru hattı ve depolama tankları.
func _at_basi() -> void:
	for k: Array in [[-0.62, 0.34, 1.0, 0.18], [0.16, 0.5, 0.84, -0.2], [-0.42, -0.42, 0.8, 0.1]]:
		var o: float = float(k[2])
		_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3(0.0, 0.25, 0.0), Vector3.ONE * o)
		_blok(TAS, 0.8, 0.05, 0.24, 0.0, 0.0)
		for sz: float in [-0.08, 0.08]:
			_t.cubuk(_renk(0, Color("#2F6DB0")), Vector3(-0.12, 0.05, sz * 1.5), Vector3(0.0, 0.56, sz * 0.3), 0.05)
			_t.cubuk(_renk(0, Color("#2F6DB0")), Vector3(0.12, 0.05, sz * 1.5), Vector3(0.0, 0.56, sz * 0.3), 0.05)
		_t.it(Vector3(0.0, 0.58, 0.0), Vector3(0.0, 0.0, float(k[3])))
		_t.kutu(_renk(1, Color("#E3B34C")), Vector3(0.9, 0.07, 0.07), Vector3.ZERO)
		_t.kutu(_renk(1, Color("#E3B34C")), Vector3(0.13, 0.3, 0.09), Vector3(0.46, 0.0, 0.0))
		_t.kutu(KOYU, Vector3(0.12, 0.16, 0.12), Vector3(-0.42, -0.06, 0.0))
		_t.cek()
		_t.cubuk(METAL, Vector3(0.5, 0.05, 0.0), Vector3(0.5, 0.52 + sin(float(k[3])) * 0.4, 0.0), 0.02)
		_blok(METAL, 0.18, 0.18, 0.18, -0.34, 0.0, 0.05)
		_t.cek()
	for k: Array in [[0.62, -0.5, 0.23], [0.98, -0.2, 0.2], [0.98, 0.26, 0.16]]:
		_boru(BEYAZ, float(k[2]), float(k[2]), 0.3, float(k[0]), float(k[1]), 0.0, 16)
		_boru(BEYAZ.darkened(0.06), float(k[2]) * 1.02, float(k[2]) * 0.2, 0.06, float(k[0]), float(k[1]), 0.3, 16)
	_t.cubuk(METAL, Vector3(-1.1, 0.07, 0.04), Vector3(0.6, 0.07, -0.3), 0.05)
	_t.cubuk(METAL, Vector3(-0.3, 0.07, 0.5), Vector3(-0.2, 0.07, -0.14), 0.04)
	_boru(METAL, 0.03, 0.025, 0.72, 0.24, -0.62, 0.0, 8)
	_koni(Color("#F08A24"), 0.07, 0.24, 0.24, -0.62, 0.72, 6)
	_koni(Color("#FFD25A"), 0.04, 0.15, 0.25, -0.61, 0.73, 6)
	_koni(Color("#EBD49C"), 0.24, 0.1, 0.72, 0.6, 0.0, 9)


## Damıtma kuleleri, küre tanklar ve alev bacası.
func _rafineri() -> void:
	if _tip == "delta":
		_deniz(0.56, Color("#5C93A0"))
	_blok(Color("#B9B1A1"), 2.0, 0.04, 1.2, 0.0, -0.14)
	for k: Array in [[-0.72, -0.4, 0.09, 1.1], [-0.46, -0.44, 0.075, 1.4], [-0.24, -0.4, 0.09, 0.9],
			[-0.6, -0.1, 0.07, 0.72]]:
		var r: float = float(k[2])
		_boru(CELIK, r, r, float(k[3]), float(k[0]), float(k[1]), 0.04, 12)
		_t.kubbe(CELIK, r, Vector3(float(k[0]), 0.04 + float(k[3]), float(k[1])), Vector3(1.0, 0.7, 1.0))
		for i: int in 3:
			_boru(_renk(0, Color("#D9622F")), r * 1.12, r * 1.12, 0.03, float(k[0]), float(k[1]),
					float(k[3]) * (0.3 + i * 0.27), 12)
	for i: int in 3:
		_t.cubuk(METAL, Vector3(-0.72, 0.3 + i * 0.2, -0.38), Vector3(-0.2, 0.34 + i * 0.2, -0.4), 0.03)
	for k: Array in [[0.14, -0.42], [0.54, -0.42]]:
		_t.kure(BEYAZ, 0.17, Vector3(float(k[0]), 0.3, float(k[1])))
		for a: int in 4:
			_t.cubuk(METAL, Vector3(float(k[0]) + cos(a * 1.57 + 0.8) * 0.17, 0.0,
					float(k[1]) + sin(a * 1.57 + 0.8) * 0.17), Vector3(float(k[0]) + cos(a * 1.57 + 0.8) * 0.15, 0.3,
					float(k[1]) + sin(a * 1.57 + 0.8) * 0.15), 0.025)
	for k: Array in [[0.02, 0.12, 0.2], [0.44, 0.12, 0.2], [0.84, 0.1, 0.18]]:
		_boru(BEYAZ, float(k[2]), float(k[2]), 0.24, float(k[0]), float(k[1]), 0.04, 16)
		_boru(_renk(1, Color("#3E8A5C")), float(k[2]) * 1.02, float(k[2]) * 1.02, 0.05, float(k[0]), float(k[1]), 0.14,
				16)
	for z: float in [0.32, 0.37]:
		_t.cubuk(METAL, Vector3(-0.95, 0.12, z), Vector3(0.95, 0.12, z), 0.03)
	for i: int in 6:
		_blok(METAL, 0.03, 0.12, 0.12, -0.85 + i * 0.34, 0.345)
	_boru(METAL, 0.035, 0.025, 1.24, 0.94, -0.56, 0.0, 8)
	_koni(Color("#F08A24"), 0.09, 0.3, 0.94, -0.56, 1.24, 7)
	_koni(Color("#FFD25A"), 0.05, 0.2, 0.95, -0.55, 1.25, 6)
	_blok(BEYAZ, 0.34, 0.2, 0.26, -0.62, 0.16, 0.04)
	_pencereler(3, -0.76, -0.48, 0.295, 0.11, 0.06, 0.07)
	if _tip == "delta":
		for k: Array in [[-0.92, 0.5, 0.62], [-0.55, 0.52, 0.52], [0.7, 0.52, 0.6]]:
			DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#3F7A3C"))
		_tekne(AHSAP, 0.1, 0.74, 0.62, 0.1)
	else:
		_blok(Color("#DDBE82").darkened(0.2), 2.2, 0.02, 0.22, 0.0, 0.62)
		_damperli(BEYAZ, Vector3(0.24, 0.02, 0.62), 0.0, 0.74)


## Kubbeli gaz depoları, iskele ve gaz gemisi.
func _gaz() -> void:
	_deniz(0.1)
	for k: Array in [[-0.74, -0.42], [-0.2, -0.46], [0.34, -0.42]]:
		_boru(BEYAZ, 0.24, 0.24, 0.34, float(k[0]), float(k[1]), 0.0, 18)
		_t.kubbe(BEYAZ, 0.24, Vector3(float(k[0]), 0.34, float(k[1])), Vector3(1.0, 0.5, 1.0))
		_boru(_renk(0, Color("#7A1F3D")), 0.245, 0.245, 0.05, float(k[0]), float(k[1]), 0.2, 18)
	_boru(CELIK, 0.07, 0.07, 0.74, 0.74, -0.5, 0.0, 10)
	_boru(CELIK, 0.06, 0.06, 0.96, 0.94, -0.44, 0.0, 10)
	_t.cubuk(METAL, Vector3(-0.8, 0.1, -0.12), Vector3(0.98, 0.1, -0.12), 0.05)
	_blok(TAS, 0.16, 0.12, 0.5, -0.62, 0.3)
	_t.cubuk(METAL, Vector3(-0.62, 0.12, 0.5), Vector3(-0.44, 0.46, 0.52), 0.04)
	# Küre tanklı gemi.
	_blok(_renk(0, Color("#7A1F3D")), 1.36, 0.14, 0.34, 0.14, 0.58, -0.01)
	_blok(KOYU, 1.38, 0.05, 0.35, 0.14, 0.58, 0.12)
	_t.kutu(_renk(0, Color("#7A1F3D")), Vector3(0.24, 0.14, 0.24), Vector3(0.82, 0.06, 0.58),
			Vector3(0.0, PI * 0.25, 0.0))
	for i: int in 4:
		_t.kubbe(BEYAZ, 0.15, Vector3(-0.1 + i * 0.29, 0.17, 0.58), Vector3(1.0, 1.05, 1.0))
	_blok(BEYAZ, 0.22, 0.34, 0.3, -0.4, 0.58, 0.16)
	_pencereler(3, -0.5, -0.3, 0.735, 0.4, 0.045, 0.05)
	_blok(_renk(0, Color("#7A1F3D")), 0.09, 0.14, 0.1, -0.46, 0.58, 0.5)


## Açık denizde sondaj platformu ve helikopter pisti.
func _platform() -> void:
	_t.kutu(SU.darkened(0.12), Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
	for sx: float in [-0.42, 0.42]:
		for sz: float in [-0.3, 0.3]:
			_boru(_renk(0, Color("#E3A72F")), 0.085, 0.085, 0.56, -0.1 + sx, -0.06 + sz, 0.0, 10)
			_boru(BEYAZ, 0.13, 0.13, 0.02, -0.1 + sx, -0.06 + sz, 0.015, 12)
	for y: float in [0.16, 0.4]:
		_t.cubuk(_renk(0, Color("#E3A72F")), Vector3(-0.52, y, 0.24), Vector3(0.32, 0.56 - y, 0.24), 0.04)
		_t.cubuk(_renk(0, Color("#E3A72F")), Vector3(0.32, y, 0.24), Vector3(0.32, 0.56 - y, -0.36), 0.04)
	_blok(METAL, 1.16, 0.1, 0.86, -0.1, -0.06, 0.55)
	_blok(BEYAZ, 0.44, 0.34, 0.36, -0.4, -0.26, 0.65)
	_pencereler(4, -0.58, -0.22, -0.075, 0.76, 0.06, 0.07)
	_pencereler(4, -0.58, -0.22, -0.075, 0.88, 0.06, 0.07)
	_sondaj(0.14, -0.2, 0.65, 0.92)
	_t.silindir(Color("#3E7F5C"), 0.26, 0.26, 0.04, Vector3(-0.72, 0.72, 0.26), Vector3.ZERO, 16)
	_t.silindir(BEYAZ, 0.17, 0.17, 0.045, Vector3(-0.72, 0.72, 0.26), Vector3.ZERO, 16)
	_t.silindir(Color("#3E7F5C"), 0.13, 0.13, 0.05, Vector3(-0.72, 0.72, 0.26), Vector3.ZERO, 16)
	_blok(Color("#C9402B"), 0.2, 0.17, 0.2, 0.32, 0.22, 0.65)
	_t.cubuk(METAL, Vector3(0.4, 0.62, -0.1), Vector3(0.98, 1.0, -0.2), 0.05)
	_koni(Color("#F08A24"), 0.08, 0.26, 1.0, -0.2, 1.0, 6)
	_koni(Color("#FFD25A"), 0.045, 0.16, 1.01, -0.19, 1.01, 6)
	_t.cubuk(_renk(0, Color("#E3A72F")), Vector3(0.3, 0.65, 0.3), Vector3(0.62, 1.06, 0.48), 0.05)
	_t.cubuk(KOYU, Vector3(0.62, 1.05, 0.48), Vector3(0.62, 0.4, 0.48), 0.012)
	_tekne(Color("#2F6DB0"), 0.62, 0.62, 0.7, 0.12)
	_blok(BEYAZ, 0.16, 0.14, 0.13, 0.72, 0.6, 0.1)


## Kuyuları denizin altında olan yüzer petrol gemisi.
func _petrol_gemisi() -> void:
	_t.kutu(SU.darkened(0.16), Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
	var govde: Color = _renk(0, Color("#B8332B"))
	_blok(govde, 1.62, 0.26, 0.46, -0.04, -0.04)
	_t.kutu(govde, Vector3(0.33, 0.26, 0.33), Vector3(0.78, 0.13, -0.04), Vector3(0.0, PI * 0.25, 0.0))
	_blok(BEYAZ, 1.64, 0.04, 0.48, -0.04, -0.04, 0.26)
	_blok(BEYAZ, 0.3, 0.52, 0.42, -0.7, -0.04, 0.28)
	for y: float in [0.4, 0.54, 0.68]:
		_pencereler(4, -0.83, -0.57, 0.175, y, 0.045, 0.06)
	_t.silindir(Color("#3E7F5C"), 0.2, 0.2, 0.03, Vector3(-0.92, 0.62, -0.04), Vector3.ZERO, 14)
	_t.silindir(BEYAZ, 0.12, 0.12, 0.035, Vector3(-0.92, 0.62, -0.04), Vector3.ZERO, 14)
	for k: Array in [[-0.36, 0.3, "#D9A441"], [-0.08, 0.24, "#6C7680"], [0.18, 0.34, "#D9622F"],
			[0.44, 0.26, "#6C7680"]]:
		_blok(Color(str(k[2])), 0.2, float(k[1]), 0.3, float(k[0]), -0.04, 0.3)
		_boru(CELIK, 0.05, 0.05, float(k[1]) + 0.16, float(k[0]) + 0.06, 0.02, 0.3, 8)
	_t.cubuk(METAL, Vector3(0.62, 0.3, -0.04), Vector3(1.0, 1.02, -0.1), 0.05)
	_koni(Color("#F08A24"), 0.09, 0.28, 1.01, -0.1, 1.02, 6)
	_koni(Color("#FFD25A"), 0.05, 0.18, 1.02, -0.09, 1.03, 6)
	_t.cubuk(YALDIZ, Vector3(0.0, 0.3, 0.12), Vector3(0.2, 0.92, 0.2), 0.045)
	for i: int in 5:
		_t.cubuk(YALDIZ.darkened(0.2), Vector3(-0.2 + i * 0.12, 0.02, 0.22), Vector3(-0.5 + i * 0.26, 0.02, 0.66),
				0.028)
	for i: int in 5:
		_boru(YALDIZ, 0.05, 0.05, 0.05, -0.5 + i * 0.26, 0.66, 0.0, 8)
	_tekne(Color("#E3A72F"), 0.72, 0.56, 0.52, 0.3)
	for d: Vector2 in [Vector2(-0.85, 0.5), Vector2(0.4, 0.42), Vector2(-0.3, -0.6), Vector2(0.7, -0.62)]:
		_t.kutu(SU.lightened(0.5), Vector3(0.24, 0.012, 0.03), Vector3(d.x, 0.02, d.y))


# --- Fabrikalar ---------------------------------------------------------------------

## "dokuma" (jüt balyaları), "traktor", "otomobil", "konserve".
func _fabrika() -> void:
	var duvar: Color = _renk(0, TUGLA)
	var cati: Color = _renk(1, Color("#8A97A0"))
	_blok(Color("#B9B1A1"), 2.2, 0.03, 1.7, 0.0, 0.0)
	_blok(duvar, 1.56, 0.44, 0.78, -0.2, -0.38)
	for i: int in 4:
		_t.it(Vector3(-0.79 + i * 0.39, 0.44, -0.38))
		_t.kutu(cati, Vector3(0.43, 0.035, 0.8), Vector3(0.0, 0.1, 0.0), Vector3(0.0, 0.0, 0.5))
		_t.kutu(CAM.lightened(0.25), Vector3(0.02, 0.2, 0.76), Vector3(0.19, 0.1, 0.0))
		_t.cati(duvar, Vector3(0.76, 0.2, 0.36), Vector3(0.0, 0.0, 0.0), Vector3(0.0, PI * 0.5, 0.0))
		_t.cek()
	_pencereler(6, -0.92, 0.36, 0.015, 0.2, 0.13, 0.14, CAM)
	_blok(KOYU, 0.3, 0.3, 0.03, 0.42, 0.015, 0.03)
	match _tip:
		"traktor":
			_blok(duvar.darkened(0.1), 0.14, 1.06, 0.14, 0.84, -0.52)
			_duman(Color("#D4D2CC"), 0.84, -0.52, 1.14, 0.8)
			for i: int in 3:
				_traktor(Vector3(-0.72 + i * 0.6, 0.03, 0.44), -0.25, 1.0 if i != 1 else 1.12)
		"otomobil":
			_blok(BEYAZ, 0.5, 0.62, 0.52, 0.82, -0.44)
			_pencereler(4, 0.62, 1.02, -0.165, 0.2, 0.08, 0.1)
			_pencereler(4, 0.62, 1.02, -0.165, 0.4, 0.08, 0.1)
			var renkler: Array[Color] = [Color("#C9402B"), Color("#2F6DB0"), Color("#E3B34C"), BEYAZ, Color("#3E8A5C"),
					Color("#6C7680"), Color("#D9622F"), Color("#8A63A8")]
			for i: int in 8:
				_otomobil(Vector3(-0.8 + (i % 4) * 0.46, 0.03, 0.28 + floorf(i / 4.0) * 0.34), renkler[i])
		"konserve":
			_boru(TUGLA, 0.1, 0.075, 1.3, 0.8, -0.56, 0.0, 12)
			_boru(BEYAZ, 0.08, 0.08, 0.05, 0.8, -0.56, 1.2, 12)
			_duman(Color("#D4D2CC"), 0.8, -0.56, 1.4, 0.8)
			for k: Array in [[-0.66, 0.42], [-0.36, 0.5], [-0.5, 0.64]]:
				_boru(CELIK, 0.13, 0.13, 0.2, float(k[0]), float(k[1]), 0.03, 14)
				_boru(Color("#C9402B"), 0.133, 0.133, 0.12, float(k[0]), float(k[1]), 0.07, 14)
				_boru(YALDIZ, 0.135, 0.135, 0.025, float(k[0]), float(k[1]), 0.12, 14)
			DogaModelleri.sigir(_t, Vector3(0.24, 0.03, 0.44), 0.62, Color("#8A4A34"))
			DogaModelleri.sigir(_t, Vector3(0.72, 0.03, 0.6), 0.62, Color("#3A2E2A"))
			for i: int in 6:
				_blok(BEYAZ, 0.03, 0.2, 0.03, 0.02 + i * 0.2, 0.8)
			_blok(BEYAZ, 1.06, 0.03, 0.025, 0.52, 0.8, 0.14)
		_:
			# "dokuma": altın sarısı jüt balyaları ve asılı kumaşlar.
			_blok(duvar.darkened(0.1), 0.14, 1.06, 0.14, 0.84, -0.52)
			_duman(Color("#D4D2CC"), 0.84, -0.52, 1.14, 0.8)
			for i: int in 5:
				_t.silindir(Color("#D9B65A"), 0.1, 0.1, 0.24, Vector3(-0.92 + (i % 3) * 0.21 + (0.1 if i > 2 else 0.0),
						0.13 + (0.17 if i > 2 else 0.0), 0.4), Vector3(PI * 0.5, 0.0, 0.0), 12)
			for x: float in [-0.14, 0.62]:
				_blok(AHSAP, 0.03, 0.42, 0.03, x, 0.42)
			_blok(AHSAP, 0.8, 0.025, 0.025, 0.24, 0.42, 0.4)
			for i: int in 5:
				_blok([Color("#C9402B"), Color("#E3B34C"), Color("#3E8A5C"), Color("#2F6DB0"), Color("#D96BA0")][i],
						0.12, 0.3, 0.02, -0.04 + i * 0.14, 0.42, 0.11)
			_tekne(AHSAP, 0.86, 0.66, 0.5, 0.2)
			DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, 0.74), 0.7)


func _traktor(yer: Vector3, donus: float, o: float) -> void:
	var renk: Color = _renk(2, Color("#2F7FB5"))
	_t.it(yer, Vector3(0.0, donus, 0.0), Vector3.ONE * o)
	for sz: float in [-0.13, 0.13]:
		_t.silindir(KOYU, 0.15, 0.15, 0.09, Vector3(-0.12, 0.15, sz), Vector3(PI * 0.5, 0.0, 0.0), 12)
		_t.silindir(renk.lightened(0.4), 0.07, 0.07, 0.1, Vector3(-0.12, 0.15, sz), Vector3(PI * 0.5, 0.0, 0.0), 8)
		_t.silindir(KOYU, 0.08, 0.08, 0.07, Vector3(0.2, 0.08, sz), Vector3(PI * 0.5, 0.0, 0.0), 10)
	_blok(renk, 0.3, 0.13, 0.15, 0.13, 0.0, 0.13)
	_blok(renk, 0.2, 0.09, 0.2, -0.1, 0.0, 0.17)
	_blok(CAM, 0.17, 0.15, 0.17, -0.1, 0.0, 0.26)
	_blok(renk, 0.2, 0.03, 0.2, -0.1, 0.0, 0.41)
	_boru(KOYU, 0.015, 0.015, 0.13, 0.17, 0.0, 0.26, 6)
	_t.cek()


func _otomobil(yer: Vector3, renk: Color) -> void:
	_t.it(yer, Vector3(0.0, -0.2, 0.0))
	for sx: float in [-0.1, 0.1]:
		_t.silindir(KOYU, 0.045, 0.045, 0.19, Vector3(sx, 0.045, 0.0), Vector3(PI * 0.5, 0.0, 0.0), 8)
	_blok(renk, 0.36, 0.08, 0.17, 0.0, 0.0, 0.04)
	_blok(CAM, 0.19, 0.07, 0.15, -0.02, 0.0, 0.12)
	_blok(renk, 0.15, 0.015, 0.15, -0.02, 0.0, 0.185)
	_t.cek()


## Yonga fabrikası: temiz beyaz bloklar, mavi ışık, önde dev yonga.
func _cip() -> void:
	_blok(Color("#C9CFD4"), 2.2, 0.03, 1.7, 0.0, 0.0)
	_blok(Color("#EEF2F5"), 1.44, 0.6, 0.66, -0.22, -0.42)
	_blok(Color("#3FB0D9"), 1.46, 0.05, 0.68, -0.22, -0.42, 0.4)
	_blok(Color("#DCE3E8"), 0.5, 0.82, 0.62, 0.7, -0.4)
	_blok(CAM, 0.36, 0.5, 0.03, 0.7, -0.08, 0.18)
	for i: int in 9:
		_blok(CAM, 0.1, 0.16, 0.03, -0.86 + i * 0.15, -0.085, 0.16)
	for i: int in 5:
		_blok(METAL, 0.17, 0.1, 0.17, -0.8 + i * 0.27, -0.44, 0.6)
		_boru(KOYU, 0.06, 0.06, 0.02, -0.8 + i * 0.27, -0.44, 0.7, 10)
	for i: int in 3:
		_boru(BEYAZ, 0.05, 0.05, 0.26, 0.56 + i * 0.14, -0.5, 0.82, 8)
	_t.it(Vector3(-0.2, 0.03, 0.42), Vector3(0.0, 0.0, 0.0))
	_blok(Color("#2F7F5C"), 0.92, 0.04, 0.62, 0.0, 0.0)
	_blok(Color("#23272F"), 0.4, 0.09, 0.4, 0.0, 0.0, 0.04)
	_blok(CELIK, 0.24, 0.02, 0.24, 0.0, 0.0, 0.13)
	for i: int in 5:
		for yan: float in [-1.0, 1.0]:
			_blok(YALDIZ, 0.12, 0.025, 0.03, yan * 0.26, -0.15 + i * 0.075, 0.045)
			_blok(YALDIZ, 0.03, 0.025, 0.1, -0.15 + i * 0.075, yan * 0.25, 0.045)
	_t.cek()
	for k: Array in [[0.6, 0.36], [0.94, 0.5], [0.66, 0.68]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), 0.5, Color("#5C9A48"))


## Kızaktaki dev gemi ve köprülü vinç.
func _tersane() -> void:
	_deniz(0.58)
	_blok(Color("#B9B1A1"), 2.26, 0.05, 1.42, 0.0, -0.14)
	var govde: Color = _renk(0, Color("#B8432F"))
	_blok(govde, 1.44, 0.2, 0.44, -0.06, -0.04, 0.1)
	_blok(Color("#2F4A6B"), 1.46, 0.22, 0.46, -0.06, -0.04, 0.3)
	_t.kutu(govde, Vector3(0.32, 0.2, 0.32), Vector3(0.68, 0.2, -0.04), Vector3(0.0, PI * 0.25, 0.0))
	_t.kutu(Color("#2F4A6B"), Vector3(0.335, 0.22, 0.335), Vector3(0.68, 0.41, -0.04), Vector3(0.0, PI * 0.25, 0.0))
	_blok(BEYAZ, 0.26, 0.42, 0.4, -0.6, -0.04, 0.52)
	for y: float in [0.62, 0.76]:
		_pencereler(4, -0.72, -0.48, 0.165, y, 0.04, 0.06)
	_blok(YALDIZ, 0.1, 0.14, 0.12, -0.66, -0.04, 0.94)
	var yukler: Array[Color] = [Color("#D9622F"), Color("#3E8A5C"), Color("#2F6DB0"), Color("#E3B34C"),
			Color("#C9402B"), Color("#8A97A0")]
	for i: int in 6:
		_blok(yukler[i], 0.24, 0.12, 0.17, -0.26 + (i % 3) * 0.26, -0.13 + floorf(i / 3.0) * 0.19, 0.52)
	# Köprülü vinç.
	var vinc: Color = _renk(1, Color("#D9A441"))
	for sz: float in [-0.62, 0.42]:
		for sx: float in [-0.14, 0.14]:
			_t.cubuk(vinc, Vector3(0.24 + sx * 1.5, 0.05, sz), Vector3(0.24 + sx * 0.6, 1.36, sz), 0.07)
	_blok(vinc, 0.26, 0.17, 1.4, 0.24, -0.1, 1.34)
	_blok(BEYAZ, 0.2, 0.1, 0.2, 0.24, 0.0, 1.24)
	for sx: float in [-0.05, 0.05]:
		_t.cubuk(KOYU, Vector3(0.24 + sx, 1.24, 0.0), Vector3(0.24 + sx, 0.86, 0.0), 0.012)
	_blok(Color("#C9402B"), 0.24, 0.12, 0.17, 0.24, 0.0, 0.74)
	_ev(BEYAZ, Color("#2F6DB0"), 0.46, 0.3, 0.34, 0.14, -0.86, -0.62, 0.05)
	_tekne(Color("#E3B34C"), -0.6, 0.74, 0.5, 0.05)


# --- Tarım --------------------------------------------------------------------------

## Tarla ve bahçeler: "cay", "gul", "muz", "seker", "vanilya", "kahve".
func _tarla() -> void:
	match _tip:
		"cay":
			for i: int in 6:
				var y: float = i * 0.085
				_blok(Color("#7C9A4A"), 2.2, 0.085, 1.5 - i * 0.24, 0.0, -0.1 - i * 0.12, y)
				for k: int in 9:
					_t.kure(Color("#4F8A3A").lightened(0.06 * ((k + i) % 2)), 0.12,
							Vector3(-0.96 + k * 0.24, y + 0.1, 0.56 - i * 0.24), Vector3(1.05, 0.62, 0.72))
			_ev(BEYAZ, Color("#8A97A0"), 0.8, 0.36, 0.34, 0.2, 0.42, -0.62, 0.5)
			_pencereler(5, 0.08, 0.76, -0.44, 0.7, 0.08, 0.08, CAM)
			DogaModelleri.palmiye(_t, Vector3(-0.8, 0.5, -0.6), 0.85)
			DogaModelleri.palmiye(_t, Vector3(-0.42, 0.5, -0.7), 0.7)
			for k: Vector2 in [Vector2(-0.5, 0.72), Vector2(0.3, 0.74)]:
				_boru(SAZ, 0.07, 0.09, 0.13, k.x, k.y, 0.0, 9)
				_t.kure(Color("#6FA24E"), 0.08, Vector3(k.x, 0.14, k.y), Vector3(1.0, 0.6, 1.0))
		"gul":
			DogaModelleri.dag(_t, Vector3(-0.55, 0.0, -0.66), 1.1, Color("#6B8A6E"), false)
			DogaModelleri.dag(_t, Vector3(0.24, 0.0, -0.7), 0.95, Color("#5F7F66"), false)
			for i: int in 5:
				_blok(Color("#7A5A3C"), 2.2, 0.02, 0.16, 0.0, 0.76 - i * 0.22)
				for k: int in 10:
					_t.kure(Color("#4E8A40"), 0.085, Vector3(-0.99 + k * 0.22, 0.07, 0.76 - i * 0.22),
							Vector3(1.1, 0.9, 0.9))
					_t.kure(Color("#E87FA6").lightened(0.1 * ((k + i) % 3)), 0.045,
							Vector3(-1.02 + k * 0.22, 0.15, 0.79 - i * 0.22))
			_ev(BEYAZ, KIREMIT, 0.5, 0.3, 0.34, 0.2, 0.78, -0.5)
			_boru(Color("#C77B3F"), 0.13, 0.13, 0.2, 0.28, -0.44, 0.0, 12)
			_t.kubbe(Color("#C77B3F"), 0.13, Vector3(0.28, 0.2, -0.44), Vector3(1.0, 1.0, 1.0))
			_t.cubuk(Color("#C77B3F"), Vector3(0.28, 0.34, -0.44), Vector3(0.52, 0.18, -0.4), 0.035)
		"muz":
			for i: int in 3:
				for k: int in 5:
					DogaModelleri.muz(_t, Vector3(-0.94 + k * 0.42 + 0.1 * (i % 2), 0.0, -0.62 + i * 0.36), 0.78)
			_ray(-1.1, 0.5, 1.1, 0.5)
			for i: int in 4:
				_vagon(Color("#F0C93C"), -0.5 + i * 0.36, 0.5, 0.0)
			_t.it(Vector3(-0.92, 0.03, 0.5))
			_blok(_renk(0, Color("#2F7F5C")), 0.34, 0.16, 0.2, 0.0, 0.0, 0.05)
			_blok(_renk(0, Color("#2F7F5C")), 0.13, 0.17, 0.2, -0.1, 0.0, 0.2)
			_boru(KOYU, 0.03, 0.04, 0.12, 0.1, 0.0, 0.2, 8)
			_t.cek()
			for k: int in 3:
				_blok(AHSAP.lightened(0.15), 0.2, 0.13, 0.17, 0.2 + k * 0.3, 0.76)
				_t.kure(Color("#F0C93C"), 0.07, Vector3(0.2 + k * 0.3, 0.15, 0.76), Vector3(1.3, 0.7, 1.0))
		"seker":
			for i: int in 5:
				for k: int in 8:
					var x: float = -1.0 + k * 0.17
					var z: float = 0.74 - i * 0.19
					_t.cubuk(Color("#8FB04A"), Vector3(x, 0.0, z), Vector3(x + 0.02, 0.4, z), 0.03)
					_t.cubuk(Color("#6E9A3C"), Vector3(x, 0.32, z), Vector3(x + 0.1, 0.46, z + 0.03), 0.025)
					_t.cubuk(Color("#6E9A3C"), Vector3(x, 0.34, z), Vector3(x - 0.09, 0.48, z - 0.02), 0.025)
			_ev(_renk(0, Color("#E3B34C")), Color("#A8492F"), 0.86, 0.4, 0.56, 0.26, 0.42, -0.5)
			_boru(TUGLA, 0.11, 0.08, 1.24, 0.96, -0.6, 0.0, 12)
			_boru(BEYAZ, 0.09, 0.09, 0.05, 0.96, -0.6, 1.1, 12)
			_duman(Color("#D4D2CC"), 0.96, -0.6, 1.34, 0.8)
			for i: int in 5:
				_t.cubuk(Color("#A9B85A"), Vector3(0.5, 0.05 + floorf(i / 3.0) * 0.06, 0.3 + (i % 3) * 0.07),
						Vector3(0.92, 0.05 + floorf(i / 3.0) * 0.06, 0.34 + (i % 3) * 0.07), 0.05)
			_yigin(BEYAZ, 0.66, 0.68, 0.17, 0.17)
			DogaModelleri.palmiye(_t, Vector3(-0.3, 0.0, -0.62), 1.15)
			DogaModelleri.palmiye(_t, Vector3(-0.72, 0.0, -0.56), 1.0)
		"vanilya":
			for i: int in 4:
				for k: int in 6:
					var x: float = -0.98 + k * 0.23
					var z: float = 0.72 - i * 0.3
					_blok(AHSAP, 0.04, 0.42, 0.04, x, z)
					_t.kure(Color("#4E8A40"), 0.08, Vector3(x, 0.4, z), Vector3(1.1, 0.8, 1.0))
					_t.kure(Color("#5F9A48"), 0.06, Vector3(x + 0.03, 0.22, z + 0.03))
					_t.kure(Color("#F3E7A8"), 0.035, Vector3(x + 0.05, 0.42, z + 0.05))
			for x: float in [0.62]:
				_blok(AHSAP, 0.62, 0.03, 0.4, x, 0.46, 0.14)
				for sx: float in [-0.26, 0.26]:
					for sz: float in [-0.16, 0.16]:
						_blok(AHSAP, 0.03, 0.14, 0.03, x + sx, 0.46 + sz)
				for i: int in 9:
					_t.cubuk(Color("#3A2418"), Vector3(x - 0.26 + i * 0.065, 0.18, 0.32),
							Vector3(x - 0.24 + i * 0.065, 0.18, 0.6), 0.028)
			_ev(Color("#C9764F"), SAZ, 0.5, 0.36, 0.36, 0.3, 0.7, -0.42)
			DogaModelleri.palmiye(_t, Vector3(0.24, 0.0, -0.66), 1.2)
			DogaModelleri.palmiye(_t, Vector3(1.02, 0.0, 0.0), 1.0)
		_:
			# "kahve": yamaçta kırmızı meyveli sıralar, renkli çiftlik evi.
			DogaModelleri.dag(_t, Vector3(-0.7, 0.0, -0.66), 1.25, Color("#5F8A5C"), false)
			DogaModelleri.dag(_t, Vector3(0.0, 0.0, -0.72), 1.45, Color("#547F58"), false)
			DogaModelleri.dag(_t, Vector3(0.72, 0.0, -0.68), 1.15, Color("#5F8A5C"), false)
			for i: int in 4:
				for k: int in 7:
					var x: float = -1.0 + k * 0.2
					var z: float = 0.74 - i * 0.24
					_t.kure(Color("#3F7A3C"), 0.095, Vector3(x, 0.1, z), Vector3(1.0, 1.2, 1.0))
					_t.kure(Color("#C9402B"), 0.026, Vector3(x + 0.05, 0.14, z + 0.075))
					_t.kure(Color("#C9402B"), 0.026, Vector3(x - 0.03, 0.09, z + 0.09))
			_ev(BEYAZ, KIREMIT, 0.66, 0.32, 0.42, 0.22, 0.68, -0.14)
			_blok(_renk(0, Color("#C9402B")), 0.68, 0.09, 0.44, 0.68, -0.14)
			for x: float in [0.42, 0.68, 0.94]:
				_blok(_renk(0, Color("#C9402B")), 0.03, 0.26, 0.03, x, 0.17)
			_t.kutu(KIREMIT, Vector3(0.72, 0.03, 0.2), Vector3(0.68, 0.28, 0.16), Vector3(0.3, 0.0, 0.0))
			_blok(Color("#A3774C"), 0.52, 0.03, 0.3, 0.66, 0.52)
			_blok(Color("#6B432B"), 0.46, 0.04, 0.24, 0.66, 0.52)
			for k: Vector2 in [Vector2(0.34, 0.74), Vector2(0.5, 0.78)]:
				_t.kure(Color("#D9C08A"), 0.09, Vector3(k.x, 0.09, k.y), Vector3(0.85, 1.1, 0.85))


## Basamak basamak sulanan pirinç tarlaları.
func _teras() -> void:
	var yesil: Color = _renk(0, Color("#7DB04A"))
	for i: int in 7:
		var r: float = 1.12 - i * 0.135
		_t.it(Vector3(-0.1 + i * 0.05, 0.0, -0.12 - i * 0.035), Vector3(0.0, 0.2 * i, 0.0), Vector3(1.0, 1.0, 0.72))
		_boru(Color("#8A6A44"), r, r * 0.97, 0.12, 0.0, 0.0, i * 0.12, 13)
		_t.silindir(yesil.lightened(0.06 * (i % 2)) if i % 3 != 1 else Color("#8FC4CF"), r * 0.95, r * 0.95, 0.03,
				Vector3(0.0, 0.125 + i * 0.12, 0.0), Vector3.ZERO, 13)
		_t.cek()
	for k: Array in [[-0.5, 0.42, 0.24], [0.52, 0.3, 0.36], [0.02, 0.16, 0.6]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var y: float = float(k[2])
		for sx: float in [-0.08, 0.08]:
			for sz: float in [-0.07, 0.07]:
				_blok(AHSAP, 0.025, 0.12, 0.025, x + sx, z + sz, y)
		_blok(AHSAP.lightened(0.1), 0.2, 0.09, 0.18, x, z, y + 0.11)
		_kesik(SAZ, 0.34, 0.03, 0.24, x, z, y + 0.19)
	for k: Array in [[0.98, -0.62, 1.0], [-1.0, -0.62, 1.05], [0.2, -0.24, 0.62]]:
		DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0 if absf(float(k[0])) > 0.5 else 0.82, float(k[1])),
				float(k[2]))
	# Mandasıyla çiftçi.
	DogaModelleri.sigir(_t, Vector3(-0.72, 0.02, 0.68), 0.5, Color("#55504A"))
	_blok(Color("#C9402B"), 0.06, 0.13, 0.06, -0.98, 0.7, 0.06)
	_koni(SAZ, 0.1, 0.07, -0.98, 0.7, 0.22, 8)


## Damla sulamalı sıralar, kemer seralar ve su deposu.
func _sera() -> void:
	for i: int in 3:
		var z: float = -0.6 + i * 0.34
		_t.silindir(Color("#DDEFF2"), 0.15, 0.15, 0.92, Vector3(-0.56, 0.06, z), Vector3(0.0, 0.0, PI * 0.5), 12)
		for k: int in 5:
			_t.silindir(CELIK, 0.156, 0.156, 0.02, Vector3(-0.98 + k * 0.21, 0.06, z), Vector3(0.0, 0.0, PI * 0.5), 12)
		_blok(Color("#6FB04A"), 0.03, 0.12, 0.2, -0.09, z)
	for i: int in 6:
		var z: float = 0.76 - i * 0.24
		_blok(Color("#A3774C"), 1.02, 0.03, 0.14, 0.5, z)
		_t.cubuk(KOYU, Vector3(0.0, 0.05, z + 0.055), Vector3(1.02, 0.05, z + 0.055), 0.018)
		for k: int in 7:
			_t.kure(Color("#5FA045"), 0.065, Vector3(0.06 + k * 0.15, 0.08, z), Vector3(1.0, 1.0, 1.0))
			if k % 2 == i % 2:
				_t.kure(Color("#D9402B"), 0.028, Vector3(0.09 + k * 0.15, 0.12, z + 0.045))
	for k: int in 6:
		_t.kure(Color("#5FA045"), 0.07, Vector3(-0.98 + k * 0.17, 0.08, 0.62))
		_t.kure(Color("#F0A23A"), 0.03, Vector3(-0.95 + k * 0.17, 0.13, 0.66))
	_boru(METAL, 0.03, 0.03, 0.62, -0.02, -0.62, 0.0, 6)
	_boru(BEYAZ, 0.17, 0.17, 0.24, -0.02, -0.62, 0.6, 12)
	_koni(Color("#2F6DB0"), 0.19, 0.1, -0.02, -0.62, 0.84, 12)
	_t.cubuk(METAL, Vector3(-0.02, 0.05, -0.5), Vector3(-0.02, 0.05, 0.8), 0.035)
	DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, 0.36), 0.85)


## Kauçuk ağaçları, damla kapları ve ham kauçuk levhaları.
func _kaucuk() -> void:
	for i: int in 3:
		for k: int in 5:
			var x: float = -0.96 + k * 0.34
			var z: float = -0.64 + i * 0.42
			_boru(Color("#B9A78C"), 0.045, 0.035, 0.6, x, z, 0.0, 7)
			_t.kure(Color("#4E8A40").lightened(0.06 * ((i + k) % 2)), 0.2, Vector3(x, 0.74, z), Vector3(1.0, 0.8, 1.0))
			_t.cubuk(BEYAZ, Vector3(x - 0.04, 0.32, z + 0.045), Vector3(x + 0.04, 0.24, z + 0.045), 0.018)
			_t.silindir(Color("#8E5A38"), 0.03, 0.045, 0.06, Vector3(x + 0.03, 0.18, z + 0.07), Vector3.ZERO, 8)
	_ev(_renk(0, Color("#C9BBA0")), Color("#A8492F"), 0.6, 0.32, 0.42, 0.2, 0.74, -0.42)
	for x: float in [0.42, 1.0]:
		_blok(AHSAP, 0.03, 0.36, 0.03, x, 0.3)
	_blok(AHSAP, 0.62, 0.025, 0.025, 0.71, 0.3, 0.34)
	for i: int in 4:
		_blok(Color("#E3C98A"), 0.12, 0.24, 0.02, 0.5 + i * 0.14, 0.3, 0.11)
	for i: int in 3:
		_t.halka(KOYU, 0.1, 0.045, Vector3(0.62 + i * 0.05, 0.05 + i * 0.09, 0.62))
	_blok(Color("#A3774C"), 1.1, 0.02, 0.2, -0.4, 0.66)
	_damperli(BEYAZ, Vector3(-0.3, 0.02, 0.66), 0.0, 0.8)


## Kayalıkta günlük ağaçları, sepetlerde reçine.
func _buhur() -> void:
	DogaModelleri.dag(_t, Vector3(-0.62, 0.0, -0.6), 1.35, Color("#B08A62"), false)
	DogaModelleri.dag(_t, Vector3(0.36, 0.0, -0.66), 1.1, Color("#A37D58"), false)
	for k: Array in [[-0.72, 0.16, 0.95], [-0.16, -0.1, 1.05], [0.42, 0.06, 0.95], [0.86, -0.3, 0.85],
			[0.02, 0.42, 0.8]]:
		_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3(0.0, float(k[0]) * 3.0, 0.0), Vector3.ONE * float(k[2]))
		_boru(Color("#C9A98A"), 0.09, 0.05, 0.16, 0.0, 0.0, 0.0, 8)
		for i: int in 4:
			var a: float = TAU * i / 4.0
			var uc: Vector3 = Vector3(cos(a) * 0.2, 0.44 + 0.05 * (i % 2), sin(a) * 0.2)
			_t.cubuk(Color("#C9A98A"), Vector3(0.0, 0.12, 0.0), uc, 0.045)
			_t.kure(Color("#7F9A52"), 0.11, uc + Vector3(0.0, 0.04, 0.0), Vector3(1.2, 0.6, 1.2))
			_t.kure(Color("#F6E2A8"), 0.022, Vector3(cos(a) * 0.1, 0.26, sin(a) * 0.1))
		_t.cek()
	for k: Array in [[0.5, 0.56], [0.8, 0.5], [0.66, 0.74]]:
		_boru(SAZ, 0.09, 0.12, 0.13, float(k[0]), float(k[1]), 0.0, 10)
		_t.kure(Color("#F2D98A"), 0.1, Vector3(float(k[0]), 0.13, float(k[1])), Vector3(1.0, 0.6, 1.0))
	_boru(YALDIZ, 0.07, 0.04, 0.05, -0.5, 0.66, 0.0, 10)
	_boru(YALDIZ, 0.03, 0.08, 0.09, -0.5, 0.66, 0.05, 10)
	_duman(Color("#E3E0DA"), -0.5, 0.66, 0.24, 0.55)
	DogaModelleri.kaya(_t, Vector3(-0.96, 0.0, 0.66), 0.3, Color("#B08A62"))


## Rüzgâr pompalı, çitli büyük çiftlik: "sigir" ya da "koyun".
func _ciftlik() -> void:
	var koyunlu: bool = _tip == "koyun"
	_ev(_renk(0, BEYAZ), _renk(1, KIREMIT), 0.82, 0.32, 0.5, 0.24, -0.5, -0.5)
	for x: float in [-0.84, -0.5, -0.16]:
		_blok(BEYAZ, 0.04, 0.26, 0.04, x, -0.14)
	_t.kutu(_renk(1, KIREMIT), Vector3(0.92, 0.035, 0.24), Vector3(-0.5, 0.28, -0.16), Vector3(0.28, 0.0, 0.0))
	_ev(Color("#A8492F") if koyunlu else AHSAP.lightened(0.1), CELIK, 0.62, 0.36, 0.5, 0.28, 0.42, -0.52)
	# Su çeken rüzgâr gülü ve deposu.
	for sx: float in [-0.1, 0.1]:
		for sz: float in [-0.1, 0.1]:
			_t.cubuk(METAL, Vector3(0.92 + sx, 0.0, -0.1 + sz), Vector3(0.92 + sx * 0.2, 0.92, -0.1 + sz * 0.2), 0.028)
	for i: int in 8:
		_t.it(Vector3(0.92, 0.96, -0.04), Vector3(0.0, 0.0, TAU * i / 8.0))
		_t.kutu(CELIK, Vector3(0.17, 0.07, 0.012), Vector3(0.13, 0.0, 0.0), Vector3(0.4, 0.0, 0.0))
		_t.cek()
	_t.kutu(_renk(1, KIREMIT), Vector3(0.02, 0.13, 0.18), Vector3(0.92, 0.97, -0.26))
	_boru(TAS, 0.17, 0.17, 0.1, 0.9, 0.2, 0.0, 14)
	_boru(SU, 0.145, 0.145, 0.02, 0.9, 0.2, 0.095, 14)
	for i: int in 9:
		_blok(AHSAP, 0.035, 0.17, 0.035, -1.06 + i * 0.265, 0.82)
	for y: float in [0.06, 0.12]:
		_blok(AHSAP, 2.16, 0.018, 0.018, 0.0, 0.82, y)
	if koyunlu:
		for k: Array in [[-0.8, 0.3, 0.72], [-0.5, 0.5, 0.66], [-0.2, 0.26, 0.72], [0.1, 0.52, 0.66], [0.4, 0.3, 0.7],
				[-0.86, 0.62, 0.6], [0.6, 0.62, 0.62]]:
			_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3(0.0, float(k[0]) * 4.0, 0.0))
			DogaModelleri.koyun(_t, Vector3.ZERO, float(k[2]))
			_t.cek()
		for i: int in 3:
			_blok(BEYAZ.darkened(0.05), 0.17, 0.14, 0.14, 0.24 + i * 0.19, -0.14)
	else:
		var renkler: Array[Color] = [Color("#8A4A34"), Color("#2F2A28"), Color("#C9A06A"), Color("#8A4A34"),
				Color("#E3D7BF")]
		var i: int = 0
		for k: Array in [[-0.72, 0.34, 0.68], [-0.2, 0.52, 0.72], [0.34, 0.3, 0.66], [-0.76, 0.62, 0.6],
				[0.64, 0.58, 0.66]]:
			_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3(0.0, float(k[0]) * 1.5, 0.0))
			DogaModelleri.sigir(_t, Vector3.ZERO, float(k[2]), renkler[i])
			_t.cek()
			i += 1
	DogaModelleri.agac(_t, Vector3(-1.0, 0.0, -0.1), 0.85, Color("#8FA85A") if koyunlu else Color("#5C8A3C"))


## Çelik tahıl siloları ve biçerdöverli buğday tarlası.
func _silo() -> void:
	for k: Array in [[-0.78, -0.44, 0.26, 0.84], [-0.22, -0.5, 0.26, 0.98], [0.34, -0.44, 0.26, 0.84]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var r: float = float(k[2])
		var boy: float = float(k[3])
		_boru(CELIK, r, r, boy, x, z, 0.0, 16)
		_koni(CELIK.lightened(0.1), r * 1.06, 0.2, x, z, boy, 16)
		for i: int in 4:
			_boru(CELIK.darkened(0.12), r * 1.015, r * 1.015, 0.02, x, z, boy * (0.2 + i * 0.2), 16)
	_blok(_renk(0, Color("#2F6DB0")), 0.27, 1.34, 0.27, 0.78, -0.5)
	_blok(_renk(1, Color("#F0C24B")), 0.28, 0.3, 0.28, 0.78, -0.5, 0.62)
	_t.cati(METAL, Vector3(0.3, 0.13, 0.3), Vector3(0.78, 1.34, -0.5))
	_t.cubuk(METAL, Vector3(0.7, 1.26, -0.46), Vector3(-0.78, 1.0, -0.42), 0.06)
	for i: int in 5:
		for k: int in 12:
			_blok(Color("#E3BC4E").lightened(0.07 * ((i + k) % 2)), 0.15, 0.17, 0.11, -1.02 + k * 0.186,
					0.74 - i * 0.15)
	_t.it(Vector3(0.24, 0.0, 0.42), Vector3(0.0, 0.0, 0.0))
	_blok(Color("#C9A83E"), 0.9, 0.02, 0.32, -0.4, 0.0, 0.1)
	_blok(Color("#C9402B"), 0.4, 0.2, 0.24, 0.0, 0.0, 0.14)
	_blok(CAM, 0.12, 0.14, 0.2, 0.16, 0.0, 0.32)
	for sx: float in [-0.13, 0.13]:
		_t.silindir(KOYU, 0.09, 0.09, 0.28, Vector3(sx, 0.17, 0.0), Vector3(PI * 0.5, 0.0, 0.0), 10)
	_t.silindir(YALDIZ, 0.075, 0.075, 0.44, Vector3(0.32, 0.17, 0.0), Vector3(PI * 0.5, 0.0, 0.0), 6)
	_t.cek()


## Tepeye oyulmuş mahzende sıra sıra fıçılar, üstünde bağ.
func _mahzen() -> void:
	_blok(Color("#A3835C"), 2.2, 0.6, 1.2, 0.0, -0.26)
	_blok(CIM, 2.2, 0.05, 1.2, 0.0, -0.26, 0.6)
	_blok(_renk(0, Color("#D9C6A0")), 1.9, 0.56, 0.06, 0.0, 0.34)
	for i: int in 3:
		var x: float = -0.6 + i * 0.6
		_kemerli(KOYU, 0.5, 0.48, x, 0.37)
		for f: Array in [[-0.12, 0.09], [0.12, 0.09], [0.0, 0.27]]:
			_t.silindir(Color("#9A6238"), 0.095, 0.095, 0.2, Vector3(x + float(f[0]), float(f[1]), 0.44),
					Vector3(PI * 0.5, 0.0, 0.0), 12)
			_t.silindir(Color("#C98A5C"), 0.075, 0.075, 0.21, Vector3(x + float(f[0]), float(f[1]), 0.442),
					Vector3(PI * 0.5, 0.0, 0.0), 12)
			_t.halka(METAL, 0.095, 0.01, Vector3(x + float(f[0]), float(f[1]), 0.5), Vector3(PI * 0.5, 0.0, 0.0))
	for i: int in 4:
		for k: int in 6:
			var x: float = -0.98 + k * 0.26
			var z: float = 0.16 - i * 0.24
			_blok(AHSAP, 0.025, 0.24, 0.025, x, z, 0.65)
			_t.kure(Color("#5F9A3C"), 0.09, Vector3(x, 0.86, z), Vector3(1.3, 0.8, 0.8))
			_t.kure(_renk(1, Color("#7A2F6B")), 0.035, Vector3(x + 0.04, 0.8, z + 0.06), Vector3(0.9, 1.3, 0.9))
	_ev(BEYAZ, KIREMIT, 0.42, 0.26, 0.34, 0.18, 0.82, -0.42, 0.65)
	_blok(AHSAP, 0.34, 0.03, 0.22, 0.5, 0.72, 0.17)
	for sx: float in [-0.13, 0.13]:
		_blok(AHSAP, 0.03, 0.17, 0.18, 0.5 + sx, 0.72)
	_boru(Color("#3E6B3C"), 0.03, 0.03, 0.12, 0.42, 0.72, 0.2, 8)
	_boru(Color("#3E6B3C"), 0.012, 0.012, 0.06, 0.42, 0.72, 0.32, 6)
	_boru(Color("#B83A5C"), 0.03, 0.02, 0.05, 0.56, 0.72, 0.23, 8)


## Zeytin ağaçları arasında taş değirmen.
func _zeytin() -> void:
	var tas: Color = _renk(0, Color("#D9CBAA"))
	_blok(tas, 0.86, 0.5, 0.62, 0.42, -0.42)
	_t.kubbe(tas.lightened(0.06), 0.26, Vector3(0.24, 0.5, -0.42), Vector3(1.0, 0.7, 1.0))
	_t.kubbe(tas.lightened(0.06), 0.22, Vector3(0.66, 0.5, -0.42), Vector3(1.0, 0.7, 1.0))
	_kemerli(KOYU, 0.2, 0.34, 0.42, -0.11)
	_kemerli(Color("#3E7F9A"), 0.1, 0.16, 0.12, -0.11, 0.2)
	_kemerli(Color("#3E7F9A"), 0.1, 0.16, 0.72, -0.11, 0.2)
	# Taş değirmen.
	_boru(tas.darkened(0.12), 0.36, 0.34, 0.16, -0.2, 0.34, 0.0, 16)
	_boru(tas.darkened(0.25), 0.29, 0.29, 0.03, -0.2, 0.34, 0.15, 16)
	_t.silindir(tas.lightened(0.05), 0.19, 0.19, 0.12, Vector3(-0.06, 0.36, 0.34), Vector3(0.0, 0.0, PI * 0.5), 16)
	_t.cubuk(AHSAP, Vector3(-0.2, 0.36, 0.34), Vector3(0.36, 0.36, 0.34), 0.05)
	_boru(AHSAP, 0.035, 0.035, 0.44, -0.2, 0.34, 0.12, 6)
	for i: int in 6:
		_t.kure(Color("#5A6B2F"), 0.03, Vector3(-0.2 + cos(i * 1.05) * 0.2, 0.19, 0.34 + sin(i * 1.05) * 0.2))
	for k: Array in [[0.6, 0.5], [0.8, 0.62], [0.56, 0.72]]:
		_boru(Color("#B9704A"), 0.06, 0.085, 0.17, float(k[0]), float(k[1]), 0.0, 9)
		_boru(Color("#B9704A"), 0.04, 0.05, 0.05, float(k[0]), float(k[1]), 0.17, 9)
	for k: Array in [[-0.86, -0.5, 1.0], [-0.34, -0.58, 0.95], [-0.94, 0.16, 0.85], [0.98, 0.16, 0.8],
			[-0.72, 0.68, 0.7]]:
		_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3.ZERO, Vector3.ONE * float(k[2]))
		_t.cubuk(Color("#8A7860"), Vector3.ZERO, Vector3(0.05, 0.3, 0.0), 0.12)
		for y: Array in [[0.05, 0.46, 0.0, 0.22], [-0.12, 0.4, 0.08, 0.15], [0.2, 0.42, -0.06, 0.15]]:
			_t.kure(Color("#8A9A6A"), float(y[3]), Vector3(float(y[0]), float(y[1]), float(y[2])),
					Vector3(1.1, 0.8, 1.1))
		_t.cek()


# --- Su, enerji, ulaşım -------------------------------------------------------------

## Barajlar: "kemer", "dolgu", "payanda", "selale".
func _baraj() -> void:
	var beton: Color = _renk(0, Color("#C9C7BF"))
	var yamac: Color = _renk(1, Color("#7C9A5C"))
	if _tip == "selale":
		_blok(Color("#7A6A54"), 2.26, 0.78, 0.76, 0.0, -0.5)
		for k: Array in [[-0.98, 0.24], [-0.8, 0.16], [0.44, 0.2], [0.98, 0.14]]:
			_t.silindir(Color("#867660"), 0.24, 0.16, 0.74, Vector3(float(k[0]), 0.37, -0.12),
					Vector3(0.0, float(k[1]) * 5.0, 0.0), 6)
		_blok(yamac, 2.26, 0.05, 0.78, 0.0, -0.5, 0.77)
		_blok(SU, 0.9, 0.06, 0.78, -0.2, -0.5, 0.77)
		for i: int in 5:
			_t.kutu(Color("#E6F4FA").darkened(0.07 * (i % 2)), Vector3(0.17, 0.84, 0.07 + 0.03 * (i % 2)),
					Vector3(-0.56 + i * 0.18, 0.41, -0.06), Vector3(-0.08, 0.0, 0.0))
		_gol(-0.2, 0.4, 0.66, 0.66)
		for k: Vector2 in [Vector2(-0.56, 0.06), Vector2(-0.3, 0.12), Vector2(-0.04, 0.11), Vector2(0.18, 0.06)]:
			_t.kure(BEYAZ, 0.1, Vector3(k.x, 0.05, k.y), Vector3(1.2, 0.6, 1.0))
		_t.cubuk(METAL, Vector3(0.52, 0.8, -0.2), Vector3(0.62, 0.16, 0.42), 0.1)
		_t.cubuk(METAL, Vector3(0.66, 0.8, -0.2), Vector3(0.76, 0.16, 0.42), 0.1)
		_blok(BEYAZ, 0.52, 0.28, 0.32, 0.74, 0.52)
		_blok(Color("#C9402B"), 0.56, 0.05, 0.36, 0.74, 0.52, 0.28)
		_pencereler(3, 0.54, 0.94, 0.685, 0.12, 0.08, 0.1)
		for k: Array in [[-0.98, 0.42, 0.85], [-0.86, 0.72, 0.62], [0.98, 0.02, 0.8]]:
			DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#3F7A3C"))
		for k: Array in [[0.6, -0.6, 0.7], [0.92, -0.42, 0.6], [-0.92, -0.62, 0.7]]:
			DogaModelleri.agac(_t, Vector3(float(k[0]), 0.82, float(k[1])), float(k[2]), Color("#4E8A40"))
		return
	# İki yamaç ve arkada göl.
	for yan: float in [-1.0, 1.0]:
		_t.silindir(yamac, 0.62, 0.3, 0.98, Vector3(yan * 0.98, 0.49, -0.12), Vector3(0.0, 0.3 + yan * 0.2, 0.0), 7)
		_t.silindir(yamac.darkened(0.08), 0.42, 0.16, 0.7, Vector3(yan * 0.94, 0.35, 0.52), Vector3(0.0, 0.8, 0.0), 7)
	_blok(SU, 1.7, 0.6, 0.72, 0.0, -0.52)
	_t.kutu(SU, Vector3(0.62, 0.03, 0.9), Vector3(0.0, 0.0, 0.46))
	match str(_g.get("yaninda", "")):
		"kar":
			for k: Array in [[-0.86, -0.62, 1.7], [0.9, -0.64, 1.55]]:
				DogaModelleri.dag(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), yamac.darkened(0.1), true)
		"orman":
			for k: Array in [[-0.98, -0.5, 0.96], [0.98, -0.46, 0.96], [-0.9, 0.16, 0.8], [0.88, 0.2, 0.8]]:
				DogaModelleri.palmiye(_t, Vector3(float(k[0]), float(k[2]) * 0.78, float(k[1])), 0.62)
			_tekne(BEYAZ, -0.3, -0.6, 0.5, 0.2, 0.58)
	match _tip:
		"kemer":
			for i: int in 11:
				var a: float = lerpf(PI * 0.16, PI * 0.84, i / 10.0)
				_t.kutu(beton.darkened(0.04 * (i % 2)), Vector3(0.24, 0.86, 0.13),
						Vector3(cos(a) * 0.86, 0.42, -0.62 + sin(a) * 0.62), Vector3(0.0, PI * 0.5 - a, 0.0))
				_t.kutu(beton.lightened(0.1), Vector3(0.24, 0.05, 0.17),
						Vector3(cos(a) * 0.86, 0.87, -0.62 + sin(a) * 0.62), Vector3(0.0, PI * 0.5 - a, 0.0))
			for x: float in [-0.26, 0.0, 0.26]:
				_t.kutu(Color("#DDF0F7"), Vector3(0.1, 0.46, 0.05), Vector3(x, 0.24, 0.12), Vector3(-0.4, 0.0, 0.0))
				_t.kure(BEYAZ, 0.1, Vector3(x, 0.05, 0.28), Vector3(1.2, 0.6, 1.0))
		"dolgu":
			# Taş dolgu set ve yanında dolusavak.
			_t.it(Vector3(0.0, 0.0, -0.14))
			_t.cati(_renk(2, Color("#A8957A")), Vector3(1.66, 1.02, 1.0), Vector3.ZERO)
			_blok(Color("#D9D3C4"), 1.6, 0.05, 0.15, 0.0, 0.0, 0.86)
			for i: int in 3:
				_t.kutu(_renk(2, Color("#A8957A")).darkened(0.12), Vector3(1.5, 0.02, 0.05),
						Vector3(0.0, 0.2 + i * 0.22, 0.42 - i * 0.108), Vector3(1.1, 0.0, 0.0))
			_t.cek()
			_t.kutu(beton, Vector3(0.3, 0.05, 1.04), Vector3(0.52, 0.44, 0.14), Vector3(0.98, 0.0, 0.0))
			_t.kutu(Color("#DDF0F7"), Vector3(0.2, 0.055, 1.0), Vector3(0.52, 0.46, 0.15), Vector3(0.98, 0.0, 0.0))
			_blok(BEYAZ, 0.44, 0.22, 0.28, -0.3, 0.56)
			_blok(Color("#2F6DB0"), 0.48, 0.04, 0.32, -0.3, 0.56, 0.22)
			_pencereler(3, -0.46, -0.14, 0.705, 0.08, 0.07, 0.09)
			_t.cubuk(METAL, Vector3(-0.3, 0.26, 0.56), Vector3(-0.3, 0.72, 0.56), 0.03)
			_t.kutu(METAL, Vector3(0.3, 0.025, 0.025), Vector3(-0.3, 0.66, 0.56))
		_:
			# "payanda": boydan boya beyaz payandalar ve cebri borular.
			_blok(beton, 1.72, 0.8, 0.17, 0.0, -0.08)
			_blok(beton.lightened(0.1), 1.76, 0.07, 0.25, 0.0, -0.08, 0.8)
			for i: int in 9:
				var x: float = -0.76 + i * 0.19
				_t.kutu(beton.darkened(0.06), Vector3(0.05, 0.98, 0.1), Vector3(x, 0.4, 0.2), Vector3(-0.56, 0.0, 0.0))
				if i < 8:
					_t.silindir(BEYAZ, 0.06, 0.06, 0.86, Vector3(x + 0.095, 0.4, 0.17), Vector3(-0.56, 0.0, 0.0), 10)
			_blok(BEYAZ, 1.5, 0.17, 0.2, 0.0, 0.46)
			_pencereler(8, -0.7, 0.7, 0.565, 0.06, 0.09, 0.07)
			for x: float in [-0.5, 0.5]:
				_t.cubuk(Color("#C9402B"), Vector3(x, 0.86, -0.08), Vector3(x, 1.12, -0.08), 0.05)
				_t.cubuk(Color("#C9402B"), Vector3(x, 1.12, -0.12), Vector3(x, 1.12, 0.2), 0.05)
			_t.kutu(SU, Vector3(1.5, 0.03, 0.3), Vector3(0.0, 0.0, 0.7))
	for k: Array in [[-0.98, 0.76, 0.5], [0.96, 0.78, 0.46]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#4E8A40"))


## Trenler: "kopru" (çelik köprüde), "dag" (tırmanan buharlı), "cevher" (çölde uzun), "seker" (kamış yüklü).
func _tren_hatti() -> void:
	var lok: Color = _renk(0, Color("#2F7F5C"))
	match _tip:
		"kopru":
			_t.kutu(SU, Vector3(1.1, 0.03, 1.78), Vector3.ZERO)
			for x: float in [-0.52, 0.52]:
				_kesik(TAS, 0.27, 0.2, 0.46, x, 0.0)
			_blok(Color("#A3774C"), 0.5, 0.46, 0.7, -0.92, 0.0)
			_blok(Color("#A3774C"), 0.5, 0.46, 0.7, 0.92, 0.0)
			var celik: Color = _renk(1, Color("#8E4B36"))
			_blok(celik, 1.5, 0.06, 0.36, 0.0, 0.0, 0.44)
			for z: float in [-0.19, 0.19]:
				_blok(celik, 1.1, 0.045, 0.045, 0.0, z, 0.96)
				for i: int in 6:
					var x: float = -0.7 + i * 0.28
					_t.cubuk(celik, Vector3(x, 0.48, z), Vector3(clampf(x + (0.14 if i % 2 == 0 else -0.14), -0.55,
							0.55), 0.98, z), 0.035)
					_t.cubuk(celik, Vector3(x, 0.48, z), Vector3(clampf(x + (-0.14 if i % 2 == 0 else 0.14), -0.55,
							0.55), 0.98, z), 0.035)
			_t.it(Vector3(0.0, 0.5, 0.0))
			_lokomotif(lok, 0.62, 0.0, 1.0, false)
			for i: int in 3:
				_blok([Color("#D9A441"), Color("#C9553F"), Color("#D9A441")][i], 0.38, 0.2, 0.22, 0.14 - i * 0.44, 0.0,
						0.05)
				_pencereler(3, 0.0 - i * 0.44, 0.28 - i * 0.44, 0.115, 0.13, 0.07, 0.07)
			_t.cek()
			for k: Array in [[-0.92, 0.62, 0.7], [0.94, 0.6, 0.8], [-0.95, -0.6, 0.8], [0.9, -0.62, 0.75]]:
				DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
		"dag":
			DogaModelleri.dag(_t, Vector3(-0.3, 0.0, -0.5), 1.75, Color("#A87E58"), false)
			DogaModelleri.dag(_t, Vector3(0.62, 0.0, -0.56), 1.4, Color("#9C7450"), false)
			_t.it(Vector3(0.0, 0.0, 0.16), Vector3(0.0, 0.0, 0.17))
			_blok(TAS, 2.1, 0.26, 0.42, 0.0, 0.0, -0.02)
			for i: int in 5:
				_kemerli(KOYU, 0.2, 0.18, -0.8 + i * 0.4, 0.215)
			_t.it(Vector3(0.0, 0.24, 0.0))
			_ray(-1.0, 0.0, 1.0, 0.0)
			_lokomotif(lok, 0.5, 0.0, 1.0, true)
			for i: int in 2:
				_blok(_renk(1, Color("#A8492F")), 0.38, 0.2, 0.2, 0.02 - i * 0.44, 0.0, 0.05)
				_blok(BEYAZ, 0.4, 0.025, 0.22, 0.02 - i * 0.44, 0.0, 0.25)
				_pencereler(3, -0.12 - i * 0.44, 0.16 - i * 0.44, 0.105, 0.14, 0.07, 0.07)
			_t.cek()
			_t.cek()
			_t.kutu(KOYU, Vector3(0.05, 0.36, 0.3), Vector3(-1.04, 0.26, 0.16))
			for k: Array in [[-0.62, 0.7, 0.62], [0.2, 0.74, 0.55]]:
				DogaModelleri.kaktus(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
			DogaModelleri.kaya(_t, Vector3(0.86, 0.0, 0.66), 0.3, Color("#A87E58"))
		"cevher":
			for d: Array in [[-0.5, -0.44, 0.62, 0.24], [0.52, -0.5, 0.56, 0.19], [0.74, 0.62, 0.36, 0.12],
					[-0.72, 0.66, 0.34, 0.11]]:
				_t.it(Vector3(float(d[0]), 0.0, float(d[1])), Vector3.ZERO, Vector3(1.0, 1.0, 0.6))
				_koni(Color("#E6CB90"), float(d[2]), float(d[3]), 0.0, 0.0, 0.0, 12)
				_t.cek()
			for sira: int in 2:
				var z: float = 0.36 - sira * 0.5
				_ray(-1.1, z, 1.1, z)
				for i: int in 5 if sira == 0 else 6:
					var x: float = 0.36 - i * 0.36 if sira == 0 else 0.92 - i * 0.36
					_blok(Color("#7A3E2C"), 0.32, 0.17, 0.2, x, z, 0.07)
					_t.kure(_renk(1, Color("#5A3A34")), 0.1, Vector3(x, 0.25, z), Vector3(1.4, 0.6, 0.95))
					for sx: float in [-0.1, 0.1]:
						_t.silindir(KOYU, 0.04, 0.04, 0.2, Vector3(x + sx, 0.06, z), Vector3(PI * 0.5, 0.0, 0.0), 8)
			_blok(lok, 0.46, 0.26, 0.22, 0.8, 0.36, 0.07)
			_blok(YALDIZ, 0.47, 0.05, 0.23, 0.8, 0.36, 0.14)
			_blok(CAM, 0.03, 0.09, 0.18, 1.03, 0.36, 0.22)
			_blok(lok, 0.2, 0.07, 0.2, 0.72, 0.36, 0.33)
			for sx: float in [-0.14, 0.0, 0.14]:
				_t.silindir(KOYU, 0.045, 0.045, 0.22, Vector3(0.8 + sx, 0.06, 0.36), Vector3(PI * 0.5, 0.0, 0.0), 8)
		_:
			# "seker": dar hatta kamış yüklü küçük tren, iki yanı kamış tarlası.
			for i: int in 3:
				for k: int in 11:
					var x: float = -1.02 + k * 0.2
					for z: float in [-0.3 - i * 0.18, 0.74]:
						if z > 0.0 and i > 0:
							continue
						_t.cubuk(Color("#8FB04A"), Vector3(x, 0.0, z), Vector3(x + 0.02, 0.42, z), 0.03)
						_t.cubuk(Color("#6E9A3C"), Vector3(x, 0.34, z), Vector3(x + 0.1, 0.48, z + 0.03), 0.025)
						_t.cubuk(Color("#6E9A3C"), Vector3(x, 0.36, z), Vector3(x - 0.09, 0.5, z - 0.02), 0.025)
			_ray(-1.1, 0.2, 1.1, 0.2)
			_t.it(Vector3(0.0, 0.0, 0.2))
			_lokomotif(lok, 0.72, 0.0, 1.0, true)
			for i: int in 3:
				var x: float = 0.24 - i * 0.44
				_blok(AHSAP, 0.4, 0.04, 0.22, x, 0.0, 0.08)
				for sx: float in [-0.18, 0.18]:
					for sz: float in [-0.1, 0.1]:
						_blok(METAL, 0.02, 0.22, 0.02, x + sx, sz, 0.1)
				for c: int in 6:
					_t.cubuk(Color("#A9B85A"), Vector3(x - 0.2, 0.15 + floorf(c / 3.0) * 0.06, -0.06 + (c % 3) * 0.06),
							Vector3(x + 0.2, 0.15 + floorf(c / 3.0) * 0.06, -0.06 + (c % 3) * 0.06), 0.055)
				for sx: float in [-0.12, 0.12]:
					_t.silindir(KOYU, 0.045, 0.045, 0.2, Vector3(x + sx, 0.05, 0.0), Vector3(PI * 0.5, 0.0, 0.0), 8)
			_t.cek()
			for k: Array in [[-0.9, -0.76, 1.2], [0.2, -0.78, 1.1], [0.98, -0.72, 1.25]]:
				DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))


func _lokomotif(renk: Color, x: float, z: float, o: float, buharli: bool) -> void:
	_t.it(Vector3(x, 0.0, z), Vector3.ZERO, Vector3.ONE * o)
	for sx: float in [-0.16, -0.02, 0.13]:
		_t.silindir(KOYU, 0.055, 0.055, 0.22, Vector3(sx, 0.06, 0.0), Vector3(PI * 0.5, 0.0, 0.0), 10)
	_blok(KOYU, 0.52, 0.05, 0.2, 0.0, 0.0, 0.07)
	_t.silindir(renk, 0.1, 0.1, 0.3, Vector3(0.1, 0.22, 0.0), Vector3(0.0, 0.0, PI * 0.5), 12)
	_t.silindir(YALDIZ, 0.104, 0.104, 0.025, Vector3(0.14, 0.22, 0.0), Vector3(0.0, 0.0, PI * 0.5), 12)
	_t.silindir(KOYU, 0.09, 0.09, 0.02, Vector3(0.26, 0.22, 0.0), Vector3(0.0, 0.0, PI * 0.5), 12)
	_blok(renk, 0.17, 0.28, 0.22, -0.15, 0.0, 0.11)
	_blok(CAM, 0.1, 0.09, 0.225, -0.15, 0.0, 0.25)
	_blok(renk.darkened(0.25), 0.22, 0.03, 0.26, -0.15, 0.0, 0.39)
	_boru(KOYU, 0.03, 0.045, 0.14, 0.18, 0.0, 0.3, 8)
	_t.kure(YALDIZ, 0.035, Vector3(0.05, 0.33, 0.0))
	_t.cek()
	if buharli:
		_duman(Color("#E9ECEE"), x + 0.17 * o, z, 0.52 * o, 0.62 * o)


## Kakao çuvalları, depo ve yükleme vinci.
func _liman() -> void:
	_deniz(0.34)
	_blok(TAS, 2.2, 0.08, 1.1, 0.0, -0.3)
	_ev(_renk(0, Color("#C98A5C")), _renk(1, Color("#3E8A5C")), 1.0, 0.36, 0.5, 0.24, -0.46, -0.52, 0.08)
	_blok(AHSAP, 0.26, 0.28, 0.03, -0.46, -0.265, 0.08)
	for i: int in 9:
		var kat: int = 0 if i < 4 else (1 if i < 7 else 2)
		var sira: int = i if i < 4 else (i - 4 if i < 7 else i - 7)
		_t.kure(Color("#C9A878").darkened(0.05 * (i % 3)), 0.1,
				Vector3(-0.88 + sira * 0.19 + kat * 0.095, 0.15 + kat * 0.12, 0.08), Vector3(1.1, 0.7, 0.9))
	for k: Vector2 in [Vector2(0.06, 0.06), Vector2(0.28, 0.12)]:
		_boru(SAZ, 0.09, 0.12, 0.1, k.x, k.y, 0.08, 10)
		for i: int in 4:
			_t.kure([Color("#D9762F"), Color("#C9402B"), Color("#E3B34C"), Color("#8A4A2C")][i], 0.055,
					Vector3(k.x + cos(i * 1.57) * 0.05, 0.2, k.y + sin(i * 1.57) * 0.05), Vector3(0.8, 1.4, 0.8))
	# Vinç.
	for sx: float in [-0.12, 0.12]:
		for sz: float in [-0.12, 0.12]:
			_t.cubuk(YALDIZ, Vector3(0.72 + sx * 1.3, 0.08, -0.1 + sz * 1.3),
					Vector3(0.72 + sx * 0.5, 0.92, -0.1 + sz * 0.5), 0.05)
	_blok(BEYAZ, 0.2, 0.14, 0.2, 0.72, -0.1, 0.92)
	_t.cubuk(YALDIZ, Vector3(0.72, 1.04, -0.1), Vector3(0.62, 1.22, 0.62), 0.055)
	_t.cubuk(KOYU, Vector3(0.62, 1.2, 0.62), Vector3(0.62, 0.62, 0.62), 0.014)
	_t.kure(Color("#C9A878"), 0.09, Vector3(0.62, 0.58, 0.62), Vector3(1.1, 0.8, 0.9))
	# Yük gemisi.
	_blok(_renk(2, Color("#2F4A6B")), 1.3, 0.17, 0.3, 0.02, 0.64)
	_t.kutu(_renk(2, Color("#2F4A6B")), Vector3(0.215, 0.17, 0.215), Vector3(0.67, 0.085, 0.64),
			Vector3(0.0, PI * 0.25, 0.0))
	_blok(BEYAZ, 0.24, 0.24, 0.24, -0.46, 0.64, 0.17)
	_blok(Color("#D9622F"), 0.09, 0.13, 0.09, -0.5, 0.64, 0.41)
	for i: int in 4:
		_t.kure(Color("#C9A878"), 0.09, Vector3(-0.2 + i * 0.18, 0.21, 0.64), Vector3(1.0, 0.7, 1.2))
	DogaModelleri.palmiye(_t, Vector3(0.98, 0.08, -0.62), 0.95)


## Nehir kıyısında kereste biçkihanesi.
func _kereste() -> void:
	_deniz(0.5, Color("#7A9A7C"))
	_blok(Color("#A3774C"), 2.2, 0.03, 1.2, 0.0, -0.2)
	for x: float in [-0.92, -0.36, 0.2]:
		for z: float in [-0.66, -0.14]:
			_blok(AHSAP, 0.05, 0.44, 0.05, x, z)
	_t.cati(CELIK, Vector3(1.3, 0.24, 0.72), Vector3(-0.36, 0.44, -0.4))
	_t.silindir(AHSAP.lightened(0.1), 0.1, 0.1, 0.86, Vector3(-0.42, 0.24, -0.3), Vector3(0.0, 0.0, PI * 0.5), 10)
	_blok(METAL, 0.96, 0.05, 0.24, -0.42, -0.3, 0.09)
	_t.silindir(CELIK, 0.2, 0.2, 0.02, Vector3(-0.3, 0.34, -0.3), Vector3(PI * 0.5, 0.0, 0.0), 16)
	for i: int in 6:
		var kat: int = 0 if i < 3 else (1 if i < 5 else 2)
		var sira: int = i if i < 3 else (i - 3 if i < 5 else 0)
		var z: float = -0.6 + sira * 0.21 + kat * 0.105
		_t.silindir(Color("#8A5630"), 0.1, 0.1, 0.72, Vector3(0.72, 0.13 + kat * 0.18, z), Vector3(0.0, 0.0, PI * 0.5),
				10)
		_t.silindir(Color("#D9A86A"), 0.085, 0.085, 0.73, Vector3(0.72, 0.13 + kat * 0.18, z),
				Vector3(0.0, 0.0, PI * 0.5), 10)
	for i: int in 4:
		_blok(Color("#D9A86A").darkened(0.05 * (i % 2)), 0.6, 0.05, 0.3, -0.5, 0.2, 0.03 + i * 0.06)
	_t.silindir(Color("#C98A5C"), 0.42, 0.06, 0.2, Vector3(0.16, 0.13, 0.22), Vector3.ZERO, 10)
	for i: int in 5:
		_t.silindir(Color("#8A5630"), 0.07, 0.07, 0.9, Vector3(0.14, 0.05, 0.6 + i * 0.055),
				Vector3(0.0, 0.04 * (i % 2), PI * 0.5), 8)
	_tekne(Color("#C9402B"), -0.72, 0.68, 0.6, 0.0)
	for k: Array in [[-1.0, 0.24, 0.9], [1.02, 0.2, 1.0], [-1.02, -0.72, 1.1]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#3F7A3C"))


## Bölmeli havuzlar: "tuz", "pembe", "civit", "zift", "lityum".
func _havuzlar() -> void:
	match _tip:
		"pembe":
			_t.kutu(Color("#EE9DB4"), Vector3(2.3, 0.03, 1.1), Vector3(0.0, 0.0, 0.34))
			for k: Array in [[-0.9, -0.42, 0.26], [-0.46, -0.5, 0.3], [0.02, -0.44, 0.28], [0.46, -0.52, 0.24]]:
				_yigin(BEYAZ, float(k[0]), float(k[1]), float(k[2]), float(k[2]) * 1.05)
			for k: Array in [[-0.6, 0.24, 0.3, "#3E7FB5"], [0.1, 0.52, -0.2, "#E3B34C"], [0.74, 0.22, 0.2, "#3E8A5C"],
					[-0.3, 0.7, 0.05, "#C9402B"]]:
				_tekne(Color(str(k[3])), float(k[0]), float(k[1]), 0.62, float(k[2]))
				_t.kure(BEYAZ, 0.08, Vector3(float(k[0]), 0.1, float(k[1])), Vector3(1.8, 0.7, 0.9))
			_boru(KERPIC, 0.16, 0.16, 0.2, 0.86, -0.42, 0.0, 10)
			_koni(SAZ, 0.26, 0.26, 0.86, -0.42, 0.19, 10)
			for k: Array in [[0.98, -0.72, 1.0], [-1.0, -0.74, 1.05], [0.3, -0.76, 0.95]]:
				DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
		"civit":
			# Basamaklı taş teknelerde maviye dönen boya, ipte kumaşlar.
			var mavi: Array[Color] = [Color("#8FB07A"), Color("#4C94B8"), Color("#2F4FA0")]
			for i: int in 3:
				_blok(TAS.darkened(0.04 * i), 0.62, 0.5 - i * 0.15, 0.74, -0.72 + i * 0.64, -0.26)
				_blok(mavi[i], 0.5, 0.03, 0.6, -0.72 + i * 0.64, -0.26, 0.5 - i * 0.15 - 0.005)
				if i < 2:
					_blok(mavi[i + 1].lightened(0.15), 0.08, 0.14, 0.08, -0.4 + i * 0.64, -0.26, 0.34 - i * 0.15)
			for x: float in [-0.92, 0.02, 0.94]:
				_blok(AHSAP, 0.035, 0.56, 0.035, x, 0.46)
			_blok(AHSAP, 1.88, 0.025, 0.025, 0.01, 0.46, 0.52)
			for i: int in 8:
				_blok([Color("#2F4FA0"), Color("#5B86C8"), BEYAZ, Color("#24386E")][i % 4], 0.17,
						0.36 - 0.05 * (i % 2), 0.02, -0.8 + i * 0.22 + (0.08 if i > 3 else 0.0), 0.46, 0.16)
			for k: Vector2 in [Vector2(-0.6, 0.72), Vector2(-0.34, 0.76), Vector2(0.52, 0.72)]:
				_t.silindir(Color("#2F4FA0"), 0.055, 0.055, 0.22, Vector3(k.x, 0.06, k.y), Vector3(0.0, 0.3, PI * 0.5),
						9)
			_ev(BEYAZ, KIREMIT, 0.5, 0.3, 0.3, 0.18, 0.72, -0.7)
			for k: int in 5:
				_t.kure(Color("#5F9A48"), 0.09, Vector3(-0.96 + k * 0.17, 0.09, -0.76))
			DogaModelleri.volkan(_t, Vector3(0.1, 0.0, -0.72), 0.82)
		"zift":
			_t.it(Vector3(-0.1, 0.0, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.74))
			_t.silindir(Color("#6B5A48"), 0.98, 0.98, 0.03, Vector3.ZERO, Vector3.ZERO, 18)
			_t.silindir(Color("#26262A"), 0.9, 0.9, 0.05, Vector3.ZERO, Vector3.ZERO, 18)
			for k: Array in [[-0.3, 0.2, 0.22], [0.3, -0.24, 0.26], [0.12, 0.4, 0.17], [-0.42, -0.42, 0.18],
					[0.56, 0.24, 0.15]]:
				_t.silindir(Color("#3F5560"), float(k[2]), float(k[2]), 0.055,
						Vector3(float(k[0]), 0.002, float(k[1])), Vector3.ZERO, 12)
				_t.kure(Color("#3A3A40"), float(k[2]) * 0.4, Vector3(float(k[0]) - 0.24, 0.02, float(k[1]) + 0.1),
						Vector3(1.3, 0.4, 1.0))
			_t.cek()
			_kepce(Vector3(-0.36, 0.03, 0.12), -0.1, 1.0)
			_ray(0.36, 0.72, 1.08, 0.5)
			_vagon(Color("#26262A"), 0.72, 0.61, 0.3)
			for i: int in 5:
				_boru(Color("#3A3A40"), 0.08, 0.08, 0.17, 0.84 + (i % 2) * 0.18, -0.32 + floorf(i / 2.0) * 0.19, 0.0,
						10)
				_boru(_renk(0, Color("#C9402B")), 0.083, 0.083, 0.03, 0.84 + (i % 2) * 0.18,
						-0.32 + floorf(i / 2.0) * 0.19, 0.07, 10)
			_ev(BEYAZ, Color("#C9402B"), 0.46, 0.26, 0.32, 0.16, 0.62, -0.66)
			for k: Array in [[-1.0, -0.6, 1.1], [-0.56, -0.74, 1.0], [-1.0, 0.66, 0.9], [1.0, -0.72, 0.95]]:
				DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
		"lityum":
			var tonlar: Array[Color] = [Color("#7FD9D0"), Color("#4CB8C4"), Color("#A8E0B0"), Color("#F0E08A"),
					Color("#2F9AB0"), Color("#C9EBE0"), Color("#6FCFC0"), Color("#E9D26A")]
			_blok(BEYAZ, 2.28, 0.03, 1.76, 0.0, 0.0)
			for i: int in 8:
				_blok(tonlar[i], 0.48, 0.035, 0.36, -0.8 + (i % 4) * 0.53, 0.18 + floorf(i / 4.0) * 0.42, 0.005)
			DogaModelleri.volkan(_t, Vector3(-0.72, 0.0, -0.56), 1.1)
			DogaModelleri.dag(_t, Vector3(0.0, 0.0, -0.66), 0.95, Color("#8A6E62"), true)
			_blok(BEYAZ.darkened(0.04), 0.6, 0.34, 0.36, 0.66, -0.5, 0.03)
			_blok(Color("#2F9AB0"), 0.62, 0.05, 0.38, 0.66, -0.5, 0.37)
			_boru(CELIK, 0.1, 0.1, 0.48, 1.0, -0.36, 0.03, 12)
			for k: Array in [[-0.28, -0.24, 0.12], [-0.02, -0.2, 0.14], [0.24, -0.24, 0.12]]:
				_koni(BEYAZ.lightened(0.5), float(k[2]), float(k[2]) * 1.1, float(k[0]), float(k[1]), 0.03, 9)
		_:
			# "tuz": turkuaz göl kıyısında beyaz tuz tepeleri ve deve yükü.
			_blok(BEYAZ, 2.28, 0.03, 1.76, 0.0, 0.0)
			_blok(Color("#3FB0B8"), 2.28, 0.045, 0.58, 0.0, 0.58)
			_blok(Color("#8FD9D4"), 2.28, 0.04, 0.12, 0.0, 0.25)
			for k: Array in [[-0.86, -0.12, 0.24], [-0.4, -0.2, 0.28], [0.1, -0.12, 0.24], [0.56, -0.2, 0.2]]:
				_yigin(BEYAZ.lightened(0.6), float(k[0]), float(k[1]), float(k[2]), float(k[2]))
			DogaModelleri.volkan(_t, Vector3(-0.7, 0.0, -0.66), 0.95)
			DogaModelleri.dag(_t, Vector3(0.1, 0.0, -0.72), 0.85, Color("#6E564C"), false)
			DogaModelleri.dag(_t, Vector3(0.78, 0.0, -0.68), 1.0, Color("#7A6054"), false)
			_kepce(Vector3(0.72, 0.03, 0.02), 2.6, 0.72)
			for i: int in 3:
				for j: int in 2:
					_blok(BEYAZ.darkened(0.03), 0.16, 0.05, 0.11, -0.12 + i * 0.18, 0.06, 0.03 + j * 0.055)
			for k: Vector2 in [Vector2(-0.6, 0.5), Vector2(0.3, 0.66), Vector2(0.8, 0.46)]:
				_blok(BEYAZ, 0.3, 0.06, 0.16, k.x, k.y, 0.0, 0.3)


## Kaju çuvallarıyla dolu ambarlar.
func _depo() -> void:
	_blok(Color("#A3774C"), 2.2, 0.03, 1.5, 0.0, 0.05)
	_ev(_renk(0, Color("#E3C27A")), CELIK, 0.94, 0.4, 0.56, 0.26, -0.5, -0.42)
	_ev(_renk(1, Color("#C98A5C")), CELIK, 0.72, 0.36, 0.52, 0.24, 0.46, -0.44)
	for k: Array in [[-0.84, 0.16, 4], [-0.02, 0.2, 3]]:
		for i: int in int(k[2]):
			for j: int in 2:
				_t.kure(Color("#D9C08A").darkened(0.06 * ((i + j) % 2)), 0.1,
						Vector3(float(k[0]) + i * 0.18, 0.1 + j * 0.13, float(k[1])), Vector3(1.0, 0.75, 1.1))
	# Dalında kaju elmaları.
	_t.it(Vector3(0.78, 0.0, 0.3))
	DogaModelleri.agac(_t, Vector3.ZERO, 1.1, Color("#5C9A48"))
	for i: int in 6:
		var a: float = TAU * i / 6.0
		_t.kure(Color("#E0502F") if i % 2 == 0 else Color("#F0B03A"), 0.05,
				Vector3(cos(a) * 0.27, 0.52 + 0.08 * (i % 3), sin(a) * 0.27), Vector3(0.85, 1.25, 0.85))
	_t.cek()
	for k: Vector2 in [Vector2(-0.7, 0.62), Vector2(-0.4, 0.68), Vector2(-0.1, 0.62)]:
		_boru(SAZ, 0.1, 0.13, 0.1, k.x, k.y, 0.0, 10)
		for i: int in 5:
			_t.kure(Color("#C9A06A"), 0.04, Vector3(k.x + cos(i * 1.26) * 0.06, 0.12, k.y + sin(i * 1.26) * 0.06),
					Vector3(1.3, 0.8, 0.8))
	_damperli(Color("#D9C08A"), Vector3(0.4, 0.03, 0.66), 0.1, 0.84)
	DogaModelleri.palmiye(_t, Vector3(-1.02, 0.0, -0.1), 1.05)


## Buhar bacaları ve boru hatları: "gayzer" buzullu, "rift" volkanlı.
func _jeotermal() -> void:
	if _tip == "gayzer":
		DogaModelleri.dag(_t, Vector3(-0.66, 0.0, -0.62), 1.15, Color("#6B747C"), true)
		DogaModelleri.volkan(_t, Vector3(0.7, 0.0, -0.6), 1.0)
		_gol(-0.62, 0.46, 0.36, 0.7, Color("#6FD0DC"))
		_t.silindir(Color("#EAF6FA"), 0.09, 0.03, 0.86, Vector3(-0.62, 0.43, 0.46), Vector3.ZERO, 8)
		_t.kure(Color("#F3FAFC"), 0.15, Vector3(-0.62, 0.9, 0.46), Vector3(1.0, 0.9, 1.0))
		_t.kure(Color("#F3FAFC"), 0.11, Vector3(-0.5, 0.78, 0.46))
		_t.kure(Color("#F3FAFC"), 0.11, Vector3(-0.74, 0.76, 0.46))
	else:
		DogaModelleri.volkan(_t, Vector3(-0.62, 0.0, -0.52), 1.4)
		for k: Array in [[-0.92, 0.5, 0.86], [-0.4, 0.68, 0.62]]:
			_boru(AHSAP, 0.03, 0.025, float(k[2]) * 0.62, float(k[0]), float(k[1]), 0.0, 6)
			_t.kure(Color("#7D9A48"), float(k[2]) * 0.34, Vector3(float(k[0]), float(k[2]) * 0.68, float(k[1])),
					Vector3(1.0, 0.34, 1.0))
	_blok(BEYAZ, 0.7, 0.36, 0.42, 0.3, -0.1)
	_blok(_renk(0, Color("#2F6DB0")), 0.72, 0.06, 0.44, 0.3, -0.1, 0.36)
	_pencereler(5, 0.0, 0.6, 0.115, 0.14, 0.08, 0.1)
	for k: Array in [[0.86, 0.06], [0.86, 0.4]]:
		_boru(BEYAZ.darkened(0.05), 0.17, 0.13, 0.4, float(k[0]), float(k[1]), 0.0, 14)
		_boru(KOYU, 0.11, 0.11, 0.02, float(k[0]), float(k[1]), 0.39, 14)
		_duman(Color("#EEF3F5"), float(k[0]), float(k[1]), 0.5, 1.0)
	for z: float in [0.3, 0.42]:
		_t.cubuk(CELIK, Vector3(-0.3, 0.13, z), Vector3(0.68, 0.13, z), 0.06)
		for i: int in 4:
			_blok(METAL, 0.03, 0.12, 0.03, -0.2 + i * 0.26, z)
	for i: int in 3:
		var x: float = -0.16 + i * 0.34
		_t.cubuk(CELIK, Vector3(x, 0.13, 0.42), Vector3(x, 0.13, 0.7), 0.045)
		_boru(_renk(0, Color("#2F6DB0")), 0.05, 0.05, 0.17, x, 0.7, 0.0, 8)
		_t.kubbe(CELIK, 0.09, Vector3(x, 0.17, 0.7), Vector3(1.0, 0.8, 1.0))


## Çölün altındaki suyu taşıyan dev borular ve daire tarlalar.
func _su_hatti() -> void:
	for i: int in 5:
		_t.silindir(TAS.lightened(0.15), 0.21, 0.21, 0.4, Vector3(-0.9 + i * 0.44, 0.17, 0.02 + i * 0.03),
				Vector3(0.0, -0.07, PI * 0.5), 16)
		_t.silindir(TAS.darkened(0.05), 0.235, 0.235, 0.06, Vector3(-0.7 + i * 0.44, 0.17, 0.03 + i * 0.03),
				Vector3(0.0, -0.07, PI * 0.5), 16)
	_t.silindir(SU, 0.17, 0.17, 0.02, Vector3(1.06, 0.17, 0.15), Vector3(0.0, -0.07, PI * 0.5), 16)
	_t.silindir(Color("#DDF0F7"), 0.09, 0.13, 0.17, Vector3(1.09, 0.08, 0.2), Vector3.ZERO, 8)
	for k: Array in [[-0.62, -0.52, 0.32], [0.12, -0.56, 0.3], [0.8, -0.5, 0.26]]:
		_t.silindir(Color("#6FA24E"), float(k[2]), float(k[2]), 0.04, Vector3(float(k[0]), 0.01, float(k[1])),
				Vector3.ZERO, 20)
		_t.silindir(Color("#8FBF5A"), float(k[2]) * 0.66, float(k[2]) * 0.66, 0.045,
				Vector3(float(k[0]), 0.01, float(k[1])), Vector3.ZERO, 20)
		_t.cubuk(METAL, Vector3(float(k[0]), 0.13, float(k[1])),
				Vector3(float(k[0]) + float(k[2]), 0.13, float(k[1]) + 0.05), 0.025)
		for i: int in 3:
			_blok(METAL, 0.02, 0.12, 0.02, float(k[0]) + float(k[2]) * (0.2 + i * 0.36), float(k[1]) + 0.02)
	_boru(TAS, 0.1, 0.12, 0.5, -0.86, 0.6, 0.0, 10)
	_boru(BEYAZ, 0.2, 0.2, 0.24, -0.86, 0.6, 0.5, 14)
	_koni(Color("#2F6DB0"), 0.22, 0.12, -0.86, 0.6, 0.74, 14)
	_kepce(Vector3(-0.2, 0.0, 0.62), 0.1, 0.9)
	_t.silindir(TAS.lightened(0.15), 0.2, 0.2, 0.36, Vector3(0.46, 0.2, 0.66), Vector3(PI * 0.5, 0.3, 0.0), 16)
	_t.silindir(KOYU, 0.15, 0.15, 0.37, Vector3(0.46, 0.2, 0.66), Vector3(PI * 0.5, 0.3, 0.0), 16)
	DogaModelleri.palmiye(_t, Vector3(0.92, 0.0, 0.62), 1.0)


## Deniz üstünde dönen rüzgâr türbinleri.
func _turbin() -> void:
	_t.kutu(SU, Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
	_blok(Color("#DDBE82"), 0.62, 0.05, 1.76, -0.84, 0.0)
	_blok(CIM, 0.5, 0.06, 1.76, -0.9, 0.0)
	var i: int = 0
	for k: Array in [[-0.34, -0.42, 1.0], [0.28, -0.12, 1.12], [0.86, -0.5, 0.92], [0.72, 0.42, 0.86]]:
		_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3(0.0, 0.18, 0.0), Vector3.ONE * float(k[2]))
		_boru(YALDIZ, 0.07, 0.065, 0.16, 0.0, 0.0, 0.0, 10)
		_boru(BEYAZ, 0.045, 0.026, 1.16, 0.0, 0.0, 0.14, 10)
		_t.kutu(BEYAZ, Vector3(0.08, 0.08, 0.2), Vector3(0.0, 1.32, 0.02))
		_t.kure(BEYAZ, 0.05, Vector3(0.0, 1.32, 0.14))
		for kanat: int in 3:
			_t.it(Vector3(0.0, 1.32, 0.15), Vector3(0.0, 0.0, TAU * kanat / 3.0 + 0.5 + i * 0.7))
			_t.kutu(BEYAZ, Vector3(0.52, 0.055, 0.02), Vector3(0.27, 0.0, 0.0), Vector3(0.25, 0.0, 0.0))
			_t.kutu(_renk(0, Color("#C9402B")), Vector3(0.07, 0.057, 0.022), Vector3(0.49, 0.0, 0.0),
					Vector3(0.25, 0.0, 0.0))
			_t.cek()
		_t.cek()
		i += 1
	_ev(_renk(0, Color("#C9402B")), Color("#3F474F"), 0.34, 0.2, 0.26, 0.17, -0.86, 0.5, 0.06)
	_ev(Color("#E3B34C"), Color("#3F474F"), 0.32, 0.2, 0.26, 0.17, -0.88, 0.12, 0.06)
	_yelkenli(BEYAZ, BEYAZ, 0.12, 0.62, 0.66, 0.2)


## Rampadaki roket: "bozkir" yeşil gövdeli ve dört yan motorlu, "kiyi" turuncu depolu.
func _uzay() -> void:
	if _tip == "kiyi":
		_deniz(0.62)
		_blok(Color("#EDEFF1"), 0.7, 0.86, 0.6, -0.72, -0.48)
		_blok(METAL, 0.2, 0.7, 0.03, -0.82, -0.17)
		_blok(METAL, 0.2, 0.7, 0.03, -0.56, -0.17)
		_t.kutu(Color("#2F6DB0"), Vector3(0.16, 0.16, 0.02), Vector3(-0.42, 0.68, -0.17))
	_boru(TAS, 0.62, 0.56, 0.12, 0.26, -0.06, 0.0, 8)
	_blok(METAL, 0.5, 0.06, 0.4, 0.26, -0.06, 0.12)
	var x: float = 0.3
	var z: float = -0.06
	if _tip == "kiyi":
		_boru(Color("#D9762F"), 0.12, 0.12, 0.96, x, z, 0.26, 14)
		_koni(Color("#D9762F"), 0.12, 0.24, x, z, 1.22, 14)
		for sx: float in [-0.17, 0.17]:
			_boru(BEYAZ, 0.055, 0.055, 0.84, x + sx, z + 0.03, 0.22, 12)
			_koni(BEYAZ, 0.055, 0.15, x + sx, z + 0.03, 1.06, 12)
			_boru(KOYU, 0.07, 0.05, 0.07, x + sx, z + 0.03, 0.17, 10)
			_boru(KOYU, 0.056, 0.056, 0.03, x + sx, z + 0.03, 0.62, 12)
		_boru(KOYU, 0.09, 0.06, 0.08, x, z, 0.18, 10)
		_boru(BEYAZ, 0.075, 0.075, 0.16, x, z, 1.44, 12)
		_koni(BEYAZ, 0.075, 0.2, x, z, 1.6, 12)
	else:
		_boru(BEYAZ, 0.095, 0.095, 0.98, x, z, 0.26, 14)
		_boru(_renk(0, Color("#6F8A5C")), 0.098, 0.098, 0.5, x, z, 0.5, 14)
		_boru(BEYAZ, 0.075, 0.085, 0.22, x, z, 1.24, 12)
		_koni(BEYAZ, 0.085, 0.18, x, z, 1.46, 12)
		_boru(KOYU, 0.012, 0.012, 0.17, x, z, 1.62, 6)
		for i: int in 4:
			var a: float = TAU * i / 4.0 + 0.78
			_t.silindir(_renk(0, Color("#6F8A5C")), 0.075, 0.02, 0.56,
					Vector3(x + cos(a) * 0.13, 0.5, z + sin(a) * 0.13), Vector3(0.0, 0.0, 0.0), 10)
			_boru(BEYAZ, 0.076, 0.07, 0.12, x + cos(a) * 0.13, z + sin(a) * 0.13, 0.22, 10)
			_boru(KOYU, 0.05, 0.035, 0.05, x + cos(a) * 0.13, z + sin(a) * 0.13, 0.18, 8)
	# Servis kulesi.
	for sx: float in [-0.09, 0.09]:
		for sz: float in [-0.09, 0.09]:
			_blok(Color("#C9402B"), 0.035, 1.5, 0.035, 0.72 + sx, -0.12 + sz)
	for i: int in 6:
		_blok(Color("#C9402B"), 0.24, 0.03, 0.24, 0.72, -0.12, 0.24 + i * 0.25)
	_t.cubuk(METAL, Vector3(0.64, 1.02, -0.1), Vector3(0.42, 1.02, -0.07), 0.05)
	_t.cubuk(METAL, Vector3(0.64, 0.62, -0.1), Vector3(0.46, 0.62, -0.07), 0.05)
	_t.cubuk(METAL, Vector3(0.72, 1.5, -0.12), Vector3(0.72, 1.82, -0.12), 0.025)
	for k: Vector2 in [Vector2(0.06, 0.2), Vector2(0.24, 0.3), Vector2(0.46, 0.26), Vector2(0.62, 0.14)]:
		_t.kure(Color("#EEF1F3"), 0.1, Vector3(k.x, 0.16, k.y), Vector3(1.3, 0.8, 1.0))
	if _tip != "kiyi":
		_ev(BEYAZ, Color("#3E8A9A"), 0.6, 0.3, 0.36, 0.13, -0.66, -0.5)
		_boru(METAL, 0.04, 0.03, 0.26, -0.62, 0.3, 0.0, 8)
		_t.silindir(BEYAZ, 0.05, 0.26, 0.11, Vector3(-0.62, 0.36, 0.32), Vector3(0.6, 0.0, 0.3), 16)
		_ray(-1.1, 0.7, 0.0, 0.14)
		_t.it(Vector3(-0.34, 0.06, 0.32), Vector3(0.0, 0.47, 0.0))
		_blok(METAL, 0.6, 0.06, 0.16, 0.0, 0.0)
		_t.cek()
	else:
		DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, 0.3), 0.9)
		DogaModelleri.palmiye(_t, Vector3(-0.56, 0.0, 0.42), 0.75)
		DogaModelleri.palmiye(_t, Vector3(0.98, 0.0, 0.44), 0.8)


## Çöl platosunda gümüş kubbeli dev teleskoplar.
func _gozlemevi() -> void:
	_t.it(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.8))
	_boru(Color("#B98A62"), 1.12, 0.96, 0.24, 0.0, 0.0, 0.0, 11)
	_boru(Color("#C99A6E"), 0.94, 0.94, 0.03, 0.0, 0.0, 0.23, 11)
	_t.cek()
	for k: Array in [[-0.52, -0.16, 0.36], [0.24, -0.3, 0.32], [0.7, 0.1, 0.22]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var r: float = float(k[2])
		_boru(BEYAZ, r, r, r * 0.76, x, z, 0.25, 18)
		_t.kubbe(CELIK.lightened(0.2), r * 1.03, Vector3(x, 0.25 + r * 0.76, z), Vector3(1.0, 1.0, 1.0))
		_t.it(Vector3(x, 0.25 + r * 0.76, z), Vector3(-0.72, 0.35, 0.0))
		_t.kutu(KOYU, Vector3(r * 0.36, r * 0.9, 0.05), Vector3(0.0, r * 0.52, r * 0.88))
		_t.silindir(_renk(0, Color("#2F6DB0")), r * 0.14, r * 0.14, r * 0.7, Vector3(0.0, r * 0.4, r * 0.86),
				Vector3(PI * 0.5, 0.0, 0.0), 10)
		_t.cek()
		_kemerli(METAL, r * 0.34, r * 0.5, x, z + r, 0.25)
	for k: Array in [[-0.62, 0.52], [-0.24, 0.6], [0.16, 0.54]]:
		_boru(METAL, 0.035, 0.03, 0.17, float(k[0]), float(k[1]), 0.24, 8)
		_t.silindir(BEYAZ, 0.03, 0.16, 0.08, Vector3(float(k[0]), 0.46, float(k[1])), Vector3(0.55, 0.0, 0.2), 14)
		_t.cubuk(METAL, Vector3(float(k[0]), 0.48, float(k[1]) + 0.03),
				Vector3(float(k[0]) - 0.02, 0.58, float(k[1]) + 0.1), 0.015)
	_ev(BEYAZ, CELIK, 0.34, 0.15, 0.22, 0.08, -0.04, 0.22, 0.25)
	DogaModelleri.kaya(_t, Vector3(0.98, 0.0, 0.66), 0.28, Color("#B98A62"))
	DogaModelleri.kaya(_t, Vector3(-1.02, 0.0, 0.6), 0.24, Color("#A87B56"))


## Kapaklarıyla gemileri basamak basamak yükselten kanal.
func _kanal() -> void:
	_blok(CIM, 2.28, 0.05, 1.76, 0.0, 0.0)
	var beton: Color = _renk(0, Color("#CFCBC0"))
	for i: int in 3:
		var x: float = -0.76 + i * 0.76
		var y: float = 0.16 + i * 0.16
		for z: float in [-0.36, 0.06, 0.48]:
			_blok(beton, 0.77, y + 0.12, 0.12, x, z)
		for z: float in [-0.15, 0.27]:
			_blok(SU, 0.76, y, 0.3, x, z)
		for z: float in [-0.15, 0.27]:
			_blok(METAL, 0.05, y + 0.1, 0.32, x + 0.36, z)
	# Yük gemisi ve çeken vagonlar.
	_t.it(Vector3(-0.06, 0.3, 0.27))
	_blok(Color("#B8332B"), 0.66, 0.13, 0.22, 0.0, 0.0)
	_t.kutu(Color("#B8332B"), Vector3(0.155, 0.13, 0.155), Vector3(0.33, 0.065, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	for i: int in 6:
		_blok([Color("#2F6DB0"), Color("#E3B34C"), Color("#3E8A5C"), Color("#D9622F"), Color("#8A97A0"),
				Color("#C9402B")][i], 0.13, 0.09, 0.18, -0.06 + (i % 3) * 0.14, 0.0, 0.13 + floorf(i / 3.0) * 0.09)
	_blok(BEYAZ, 0.12, 0.24, 0.2, -0.24, 0.0, 0.13)
	_t.cek()
	_blok(Color("#6C7680"), 0.16, 0.12, 0.1, 0.06, 0.48, 0.44)
	_blok(Color("#6C7680"), 0.16, 0.12, 0.1, -0.24, 0.06, 0.44)
	_blok(BEYAZ, 0.4, 0.34, 0.24, 0.0, -0.62, 0.05)
	_blok(KIREMIT, 0.46, 0.05, 0.3, 0.0, -0.62, 0.39)
	_boru(BEYAZ, 0.08, 0.07, 0.62, 0.42, -0.64, 0.05, 10)
	_boru(CAM, 0.09, 0.09, 0.09, 0.42, -0.64, 0.67, 10)
	_koni(KIREMIT, 0.11, 0.11, 0.42, -0.64, 0.76, 10)
	for k: Array in [[-0.9, -0.66, 0.9], [-0.56, -0.72, 0.8], [0.9, -0.66, 1.0], [-0.96, 0.74, 0.6], [0.3, 0.76, 0.6],
			[0.94, 0.74, 0.66]]:
		DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
