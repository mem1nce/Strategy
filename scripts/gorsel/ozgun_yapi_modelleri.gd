class_name OzgunYapiModelleri
extends OzgunBinaModeli
## Özgün binalardan köy ve şehir yapıları: evler, çarşılar, kamplar, sığınaklar, fenerler (TASARIM.md 8p).
## Her işlev bir kalıptır; adı data/national.json → "bina" → "gorunum" → "kalip"ta geçer.


# --- Asya ---------------------------------------------------------------------------

## Avlulu evlerin üstünde ahşap kirişli rüzgâr kuleleri.
func _ruzgar_kulesi() -> void:
	var duvar: Color = _renk(0, Color("#D9BC8C"))
	_deniz(0.56)
	for e: Array in [[-0.62, -0.1, 0.72, 0.42, 0.7], [0.2, -0.28, 0.72, 0.36, 0.6], [0.82, 0.08, 0.46, 0.46, 0.56]]:
		_blok(duvar, float(e[2]), float(e[3]), float(e[4]), float(e[0]), float(e[1]))
		_disler(duvar.lightened(0.08), Vector2(float(e[0]) - float(e[2]) * 0.46, float(e[1]) + float(e[4]) * 0.47),
				Vector2(float(e[0]) + float(e[2]) * 0.46, float(e[1]) + float(e[4]) * 0.47), float(e[3]), 5, 0.06)
		_blok(AHSAP, 0.13, 0.24, 0.03, float(e[0]), float(e[1]) + float(e[4]) * 0.505)
	for k: Array in [[-0.72, -0.16, 0.92, 0.3], [0.24, -0.34, 1.08, 0.3], [0.86, 0.0, 0.76, 0.24]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var boy: float = float(k[2])
		var en: float = float(k[3])
		_blok(duvar.lightened(0.06), en, boy * 0.62, en, x, z, 0.3)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_blok(duvar.lightened(0.06), 0.06, boy * 0.4, 0.06, x + sx * (en * 0.5 - 0.03),
						z + sz * (en * 0.5 - 0.03), 0.3 + boy * 0.6)
		_blok(KOYU, en * 0.72, boy * 0.38, en * 0.72, x, z, 0.3 + boy * 0.6)
		_blok(duvar.lightened(0.1), 0.05, boy * 0.38, en * 0.98, x, z, 0.3 + boy * 0.6)
		_blok(duvar.lightened(0.1), en * 0.98, boy * 0.38, 0.05, x, z, 0.3 + boy * 0.6)
		_blok(duvar.lightened(0.1), en * 1.08, 0.06, en * 1.08, x, z, 0.3 + boy)
		for y: float in [0.68, 0.92]:
			_t.kutu(AHSAP, Vector3(en + 0.2, 0.025, 0.025), Vector3(x, 0.3 + boy * y, z + en * 0.3))
			_t.kutu(AHSAP, Vector3(0.025, 0.025, en + 0.2), Vector3(x + en * 0.3, 0.3 + boy * y, z))
	_yelkenli(AHSAP, BEYAZ, -0.2, 0.74, 0.62, 0.15)
	DogaModelleri.palmiye(_t, Vector3(-1.02, 0.0, 0.46), 0.8)


## Savunmalı kule evler: "svan", "yemen", "kulla", "takienta".
func _kule_ev() -> void:
	match _tip:
		"yemen":
			# Bitişik kerpiç kuleler: beyaz kireç süslü pencereler.
			for k: Array in [[-0.78, 0.0, 0.44, 1.05, "#A9693F"], [-0.32, -0.28, 0.42, 1.5, "#B87A4C"],
					[0.14, 0.02, 0.44, 1.22, "#9C5F3A"], [0.58, -0.22, 0.4, 1.62, "#AE7145"],
					[0.94, 0.16, 0.36, 0.9, "#B87A4C"], [-0.62, 0.5, 0.34, 0.6, "#C08A58"],
					[0.44, 0.5, 0.36, 0.72, "#B87A4C"]]:
				var renk: Color = Color(str(k[4]))
				var x: float = float(k[0])
				var z: float = float(k[1])
				var en: float = float(k[2])
				var boy: float = float(k[3])
				_kesik(renk, en, en * 0.94, boy, x, z)
				_blok(BEYAZ, en * 1.0, 0.035, en * 1.0, x, z, boy - 0.02)
				_disler(BEYAZ, Vector2(x - en * 0.42, z + en * 0.44), Vector2(x + en * 0.42, z + en * 0.44), boy, 4,
						0.05)
				for kat: int in int(boy / 0.27) - 1:
					var y: float = 0.28 + kat * 0.27
					_blok(BEYAZ, en * 1.01, 0.025, en * 1.01, x, z, y - 0.05)
					for i: int in 3:
						_kemerli(BEYAZ, en * 0.22, 0.17, x + (i - 1) * en * 0.29, z + en * 0.495, y)
						_kemerli(Color("#3D6C8C") if (i + kat) % 2 == 0 else KOYU, en * 0.13, 0.12,
								x + (i - 1) * en * 0.29, z + en * 0.505, y + 0.015)
						_kemerli_yan(BEYAZ, en * 0.22, 0.17, x + en * 0.495, z + (i - 1) * en * 0.29, y)
				_blok(AHSAP, en * 0.24, 0.2, 0.03, x, z + en * 0.505)
		"kulla":
			# Kalın taş duvarlı, üst katı cumbalı iki kule ev.
			DogaModelleri.dag(_t, Vector3(0.1, 0.0, -0.66), 1.3, Color("#7F8892"), true)
			DogaModelleri.dag(_t, Vector3(-0.8, 0.0, -0.62), 1.0, Color("#747E78"), true)
			for k: Array in [[-0.36, 0.02, 0.74, 0.92], [0.6, 0.16, 0.6, 0.72]]:
				var x: float = float(k[0])
				var z: float = float(k[1])
				var en: float = float(k[2])
				var boy: float = float(k[3])
				var tas: Color = _renk(0, Color("#A89F8E"))
				_blok(tas, en, boy, en * 0.84, x, z)
				for i: int in 3:
					_blok(tas.lightened(0.08), en * 1.01, 0.025, en * 0.85, x, z, boy * (0.25 + i * 0.25))
				_blok(AHSAP, en * 0.62, boy * 0.24, 0.16, x, z + en * 0.46, boy * 0.68)
				_pencereler(4, x - en * 0.28, x + en * 0.28, z + en * 0.46 + 0.085, boy * 0.74, 0.06, 0.09, YALDIZ)
				_kesik(_renk(1, Color("#B5583C")), en * 1.14, en * 0.3, 0.26, x, z, boy)
				_kemerli(AHSAP, 0.17, 0.3, x, z + en * 0.425)
				_pencereler(2, x - en * 0.42, x + en * 0.42, z + en * 0.425, boy * 0.42, 0.04, 0.1, KOYU)
			_blok(TAS, 2.1, 0.13, 0.08, 0.0, 0.76)
			DogaModelleri.agac(_t, Vector3(-0.96, 0.0, 0.5), 0.75, Color("#5C8A3C"))
		"takienta":
			# Yuvarlak kuleleri sazdan külahlı, iki katlı toprak ev.
			var toprak: Color = _renk(0, Color("#B77B4E"))
			for ev: Array in [[-0.34, -0.12, 1.0], [0.72, 0.3, 0.62]]:
				_t.it(Vector3(float(ev[0]), 0.0, float(ev[1])), Vector3.ZERO, Vector3.ONE * float(ev[2]))
				_blok(toprak, 0.72, 0.5, 0.6, 0.0, -0.04)
				_blok(toprak.lightened(0.08), 0.76, 0.05, 0.64, 0.0, -0.04, 0.5)
				for t: Array in [[-0.42, 0.24, 0.2, 0.74, true], [0.42, 0.24, 0.2, 0.62, false],
						[-0.4, -0.32, 0.18, 0.58, false], [0.4, -0.32, 0.18, 0.82, true]]:
					_boru(toprak.lightened(0.05), float(t[2]), float(t[2]) * 0.9, float(t[3]), float(t[0]),
							float(t[1]), 0.0, 10)
					if t[4]:
						_koni(SAZ, float(t[2]) * 1.45, 0.36, float(t[0]), float(t[1]), float(t[3]) - 0.02, 10)
						_koni(SAZ.darkened(0.2), 0.05, 0.12, float(t[0]), float(t[1]), float(t[3]) + 0.32, 6)
					for i: int in 2:
						_boru(BEYAZ.darkened(0.1), float(t[2]) * 1.01, float(t[2]) * 1.01, 0.02, float(t[0]),
								float(t[1]), float(t[3]) * (0.4 + i * 0.2), 10)
				_kemerli(KOYU, 0.17, 0.3, 0.0, 0.265)
				_t.cubuk(AHSAP, Vector3(0.12, 0.0, 0.5), Vector3(0.18, 0.56, 0.26), 0.05)
				_t.cek()
			DogaModelleri.baobab(_t, Vector3(0.72, 0.0, -0.52), 1.15)
			_boru(Color("#8E5A38"), 0.08, 0.06, 0.14, -0.9, 0.62, 0.0, 8)
			_boru(Color("#8E5A38"), 0.06, 0.05, 0.1, -0.72, 0.7, 0.0, 8)
		_:
			# "svan": karlı doruklar önünde dişli başlıklı ince kuleler.
			DogaModelleri.dag(_t, Vector3(-0.5, 0.0, -0.6), 1.6, Color("#808A94"), true)
			DogaModelleri.dag(_t, Vector3(0.62, 0.0, -0.64), 1.25, Color("#76808A"), true)
			var svan: Color = _renk(0, Color("#A79C88"))
			for k: Array in [[-0.66, 0.1, 1.12], [-0.08, -0.08, 1.4], [0.46, 0.2, 1.2], [0.92, -0.1, 0.96]]:
				var x: float = float(k[0])
				var z: float = float(k[1])
				var boy: float = float(k[2])
				_kesik(svan, 0.29, 0.23, boy, x, z)
				_blok(svan.lightened(0.06), 0.32, 0.2, 0.32, x, z, boy)
				for i: int in 3:
					_kemerli(KOYU, 0.05, 0.1, x + (i - 1) * 0.09, z + 0.165, boy + 0.04)
				_kesik(Color("#6B6257"), 0.35, 0.04, 0.15, x, z, boy + 0.2)
				_kemerli(KOYU, 0.05, 0.09, x, z + 0.13, boy * 0.62)
			for e: Array in [[-0.36, 0.42], [0.18, 0.48], [0.74, 0.46], [-0.94, 0.46]]:
				_ev(svan.darkened(0.06), Color("#6B6257"), 0.36, 0.22, 0.3, 0.14, float(e[0]), float(e[1]))


## Suyun üstünde kazıklı evler: "renkli", "saz", "yuksek" (karada), "tas_ada".
func _kazikli() -> void:
	if _tip == "yuksek":
		# Karada, çok yüksek saz çatılı kutsal evler.
		for k: Array in [[-0.5, -0.12, 1.0], [0.56, 0.08, 0.82]]:
			_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3.ZERO, Vector3.ONE * float(k[2]))
			for sx: float in [-0.26, 0.26]:
				for sz: float in [-0.22, 0.22]:
					_boru(AHSAP, 0.05, 0.05, 0.4, sx, sz, 0.0, 6)
			_blok(AHSAP.lightened(0.08), 0.78, 0.06, 0.66, 0.0, 0.0, 0.4)
			_blok(Color("#8E5A38"), 0.5, 0.24, 0.42, 0.0, 0.0, 0.46)
			_t.it(Vector3(0.0, 0.66, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
			_boru(SAZ, 0.6, 0.36, 0.34, 0.0, 0.0, 0.0, 4)
			_boru(SAZ.lightened(0.06), 0.36, 0.1, 0.62, 0.0, 0.0, 0.34, 4)
			_t.cek()
			_t.kutu(AHSAP, Vector3(0.4, 0.05, 0.05), Vector3(0.0, 1.62, 0.0))
			for u: float in [-0.2, 0.2]:
				_t.kure(BEYAZ, 0.05, Vector3(u, 1.66, 0.0))
			_blok(KOYU, 0.14, 0.18, 0.03, 0.0, 0.22, 0.48)
			_t.cubuk(AHSAP, Vector3(0.0, 0.0, 0.56), Vector3(0.0, 0.42, 0.32), 0.09)
			_t.cek()
		DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, 0.6), 1.05)
		DogaModelleri.palmiye(_t, Vector3(0.05, 0.0, -0.66), 1.2)
		DogaModelleri.agac(_t, Vector3(0.98, 0.0, -0.55), 0.8, Color("#4E8A40"))
		return
	_t.kutu(SU, Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
	var evler: Array[Array] = [[-0.74, -0.42, 0.0], [-0.06, -0.5, 0.0], [0.66, -0.42, 0.0], [-0.5, 0.22, 0.0],
			[0.36, 0.2, 0.0]]
	var renkler: Array[Color] = [Color("#D96B4F"), Color("#4C94B8"), Color("#E3B34C"), Color("#5E9A58"),
			Color("#B569A0")]
	for i: int in evler.size():
		var x: float = float(evler[i][0])
		var z: float = float(evler[i][1])
		if _tip == "tas_ada":
			# Mercan taşından yığılmış küçük ada.
			_boru(Color("#C9C2B0"), 0.36, 0.31, 0.12, x, z, 0.0, 9)
			_t.it(Vector3(x, 0.1, z))
		else:
			for sx: float in [-0.2, 0.2]:
				for sz: float in [-0.15, 0.15]:
					_blok(AHSAP, 0.035, 0.28, 0.035, x + sx, z + sz)
			_blok(AHSAP.lightened(0.1), 0.56, 0.035, 0.46, x, z, 0.26)
			_t.it(Vector3(x, 0.29, z))
		var duvar: Color = renkler[i] if _tip == "renkli" else Color("#B08A58")
		var cati: Color = Color("#B9BDC0") if _tip == "renkli" and i % 2 == 0 else (KIREMIT if _tip == "renkli" else SAZ)
		_ev(duvar, cati, 0.42, 0.2, 0.32, 0.22 if _tip != "renkli" else 0.15, 0.0, 0.0)
		_t.cek()
	if _tip == "renkli":
		for y: Array in [[-0.4, -0.12], [0.3, -0.14]]:
			_blok(AHSAP.lightened(0.15), 0.9, 0.03, 0.1, float(y[0]), float(y[1]), 0.24)
		_blok(BEYAZ, 0.32, 0.3, 0.3, 0.9, 0.12, 0.2)
		_t.kubbe(YALDIZ, 0.17, Vector3(0.9, 0.5, 0.12), Vector3(1.0, 1.15, 1.0))
		_minare(BEYAZ, YALDIZ, 0.74, 0.32, 0.72, 0.035, 0.1)
	if _tip == "tas_ada":
		for k: Vector2 in [Vector2(-0.94, -0.5), Vector2(0.86, -0.3), Vector2(-0.28, 0.1), Vector2(0.58, 0.32)]:
			DogaModelleri.palmiye(_t, Vector3(k.x, 0.1, k.y), 0.72)
	else:
		DogaModelleri.sazlik(_t, Vector3(-1.0, 0.0, 0.66), 0.5)
		DogaModelleri.sazlik(_t, Vector3(1.0, 0.0, 0.7), 0.45)
	_tekne(AHSAP, -0.15, 0.66, 0.62, 0.2)
	_tekne(AHSAP.lightened(0.12), 0.72, 0.62, 0.52, -0.35)


## Keçe yurtlar ve önünde at.
func _yurt() -> void:
	for k: Array in [[-0.42, -0.18, 0.5], [0.56, -0.36, 0.38], [0.66, 0.42, 0.32]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var r: float = float(k[2])
		_boru(BEYAZ, r, r, r * 0.62, x, z, 0.0, 16)
		_boru(_renk(0, Color("#2F6DB0")), r * 1.02, r * 1.02, r * 0.1, x, z, r * 0.46, 16)
		_boru(_renk(1, Color("#C0392B")), r * 1.015, r * 1.015, r * 0.06, x, z, r * 0.12, 16)
		_boru(BEYAZ.darkened(0.05), r * 1.06, r * 0.22, r * 0.46, x, z, r * 0.62, 16)
		_boru(AHSAP, r * 0.2, r * 0.18, r * 0.1, x, z, r * 1.06, 10)
		_blok(_renk(1, Color("#C0392B")), r * 0.42, r * 0.56, 0.04, x, z + r * 0.99)
		_blok(YALDIZ, r * 0.26, r * 0.36, 0.05, x, z + r * 0.99, r * 0.06)
	_duman(Color("#D9DDE0"), -0.42, -0.18, 0.66, 0.6)
	for sx: float in [-0.92, -0.5]:
		_blok(AHSAP, 0.035, 0.3, 0.035, sx, 0.62)
	_blok(AHSAP, 0.46, 0.03, 0.03, -0.71, 0.62, 0.26)
	_kucuk_at(Vector3(-0.72, 0.0, 0.48), Color("#8A5A34"), 0.3)
	_kucuk_at(Vector3(0.12, 0.0, 0.62), Color("#C9A06A"), -0.4)
	DogaModelleri.koyun(_t, Vector3(-0.1, 0.0, 0.36), 0.42)


func _kucuk_at(yer: Vector3, renk: Color, donus: float, o: float = 0.44) -> void:
	_t.it(yer, Vector3(0.0, donus, 0.0), Vector3.ONE * o)
	_t.kutu(renk, Vector3(0.7, 0.3, 0.26), Vector3(0.0, 0.62, 0.0))
	for on: float in [-0.26, 0.26]:
		for yan: float in [-0.08, 0.08]:
			_t.kutu(renk.darkened(0.2), Vector3(0.09, 0.5, 0.09), Vector3(on, 0.25, yan))
	_t.cubuk(renk, Vector3(0.3, 0.7, 0.0), Vector3(0.48, 1.06, 0.0), 0.18)
	_t.kutu(renk, Vector3(0.32, 0.15, 0.15), Vector3(0.58, 1.04, 0.0), Vector3(0.0, 0.0, -0.5))
	_t.cubuk(renk.darkened(0.4), Vector3(-0.36, 0.7, 0.0), Vector3(-0.46, 0.36, 0.0), 0.08)
	_t.cek()


## Renk renk cepheli dükkân evleri.
func _sira_ev() -> void:
	var renkler: Array[Color] = [Color("#E3B34C"), Color("#5AA0A8"), Color("#D97F6A"), Color("#8FB56A"),
			Color("#C9A0C4"), Color("#5B86B8")]
	_blok(Color("#A39C90"), 2.26, 0.02, 0.5, 0.0, 0.6)
	for i: int in 6:
		var x: float = -0.92 + i * 0.368
		var boy: float = 0.62 + 0.06 * ((i * 5) % 3)
		_blok(renkler[i], 0.35, boy, 0.86, x, -0.2)
		_t.cati(KIREMIT, Vector3(0.36, 0.24, 0.94), Vector3(x, boy, -0.2))
		_blok(BEYAZ, 0.36, 0.05, 0.05, x, 0.24, boy * 0.52)
		_blok(renkler[i].lightened(0.35), 0.3, 0.12, 0.03, x, 0.24, boy * 0.56)
		for p: int in 3:
			_kemerli(renkler[(i + 2) % 6].darkened(0.25), 0.075, 0.19, x - 0.1 + p * 0.1, 0.24, boy * 0.64)
		_blok(KOYU, 0.26, boy * 0.44, 0.03, x, 0.235)
		for yan: float in [-0.155, 0.155]:
			_blok(BEYAZ, 0.045, boy * 0.5, 0.045, x + yan, 0.4)
		_blok(renkler[i].darkened(0.12), 0.35, 0.04, 0.2, x, 0.33, boy * 0.5)
	for i: int in 5:
		_t.kure(Color("#D9342B"), 0.045, Vector3(-0.74 + i * 0.37, 0.44, 0.46), Vector3(1.0, 1.2, 1.0))
	# Üç tekerli bisiklet.
	for w: Vector2 in [Vector2(-0.3, 0.62), Vector2(-0.3, 0.8), Vector2(-0.02, 0.71)]:
		_t.halka(KOYU, 0.085, 0.015, Vector3(w.x, 0.1, w.y), Vector3(PI * 0.5, 0.0, 0.0))
	_blok(Color("#C0392B"), 0.2, 0.06, 0.18, -0.3, 0.71, 0.12)
	_blok(YALDIZ, 0.24, 0.02, 0.2, -0.3, 0.71, 0.36)


## Karlı geçitte taş kervansaray.
func _kervansaray() -> void:
	var tas: Color = _renk(0, Color("#A79C88"))
	DogaModelleri.dag(_t, Vector3(-0.72, 0.0, -0.64), 1.2, Color("#7F8A82"), true)
	DogaModelleri.dag(_t, Vector3(0.5, 0.0, -0.68), 1.45, Color("#76827C"), true)
	_blok(tas, 1.5, 0.46, 0.86, -0.05, 0.0)
	_disler(tas.lightened(0.06), Vector2(-0.78, 0.4), Vector2(0.68, 0.4), 0.46, 10, 0.08)
	for x: float in [-0.8, 0.7]:
		_kule(tas.lightened(0.04), tas, 0.15, 0.56, x, 0.4, 0.0, 0.0)
	_blok(tas.lightened(0.05), 0.44, 0.7, 0.24, -0.05, 0.42)
	_kemerli(KOYU, 0.24, 0.46, -0.05, 0.55)
	_boru(tas, 0.27, 0.27, 0.12, -0.05, -0.12, 0.46, 12)
	_t.kubbe(tas.lightened(0.05), 0.28, Vector3(-0.05, 0.58, -0.12), Vector3(1.0, 0.9, 1.0))
	for i: int in 3:
		for z: float in [-0.2, 0.1]:
			_t.kubbe(tas.lightened(0.02), 0.1, Vector3(-0.62 + i * 0.13, 0.46, z), Vector3(1.0, 0.7, 1.0))
			_t.kubbe(tas.lightened(0.02), 0.1, Vector3(0.3 + i * 0.13, 0.46, z), Vector3(1.0, 0.7, 1.0))
	# Yüklü deve kervanı.
	for i: int in 3:
		_t.it(Vector3(0.36 + i * 0.32, 0.0, 0.72), Vector3.ZERO, Vector3.ONE * 0.3)
		_t.kure(Color("#C99B62"), 0.3, Vector3(0.0, 0.8, 0.0), Vector3(1.5, 0.85, 0.75))
		_t.kure(Color("#C99B62"), 0.17, Vector3(0.0, 1.06, 0.0))
		_t.kutu(Color("#B33A32"), Vector3(0.4, 0.3, 0.7), Vector3(0.0, 0.9, 0.0))
		for on: float in [-0.28, 0.28]:
			_t.kutu(Color("#A87C48"), Vector3(0.12, 0.66, 0.3), Vector3(on, 0.33, 0.0))
		_t.cubuk(Color("#C99B62"), Vector3(0.4, 0.8, 0.0), Vector3(0.64, 1.3, 0.0), 0.15)
		_t.kutu(Color("#C99B62"), Vector3(0.28, 0.15, 0.15), Vector3(0.74, 1.32, 0.0))
		_t.cek()


## Çarşılar: "kubbeli" (dizi dizi küçük kubbe), "suk" (kızıl duvar ve kare minare), "tente" (baharat tezgâhları).
func _carsi() -> void:
	match _tip:
		"suk":
			var kizil: Color = _renk(0, Color("#C06B4A"))
			_blok(kizil, 1.3, 0.42, 0.7, -0.3, -0.36)
			_disler(kizil, Vector2(-0.92, -0.04), Vector2(0.32, -0.04), 0.42, 9, 0.08)
			for i: int in 4:
				_kemerli(KOYU, 0.18, 0.28, -0.78 + i * 0.3, -0.005)
			_blok(kizil.lightened(0.06), 0.36, 1.18, 0.36, 0.72, -0.42)
			for y: float in [0.5, 0.78]:
				_kemerli(BEYAZ, 0.13, 0.17, 0.72, -0.235, y)
				_kemerli(KOYU, 0.08, 0.12, 0.72, -0.225, y + 0.01)
			_blok(Color("#3E9A8C"), 0.37, 0.09, 0.37, 0.72, -0.42, 1.04)
			_disler(kizil.lightened(0.06), Vector2(0.56, -0.27), Vector2(0.88, -0.27), 1.18, 3, 0.07)
			_blok(kizil.lightened(0.08), 0.18, 0.24, 0.18, 0.72, -0.42, 1.18)
			_t.kubbe(kizil.lightened(0.08), 0.1, Vector3(0.72, 1.42, -0.42), Vector3(1.0, 1.0, 1.0))
			for i: int in 3:
				_t.kure(YALDIZ, 0.045 - i * 0.01, Vector3(0.72, 1.55 + i * 0.07, -0.42))
			_tezgah(-0.8, 0.42, Color("#D9A441"), [Color("#E0762F"), Color("#C0392B"), Color("#F0C24B")])
			_tezgah(-0.22, 0.5, Color("#3E7FB5"), [Color("#7A3E8C"), Color("#3E9A58"), Color("#E0762F")])
			_tezgah(0.38, 0.42, Color("#B33A32"), [Color("#F0C24B"), Color("#8A5A34"), Color("#C0392B")])
			DogaModelleri.palmiye(_t, Vector3(0.98, 0.0, 0.42), 1.05)
		"tente":
			# Oymalı kapılı beyaz ev, önünde renkli tenteler ve baharat yığınları.
			_deniz(0.66)
			_blok(BEYAZ, 0.86, 0.86, 0.6, -0.5, -0.42)
			_blok(AHSAP, 0.9, 0.05, 0.22, -0.5, -0.06, 0.44)
			for i: int in 5:
				_blok(AHSAP, 0.03, 0.18, 0.03, -0.9 + i * 0.2, 0.03, 0.48)
			_blok(Color("#A9B0B4"), 0.96, 0.05, 0.7, -0.5, -0.42, 0.86)
			_kemerli(AHSAP.darkened(0.15), 0.22, 0.38, -0.5, -0.11)
			_t.kutu(YALDIZ, Vector3(0.03, 0.3, 0.02), Vector3(-0.5, 0.17, -0.09))
			_pencereler(3, -0.9, -0.1, -0.115, 0.56, 0.12, 0.2, AHSAP)
			_blok(BEYAZ.darkened(0.06), 0.72, 0.6, 0.52, 0.5, -0.46)
			_blok(KIREMIT, 0.8, 0.05, 0.6, 0.5, -0.46, 0.6)
			_kemerli(KOYU, 0.16, 0.3, 0.5, -0.19)
			_tezgah(-0.72, 0.34, Color("#C0392B"), [Color("#E0762F"), Color("#F0C24B"), Color("#8A3E2A")])
			_tezgah(-0.08, 0.4, Color("#E3B34C"), [Color("#C0392B"), Color("#6B8A3C"), Color("#E0A23A")])
			_tezgah(0.56, 0.34, Color("#3E9A7C"), [Color("#7A4A2C"), Color("#F0C24B"), Color("#C9553F")])
			DogaModelleri.palmiye(_t, Vector3(1.0, 0.0, 0.08), 1.2)
			_yelkenli(AHSAP, BEYAZ, 0.82, 0.77, 0.52, 0.1)
		_:
			# "kubbeli": üstü dizi dizi kubbe ve tonozlu kapalı çarşı, köşede tek minareli cami.
			var duvar: Color = _renk(0, Color("#CDB08A"))
			var cati: Color = _renk(1, Color("#B5603E"))
			_blok(duvar, 1.72, 0.36, 1.06, -0.12, -0.12)
			for i: int in 5:
				for j: int in 3:
					var x: float = -0.8 + i * 0.34
					var z: float = -0.46 + j * 0.34
					_blok(cati, 0.33, 0.07, 0.33, x, z, 0.36)
					_t.kubbe(cati.lightened(0.05), 0.145, Vector3(x, 0.43, z), Vector3(1.0, 0.75, 1.0))
					_boru(CAM, 0.035, 0.035, 0.03, x, z, 0.53, 6)
			_blok(duvar.lightened(0.08), 0.5, 0.56, 0.2, -0.12, 0.44)
			_kemerli(KOYU, 0.26, 0.42, -0.12, 0.55)
			_t.kutu(Color("#2F7F5C"), Vector3(0.34, 0.07, 0.02), Vector3(-0.12, 0.49, 0.55))
			_t.kutu(YALDIZ, Vector3(0.24, 0.03, 0.03), Vector3(-0.12, 0.49, 0.555))
			for x: float in [-0.82, -0.55, 0.32, 0.58]:
				_kemerli(KOYU, 0.13, 0.22, x, 0.415)
				_t.kutu(Color("#C0392B") if x < 0.0 else Color("#3E7FB5"), Vector3(0.2, 0.02, 0.14),
						Vector3(x, 0.26, 0.48), Vector3(0.35, 0.0, 0.0))
			# Sokak satıcısının halıları ve bakırları.
			_t.silindir(Color("#B33A32"), 0.05, 0.05, 0.34, Vector3(0.42, 0.05, 0.68), Vector3(0.0, 0.3, PI * 0.5), 8)
			_t.silindir(Color("#2F6DB0"), 0.05, 0.05, 0.34, Vector3(0.44, 0.05, 0.79), Vector3(0.0, 0.3, PI * 0.5), 8)
			_blok(Color("#C0392B"), 0.36, 0.015, 0.24, -0.62, 0.72)
			_blok(YALDIZ, 0.26, 0.018, 0.15, -0.62, 0.72)
			_t.kure(Color("#C77B3F"), 0.06, Vector3(-0.2, 0.05, 0.74))
			_t.kure(YALDIZ, 0.05, Vector3(-0.06, 0.045, 0.78))
			_blok(BEYAZ, 0.34, 0.36, 0.34, 0.93, -0.42)
			_t.kubbe(Color("#8A97A0"), 0.19, Vector3(0.93, 0.36, -0.42), Vector3(1.0, 0.9, 1.0))
			_koni(YALDIZ, 0.02, 0.1, 0.93, -0.42, 0.52, 6)
			_minare(BEYAZ, Color("#6C7680"), 1.02, -0.12, 1.05, 0.045)


## Renkli tenteli tezgâh ve üstünde baharat yığınları.
func _tezgah(x: float, z: float, tente: Color, yiginlar: Array[Color]) -> void:
	for sx: float in [-0.22, 0.22]:
		_blok(AHSAP, 0.025, 0.4, 0.025, x + sx, z + 0.12)
		_blok(AHSAP, 0.025, 0.46, 0.025, x + sx, z - 0.14)
	_t.kutu(tente, Vector3(0.52, 0.025, 0.38), Vector3(x, 0.44, z), Vector3(0.2, 0.0, 0.0))
	for i: int in 3:
		_t.kutu(BEYAZ, Vector3(0.07, 0.028, 0.385), Vector3(x - 0.17 + i * 0.17, 0.441, z), Vector3(0.2, 0.0, 0.0))
	_blok(AHSAP.lightened(0.15), 0.46, 0.12, 0.24, x, z + 0.02)
	for i: int in 3:
		_koni(yiginlar[i], 0.07, 0.11, x - 0.15 + i * 0.15, z + 0.03, 0.12, 8)


# --- Afrika -------------------------------------------------------------------------

## Sazdan büyük kubbe: "davul" önünde kutsal davullarla, "buyuk" çitli avluda.
func _kubbe_ev() -> void:
	var saz: Color = _renk(0, SAZ)
	if _tip == "davul":
		for k: Array in [[-0.5, -0.3, 0.5], [0.52, -0.36, 0.4]]:
			var r: float = float(k[2])
			_boru(Color("#A9703F"), r * 0.86, r * 0.86, 0.2, float(k[0]), float(k[1]), 0.0, 14)
			_boru(saz, r * 1.14, r * 0.62, r * 0.62, float(k[0]), float(k[1]), 0.18, 14)
			_boru(saz.lightened(0.06), r * 0.62, r * 0.1, r * 0.6, float(k[0]), float(k[1]), 0.18 + r * 0.62, 14)
			_koni(AHSAP, 0.04, 0.16, float(k[0]), float(k[1]), 0.18 + r * 1.2, 6)
			_kemerli(KOYU, 0.18, 0.24, float(k[0]), float(k[1]) + r * 0.95)
		for i: int in 7:
			var a: float = PI * (0.08 + 0.84 * i / 6.0)
			var x: float = -cos(a) * 0.78
			var z: float = 0.2 + sin(a) * 0.42
			var o: float = 1.25 if i == 3 else 1.0
			_boru(Color("#8E5A38"), 0.075 * o, 0.1 * o, 0.24 * o, x, z, 0.0, 10)
			_boru([Color("#C0392B"), BEYAZ, Color("#3E8A4E")][i % 3], 0.103 * o, 0.103 * o, 0.05 * o, x, z, 0.15 * o,
					10)
			_boru(Color("#F2E6CC"), 0.1 * o, 0.1 * o, 0.02, x, z, 0.24 * o, 10)
		return
	_blok(Color("#C08A58"), 2.1, 0.02, 1.6, 0.0, 0.0)
	_boru(saz, 0.78, 0.7, 0.26, -0.05, -0.2, 0.0, 18)
	_boru(saz.lightened(0.04), 0.7, 0.44, 0.36, -0.05, -0.2, 0.26, 18)
	_boru(saz.lightened(0.08), 0.44, 0.1, 0.36, -0.05, -0.2, 0.62, 18)
	for i: int in 3:
		_boru(saz.darkened(0.2), 0.72 - i * 0.14, 0.72 - i * 0.14, 0.02, -0.05, -0.2, 0.26 + i * 0.17, 18)
	_koni(AHSAP, 0.05, 0.16, -0.05, -0.2, 0.96, 6)
	_blok(AHSAP, 0.44, 0.3, 0.12, -0.05, 0.55)
	_t.kubbe(saz, 0.3, Vector3(-0.05, 0.24, 0.48), Vector3(1.0, 0.75, 0.7))
	_kemerli(KOYU, 0.26, 0.32, -0.05, 0.62)
	for i: int in 26:
		var x: float = -1.06 + i * 0.085
		if absf(x + 0.05) < 0.22:
			continue
		_t.cubuk(AHSAP.lightened(0.15), Vector3(x, 0.0, 0.76), Vector3(x + 0.05, 0.22, 0.76), 0.03)
	_blok(AHSAP, 2.12, 0.025, 0.03, 0.0, 0.77, 0.15)
	for k: Vector2 in [Vector2(0.95, 0.3), Vector2(-1.0, 0.36)]:
		_boru(Color("#A9703F"), 0.13, 0.13, 0.16, k.x, k.y, 0.0, 10)
		_koni(saz, 0.2, 0.24, k.x, k.y, 0.16, 10)
	DogaModelleri.muz(_t, Vector3(0.96, 0.0, -0.55), 0.85)
	DogaModelleri.muz(_t, Vector3(-1.0, 0.0, -0.5), 0.75)


## Denize inen yamaçta üst üste beyaz küp evler.
func _kasba() -> void:
	_deniz(0.6)
	_t.it(Vector3(0.0, 0.0, -0.36), Vector3.ZERO, Vector3(1.0, 1.0, 0.5))
	_kesik(Color("#8FA060"), 2.1, 0.9, 0.92, 0.0, 0.0)
	_t.cek()
	for sira: int in 5:
		for i: int in 6 - sira:
			var x: float = (i - (5 - sira) * 0.5) * 0.33 + 0.05 * (sira % 2)
			var z: float = 0.42 - sira * 0.21
			var boy: float = 0.24 + 0.07 * ((i * 3 + sira) % 3)
			var y: float = 0.02 + sira * 0.2
			_blok(BEYAZ.darkened(0.03 * ((i + sira) % 3)), 0.31, boy, 0.27, x, z, y)
			_blok(Color("#D9C39A"), 0.27, 0.02, 0.23, x, z, y + boy)
			_pencereler(1, x - 0.1, x + 0.02, z + 0.14, y + boy * 0.5, 0.055, 0.08, Color("#2F6DB0"))
			if (i + sira) % 2 == 0:
				_kemerli(Color("#3E7F5C"), 0.08, 0.13, x + 0.08, z + 0.14, y + 0.01)
	_blok(Color("#D9C39A"), 0.5, 0.34, 0.3, 0.05, -0.62, 0.98)
	_disler(Color("#D9C39A"), Vector2(-0.18, -0.48), Vector2(0.28, -0.48), 1.32, 4, 0.07)
	_blok(BEYAZ, 0.13, 0.66, 0.13, -0.62, 0.02, 0.5)
	_disler(BEYAZ, Vector2(-0.68, 0.06), Vector2(-0.56, 0.06), 1.16, 2, 0.05)
	_t.kubbe(BEYAZ, 0.055, Vector3(-0.62, 1.16, 0.02), Vector3(1.0, 1.4, 1.0))
	_yelkenli(AHSAP, Color("#E8C98A"), 0.6, 0.76, 0.54, 0.15)


## Tuğla kemerli, köşe kuleli sultan sarayı.
func _foumban() -> void:
	var tugla: Color = _renk(0, Color("#B96A48"))
	_blok(Color("#C08A58"), 2.1, 0.03, 1.6, 0.0, 0.0)
	_blok(tugla, 1.5, 0.72, 0.62, 0.0, -0.2)
	for x: float in [-0.72, 0.72]:
		_blok(tugla.lightened(0.05), 0.32, 0.9, 0.7, x, -0.18)
		_kesik(KIREMIT, 0.42, 0.08, 0.2, x, -0.18, 0.9)
	for i: int in 6:
		_kemerli(KOYU, 0.14, 0.28, -0.46 + i * 0.184, 0.115)
		_kemerli(KOYU, 0.14, 0.24, -0.46 + i * 0.184, 0.115, 0.4)
	_blok(BEYAZ, 1.14, 0.035, 0.12, 0.0, 0.14, 0.33)
	_blok(BEYAZ, 1.16, 0.04, 0.1, 0.0, 0.12, 0.7)
	_kesik(KIREMIT, 1.3, 0.9, 0.16, 0.0, -0.2, 0.72)
	_blok(tugla.lightened(0.05), 0.34, 1.16, 0.34, 0.0, 0.12)
	_kemerli(AHSAP, 0.18, 0.34, 0.0, 0.29)
	_kemerli(KOYU, 0.12, 0.2, 0.0, 0.29, 0.86)
	_kesik(KIREMIT, 0.44, 0.06, 0.24, 0.0, 0.12, 1.16)
	# Avluda iki başlı yılan ve çifte çan heykeli.
	_blok(TAS, 0.3, 0.1, 0.2, 0.0, 0.62)
	_t.halka(Color("#7F9A6A"), 0.13, 0.03, Vector3(0.0, 0.24, 0.62), Vector3(PI * 0.5, 0.0, 0.0))
	for x: float in [-0.07, 0.07]:
		_boru(YALDIZ, 0.06, 0.03, 0.12, x, 0.62, 0.17, 8)
	DogaModelleri.palmiye(_t, Vector3(-0.96, 0.0, 0.56), 1.0)
	DogaModelleri.palmiye(_t, Vector3(0.96, 0.0, 0.56), 1.05)


## Dik yamaçlı sofra dağın düzlüğünde taş kale köyü.
func _plato() -> void:
	var kaya: Color = _renk(0, Color("#B08A62"))
	_t.it(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.74))
	_boru(Color("#7A9A52"), 1.1, 0.96, 0.24, 0.0, 0.0, 0.0, 11)
	_boru(kaya, 0.92, 0.84, 0.46, 0.0, 0.0, 0.24, 11)
	_boru(kaya.lightened(0.1), 0.86, 0.86, 0.06, 0.0, 0.0, 0.66, 11)
	_boru(Color("#86A85A"), 0.83, 0.83, 0.05, 0.0, 0.0, 0.7, 11)
	_t.cek()
	for k: Array in [[-0.42, -0.1, 0.17], [-0.08, -0.26, 0.15], [0.3, -0.12, 0.17], [0.52, 0.1, 0.13],
			[-0.16, 0.14, 0.15]]:
		_boru(TAS, float(k[2]), float(k[2]), 0.14, float(k[0]), float(k[1]), 0.74, 10)
		_koni(SAZ, float(k[2]) * 1.4, 0.22, float(k[0]), float(k[1]), 0.87, 10)
		_blok(KOYU, 0.07, 0.11, 0.03, float(k[0]), float(k[1]) + float(k[2]), 0.74)
	for i: int in 7:
		_blok(TAS.darkened(0.08), 0.17, 0.09, 0.07, -0.54 + i * 0.18, 0.42 + 0.06 * sin(PI * i / 6.0), 0.74)
	_t.cubuk(Color("#D9C39A"), Vector3(0.62, 0.1, 0.74), Vector3(0.44, 0.7, 0.5), 0.1)
	_kucuk_at(Vector3(0.16, 0.75, 0.3), Color("#6E4A30"), 0.2, 0.3)
	DogaModelleri.dag(_t, Vector3(-0.96, 0.0, -0.66), 0.8, Color("#8A9488"), false)
	DogaModelleri.kaya(_t, Vector3(-0.92, 0.0, 0.66), 0.3, kaya)


## Göl kıyısında kurutma sergileri, kayıklar ve ağlar.
func _balik() -> void:
	_deniz(0.16, Color("#3F8FC0"))
	for k: Array in [[-0.82, -0.56], [-0.3, -0.62], [0.3, -0.58], [0.84, -0.54]]:
		_boru(Color("#B07A4E"), 0.17, 0.17, 0.2, float(k[0]), float(k[1]), 0.0, 10)
		_koni(SAZ, 0.27, 0.27, float(k[0]), float(k[1]), 0.19, 10)
		_blok(KOYU, 0.08, 0.14, 0.03, float(k[0]), float(k[1]) + 0.17)
	for x: float in [-0.62, 0.2]:
		for sx: float in [-0.26, 0.26]:
			for sz: float in [-0.08, 0.08]:
				_blok(AHSAP, 0.03, 0.17, 0.03, x + sx, -0.08 + sz)
		_blok(SAZ.darkened(0.12), 0.66, 0.03, 0.26, x, -0.08, 0.17)
		for i: int in 5:
			_t.kure(CELIK, 0.05, Vector3(x - 0.24 + i * 0.12, 0.215, -0.08 + 0.05 * (i % 2)), Vector3(1.2, 0.45, 0.5),
					Vector3(0.0, 0.5, 0.0))
	_tekne(Color("#C9553F"), -0.62, 0.42, 0.72, 0.25)
	_tekne(Color("#E3B34C"), 0.08, 0.62, 0.66, -0.2)
	_tekne(Color("#3E9A7C"), 0.72, 0.4, 0.7, 0.35)
	_t.cubuk(AHSAP, Vector3(-0.62, 0.1, 0.42), Vector3(-0.62, 0.62, 0.42), 0.03)
	for x: float in [0.62, 1.02]:
		_blok(AHSAP, 0.03, 0.36, 0.03, x, -0.02)
	_t.kutu(Color("#DCD3BE"), Vector3(0.38, 0.2, 0.012), Vector3(0.82, 0.22, -0.02))
	for i: int in 3:
		_t.kutu(Color("#9C8F74"), Vector3(0.38, 0.012, 0.016), Vector3(0.82, 0.15 + i * 0.07, -0.02))
	DogaModelleri.palmiye(_t, Vector3(-1.02, 0.0, -0.12), 0.95)


## Çölde kuyu, hurma ağaçları ve kara çadır.
func _vaha() -> void:
	_gol(-0.3, 0.1, 0.5, 0.62)
	for k: Array in [[-0.86, -0.1, 1.15], [-0.62, -0.42, 1.3], [-0.1, -0.44, 1.2], [0.24, 0.02, 1.05],
			[-0.72, 0.5, 0.9], [0.1, 0.56, 0.8]]:
		DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
	for i: int in 7:
		var a: float = TAU * i / 7.0
		_t.kure(Color("#6E9A4B"), 0.07, Vector3(-0.3 + cos(a) * 0.53, 0.03, 0.1 + sin(a) * 0.34),
				Vector3(1.2, 0.7, 1.0))
	# Kara çadır.
	_t.cati(_renk(0, Color("#4A3A34")), Vector3(0.62, 0.34, 0.56), Vector3(0.74, 0.06, -0.4))
	_t.cati(Color("#C0503A"), Vector3(0.64, 0.05, 0.2), Vector3(0.74, 0.39, -0.4))
	for sx: float in [-0.3, 0.3]:
		for sz: float in [-0.36, 0.36]:
			_t.cubuk(AHSAP, Vector3(0.74 + sx, 0.2, -0.4 + sz * 0.6), Vector3(0.74 + sx * 1.4, 0.0, -0.4 + sz), 0.02)
	_boru(TAS, 0.13, 0.13, 0.14, 0.5, 0.3, 0.0, 10)
	_boru(KOYU, 0.09, 0.09, 0.02, 0.5, 0.3, 0.13, 10)
	for sx: float in [-0.13, 0.13]:
		_blok(AHSAP, 0.03, 0.42, 0.03, 0.5 + sx, 0.3)
	_blok(AHSAP, 0.32, 0.03, 0.03, 0.5, 0.3, 0.4)
	_koni(Color("#E6CF9A"), 0.27, 0.12, 0.84, 0.6, 0.0, 9)
	_koni(Color("#E6CF9A"), 0.22, 0.1, -0.88, 0.64, 0.0, 9)


## Uzun boynuzlu sığırlar, duman tüten ocak ve sazdan barınaklar.
func _sigir_kampi() -> void:
	for k: Array in [[-0.8, -0.5, 0.24], [0.0, -0.62, 0.22], [0.82, -0.5, 0.25]]:
		_t.kubbe(SAZ, float(k[2]), Vector3(float(k[0]), 0.0, float(k[1])), Vector3(1.0, 1.15, 1.0))
		_koni(SAZ.darkened(0.15), 0.06, 0.12, float(k[0]), float(k[1]), float(k[2]) * 1.1, 6)
		_kemerli(KOYU, 0.13, 0.18, float(k[0]), float(k[1]) + float(k[2]) * 0.96)
	var renkler: Array[Color] = [Color("#D8CDB8"), Color("#9C6A44"), Color("#E9E2D2"), Color("#6E5442"),
			Color("#C9A878")]
	var i: int = 0
	for k: Array in [[-0.72, 0.1, 0.72, 0.3], [-0.2, -0.16, 0.66, -0.4], [0.4, -0.08, 0.72, 0.2],
			[-0.42, 0.56, 0.78, 0.1], [0.62, 0.5, 0.8, -0.3]]:
		_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3(0.0, float(k[3]), 0.0))
		DogaModelleri.sigir(_t, Vector3.ZERO, float(k[2]), renkler[i])
		var o: float = float(k[2])
		for yan: float in [-1.0, 1.0]:
			_t.cubuk(Color("#EFE6D2"), Vector3(0.32, 0.8, yan * 0.22) * o, Vector3(0.28, 1.0, yan * 0.24) * o, 0.022)
		_t.cek()
		i += 1
	for a: int in 3:
		_t.cubuk(AHSAP, Vector3(0.1 + cos(a * 2.1) * 0.12, 0.02, 0.3 + sin(a * 2.1) * 0.12), Vector3(0.1, 0.08, 0.3),
				0.04)
	_koni(Color("#F08A24"), 0.06, 0.18, 0.1, 0.3, 0.05, 6)
	_duman(Color("#C9C6C0"), 0.1, 0.3, 0.42, 0.9)
	DogaModelleri.agac(_t, Vector3(-1.0, 0.0, 0.7), 0.7, Color("#7D9A48"))


