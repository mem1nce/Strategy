"""Kullanıcıya görünen metinleri toplar ve data/translation_en.json'a ekler (bkz. TASARIM.md 10g).

Kod (scripts/**/*.gd) içindeki dizgi sabitlerinden "metin gibi" olanlar (boşluk, Türkçe harf ya da
büyük harfle başlayan) ve data/*.json'daki ad, aciklama, baslik, metin alanları toplanır.
Var olan çeviriler korunur; yeni metinler boş karşılıkla eklenir. Sonunda eksik (boş) karşılık sayısı
yazılır.

Kullanım:
    python tools/metinleri_topla.py            # topla, ekle, say
    python tools/metinleri_topla.py --temizle  # artık kullanılmayan metinleri de sil
    python tools/metinleri_topla.py --eksik    # karşılığı boş metinleri listele
"""

import glob
import json
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CEVIRI = os.path.join(KOK, "data", "translation_en.json")
VERI_ALANLARI = {"ad", "aciklama", "baslik", "metin"}
ATLANAN_VERILER = {"world.json", "regions.json", "translation_en.json", "terrain.json"}
TURKCE = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
HARF = re.compile(r"[A-Za-zçğıöşüÇĞİÖŞÜ]")
# Bu satırlardaki dizgiler kullanıcıya gösterilmez.
# "# metin-degil" ile biten satırdaki dizgiler anahtar kelimedir, gösterilmez.
ATLANAN_SATIR = re.compile(r"push_error|push_warning|print\(|printerr|assert\(|preload\(|load\(|get_node|"
                           r"has_method|set_meta|get_meta|add_theme_|Dil\.kod|find_child|\.call\(\"|"
                           r"get_theme_|is_in_group|add_to_group|hatalar\.append|\.name = |# metin-degil")


def dizgiler(satir):
    """Satırdaki "..." dizgi sabitleri (yorumdan önce); StringName (&"") ve NodePath (^"") atlanır."""
    sonuc = []
    i = 0
    while i < len(satir):
        c = satir[i]
        if c == "#":
            break
        if c == '"':
            onceki = satir[i - 1] if i > 0 else ""
            j = i + 1
            parca = []
            while j < len(satir) and satir[j] != '"':
                if satir[j] == "\\" and j + 1 < len(satir):
                    parca.append(satir[j:j + 2])
                    j += 2
                    continue
                parca.append(satir[j])
                j += 1
            if onceki not in "&^":
                sonuc.append(("".join(parca), i, j + 1))
            i = j + 1
            continue
        i += 1
    return sonuc


def metin_mi(t):
    if not HARF.search(t) or t.startswith(("res://", "user://", "#")) or "://" in t:
        return False
    if re.fullmatch(r"[a-z0-9_./:%-]+", t):  # anahtar, kimlik, yol
        return False
    if re.fullmatch(r"[A-Z]{2,4}(_\d+)?", t):  # ülke ve bölge kimlikleri
        return False
    if re.search(r"\d", t) and not re.search(r"[a-zçğıöşü]{2}|[A-ZÇĞİÖŞÜ]{3}", t):  # tarih, saat biçimi
        return False
    if re.fullmatch(r"[A-Za-z_]+[A-Za-z0-9_]*", t) and not t[0].isupper():
        return False
    if re.fullmatch(r"[A-Za-z]*[a-z][A-Z][A-Za-z]*", t) or t.endswith(".txt") or len(t) < 2:
        return False  # düğüm/sınıf adı (PanelContainer), dosya adı, tek harf
    if t in ("Button", "Label", "Window", "HSeparator", "VSeparator"):
        return False
    return bool(" " in t or TURKCE.search(t) or t[0].isupper())


def coz(t):
    """GDScript kaçışlarını çözer (\\n, \\", \\\\)."""
    return t.encode("utf-8").decode("unicode_escape").encode("latin-1").decode("utf-8")


def koddan_topla():
    metinler = {}
    for yol in sorted(glob.glob(os.path.join(KOK, "scripts", "**", "*.gd"), recursive=True)):
        for satir in open(yol, encoding="utf-8"):
            duz = satir.strip()
            if duz.startswith("#") or ATLANAN_SATIR.search(satir) or duz.startswith(("class_name", "extends", "signal")):
                continue
            for t, b, _ in dizgiler(satir):
                if metin_mi(t) or satir[:b].endswith("Dil.m("):
                    metinler[coz(t)] = os.path.relpath(yol, KOK)
    return metinler


def veriden_topla():
    metinler = {}

    def gez(deger, anahtar, dosya):
        if isinstance(deger, dict):
            for a, b in deger.items():
                gez(b, a, dosya)
        elif isinstance(deger, list):
            for b in deger:
                gez(b, anahtar, dosya)
        elif isinstance(deger, str) and anahtar in VERI_ALANLARI and HARF.search(deger):
            metinler[deger] = dosya

    for yol in sorted(glob.glob(os.path.join(KOK, "data", "*.json"))):
        ad = os.path.basename(yol)
        if ad in ATLANAN_VERILER:
            continue
        veri = json.load(open(yol, encoding="utf-8"))
        gez(veri, None, ad)
        if ad == "trade.json":
            for havza in veri.get("havzalar", []):
                metinler[havza] = ad
    # Kıta adları world.json'dadır (arayüzde Dil.m(ulke.kita) ile gösterilir).
    dunya = json.load(open(os.path.join(KOK, "data", "world.json"), encoding="utf-8"))
    ulkeler = dunya["ulkeler"].values() if isinstance(dunya["ulkeler"], dict) else dunya["ulkeler"]
    for ulke in ulkeler:
        metinler[ulke["kita"]] = "world.json"
    return metinler


def main():
    toplanan = {}
    toplanan.update(veriden_topla())
    toplanan.update(koddan_topla())
    if os.path.exists(CEVIRI):
        mevcut = json.load(open(CEVIRI, encoding="utf-8"))
    else:
        mevcut = {"not": "", "metinler": {}}
    mevcut["not"] = ("Türkçe kaynak metin -> İngilizce karşılık (bkz. TASARIM.md 10g). "
                     "python tools/metinleri_topla.py yeni metinleri boş karşılıkla ekler.")
    eski = mevcut.get("metinler", {})
    yeni = dict(eski)
    eklenen = 0
    for metin in toplanan:
        if metin not in yeni:
            yeni[metin] = ""
            eklenen += 1
    artik = [m for m in yeni if m not in toplanan]
    if "--temizle" in sys.argv:
        for m in artik:
            del yeni[m]
    mevcut["metinler"] = dict(sorted(yeni.items(), key=lambda x: x[0].lower()))
    with open(CEVIRI, "w", encoding="utf-8", newline="\n") as dosya:
        json.dump(mevcut, dosya, ensure_ascii=False, indent="\t")
        dosya.write("\n")
    bos = [m for m, k in mevcut["metinler"].items() if k == ""]
    print("Toplam %d metin, %d yeni, %d karşılığı boş, %d artık%s." % (
        len(mevcut["metinler"]), eklenen, len(bos), len(artik), " (silindi)" if "--temizle" in sys.argv else ""))
    if "--eksik" in sys.argv:
        for m in bos:
            print(json.dumps(m, ensure_ascii=False))


if __name__ == "__main__":
    main()
