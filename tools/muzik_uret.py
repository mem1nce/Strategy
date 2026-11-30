#!/usr/bin/env python3
"""Oyunun arka plan müziğini sentezleyip music/ klasörüne WAV olarak yazar (bkz. TASARIM.md 10d).

Kullanım (proje klasöründen):
    python tools/muzik_uret.py

Dışarıdan hiçbir dosya ya da örnek kullanılmaz; her parça bu betikte tanımlanan akor dizisinden,
sinüs tabanlı yumuşak "pad" sesleri, alçak bas, çan benzeri ezgi ve (savaşta) sentezlenmiş
davuldan üretilir. Ezgi, tohumlu rastgele sayı üreteciyle akor ve beşli (pentatonik) dizi
notalarından seçilir; bu yüzden her çalıştırmada aynı sonuç çıkar. Parçalar döngüseldir: sona
taşan sönümler başa eklenir, yankı da döngü üzerinde hesaplanır, başı ile sonu kesintisiz birleşir.
Çıktı: 22 050 Hz, tek kanal, 16 bit.
"""

import wave
from pathlib import Path

import numpy as np

KOK = Path(__file__).resolve().parent.parent
CIKTI = KOK / "music"
ORNEKLEME = 22050
TEPE = 0.45

# Parçalar: tempo (vuruş/dk), akorlar (her ölçüye bir akor; MIDI nota numaraları), ölçü
# sayısı, ezgi dizisi (MIDI), ezgi yoğunluğu (sekizlikte nota olasılığı), davul ve tohum.
PARCALAR = {
    # Re minör, sakin: i - VI - III - VII.
    "menu": {
        "tempo": 60, "olcu": 16, "tohum": 11, "ezgi_yogunlugu": 0.28, "davul": False,
        "akorlar": [[50, 57, 62, 65], [46, 53, 58, 62], [53, 57, 60, 65], [48, 55, 60, 64]],
        "dizi": [62, 65, 67, 69, 72, 74, 77],
    },
    # La minör / Do majör, ağır ve umutlu: vi - IV - I - V.
    "baris": {
        "tempo": 72, "olcu": 16, "tohum": 23, "ezgi_yogunlugu": 0.38, "davul": False,
        "akorlar": [[45, 57, 60, 64], [41, 57, 60, 65], [48, 55, 60, 64], [43, 55, 59, 62]],
        "dizi": [64, 67, 69, 72, 74, 76, 79],
    },
    # Mi minör, gergin: i - VI - VII - V (Si majör, armonik minör).
    "savas": {
        "tempo": 84, "olcu": 16, "tohum": 37, "ezgi_yogunlugu": 0.3, "davul": True,
        "akorlar": [[40, 52, 55, 59], [36, 52, 55, 60], [38, 50, 54, 57], [35, 51, 54, 59]],
        "dizi": [64, 66, 67, 71, 72, 75, 76],
    },
}


def frekans(midi):
    return 440.0 * 2.0 ** ((midi - 69) / 12.0)


def ekle(hedef, parca, baslangic):
    """`parca`yı `hedef`e döngüsel ekler: sona taşan kısım başa sarılır."""
    n = len(hedef)
    son = baslangic + len(parca)
    if son <= n:
        hedef[baslangic:son] += parca
    else:
        ilk = n - baslangic
        hedef[baslangic:] += parca[:ilk]
        kalan = parca[ilk:]
        while len(kalan) > 0:
            k = min(n, len(kalan))
            hedef[:k] += kalan[:k]
            kalan = kalan[k:]


def pad(notalar, sure):
    """Akorun yumuşak, hafif ayrık akortlu (koro etkili) sürekli sesi; yavaş giriş ve çıkış."""
    t = np.arange(int((sure + 1.5) * ORNEKLEME)) / ORNEKLEME
    dalga = np.zeros(len(t))
    for m in notalar:
        f = frekans(m)
        for sapma in (-0.0015, 0.0015):
            dalga += np.sin(2 * np.pi * f * (1 + sapma) * t) + 0.25 * np.sin(2 * np.pi * 2 * f * (1 + sapma) * t)
    giris = np.clip(t / 0.8, 0.0, 1.0)
    cikis = np.clip((sure + 1.5 - t) / 1.5, 0.0, 1.0)
    return dalga * giris * cikis / (len(notalar) * 2)


def bas(nota, sure):
    t = np.arange(int(sure * ORNEKLEME)) / ORNEKLEME
    f = frekans(nota)
    dalga = np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t)
    return dalga * np.clip(t / 0.02, 0.0, 1.0) * np.exp(-1.8 * t)