## Tepede, kuleli kolej binası ve bahçesi.
func _kolej() -> void:
	var tas: Color = _renk(0, Color("#C97B5C"))
	_t.it(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.8))
	_boru(Color("#6FA24E"), 1.1, 0.96, 0.16, 0.0, 0.0, 0.0, 14)
	_t.cek()
	_blok(tas, 1.5, 0.52, 0.42, 0.0, -0.2, 0.16)
	_t.cati(Color("#5C6672"), Vector3(1.6, 0.24, 0.54), Vector3(0.0, 0.68, -0.2))
	for yan: float in [-1.0, 1.0]:
		_blok(tas, 0.3, 0.52, 0.6, yan * 0.7, -0.06, 0.16)
		_t.cati(Color("#5C6672"), Vector3(0.7, 0.24, 0.36), Vector3(yan * 0.7, 0.68, -0.06),
				Vector3(0.0, PI * 0.5, 0.0))
		_pencereler(1, yan * 0.7 - 0.07, yan * 0.7 + 0.07, 0.25, 0.5, 0.1, 0.14, BEYAZ)
		_pencereler(1, yan * 0.7 - 0.07, yan * 0.7 + 0.07, 0.25, 0.24, 0.1, 0.14, BEYAZ)
	for y: float in [0.24, 0.48]:
		_pencereler(3, -0.54, -0.14, 0.02, y, 0.08, 0.15, BEYAZ)
		_pencereler(3, 0.14, 0.54, 0.02, y, 0.08, 0.15, BEYAZ)
	_blok(tas.lightened(0.05), 0.28, 0.9, 0.28, 0.0, -0.06, 0.16)
	_t.silindir(BEYAZ, 0.09, 0.09, 0.03, Vector3(0.0, 0.9, 0.09), Vector3(PI * 0.5, 0.0, 0.0), 12)
	_t.cubuk(KOYU, Vector3(0.0, 0.9, 0.11), Vector3(0.0, 0.96, 0.11), 0.015)
	_t.cubuk(KOYU, Vector3(0.0, 0.9, 0.11), Vector3(0.04, 0.88, 0.11), 0.015)
	_kesik(Color("#5C6672"), 0.34, 0.03, 0.34, 0.0, -0.06, 1.06)
	_kemerli(AHSAP, 0.14, 0.24, 0.0, 0.085, 0.16)
	_blok(Color("#D9C6A0"), 0.16, 0.02, 0.5, 0.0, 0.36, 0.16)
	for k: Array in [[-0.5, 0.5, 0.62], [0.5, 0.5, 0.66], [-0.98, 0.1, 0.7], [0.98, 0.12, 0.72]]:
		DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.12, float(k[1])), float(k[2]))


