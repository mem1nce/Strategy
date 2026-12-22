class_name DogaModelleri
extends RefCounted
## Özgün birim ve bina modellerinde kullanılan ağaç, kaya, dağ, hayvan gibi küçük parçalar
## (TASARIM.md 8p). Hepsi verilen ModelTezgahi'na eklenir; `o` parçanın yaklaşık boyudur.

const GOVDE: Color = Color("#6E4B2F")
const KAR: Color = Color("#F2F6F9")


static func agac(t: ModelTezgahi, yer: Vector3, o: float, yaprak: Color) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(GOVDE, 0.07, 0.05, 0.4, Vector3(0.0, 0.2, 0.0), Vector3.ZERO, 6)
	t.kure(yaprak, 0.27, Vector3(0.0, 0.6, 0.0))
	t.kure(yaprak.lightened(0.1), 0.19, Vector3(0.12, 0.78, 0.06))
	t.kure(yaprak.darkened(0.12), 0.18, Vector3(-0.14, 0.52, 0.1))
	t.cek()


## Katlı çam; `karli` ise uçları beyazdır.
static func cam(t: ModelTezgahi, yer: Vector3, o: float, yaprak: Color, karli: bool = false) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(GOVDE, 0.06, 0.05, 0.2, Vector3(0.0, 0.1, 0.0), Vector3.ZERO, 6)
	for i: int in 3:
		t.silindir(yaprak.lightened(i * 0.05), 0.27 - i * 0.07, 0.0, 0.36, Vector3(0.0, 0.33 + i * 0.21, 0.0),
				Vector3.ZERO, 8)
	if karli:
		t.silindir(KAR, 0.08, 0.0, 0.16, Vector3(0.0, 0.88, 0.0), Vector3.ZERO, 8)
	t.cek()