def can(nota, sure):
    """Çan benzeri ezgi notası: temel ton, zayıf üst kısmi, üstel sönüm."""
    t = np.arange(int(sure * ORNEKLEME)) / ORNEKLEME
    f = frekans(nota)
    dalga = np.sin(2 * np.pi * f * t) + 0.2 * np.sin(2 * np.pi * 3 * f * t) * np.exp(-6 * t)
    return dalga * np.clip(t / 0.01, 0.0, 1.0) * np.exp(-2.2 * t)


def davul(guclu):
    t = np.arange(int(0.5 * ORNEKLEME)) / ORNEKLEME
    f = 95.0 * np.exp(-9.0 * t) + 42.0
    faz = 2 * np.pi * np.cumsum(f) / ORNEKLEME
    vurus = np.sin(faz) * np.clip(t / 0.003, 0.0, 1.0) * np.exp(-7.0 * t)
    return vurus * (1.0 if guclu else 0.55)


def yanki(dalga):
    """Döngü üzerinde basit yankı: birkaç geri beslemeli gecikme, iki tur işlenir (kararlı hâl)."""
    cift = np.concatenate([dalga, dalga])
    sonuc = cift.copy()
    for gecikme_sn, kazanc in ((0.137, 0.32), (0.211, 0.26), (0.293, 0.2)):
        g = int(gecikme_sn * ORNEKLEME)
        tampon = cift.copy()
        for i in range(g, len(tampon), g):
            son = min(len(tampon), i + g)
            tampon[i:son] += kazanc * tampon[i - g:son - g]
        sonuc += 0.35 * (tampon - cift)
    return sonuc[len(dalga):]


def parca_uret(tanim):
    vurus = 60.0 / tanim["tempo"]
    olcu_suresi = 4 * vurus
    n = int(tanim["olcu"] * olcu_suresi * ORNEKLEME)
    pad_izi = np.zeros(n)
    bas_izi = np.zeros(n)
    ezgi_izi = np.zeros(n)
    davul_izi = np.zeros(n)
    rng = np.random.default_rng(tanim["tohum"])
    akorlar = tanim["akorlar"]
    dizi = tanim["dizi"]
    onceki = dizi[len(dizi) // 2]
    for o in range(tanim["olcu"]):
        akor = akorlar[o % len(akorlar)]
        bas_ = int(o * olcu_suresi * ORNEKLEME)
        ekle(pad_izi, pad(akor[1:], olcu_suresi), bas_)
        for v in (0, 2):
            ekle(bas_izi, bas(akor[0] - 12 if akor[0] > 40 else akor[0], 2 * vurus), bas_ + int(v * vurus * ORNEKLEME))
        # Ezgi: sekizliklerde, akor notalarına ve diziye yakın, küçük adımlarla.
        for s in range(8):
            # Her dört ölçüde bir, son ölçünün ikinci yarısı sessiz (nefes).
            if o % 4 == 3 and s >= 4:
                continue
            if rng.random() > tanim["ezgi_yogunlugu"] * (1.4 if s % 2 == 0 else 0.7):
                continue
            adaylar = [m for m in dizi if abs(m - onceki) <= 5] or dizi
            akor_notalari = [m for m in adaylar if (m - akor[1]) % 12 in [(x - akor[1]) % 12 for x in akor]]
            havuz = akor_notalari if akor_notalari and rng.random() < 0.6 else adaylar
            nota = int(rng.choice(havuz))
            onceki = nota
            ekle(ezgi_izi, can(nota, 2.0), bas_ + int(s * vurus / 2 * ORNEKLEME))
        if tanim["davul"]:
            for v, guclu in ((0, True), (1.5, False), (2, True), (3.5, False)):
                ekle(davul_izi, davul(guclu), bas_ + int(v * vurus * ORNEKLEME))
    karisim = 0.55 * pad_izi + 0.35 * bas_izi + 0.3 * ezgi_izi + 0.5 * davul_izi
    karisim = karisim + yanki(0.3 * ezgi_izi + 0.2 * pad_izi)
    return karisim


def yaz(yol, dalga):
    tepe = np.max(np.abs(dalga))
    if tepe > 0:
        dalga = dalga / tepe * TEPE
    ornekler = (dalga * 32767).astype(np.int16)
    with wave.open(str(yol), "wb") as dosya:
        dosya.setnchannels(1)
        dosya.setsampwidth(2)
        dosya.setframerate(ORNEKLEME)
        dosya.writeframes(ornekler.tobytes())


def main():
    CIKTI.mkdir(exist_ok=True)
    for ad, tanim in PARCALAR.items():
        dalga = parca_uret(tanim)
        yaz(CIKTI / (ad + ".wav"), dalga)
        # Döngü noktasında sıçrama olmamalı: son ve ilk örnek arasındaki fark küçük.
        print("%-9s %.1f sn, döngü sıçraması %.4f" % (ad + ".wav", len(dalga) / ORNEKLEME,
                                                     abs(dalga[-1] - dalga[0]) / max(1e-9, np.max(np.abs(dalga)))))


if __name__ == "__main__":
    main()