## İçinde boyalı sığır resimleri olan kaya sığınağı.
func _magara() -> void:
	var kaya: Color = _renk(0, Color("#B9855A"))
	_t.silindir(kaya, 0.72, 0.56, 1.02, Vector3(-0.52, 0.51, -0.34), Vector3(0.0, 0.4, 0.0), 6)
	_t.silindir(kaya.lightened(0.05), 0.66, 0.5, 0.86, Vector3(0.62, 0.43, -0.36), Vector3(0.0, 0.9, 0.0), 6)
	_blok(kaya.lightened(0.24), 1.5, 0.8, 0.1, 0.05, 0.1)
	_t.kutu(kaya.darkened(0.08), Vector3(1.66, 0.22, 0.5), Vector3(0.05, 0.9, 0.02), Vector3(0.1, 0.0, 0.03))
	_t.kutu(kaya.darkened(0.14), Vector3(1.2, 0.16, 0.5), Vector3(-0.05, 1.06, -0.1), Vector3(0.1, 0.2, -0.04))
	# Kırmızı ve beyaz boyalı sığırlar ve insanlar.
	for k: Array in [[-0.36, 0.42, Color("#9E3428")], [0.02, 0.36, BEYAZ], [0.4, 0.44, Color("#B8492F")],
			[0.2, 0.18, Color("#9E3428")], [-0.22, 0.17, BEYAZ]]:
		var x: float = float(k[0])
		var y: float = float(k[1])
		_boya(k[2], x - 0.11, x + 0.11, y - 0.045, y + 0.05)
		_boya(k[2], x + 0.09, x + 0.15, y, y + 0.12)
		for l: float in [-0.1, -0.05, 0.05, 0.09]:
			_boya(k[2], x + l, x + l + 0.022, y - 0.12, y - 0.04)
		_boya(k[2], x + 0.04, x + 0.07, y + 0.11, y + 0.2)
		_boya(k[2], x + 0.16, x + 0.19, y + 0.11, y + 0.2)
	for i: int in 5:
		_blok(kaya.lightened(0.1), 0.3, 0.05 * (i + 1), 0.09, -0.62, 0.62 - i * 0.09)
	DogaModelleri.agac(_t, Vector3(1.0, 0.0, 0.66), 0.6, Color("#7D9A48"))
	DogaModelleri.kaya(_t, Vector3(-0.98, 0.0, 0.62), 0.32, kaya)


