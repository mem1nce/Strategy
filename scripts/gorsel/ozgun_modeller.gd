class_name OzgunModeller
extends RefCounted
## Özgün birim ve bina modellerinin deposu (TASARIM.md 8p): her ülkenin modeli ilk istendiğinde bir kez
## kurulur ve saklanır. Birim modelinde ülke rengi, bina modelinde seviyesi modele işlendiği için bunlar
## anahtara girer.

static var _birimler: Dictionary[String, ArrayMesh] = {}
static var _binalar: Dictionary[String, ArrayMesh] = {}


## Ülkenin özgün biriminin modeli, kaidesi `renk` renginde.
static func birim(kimlik: String, renk: Color) -> ArrayMesh:
	var anahtar: String = "%s:%s" % [kimlik, renk.to_html(false)]
	if not _birimler.has(anahtar):
		_birimler[anahtar] = OzgunBirimModeli.model(Ozgun.birim_gorunumu(kimlik), renk)
	return _birimler[anahtar]


static func birim_hazir_mi(kimlik: String, renk: Color) -> bool:
	return _birimler.has("%s:%s" % [kimlik, renk.to_html(false)])


static func bina(kimlik: String, seviye: int = 1) -> ArrayMesh:
	var anahtar: String = "%s:%d" % [kimlik, seviye]
	if not _binalar.has(anahtar):
		_binalar[anahtar] = bina_modeli(Ozgun.bina_gorunumu(kimlik), seviye)
	return _binalar[anahtar]


static func bina_hazir_mi(kimlik: String, seviye: int = 1) -> bool:
	return _binalar.has("%s:%d" % [kimlik, seviye])


## Harita teması değişince eski renkteki birim modelleri bırakılır.
static func renkleri_unut() -> void:
	_birimler.clear()


## Tanımın kalıbını hangi dosya biliyorsa modeli o kurar; bilinmeyen kalıp boş kaide verir.
static func bina_modeli(gorunum: Dictionary, seviye: int = 1) -> ArrayMesh:
	return _kalibi_bilen(str(gorunum.get("kalip", ""))).kur(gorunum, seviye)


static func bina_kalibi_var_mi(kalip: String) -> bool:
	return kalip != "" and _kalibi_bilen(kalip).has_method("_" + kalip)


static func _kalibi_bilen(kalip: String) -> OzgunBinaModeli:
	for m: OzgunBinaModeli in [OzgunAnitModelleri.new(), OzgunYapiModelleri.new(), OzgunTesisModelleri.new()]:
		if m.has_method("_" + kalip):
			return m
	return OzgunBinaModeli.new()
