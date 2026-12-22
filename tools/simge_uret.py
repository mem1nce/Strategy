#!/usr/bin/env python3
"""Uygulama simgesini üretip icons/ klasörüne PNG olarak yazar: oyunun kendi harita renkleriyle
boyanmış, uzaydan görünen yerküre ve altın halka.

Kullanım (proje klasöründen):
    python -m pip install -r tools/requirements.txt   (bir kez)
    python tools/simge_uret.py

Girdiler: tools/kaynak/ne_110m_admin_0_countries.geojson (Natural Earth, kamu malı), data/world.json
(ülkelerin renk sırası) ve data/map_themes.json (renkler).

Çıktılar:
    icons/icon_512.png                  projenin ve mağazanın simgesi
    icons/main_192.png                  Android'in klasik simgesi
    icons/adaptive_foreground_432.png   uyarlanabilir simge: ön plan (saydam zemin)
    icons/adaptive_background_432.png   uyarlanabilir simge: arka plan
    icons/adaptive_monochrome_432.png   uyarlanabilir simge: tek renk (Android 13+ temalı simgeler)
"""

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

KOK = Path(__file__).resolve().parent.parent
CIKTI = KOK / "icons"
KAYNAK = KOK / "tools" / "kaynak" / "ne_110m_admin_0_countries.geojson"
KAT = 4  # Yumuşatma için kaç kat büyük çizilip küçültüleceği.

# Kürenin ortasındaki nokta (boylam, enlem): Avrupa, Afrika ve Asya birlikte görünür.
ORTA = (30.0, 27.0)
ZEMIN_ORTA = (24, 42, 66)
ZEMIN_KENAR = (8, 14, 24)
DENIZ = (22, 62, 84)
SINIR = (12, 20, 30)
ALTIN = (237, 181, 75)
# Uyarlanabilir simgede küre, Android'in kestiği dairenin (genişliğin %61'i) içinde kalır.
UYARLANABILIR_ORAN = 0.54


def dizgi_rengi(metin):
    return tuple(int(metin[i:i + 2], 16) for i in (1, 3, 5))


def ulkeleri_oku():
    """[(renk, [halka, ...])]: halkalar (n, 2) boylam-enlem dizileri."""
    palet = [dizgi_rengi(r) for r in json.loads((KOK / "data" / "map_themes.json").read_text(encoding="utf-8"))["temalar"][0]["ulkeler"]]
    dunya = json.loads((KOK / "data" / "world.json").read_text(encoding="utf-8"))["ulkeler"]
    ulkeler = dunya.values() if isinstance(dunya, dict) else dunya
    renkler = {u["id"]: palet[(int(u["renk"]) - 1) % len(palet)] for u in ulkeler if isinstance(u, dict) and "id" in u}
    sonuc = []
    for oge in json.loads(KAYNAK.read_text(encoding="utf-8"))["features"]:
        geometri = oge["geometry"]
        cokgenler = geometri["coordinates"] if geometri["type"] == "MultiPolygon" else [geometri["coordinates"]]
        renk = renkler.get(oge["properties"]["ADM0_A3"], (150, 160, 170))
        sonuc.append((renk, [np.asarray(c[0], dtype=float)[:, :2] for c in cokgenler]))
    return sonuc


def siklastir(halka, adim=1.0):
    """Uzun kenarları böler; küreye izdüşürülünce kenarlar düz kalmasın."""
    parcalar = []
    for a, b in zip(halka[:-1], halka[1:]):
        n = max(1, int(np.hypot(*(b - a)) / adim))
        parcalar.append(a + (b - a) * (np.arange(n)[:, None] / n))
    parcalar.append(halka[-1:])
    return np.vstack(parcalar)


def izdusur(halka):
    """Dik (ortografik) izdüşüm, yarıçap 1. Arka yüzdeki noktalar kürenin kenarına itilir."""
    boylam = np.radians(halka[:, 0] - ORTA[0])
    enlem = np.radians(halka[:, 1])
    f0 = math.radians(ORTA[1])
    x = np.cos(enlem) * np.sin(boylam)
    y = math.cos(f0) * np.sin(enlem) - math.sin(f0) * np.cos(enlem) * np.cos(boylam)
    z = math.sin(f0) * np.sin(enlem) + math.cos(f0) * np.cos(enlem) * np.cos(boylam)
    if (z < 0).all():
        return None
    uzunluk = np.maximum(np.hypot(x, y), 1e-6)
    arkada = z < 0
    x[arkada] /= uzunluk[arkada]
    y[arkada] /= uzunluk[arkada]
    return np.stack([x, -y], axis=1)