## Mağara duvarında düz boya lekesi.
func _boya(renk: Color, x0: float, x1: float, y0: float, y1: float) -> void:
	_t.kutu(renk, Vector3(x1 - x0, y1 - y0, 0.004), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5 + 0.06, 0.154))


## Kabartmalı, sivri kubbe biçimli toprak evler.
func _musgum() -> void:
	var toprak: Color = _renk(0, Color("#B57A4C"))
	for k: Array in [[-0.62, -0.2, 0.36, 1.12], [0.04, -0.4, 0.4, 1.3], [0.68, -0.1, 0.36, 1.08],
			[-0.2, 0.36, 0.28, 0.78], [0.42, 0.46, 0.26, 0.7]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var r: float = float(k[2])
		var boy: float = float(k[3])
		_t.kubbe(toprak, r, Vector3(x, 0.0, z), Vector3(1.0, boy / r, 1.0))
		for i: int in 3:
			var y: float = boy * (0.3 + i * 0.2)
			var ry: float = r * sqrt(maxf(0.0, 1.0 - (y / boy) * (y / boy)))
			for j: int in 6:
				var a: float = TAU * (j + 0.5 * (i % 2)) / 6.0
				_t.kure(toprak.lightened(0.16), 0.035, Vector3(x + cos(a) * ry, y, z + sin(a) * ry),
						Vector3(1.0, 1.9, 1.0))
		_kemerli(KOYU, r * 0.44, r * 0.86, x, z + r * 0.985)
		_boru(toprak.lightened(0.16), r * 0.12, r * 0.12, 0.03, x, z, boy - 0.03, 8)
	_blok(toprak.darkened(0.08), 0.6, 0.2, 0.07, -0.88, 0.62)
	_blok(toprak.darkened(0.08), 0.5, 0.2, 0.07, 0.9, 0.72)
	_boru(Color("#8E5A38"), 0.08, 0.06, 0.15, 0.06, 0.72, 0.0, 8)
	_boru(Color("#8E5A38"), 0.06, 0.05, 0.11, -0.1, 0.76, 0.0, 8)
	DogaModelleri.agac(_t, Vector3(-1.0, 0.0, -0.62), 0.9, Color("#7D9A48"))


# --- Avrupa ve kutuplar -------------------------------------------------------------

## Yamaca serpilmiş mazgallı beton kubbeler.
func _siginak() -> void:
	var beton: Color = _renk(0, Color("#A9A9A2"))
	_koni(Color("#6E9A4B"), 0.98, 0.42, 0.2, -0.36, 0.0, 10)
	for k: Array in [[-0.62, 0.22, 0.34, 0.0], [0.28, 0.34, 0.4, 0.0], [0.92, 0.0, 0.24, 0.02],
			[0.2, -0.36, 0.27, 0.36], [-0.72, -0.42, 0.22, 0.02]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var r: float = float(k[2])
		var y: float = float(k[3])
		_boru(beton.darkened(0.08), r * 1.04, r, r * 0.32, x, z, y, 14)
		_t.kubbe(beton, r, Vector3(x, y + r * 0.32, z), Vector3(1.0, 0.72, 1.0))
		_t.kutu(KOYU, Vector3(r * 0.9, r * 0.14, 0.05), Vector3(x, y + r * 0.42, z + r * 0.95))
		_t.kutu(beton.lightened(0.08), Vector3(r * 1.05, r * 0.1, 0.12), Vector3(x, y + r * 0.56, z + r * 0.9))
		_t.kure(Color("#7C9A5A"), r * 0.2, Vector3(x - r * 0.4, y + r * 0.92, z), Vector3(1.4, 0.3, 1.2))
	_t.silindir(KOYU, 0.03, 0.03, 0.3, Vector3(0.28, 0.17, 0.82), Vector3(PI * 0.5, 0.0, 0.0), 8)
	DogaModelleri.cam(_t, Vector3(-0.2, 0.0, -0.66), 0.8, Color("#3E6B45"))
	DogaModelleri.cam(_t, Vector3(0.95, 0.0, -0.6), 0.9, Color("#355E3D"))
	DogaModelleri.kaya(_t, Vector3(-0.14, 0.0, 0.72), 0.2, Color("#8E8A83"))


## Dağın içine oyulmuş sığınak: demir kapı, top mazgalları, teleferik.
func _dag_kalesi() -> void:
	DogaModelleri.dag(_t, Vector3(-0.2, 0.0, -0.3), 1.75, Color("#8A929C"), true)
	DogaModelleri.dag(_t, Vector3(0.72, 0.0, -0.46), 1.35, Color("#7E8791"), true)
	_t.silindir(Color("#8A929C"), 0.72, 0.42, 0.62, Vector3(-0.1, 0.31, 0.12), Vector3(0.0, 0.3, 0.0), 7)
	var beton: Color = _renk(0, Color("#B4B4AC"))
	_blok(beton, 0.62, 0.42, 0.14, -0.12, 0.62)
	_blok(KOYU, 0.36, 0.3, 0.03, -0.12, 0.7)
	_blok(METAL, 0.17, 0.29, 0.03, -0.21, 0.715)
	_t.kutu(_renk(1, Color("#C0392B")), Vector3(0.15, 0.13, 0.02), Vector3(0.14, 0.3, 0.7))
	_t.kutu(BEYAZ, Vector3(0.09, 0.03, 0.03), Vector3(0.14, 0.3, 0.705))
	_t.kutu(BEYAZ, Vector3(0.03, 0.09, 0.03), Vector3(0.14, 0.3, 0.705))
	for k: Array in [[-0.52, 0.5, 0.44], [0.3, 0.62, 0.42]]:
		_t.kutu(beton, Vector3(0.24, 0.13, 0.16), Vector3(float(k[0]), float(k[1]), float(k[2])))
		_t.kutu(KOYU, Vector3(0.16, 0.05, 0.03), Vector3(float(k[0]), float(k[1]), float(k[2]) + 0.08))
		_t.silindir(METAL, 0.025, 0.02, 0.26, Vector3(float(k[0]), float(k[1]), float(k[2]) + 0.18),
				Vector3(PI * 0.5, 0.0, 0.0), 8)
	# Teleferik.
	_t.cubuk(METAL, Vector3(0.98, 0.0, 0.5), Vector3(0.98, 0.62, 0.5), 0.05)
	_t.cubuk(METAL, Vector3(0.98, 0.6, 0.5), Vector3(0.66, 1.36, -0.32), 0.016)
	_blok(Color("#D9342B"), 0.2, 0.15, 0.14, 0.86, 0.18, 0.68)
	_blok(CAM, 0.21, 0.07, 0.145, 0.86, 0.18, 0.72)
	_ev(Color("#A9703F"), Color("#6B4A32"), 0.36, 0.17, 0.28, 0.14, 0.62, 0.6)
	DogaModelleri.cam(_t, Vector3(-0.96, 0.0, 0.5), 0.75, Color("#355E3D"))
	DogaModelleri.cam(_t, Vector3(-0.78, 0.0, 0.72), 0.55, Color("#3E6B45"))


## Nehir üstünde kayaya oyulmuş kemerli top galerileri.
func _kazamat() -> void:
	var kaya: Color = _renk(0, Color("#C2AF8C"))
	_deniz(0.52, Color("#5A97A8"))
	_t.silindir(kaya, 0.9, 0.78, 0.86, Vector3(-0.16, 0.43, -0.16), Vector3(0.0, 0.26, 0.0), 8)
	_t.silindir(kaya.darkened(0.06), 0.5, 0.36, 0.6, Vector3(0.74, 0.3, -0.24), Vector3(0.0, 0.6, 0.0), 7)
	for y: float in [0.16, 0.46]:
		for i: int in 5:
			var a: float = 0.32 + i * 0.36
			var r: float = 0.845 - y * 0.08
			_t.it(Vector3(-0.16 + cos(a) * r, y, -0.16 + sin(a) * r), Vector3(0.0, PI * 0.5 - a, 0.0))
			_kemerli(KOYU, 0.15, 0.21, 0.0, 0.0)
			_t.cek()
	_blok(kaya.lightened(0.1), 1.2, 0.12, 0.09, -0.16, 0.36, 0.86)
	_disler(kaya.lightened(0.1), Vector2(-0.72, 0.36), Vector2(0.4, 0.36), 0.96, 8, 0.07)
	_kule(kaya.lightened(0.08), Color("#4A555F"), 0.13, 0.42, -0.72, -0.1, 0.86, 0.3)
	_ev(BEYAZ, Color("#4A555F"), 0.42, 0.26, 0.3, 0.2, -0.1, -0.22, 0.86)
	_ev(Color("#E3C99A"), Color("#4A555F"), 0.3, 0.22, 0.26, 0.17, 0.32, -0.32, 0.86)
	for i: int in 3:
		_blok(kaya.lightened(0.05), 0.11, 0.4, 0.16, 0.5 + i * 0.26, 0.4)
	_blok(kaya.lightened(0.08), 0.9, 0.08, 0.2, 0.72, 0.4, 0.4)
	DogaModelleri.agac(_t, Vector3(0.84, 0.5, -0.3), 0.52, Color("#5C8A3C"))
	DogaModelleri.agac(_t, Vector3(-0.98, 0.0, 0.4), 0.55, Color("#4E7F42"))


## Meydanda gösterişli tuğla lonca evi, basamaklı sivri alınlık.
func _lonca() -> void:
	var tugla: Color = _renk(0, Color("#B9553F"))
	_blok(Color("#A39C90"), 2.2, 0.03, 1.7, 0.0, 0.0)
	_blok(tugla, 0.82, 0.74, 0.86, -0.32, -0.2)
	_t.cati(Color("#7C3E30"), Vector3(0.9, 0.62, 0.8), Vector3(-0.32, 0.74, -0.22), Vector3(0.0, PI * 0.5, 0.0))
	for i: int in 5:
		var en: float = 0.84 - i * 0.17
		_blok(tugla.lightened(0.05), en, 0.15, 0.1, -0.32, 0.22, 0.74 + i * 0.14)
		for x: float in [-1.0, 1.0]:
			_koni(BEYAZ, 0.03, 0.11, -0.32 + x * (en * 0.5 - 0.03), 0.22, 0.88 + i * 0.14, 6)
	_blok(BEYAZ, 0.86, 0.04, 0.04, -0.32, 0.25, 0.42)
	_blok(BEYAZ, 0.86, 0.04, 0.04, -0.32, 0.25, 0.74)
	_t.silindir(YALDIZ, 0.12, 0.12, 0.04, Vector3(-0.32, 0.98, 0.28), Vector3(PI * 0.5, 0.0, 0.0), 14)
	_t.silindir(Color("#24476E"), 0.09, 0.09, 0.05, Vector3(-0.32, 0.98, 0.283), Vector3(PI * 0.5, 0.0, 0.0), 14)
	for x: float in [-0.6, -0.46, -0.18, -0.04]:
		_kemerli(BEYAZ, 0.1, 0.24, x, 0.24, 0.47)
	_kemerli(AHSAP, 0.2, 0.36, -0.32, 0.25)
	for x: float in [-0.62, -0.02]:
		_kemerli(CAM, 0.12, 0.24, x, 0.24, 0.1)
	_koni(YALDIZ, 0.03, 0.2, -0.32, 0.22, 1.48, 6)
	_ev(Color("#E3B34C"), KIREMIT, 0.4, 0.56, 0.62, 0.3, 0.36, -0.28)
	_ev(Color("#8FB0A0"), KIREMIT, 0.38, 0.48, 0.6, 0.28, 0.78, -0.3)
	_blok(tugla.darkened(0.06), 0.26, 0.8, 0.26, 0.98, -0.62)
	_koni(Color("#5B7F74"), 0.2, 0.72, 0.98, -0.62, 0.8, 8)
	_boru(TAS, 0.1, 0.1, 0.22, 0.42, 0.52, 0.0, 8)
	_t.kure(TAS, 0.08, Vector3(0.42, 0.3, 0.52), Vector3(0.8, 1.6, 0.8))
	DogaModelleri.agac(_t, Vector3(-0.98, 0.0, 0.56), 0.6, Color("#5C8A3C"))


## Sarı barok hamam ve dumanı tüten açık havuzlar.
func _hamam() -> void:
	var sari: Color = _renk(0, Color("#E8C25A"))
	_blok(Color("#D9CDB6"), 2.2, 0.05, 1.7, 0.0, 0.0)
	_blok(sari, 1.9, 0.46, 0.4, 0.0, -0.58, 0.05)
	for yan: float in [-1.0, 1.0]:
		_blok(sari, 0.34, 0.46, 0.9, yan * 0.86, -0.1, 0.05)
		_blok(sari.lightened(0.05), 0.36, 0.62, 0.36, yan * 0.86, 0.26, 0.05)
		_t.kubbe(Color("#6FA08E"), 0.19, Vector3(yan * 0.86, 0.67, 0.26), Vector3(1.0, 0.95, 1.0))
		_koni(YALDIZ, 0.02, 0.1, yan * 0.86, 0.26, 0.84, 6)
		_kemerli(BEYAZ, 0.17, 0.32, yan * 0.86, 0.445, 0.05)
	_blok(BEYAZ, 1.92, 0.05, 0.44, 0.0, -0.58, 0.5)
	for i: int in 7:
		_kemerli(BEYAZ, 0.12, 0.3, -0.6 + i * 0.2, -0.375, 0.08)
	_blok(sari.lightened(0.06), 0.5, 0.7, 0.44, 0.0, -0.54, 0.05)
	_boru(BEYAZ, 0.23, 0.23, 0.12, 0.0, -0.54, 0.75, 14)
	_t.kubbe(Color("#6FA08E"), 0.25, Vector3(0.0, 0.87, -0.54), Vector3(1.0, 1.0, 1.0))
	_boru(YALDIZ, 0.06, 0.05, 0.1, 0.0, -0.54, 1.1, 8)
	_koni(YALDIZ, 0.03, 0.12, 0.0, -0.54, 1.2, 6)
	_t.it(Vector3(0.0, 0.05, 0.16), Vector3.ZERO, Vector3(1.0, 1.0, 0.7))
	_t.silindir(BEYAZ, 0.58, 0.58, 0.06, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, 20)
	_t.silindir(Color("#5FC0D0"), 0.52, 0.52, 0.07, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, 20)
	_t.cek()
	for k: Vector2 in [Vector2(-0.24, 0.1), Vector2(0.12, 0.28), Vector2(0.28, 0.06)]:
		_t.kure(Color("#E3B08A"), 0.035, Vector3(k.x, 0.14, k.y))
	_duman(Color("#EAF2F5"), 0.1, 0.12, 0.3, 0.62)
	_duman(Color("#EAF2F5"), -0.3, 0.2, 0.26, 0.5)
	_boru(TAS, 0.09, 0.11, 0.1, 0.0, 0.66, 0.05, 10)
	_boru(SU, 0.09, 0.09, 0.02, 0.0, 0.66, 0.14, 10)


## Göl kıyısında kütük saunalar, iskele ve huş ağaçları.
func _sauna() -> void:
	_deniz(0.22, Color("#4C86A8"))
	for k: Array in [[-0.5, -0.24, 0.72, 0.0], [0.56, -0.34, 0.56, 0.0]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var en: float = float(k[2])
		for i: int in 5:
			for yan: float in [-1.0, 1.0]:
				_t.silindir(Color("#9A6238").lightened(0.05 * (i % 2)), 0.045, 0.045, en * 1.12,
						Vector3(x, 0.045 + i * 0.085, z + yan * en * 0.34), Vector3(0.0, 0.0, PI * 0.5), 8)
				_t.silindir(Color("#9A6238").lightened(0.05 * (i % 2)), 0.045, 0.045, en * 0.8,
						Vector3(x + yan * en * 0.46, 0.045 + i * 0.085, z), Vector3(PI * 0.5, 0.0, 0.0), 8)
		_blok(Color("#8A5630"), en * 0.86, 0.4, en * 0.62, x, z)
		_t.cati(Color("#5F8A4A"), Vector3(en * 1.2, 0.26, en * 0.94), Vector3(x, 0.42, z))
		_blok(KOYU, 0.14, 0.27, 0.03, x + 0.08, z + en * 0.39)
		_blok(YALDIZ, 0.1, 0.1, 0.03, x - 0.17, z + en * 0.39, 0.18)
		_blok(TAS, 0.1, 0.32, 0.1, x + en * 0.3, z - 0.04, 0.46)
		_duman(Color("#E3E6E8"), x + en * 0.3, z - 0.04, 0.86, 0.6)
	_blok(AHSAP.lightened(0.15), 0.2, 0.04, 0.66, -0.42, 0.44, 0.08)
	for z: float in [0.32, 0.72]:
		for x: float in [-0.5, -0.34]:
			_blok(AHSAP, 0.03, 0.12, 0.03, x, z)
	_tekne(Color("#C9553F"), 0.5, 0.56, 0.66, 0.2)
	for i: int in 3:
		_t.silindir(Color("#B98A5C"), 0.04, 0.04, 0.24, Vector3(0.12, 0.04 + (0.07 if i == 2 else 0.0),
				-0.02 + (i % 2) * 0.09 + (0.045 if i == 2 else 0.0)), Vector3(0.0, 0.0, PI * 0.5), 7)
	for k: Array in [[-1.0, -0.62, 0.9], [0.04, -0.66, 1.0], [0.98, -0.7, 0.85], [-1.02, 0.02, 0.62]]:
		_boru(BEYAZ, 0.03, 0.025, float(k[2]) * 0.6, float(k[0]), float(k[1]), 0.0, 6)
		_t.kure(Color("#8DB35A"), float(k[2]) * 0.21, Vector3(float(k[0]), float(k[2]) * 0.74, float(k[1])),
				Vector3(0.85, 1.3, 0.85))


## Kanal boyunda yel değirmenleri ve lale tarlası.
func _degirmen() -> void:
	_t.kutu(SU, Vector3(2.3, 0.03, 0.34), Vector3(0.0, 0.0, 0.16))
	for k: Array in [[-0.62, -0.32, 1.0], [0.42, -0.44, 0.86]]:
		_t.it(Vector3(float(k[0]), 0.0, float(k[1])), Vector3.ZERO, Vector3.ONE * float(k[2]))
		_boru(TUGLA, 0.3, 0.28, 0.26, 0.0, 0.0, 0.0, 8)
		_boru(BEYAZ, 0.4, 0.4, 0.03, 0.0, 0.0, 0.26, 8)
		_boru(_renk(0, Color("#5F7F6A")), 0.26, 0.17, 0.6, 0.0, 0.0, 0.28, 8)
		_t.kubbe(Color("#7A5A3C"), 0.21, Vector3(0.0, 0.88, 0.0), Vector3(1.0, 0.85, 1.1))
		_kemerli(KOYU, 0.13, 0.19, 0.0, 0.28)
		_blok(BEYAZ, 0.07, 0.09, 0.03, 0.0, 0.225, 0.56)
		_t.silindir(AHSAP, 0.03, 0.03, 0.16, Vector3(0.0, 0.95, 0.24), Vector3(PI * 0.5, 0.0, 0.0), 8)
		for i: int in 4:
			_t.it(Vector3(0.0, 0.95, 0.32), Vector3(0.0, 0.0, PI * 0.5 * i + 0.4))
			_t.kutu(AHSAP, Vector3(0.6, 0.03, 0.02), Vector3(0.32, 0.0, 0.0))
			_t.kutu(BEYAZ, Vector3(0.44, 0.13, 0.012), Vector3(0.38, 0.075, 0.0))
			_t.cek()
		_t.cek()
	var laleler: Array[Color] = [Color("#D9342B"), Color("#F0C24B"), Color("#D96BA0"), Color("#F2EEE4"),
			Color("#8A3EA0")]
	for i: int in 5:
		_blok(laleler[i], 0.4, 0.06, 0.38, -0.88 + i * 0.44, 0.6)
		for j: int in 3:
			_blok(Color("#4E8A40"), 0.4, 0.064, 0.03, -0.88 + i * 0.44, 0.48 + j * 0.12)
	_tekne(AHSAP, 0.9, 0.16, 0.42, 0.05)
	_ev(TUGLA, Color("#7C4A36"), 0.32, 0.22, 0.28, 0.2, 0.98, -0.4)
	DogaModelleri.koyun(_t, Vector3(-0.1, 0.0, -0.14), 0.42)


## Kar üstünde kızaklı modüller, uydu çanağı ve penguenler.
func _us() -> void:
	var turuncu: Color = _renk(0, Color("#D9622F"))
	for i: int in 3:
		var x: float = -0.66 + i * 0.56
		for sx: float in [-0.17, 0.17]:
			_blok(METAL, 0.05, 0.22, 0.05, x + sx, -0.36)
			_blok(METAL, 0.05, 0.22, 0.05, x + sx, -0.06)
		_blok(turuncu if i != 1 else Color("#2F6DB0"), 0.52, 0.34, 0.56, x, -0.2, 0.2)
		_blok(BEYAZ, 0.53, 0.05, 0.58, x, -0.2, 0.5)
		_pencereler(3, x - 0.22, x + 0.22, 0.085, 0.32, 0.09, 0.11)
	_t.kure(BEYAZ, 0.2, Vector3(0.88, 0.62, -0.34))
	_boru(METAL, 0.09, 0.09, 0.46, 0.88, -0.34, 0.0, 8)
	_t.cubuk(METAL, Vector3(-0.98, 0.0, -0.5), Vector3(-0.98, 1.05, -0.5), 0.03)
	_t.kutu(turuncu, Vector3(0.3, 0.17, 0.02), Vector3(-0.82, 0.94, -0.5))
	_t.it(Vector3(0.44, 0.0, 0.44), Vector3(0.0, 0.5, -0.5))
	_t.silindir(BEYAZ, 0.05, 0.22, 0.09, Vector3(0.0, 0.32, 0.0), Vector3.ZERO, 14)
	_t.cubuk(METAL, Vector3(0.0, 0.34, 0.0), Vector3(0.0, 0.52, 0.0), 0.02)
	_t.cek()
	_blok(METAL, 0.05, 0.26, 0.05, 0.4, 0.44)
	# Paletli kar aracı.
	_blok(KOYU, 0.42, 0.09, 0.26, -0.62, 0.46)
	_blok(turuncu, 0.36, 0.13, 0.22, -0.62, 0.46, 0.08)
	_blok(CAM, 0.15, 0.1, 0.2, -0.54, 0.46, 0.2)
	for k: Array in [[-0.1, 0.52], [0.04, 0.62], [-0.2, 0.68], [0.78, 0.66]]:
		_t.kure(KOYU, 0.05, Vector3(float(k[0]), 0.085, float(k[1])), Vector3(0.9, 1.6, 0.9))
		_t.kure(BEYAZ, 0.042, Vector3(float(k[0]) + 0.01, 0.08, float(k[1]) + 0.02), Vector3(0.8, 1.4, 0.8))
		_t.kure(YALDIZ, 0.016, Vector3(float(k[0]) + 0.02, 0.15, float(k[1]) + 0.05))
	DogaModelleri.buz(_t, Vector3(0.98, 0.0, 0.32), 0.44)
	DogaModelleri.buz(_t, Vector3(-1.0, 0.0, 0.06), 0.36)


## Deniz feneri: "seker" kırmızı-beyaz çizgili ve palmiyeli, "kaya" siyah-beyaz ve kayalıkta.
func _fener() -> void:
	var kayalik: bool = _tip == "kaya"
	var cizgi: Color = _renk(0, Color("#D9342B"))
	_t.kutu(SU, Vector3(2.3, 0.03, 1.78), Vector3.ZERO)
	_t.it(Vector3(-0.12, 0.0, -0.1), Vector3.ZERO, Vector3(1.0, 1.0, 0.76))
	_boru(Color("#8E8A83") if kayalik else Color("#E6D3A0"), 0.88, 0.76, 0.1 if not kayalik else 0.2, 0.0, 0.0, 0.0, 12)
	_boru(CIM, 0.68, 0.58, 0.05, 0.0, 0.0, 0.1 if not kayalik else 0.2, 12)
	_t.cek()
	var y: float = 0.14 if not kayalik else 0.24
	for i: int in 6:
		var r: float = 0.2 - i * 0.015
		_boru(cizgi if i % 2 == 0 else BEYAZ, r, r - 0.015, 0.19, -0.26, -0.16, y + i * 0.19, 14)
	var tepe: float = y + 6 * 0.19
	_boru(KOYU, 0.17, 0.17, 0.035, -0.26, -0.16, tepe, 14)
	_boru(Color("#FFE08A"), 0.085, 0.085, 0.15, -0.26, -0.16, tepe + 0.035, 10)
	_boru(KOYU, 0.012, 0.012, 0.17, -0.17, -0.16, tepe + 0.03, 4)
	_koni(cizgi if not kayalik else KOYU, 0.14, 0.14, -0.26, -0.16, tepe + 0.185, 12)
	_kemerli(KOYU, 0.1, 0.18, -0.26, 0.035, y)
	_ev(BEYAZ, cizgi if not kayalik else Color("#5C6672"), 0.42, 0.2, 0.28, 0.16, 0.28, -0.16, y)
	if kayalik:
		for k: Array in [[-0.86, 0.3, 0.34], [0.5, 0.42, 0.3], [0.74, -0.3, 0.32], [-0.3, 0.6, 0.24]]:
			DogaModelleri.kaya(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#7F7B75"))
		DogaModelleri.koyun(_t, Vector3(0.12, y, 0.22), 0.4)
		DogaModelleri.koyun(_t, Vector3(-0.56, y, 0.16), 0.36)
	else:
		for k: Array in [[-0.74, 0.02, 0.95], [0.5, 0.2, 0.85], [0.06, 0.34, 0.7]]:
			DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.1, float(k[1])), float(k[2]))
	_yelkenli(AHSAP if kayalik else BEYAZ, BEYAZ, 0.72, 0.6, 0.62, 0.2)
	for d: Vector2 in [Vector2(-0.8, 0.72), Vector2(0.2, 0.78), Vector2(0.96, 0.0)]:
		_t.kutu(SU.lightened(0.55), Vector3(0.2, 0.012, 0.03), Vector3(d.x, 0.02, d.y))


# --- Amerika ve Okyanusya -----------------------------------------------------------

## Kızıl akçaağaçlar arasında şurup kaynatma kulübesi.
func _seker_evi() -> void:
	_ev(Color("#8E5A38"), Color("#5A3E2C"), 0.92, 0.36, 0.6, 0.3, -0.1, -0.12)
	_t.cati(Color("#5A3E2C"), Vector3(0.34, 0.12, 0.26), Vector3(-0.1, 0.66, -0.12))
	_blok(Color("#8E5A38"), 0.28, 0.1, 0.16, -0.1, -0.12, 0.6)
	_duman(Color("#EDEFF0"), -0.1, -0.12, 0.88, 1.0)
	_blok(TUGLA, 0.12, 0.56, 0.12, 0.34, -0.26)
	for i: int in 4:
		_t.silindir(Color("#B98A5C"), 0.05, 0.05, 0.3, Vector3(0.56, 0.05 + floorf(i / 2.0) * 0.09,
				-0.02 + (i % 2) * 0.11), Vector3(0.0, 0.0, PI * 0.5), 7)
	var kizillar: Array[Color] = [Color("#C9402B"), Color("#E0762F"), Color("#D9A23A"), Color("#B8321F")]
	var i: int = 0
	for k: Array in [[-0.94, -0.5, 1.05], [-0.92, 0.36, 0.95], [0.86, -0.56, 1.1], [0.92, 0.32, 0.95],
			[0.3, -0.72, 0.95], [-0.4, -0.72, 0.9]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), kizillar[i % 4])
		i += 1
	for k: Vector2 in [Vector2(-0.84, 0.44), Vector2(0.84, 0.4)]:
		_boru(CELIK, 0.05, 0.065, 0.1, k.x, k.y, 0.12, 8)
	for x: float in [-0.3, -0.12, 0.06]:
		_boru(_renk(0, Color("#C0392B")), 0.055, 0.055, 0.14, x, 0.5, 0.0, 8)
		_boru(YALDIZ, 0.03, 0.03, 0.05, x, 0.5, 0.14, 8)
	_blok(KAR, 0.6, 0.03, 0.3, 0.42, 0.62)
	_blok(KAR, 0.5, 0.03, 0.26, -0.7, 0.72)
	_t.kutu(Color("#D9342B"), Vector3(0.13, 0.13, 0.02), Vector3(-0.36, 0.3, 0.19), Vector3(0.0, 0.0, PI * 0.25))


## Bulut ormanının tepesinde asma köprüyle bağlı gözlem kuleleri.
func _orman_ust() -> void:
	for k: Array in [[-0.95, -0.5, 1.2], [-0.5, -0.66, 1.35], [0.0, -0.6, 1.25], [0.52, -0.66, 1.4],
			[0.98, -0.46, 1.2], [-0.98, 0.2, 1.0], [0.98, 0.28, 1.05], [-0.3, 0.62, 0.72], [0.42, 0.66, 0.78]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]),
				Color("#3F7A3C").lightened(0.08 * (int(float(k[2]) * 100.0) % 3)))
	for x: float in [-0.62, 0.62]:
		for sx: float in [-0.12, 0.12]:
			for sz: float in [-0.12, 0.12]:
				_t.cubuk(AHSAP, Vector3(x + sx * 1.3, 0.0, 0.05 + sz * 1.3), Vector3(x + sx, 0.92, 0.05 + sz), 0.05)
		_blok(AHSAP.lightened(0.12), 0.42, 0.05, 0.42, x, 0.05, 0.9)
		_blok(_renk(0, Color("#E3D7BF")), 0.28, 0.2, 0.28, x, 0.05, 0.95)
		_kesik(_renk(1, Color("#5F8A4A")), 0.48, 0.06, 0.2, x, 0.05, 1.15)
		_pencereler(2, x - 0.12, x + 0.12, 0.195, 1.0, 0.07, 0.1)
		_t.cubuk(AHSAP, Vector3(x, 0.0, 0.42), Vector3(x, 0.92, 0.27), 0.06)
	for i: int in 9:
		var t: float = (i + 0.5) / 9.0
		var x: float = lerpf(-0.42, 0.42, t)
		var y: float = 0.92 - 0.13 * sin(PI * t)
		_t.kutu(AHSAP.lightened(0.2), Vector3(0.075, 0.02, 0.16), Vector3(x, y, 0.05))
		for z: float in [-0.08, 0.08]:
			_t.kutu(AHSAP, Vector3(0.012, 0.13, 0.012), Vector3(x, y + 0.07, 0.05 + z))
			_t.kutu(AHSAP, Vector3(0.1, 0.014, 0.014), Vector3(x, y + 0.13, 0.05 + z))
	for k: Array in [[-0.3, 0.5, -0.3, 0.8], [0.3, 0.42, -0.34, 1.0], [0.9, 0.7, 0.06, 0.7]]:
		_t.kure(Color("#F0F5F7"), 0.13 * float(k[3]), Vector3(float(k[0]), float(k[1]), float(k[2])),
				Vector3(1.9, 0.6, 1.0))
	# Tukan.
	_t.kure(KOYU, 0.05, Vector3(0.06, 0.99, 0.13))
	_t.cubuk(Color("#F0A23A"), Vector3(0.08, 1.0, 0.13), Vector3(0.18, 0.98, 0.15), 0.035)