## Yatay dalları kat kat yayılan sedir.
static func sedir(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	var yaprak: Color = Color("#3F6B3C")
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(GOVDE, 0.07, 0.04, 0.8, Vector3(0.0, 0.4, 0.0), Vector3.ZERO, 6)
	for kat: Array in [[0.34, 0.36], [0.27, 0.56], [0.19, 0.74], [0.1, 0.88]]:
		t.silindir(yaprak, float(kat[0]), float(kat[0]) * 0.75, 0.07, Vector3(0.0, float(kat[1]), 0.0), Vector3.ZERO, 9)
	t.cek()


static func palmiye(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	var yaprak: Color = Color("#5E9142")
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.cubuk(Color("#8B6B45"), Vector3.ZERO, Vector3(0.05, 0.42, 0.0), 0.08)
	t.cubuk(Color("#8B6B45"), Vector3(0.05, 0.4, 0.0), Vector3(0.12, 0.8, 0.02), 0.065)
	for i: int in 7:
		var a: float = TAU * i / 7.0
		var orta: Vector3 = Vector3(0.12 + cos(a) * 0.2, 0.86, 0.02 + sin(a) * 0.2)
		t.cubuk(yaprak, Vector3(0.12, 0.8, 0.02), orta, 0.06)
		t.cubuk(yaprak.darkened(0.08), orta, Vector3(0.12 + cos(a) * 0.36, 0.68, 0.02 + sin(a) * 0.36), 0.05)
	t.kure(Color("#6B4A2A"), 0.05, Vector3(0.15, 0.76, 0.07))
	t.cek()


## Geniş yapraklı muz bitkisi, sarı hevengiyle.
static func muz(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(Color("#93A75A"), 0.07, 0.05, 0.46, Vector3(0.0, 0.23, 0.0), Vector3.ZERO, 6)
	for i: int in 6:
		var a: float = TAU * i / 6.0 + 0.3
		t.it(Vector3(0.0, 0.46, 0.0), Vector3(0.0, a, 0.0))
		t.kutu(Color("#5FA045"), Vector3(0.3, 0.025, 0.13), Vector3(0.16, 0.1, 0.0), Vector3(0.0, 0.0, 0.65))
		t.kutu(Color("#4F8C3A"), Vector3(0.24, 0.025, 0.12), Vector3(0.36, 0.13, 0.0), Vector3(0.0, 0.0, -0.45))
		t.cek()
	t.kure(Color("#F0C93C"), 0.08, Vector3(0.1, 0.4, 0.06), Vector3(0.8, 1.5, 0.8))
	t.cek()


static func kaktus(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	var renk: Color = Color("#5D8A4C")
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(renk, 0.1, 0.09, 0.8, Vector3(0.0, 0.4, 0.0), Vector3.ZERO, 8)
	t.kure(renk, 0.09, Vector3(0.0, 0.8, 0.0))
	for yan: Array in [[1.0, 0.34], [-1.0, 0.46]]:
		var z: float = float(yan[0]) * 0.2
		t.cubuk(renk, Vector3(0.0, float(yan[1]), 0.0), Vector3(0.0, float(yan[1]), z), 0.11)
		t.cubuk(renk, Vector3(0.0, float(yan[1]) - 0.04, z), Vector3(0.0, float(yan[1]) + 0.26, z), 0.11)
	t.cek()


## Kalın gövdeli, tepesi seyrek dallı baobab.
static func baobab(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	var govde: Color = Color("#A98B6E")
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(govde, 0.19, 0.14, 0.6, Vector3(0.0, 0.3, 0.0), Vector3.ZERO, 9)
	for i: int in 5:
		var a: float = TAU * i / 5.0 + 0.4
		var uc: Vector3 = Vector3(cos(a) * 0.3, 0.84 + (i % 2) * 0.05, sin(a) * 0.3)
		t.cubuk(govde, Vector3(cos(a) * 0.06, 0.56, sin(a) * 0.06), uc, 0.06)
		t.kure(Color("#6F9A4A"), 0.13, uc + Vector3(0.0, 0.03, 0.0), Vector3(1.2, 0.55, 1.2))
	t.cek()


static func kaya(t: ModelTezgahi, yer: Vector3, o: float, renk: Color) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(renk, 0.5, 0.26, 0.6, Vector3(0.0, 0.3, 0.0), Vector3(0.0, 0.4, 0.0), 5)
	t.silindir(renk.darkened(0.12), 0.34, 0.16, 0.36, Vector3(0.4, 0.18, 0.24), Vector3(0.0, 1.1, 0.0), 5)
	t.cek()


## Sivri dağ; `karli` ise tepesi beyazdır.
static func dag(t: ModelTezgahi, yer: Vector3, o: float, renk: Color, karli: bool) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(renk, 0.42, 0.0, 0.95, Vector3(0.0, 0.475, 0.0), Vector3(0.0, 0.3, 0.0), 6)
	t.silindir(renk.darkened(0.12), 0.28, 0.0, 0.56, Vector3(-0.3, 0.28, 0.12), Vector3(0.0, 0.9, 0.0), 6)
	if karli:
		t.silindir(KAR, 0.165, 0.0, 0.37, Vector3(0.0, 0.775, 0.0), Vector3(0.0, 0.3, 0.0), 6)
	t.cek()


## Dumanı tüten yanardağ.
static func volkan(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(Color("#6A5148"), 0.46, 0.13, 0.7, Vector3(0.0, 0.35, 0.0), Vector3.ZERO, 9)
	t.silindir(Color("#F0662B"), 0.125, 0.125, 0.04, Vector3(0.0, 0.7, 0.0), Vector3.ZERO, 9)
	t.cubuk(Color("#F0662B"), Vector3(0.1, 0.69, 0.05), Vector3(0.3, 0.32, 0.16), 0.06)
	t.kure(Color("#B9B4B2"), 0.12, Vector3(-0.02, 0.88, 0.0))
	t.kure(Color("#CFCBC9"), 0.15, Vector3(-0.1, 1.08, 0.0))
	t.cek()


## Buz kütlesi.
static func buz(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.silindir(Color("#CFE9F5"), 0.36, 0.1, 0.85, Vector3(0.0, 0.42, 0.0), Vector3(0.0, 0.2, 0.0), 5)
	t.silindir(Color("#A9D6EB"), 0.26, 0.08, 0.5, Vector3(0.32, 0.25, 0.14), Vector3(0.0, 0.8, 0.0), 5)
	t.silindir(Color("#E8F6FB"), 0.22, 0.06, 0.4, Vector3(-0.28, 0.2, 0.16), Vector3(0.0, 1.3, 0.0), 5)
	t.cek()


static func sazlik(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	for i: int in 9:
		var a: float = i * 2.4
		var r: float = 0.08 + 0.03 * i
		var dip: Vector3 = Vector3(cos(a) * r, 0.0, sin(a) * r)
		var uc: Vector3 = dip + Vector3(cos(a) * 0.05, 0.62 + 0.09 * (i % 4), sin(a) * 0.05)
		t.cubuk(Color("#7D9B4A"), dip, uc, 0.03)
		if i % 2 == 0:
			t.cubuk(Color("#7A5230"), uc + Vector3(0.0, -0.12, 0.0), uc + Vector3(0.0, 0.05, 0.0), 0.06)
	t.cek()


static func koyun(t: ModelTezgahi, yer: Vector3, o: float) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.kure(Color("#F3F0E8"), 0.18, Vector3(0.0, 0.3, 0.0), Vector3(1.4, 1.0, 1.0))
	t.kutu(Color("#3A332E"), Vector3(0.15, 0.14, 0.12), Vector3(0.28, 0.36, 0.0))
	for on: float in [-0.12, 0.12]:
		for yan: float in [-0.07, 0.07]:
			t.kutu(Color("#3A332E"), Vector3(0.05, 0.18, 0.05), Vector3(on, 0.09, yan))
	t.cek()


## Uzun boynuzlu sığır.
static func sigir(t: ModelTezgahi, yer: Vector3, o: float, renk: Color) -> void:
	t.it(yer, Vector3.ZERO, Vector3.ONE * o)
	t.kutu(renk, Vector3(0.56, 0.26, 0.24), Vector3(0.0, 0.42, 0.0))
	t.kutu(renk, Vector3(0.18, 0.17, 0.17), Vector3(0.36, 0.52, 0.0))
	t.kutu(renk.lightened(0.35), Vector3(0.07, 0.1, 0.13), Vector3(0.47, 0.48, 0.0))
	for yan: float in [-1.0, 1.0]:
		t.cubuk(Color("#EFE6D2"), Vector3(0.34, 0.6, yan * 0.06), Vector3(0.32, 0.8, yan * 0.22), 0.035)
	for on: float in [-0.2, 0.2]:
		for yan: float in [-0.08, 0.08]:
			t.kutu(renk.darkened(0.2), Vector3(0.07, 0.3, 0.07), Vector3(on, 0.15, yan))
	t.cek()