def kure(boyut, oran, ulkeler):
    """`boyut` piksellik saydam zeminde, çapı boyutun `oran` katı olan boyalı küre ve halkası."""
    b = boyut * KAT
    r = b * oran / 2.0
    orta = b / 2.0
    resim = Image.new("RGB", (b, b), DENIZ)
    cizim = ImageDraw.Draw(resim)
    cizgi = max(1, round(b * 0.0022))
    for renk, halkalar in ulkeler:
        for halka in halkalar:
            noktalar = izdusur(siklastir(halka))
            if noktalar is None:
                continue
            noktalar = [tuple(n) for n in noktalar * r + orta]
            cizim.polygon(noktalar, fill=renk)
            cizim.line(noktalar, fill=SINIR, width=cizgi, joint="curve")

    # Işık sol üstten gelir; küre kenara doğru koyulaşır.
    y, x = np.mgrid[0:b, 0:b].astype(np.float32)
    dx, dy = (x + 0.5 - orta) / r, (y + 0.5 - orta) / r
    uzaklik = np.sqrt(dx * dx + dy * dy)
    dz = np.sqrt(np.clip(1.0 - uzaklik ** 2, 0.0, 1.0))
    isik = np.clip(-0.42 * dx - 0.52 * dy + 0.74 * dz, 0.0, 1.0)
    dizi = np.asarray(resim, dtype=np.float32) * (0.5 + 0.68 * isik)[:, :, None]
    dizi += (np.array([120.0, 170.0, 210.0]) * (np.clip(uzaklik, 0, 1) ** 9 * 0.35)[:, :, None]).astype(np.float32)

    # Halka: küreden ince bir boşlukla ayrılır.
    halka = (uzaklik > 1.075) & (uzaklik < 1.135)
    dizi[halka] = ALTIN
    opaklik = np.where((uzaklik <= 1.0) | halka, 255.0, 0.0)
    rgba = np.dstack([np.clip(dizi, 0, 255), opaklik]).astype(np.uint8)
    return kucult(rgba, boyut)


def kucult(rgba, boyut):
    """Saydamlıkla önden çarpılmış ortalamayla küçültür (kenarda koyu iz kalmaz)."""
    a = rgba[:, :, 3:].astype(np.float32) / 255.0
    carpik = np.dstack([rgba[:, :, :3] * a, a])
    parca = carpik.reshape(boyut, KAT, boyut, KAT, 4).mean(axis=(1, 3))
    a = parca[:, :, 3:]
    renk = np.where(a > 0, parca[:, :, :3] / np.maximum(a, 1e-6), 0)
    return Image.fromarray(np.dstack([renk, a * 255.0]).round().clip(0, 255).astype(np.uint8), "RGBA")


def zemin(boyut):
    """Ortadan kenara koyulaşan lacivert."""
    y, x = np.mgrid[0:boyut, 0:boyut].astype(np.float32) / boyut - 0.5
    t = np.clip(np.hypot(x + 0.08, y + 0.1) / 0.72, 0.0, 1.0)[:, :, None]
    dizi = np.array(ZEMIN_ORTA) * (1 - t) + np.array(ZEMIN_KENAR) * t
    return Image.fromarray(np.dstack([dizi, np.full((boyut, boyut), 255)]).astype(np.uint8), "RGBA")


def tek_renk(boyut, oran, ulkeler):
    """Beyaz kara parçaları ve halka; rengi Android verir (yalnızca saydamlık önemlidir)."""
    b = boyut * KAT
    r = b * oran / 2.0
    maske = Image.new("L", (b, b), 0)
    cizim = ImageDraw.Draw(maske)
    for _, halkalar in ulkeler:
        for halka in halkalar:
            noktalar = izdusur(siklastir(halka))
            if noktalar is not None:
                cizim.polygon([tuple(n) for n in noktalar * r + b / 2.0], fill=255)
    for yaricap, kalinlik in ((1.0, 0.03), (1.135, 0.06)):
        kutu = [b / 2.0 - yaricap * r, b / 2.0 - yaricap * r, b / 2.0 + yaricap * r, b / 2.0 + yaricap * r]
        cizim.ellipse(kutu, outline=255, width=round(kalinlik * r))
    beyaz = np.full((b, b, 3), 255, dtype=np.uint8)
    return kucult(np.dstack([beyaz, np.asarray(maske)]), boyut)


def main():
    CIKTI.mkdir(exist_ok=True)
    ulkeler = ulkeleri_oku()
    for ad, boyut in (("icon_512", 512), ("main_192", 192)):
        Image.alpha_composite(zemin(boyut), kure(boyut, 0.74, ulkeler)).save(CIKTI / (ad + ".png"))
    kure(432, UYARLANABILIR_ORAN, ulkeler).save(CIKTI / "adaptive_foreground_432.png")
    zemin(432).save(CIKTI / "adaptive_background_432.png")
    tek_renk(432, UYARLANABILIR_ORAN, ulkeler).save(CIKTI / "adaptive_monochrome_432.png")
    for yol in sorted(CIKTI.glob("*.png")):
        print(yol.relative_to(KOK))


if __name__ == "__main__":
    main()