## Buz dağlarının önünde renkli ahşap evler ve araştırma istasyonu.
func _renkli_evler() -> void:
	_deniz(0.34, Color("#3F7FA8"))
	_t.silindir(Color("#8E949A"), 0.66, 0.44, 0.24, Vector3(-0.5, 0.12, -0.2), Vector3(0.0, 0.4, 0.0), 7)
	_t.silindir(Color("#7F868C"), 0.62, 0.4, 0.17, Vector3(0.52, 0.085, -0.22), Vector3(0.0, 0.8, 0.0), 7)
	var renkler: Array[Color] = [Color("#C9402B"), Color("#2F6DB0"), Color("#E3B34C"), Color("#3E8A5C"),
			Color("#B8492F")]
	var i: int = 0
	for k: Array in [[-0.72, -0.1, 0.22], [-0.36, -0.28, 0.22], [0.3, -0.12, 0.15], [0.7, -0.26, 0.15],
			[-0.52, -0.56, 0.1]]:
		_ev(renkler[i], Color("#3F474F"), 0.32, 0.22, 0.26, 0.2, float(k[0]), float(k[1]), float(k[2]))
		i += 1
	_blok(BEYAZ, 0.34, 0.28, 0.3, 0.32, -0.62, 0.05)
	_t.kubbe(CELIK, 0.17, Vector3(0.32, 0.33, -0.62), Vector3(1.0, 1.0, 1.0))
	_t.kutu(KOYU, Vector3(0.05, 0.16, 0.05), Vector3(0.32, 0.42, -0.48), Vector3(-0.5, 0.0, 0.0))
	DogaModelleri.buz(_t, Vector3(-0.1, 0.0, 0.62), 0.72)
	DogaModelleri.buz(_t, Vector3(0.78, 0.0, 0.52), 0.5)
	DogaModelleri.buz(_t, Vector3(-0.92, 0.0, 0.66), 0.42)
	_tekne(Color("#C9402B"), 0.3, 0.74, 0.5, 0.3)
	DogaModelleri.dag(_t, Vector3(0.94, 0.0, -0.66), 1.0, Color("#7F8892"), true)
	DogaModelleri.dag(_t, Vector3(-0.98, 0.0, -0.66), 0.9, Color("#76808A"), true)


## Damında dev hasır şapka duran atölye.
func _sapka() -> void:
	_ev(_renk(0, Color("#E9D9B4")), KIREMIT, 1.06, 0.42, 0.62, 0.22, -0.16, -0.2)
	_blok(_renk(1, Color("#3E7FB5")), 1.08, 0.12, 0.64, -0.16, -0.2)
	_t.silindir(Color("#F1E3BC"), 0.42, 0.4, 0.035, Vector3(-0.16, 0.74, -0.2), Vector3(0.08, 0.0, 0.05), 20)
	_t.silindir(Color("#F1E3BC"), 0.24, 0.19, 0.22, Vector3(-0.155, 0.86, -0.19), Vector3(0.08, 0.0, 0.05), 16)
	_t.silindir(KOYU, 0.245, 0.235, 0.06, Vector3(-0.16, 0.785, -0.195), Vector3(0.08, 0.0, 0.05), 16)
	# Önde kalıplar ve kuruyan şapkalar.
	for i: int in 4:
		var x: float = -0.72 + i * 0.3
		_blok(AHSAP, 0.03, 0.22, 0.03, x, 0.42)
		_t.silindir(Color("#F1E3BC"), 0.115, 0.11, 0.015, Vector3(x, 0.24, 0.42), Vector3.ZERO, 14)
		_t.silindir(Color("#F1E3BC"), 0.06, 0.05, 0.07, Vector3(x, 0.28, 0.42), Vector3.ZERO, 12)
		_t.silindir([Color("#C0392B"), KOYU, Color("#2F6DB0"), Color("#3E8A5C")][i], 0.063, 0.061, 0.02,
				Vector3(x, 0.255, 0.42), Vector3.ZERO, 12)
	for i: int in 3:
		_t.cubuk(Color("#C9B06A"), Vector3(0.62 + i * 0.05, 0.0, 0.3), Vector3(0.68, 0.46, 0.3), 0.05)
	_t.kutu(Color("#A8492F"), Vector3(0.24, 0.03, 0.03), Vector3(0.68, 0.24, 0.32))
	DogaModelleri.dag(_t, Vector3(0.78, 0.0, -0.6), 1.35, Color("#7C8A78"), true)
	DogaModelleri.palmiye(_t, Vector3(-0.98, 0.0, -0.5), 1.05)
	DogaModelleri.agac(_t, Vector3(0.98, 0.0, 0.56), 0.6, Color("#4E8A40"))


## Kızıl oymalı, geniş saçaklı toplanma evi.
func _toplanma_evi() -> void:
	var kizil: Color = _renk(0, Color("#A63A2A"))
	_blok(Color("#7FA85A"), 2.2, 0.03, 1.7, 0.0, 0.0)
	_blok(Color("#C9A878"), 1.0, 0.34, 1.12, 0.0, -0.24)
	for yan: float in [-1.0, 1.0]:
		_t.kutu(Color("#5C4A3E"), Vector3(0.86, 0.06, 1.34), Vector3(yan * 0.34, 0.56, -0.18),
				Vector3(0.0, 0.0, yan * -0.62))
		_t.cubuk(kizil, Vector3(0.0, 0.86, 0.5), Vector3(yan * 0.74, 0.3, 0.5), 0.1)
		_t.cubuk(BEYAZ, Vector3(yan * 0.1, 0.78, 0.555), Vector3(yan * 0.66, 0.36, 0.555), 0.03)
		_blok(kizil, 0.09, 0.42, 0.09, yan * 0.66, 0.5)
		_t.kure(kizil.lightened(0.1), 0.06, Vector3(yan * 0.76, 0.27, 0.5))
	_t.cati(Color("#C9A878"), Vector3(0.96, 0.44, 0.96), Vector3(0.0, 0.34, -0.24), Vector3(0.0, PI * 0.5, 0.0))
	_t.kure(kizil, 0.09, Vector3(0.0, 0.92, 0.52), Vector3(0.9, 1.3, 0.8))
	for yan: float in [-0.03, 0.03]:
		_t.kure(Color("#7FD0C0"), 0.017, Vector3(yan, 0.95, 0.59))
	_blok(kizil, 0.08, 0.6, 0.06, 0.0, 0.36)
	_blok(KOYU, 0.18, 0.28, 0.03, -0.2, 0.33)
	_blok(KOYU, 0.18, 0.16, 0.03, 0.22, 0.33, 0.12)
	for x: float in [-0.4, 0.4]:
		_blok(kizil, 0.07, 0.34, 0.03, x, 0.335)
	# Oymalı giriş kapısı.
	for x: float in [-0.88, -0.52]:
		_blok(kizil, 0.08, 0.56, 0.07, x, 0.74)
		_t.kure(kizil.lightened(0.1), 0.055, Vector3(x, 0.6, 0.74))
	_t.kutu(kizil, Vector3(0.52, 0.09, 0.07), Vector3(-0.7, 0.54, 0.74))
	DogaModelleri.palmiye(_t, Vector3(0.94, 0.0, 0.5), 0.95)
	DogaModelleri.agac(_t, Vector3(0.96, 0.0, -0.5), 0.95, Color("#3F7A3C"))
	DogaModelleri.agac(_t, Vector3(-0.98, 0.0, -0.4), 0.9, Color("#4E8A40"))


## Ön yüzü göğe yükselen, maskeli ruh evi.
func _ruh_evi() -> void:
	_t.kutu(SU, Vector3(2.3, 0.03, 0.4), Vector3(0.0, 0.0, 0.7))
	for sx: float in [-0.26, 0.26]:
		for sz: float in [-0.56, -0.1, 0.24]:
			_boru(AHSAP, 0.045, 0.045, 0.24, sx - 0.1, sz - 0.1, 0.0, 6)
	_blok(AHSAP.lightened(0.1), 0.7, 0.05, 1.06, -0.1, -0.26, 0.22)
	_blok(Color("#A9804E"), 0.56, 0.3, 0.9, -0.1, -0.3, 0.27)
	# Öne doğru yükselen saz çatı.
	for yan: float in [-1.0, 1.0]:
		_t.it(Vector3(-0.1 + yan * 0.24, 0.86, -0.22), Vector3(-0.42, 0.0, yan * -0.95))
		_t.kutu(SAZ, Vector3(0.74, 0.07, 1.36), Vector3.ZERO)
		_t.cek()
	_t.cati(Color("#D9B878"), Vector3(0.06, 0.86, 0.66), Vector3(-0.1, 0.52, 0.2), Vector3(0.0, PI * 0.5, 0.0))
	for k: Array in [[-0.1, 1.02, 0.11], [-0.24, 0.72, 0.09], [0.04, 0.72, 0.09]]:
		_t.kure(_renk(0, Color("#B33A2A")), float(k[2]), Vector3(float(k[0]), float(k[1]), 0.24),
				Vector3(0.8, 1.3, 0.35))
		for yan: float in [-0.3, 0.3]:
			_t.kure(BEYAZ, float(k[2]) * 0.24, Vector3(float(k[0]) + yan * float(k[2]), float(k[1]) + 0.03, 0.28))
		_t.kutu(BEYAZ, Vector3(float(k[2]) * 0.7, 0.02, 0.02), Vector3(float(k[0]), float(k[1]) - float(k[2]) * 0.6,
				0.275))
	_t.cubuk(AHSAP, Vector3(-0.1, 1.36, 0.34), Vector3(-0.1, 1.62, 0.5), 0.05)
	_blok(KOYU, 0.18, 0.24, 0.03, -0.1, 0.17, 0.27)
	_t.cubuk(AHSAP, Vector3(-0.1, 0.0, 0.48), Vector3(-0.1, 0.27, 0.2), 0.14)
	_tekne(AHSAP, 0.52, 0.72, 0.72, 0.08)
	_t.kure(Color("#B33A2A"), 0.05, Vector3(0.8, 0.14, 0.69))
	for k: Array in [[0.72, -0.46, 1.3], [0.98, -0.02, 1.0], [-0.92, 0.3, 0.95], [-0.96, -0.5, 1.2]]:
		DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))


## Sarmaşıkla bağlı atlayışların yapıldığı dal kulesi.
func _dalis_kulesi() -> void:
	_koni(Color("#5F9A4A"), 0.92, 0.32, -0.1, -0.36, 0.0, 10)
	for kat: int in 6:
		var y0: float = 0.12 + kat * 0.26
		var y1: float = y0 + 0.26
		var r0: float = 0.36 - kat * 0.035
		var r1: float = 0.36 - (kat + 1) * 0.035
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_t.cubuk(AHSAP, Vector3(-0.1 + sx * r0, y0, -0.3 + sz * r0),
						Vector3(-0.1 + sx * r1, y1, -0.3 + sz * r1), 0.045)
			_t.cubuk(AHSAP.lightened(0.15), Vector3(-0.1 - r0, y0, -0.3 + sx * r0),
					Vector3(-0.1 + r1, y1, -0.3 + sx * r1), 0.028)
			_t.cubuk(AHSAP.lightened(0.15), Vector3(-0.1 + sx * r0, y0, -0.3 + r0),
					Vector3(-0.1 + sx * r1, y1, -0.3 - r1), 0.028)
		_t.kutu(AHSAP.lightened(0.1), Vector3(r1 * 2.2, 0.03, 0.05), Vector3(-0.1, y1, -0.3 + r1))
		_t.kutu(AHSAP.lightened(0.1), Vector3(0.05, 0.03, r1 * 2.2), Vector3(-0.1 + r1, y1, -0.3))
		if kat > 1:
			_t.kutu(SAZ, Vector3(0.12, 0.03, 0.42), Vector3(-0.1, y1 - 0.06, -0.3 + r1 + 0.18))
	# Atlayan genç ve ayağındaki sarmaşık.
	_t.cubuk(Color("#8FC04A"), Vector3(-0.1, 1.44, 0.16), Vector3(0.0, 1.16, 0.62), 0.03)
	_t.it(Vector3(0.0, 0.98, 0.66), Vector3(0.5, 0.0, 0.0), Vector3.ONE * 1.5)
	_t.kutu(Color("#7A4C30"), Vector3(0.09, 0.2, 0.07), Vector3.ZERO)
	_t.kutu(Color("#C0392B"), Vector3(0.1, 0.06, 0.08), Vector3(0.0, 0.07, 0.0))
	_t.kure(Color("#7A4C30"), 0.055, Vector3(0.0, -0.15, 0.0))
	for yan: float in [-1.0, 1.0]:
		_t.cubuk(Color("#7A4C30"), Vector3(yan * 0.04, -0.06, 0.0), Vector3(yan * 0.18, -0.14, 0.03), 0.035)
		_t.cubuk(Color("#7A4C30"), Vector3(yan * 0.03, 0.1, 0.0), Vector3(yan * 0.04, 0.24, 0.0), 0.04)
	_t.cek()
	_blok(Color("#A3774C"), 0.7, 0.03, 0.4, 0.0, 0.56)
	for k: Array in [[-0.86, 0.36, 0.95], [0.86, 0.3, 1.05], [0.92, -0.5, 1.2], [-0.94, -0.56, 1.1]]:
		DogaModelleri.palmiye(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]))
	_boru(Color("#A9703F"), 0.13, 0.13, 0.14, 0.6, 0.66, 0.0, 8)
	_koni(SAZ, 0.2, 0.2, 0.6, 0.66, 0.13, 8)


## Sütunlu metro girişi, yerin altındaki peron ve tren kesiti.
func _metro() -> void:
	_blok(Color("#8E8A83"), 2.24, 0.5, 1.72, 0.0, 0.0, -0.01)
	_blok(Color("#C9C4B8"), 2.0, 0.42, 0.06, 0.0, 0.85, 0.02)
	for x: float in [-0.5, 0.5]:
		_blok(Color("#F0D9A0"), 0.86, 0.34, 0.03, x, 0.885, 0.06)
		_blok(_renk(0, Color("#B8332B")), 0.72, 0.2, 0.05, x, 0.9, 0.09)
		_blok(Color("#3E7F5C"), 0.72, 0.06, 0.055, x, 0.9, 0.09)
		_pencereler(5, x - 0.32, x + 0.32, 0.93, 0.18, 0.09, 0.08, Color("#FFF3C9"))
	_blok(CIM, 2.24, 0.04, 1.6, 0.0, -0.06, 0.5)
	_blok(BEYAZ, 1.2, 0.08, 0.8, -0.1, -0.2, 0.52)
	_blok(BEYAZ.darkened(0.06), 0.9, 0.46, 0.44, -0.1, -0.3, 0.6)
	_sutunlar(BEYAZ, 6, -0.5, 0.3, 0.04, 0.46, 0.04, 0.6)
	_blok(BEYAZ, 1.06, 0.12, 0.76, -0.1, -0.18, 1.06)
	_blok(BEYAZ.darkened(0.04), 0.7, 0.1, 0.4, -0.1, -0.22, 1.18)
	_t.kutu(YALDIZ, Vector3(0.16, 0.16, 0.03), Vector3(-0.1, 1.23, 0.01), Vector3(0.0, 0.0, PI * 0.25))
	_blok(KOYU, 0.36, 0.34, 0.03, -0.1, -0.075, 0.6)
	for x: float in [0.72, 0.98]:
		DogaModelleri.agac(_t, Vector3(x, 0.52, -0.1 - (x - 0.72)), 0.6, Color("#4E8A40"))
	DogaModelleri.agac(_t, Vector3(-0.98, 0.52, 0.0), 0.55, Color("#5C9A48"))


## Yanardağın eteğinde orman parkı ve seyir evi.
func _milli_park() -> void:
	DogaModelleri.volkan(_t, Vector3(-0.42, 0.0, -0.36), 1.65)
	DogaModelleri.dag(_t, Vector3(0.66, 0.0, -0.52), 1.25, Color("#5F7F58"), false)
	for k: Array in [[-1.0, 0.1, 0.75], [-0.74, 0.36, 0.7], [-0.3, 0.42, 0.62], [0.18, 0.1, 0.72], [0.98, -0.1, 0.8],
			[0.5, 0.0, 0.6], [-1.0, 0.62, 0.55]]:
		DogaModelleri.agac(_t, Vector3(float(k[0]), 0.0, float(k[1])), float(k[2]), Color("#3F7A3C"))
	for sx: float in [-0.2, 0.2]:
		for sz: float in [-0.14, 0.14]:
			_blok(AHSAP, 0.045, 0.18, 0.045, 0.62 + sx, 0.42 + sz)
	_blok(AHSAP.lightened(0.12), 0.62, 0.04, 0.5, 0.62, 0.42, 0.17)
	_t.it(Vector3(0.62, 0.21, 0.4))
	_ev(Color("#B98A5C"), SAZ, 0.42, 0.18, 0.32, 0.22, 0.0, 0.0)
	_t.cek()
	# Dağ gorili ailesi.
	for g: Array in [[-0.1, 0.66, 1.0], [0.14, 0.74, 0.66]]:
		_t.it(Vector3(float(g[0]), 0.0, float(g[1])), Vector3(0.0, -0.5, 0.0), Vector3.ONE * float(g[2]))
		_t.kure(Color("#33363B"), 0.13, Vector3(0.0, 0.14, 0.0), Vector3(1.0, 1.05, 0.9))
		_t.kure(Color("#8A9098"), 0.09, Vector3(-0.06, 0.16, 0.0))
		_t.kure(Color("#33363B"), 0.075, Vector3(0.06, 0.3, 0.0))
		_t.kure(Color("#5E5A58"), 0.04, Vector3(0.115, 0.29, 0.0))
		for yan: float in [-1.0, 1.0]:
			_t.cubuk(Color("#33363B"), Vector3(0.02, 0.22, yan * 0.11), Vector3(0.12, 0.02, yan * 0.13), 0.06)
		_t.cek()


## And doruğunda taş teraslar ve çatısız evler.
func _inka() -> void:
	DogaModelleri.dag(_t, Vector3(0.36, 0.0, -0.5), 1.85, Color("#5F8250"), false)
	DogaModelleri.dag(_t, Vector3(-0.72, 0.0, -0.62), 1.2, Color("#6B8A5C"), false)
	var tas: Color = _renk(0, Color("#B4AC9A"))
	for i: int in 5:
		_blok(tas.darkened(0.05 * (i % 2)), 1.96 - i * 0.24, 0.13, 1.16 - i * 0.2, -0.08 + i * 0.02, 0.2 - i * 0.08,
				i * 0.13)
		_blok(Color("#86B05A"), 1.92 - i * 0.24, 0.02, 1.12 - i * 0.2, -0.08 + i * 0.02, 0.2 - i * 0.08,
				0.13 + i * 0.13)
	for k: Array in [[-0.42, 0.06, 0.65], [-0.12, 0.08, 0.65], [0.2, 0.02, 0.65], [-0.24, -0.1, 0.65],
			[-0.7, 0.3, 0.39], [0.5, 0.24, 0.39], [0.62, 0.42, 0.26]]:
		var x: float = float(k[0])
		var z: float = float(k[1])
		var y: float = float(k[2])
		for sx: float in [-0.1, 0.1]:
			_blok(tas.lightened(0.06), 0.03, 0.13, 0.17, x + sx, z, y)
			_t.cati(tas.lightened(0.06), Vector3(0.03, 0.09, 0.17), Vector3(x + sx, y + 0.13, z))
		_blok(tas.lightened(0.06), 0.22, 0.13, 0.03, x, z - 0.07, y)
		_blok(tas.lightened(0.06), 0.07, 0.13, 0.03, x - 0.07, z + 0.07, y)
	for i: int in 7:
		_blok(tas.lightened(0.16), 0.15, 0.09 * (i + 1), 0.075, -0.98 + 0.02 * i, 0.8 - i * 0.075)
	# Lama.
	_t.it(Vector3(0.66, 0.02, 0.76), Vector3(0.0, -0.3, 0.0), Vector3.ONE * 0.46)
	_t.kure(BEYAZ, 0.2, Vector3(0.0, 0.46, 0.0), Vector3(1.5, 0.9, 0.85))
	_t.cubuk(BEYAZ, Vector3(0.24, 0.5, 0.0), Vector3(0.32, 0.98, 0.0), 0.14)
	_t.kutu(BEYAZ, Vector3(0.24, 0.13, 0.12), Vector3(0.38, 1.02, 0.0))
	for on: float in [-0.18, 0.18]:
		_t.kutu(BEYAZ.darkened(0.1), Vector3(0.08, 0.34, 0.2), Vector3(on, 0.17, 0.0))
	_t.kutu(Color("#C0392B"), Vector3(0.3, 0.06, 0.38), Vector3(0.0, 0.63, 0.0))
	_t.cek()
