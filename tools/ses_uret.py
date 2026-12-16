#!/usr/bin/env python3
"""Oyunun kısa ses efektlerini sentezleyip sounds/ klasörüne WAV olarak yazar.

Kullanım (proje klasöründen):
    python tools/ses_uret.py

Dışarıdan hiçbir dosya indirilmez; her ses birkaç sinüs dalgası, yumuşak bir zarf (hızlı
yükseliş, üstel sönüm) ve gerektiğinde az miktarda süzülmüş gürültüden üretilir. Sesler
kısa (0,05-1,1 sn), alçak sesli ve tok tutulur ki üst üste çaldığında rahatsız etmesin.
Çıktı: 22 050 Hz, tek kanal, 16 bit.

"Seyir" ses paketi (premium, bkz. TASARIM.md 10e-3) aynı seslerden türetilir ve sounds/seyir/'e
yazılır: pesleştirilir (yavaşlatılarak), yumuşatılır (alçak geçiren) ve hafif yankı eklenir.
"""

import math
import wave
from pathlib import Path

import numpy as np

KOK = Path(__file__).resolve().parent.parent
CIKTI = KOK / "sounds"
ORNEKLEME = 22050
# Bütün seslerin tepe genliği (0-1). Düşük tutulur; oyundaki ses düzeyi ayrıca ayarlanır.
TEPE = 0.5


def zaman(sure):
    return np.arange(int(sure * ORNEKLEME)) / ORNEKLEME


def zarf(t, yukselis=0.005, sonum=6.0):
    """Hızlı yükselen, üstel sönen yumuşak zarf (tık sesi olmasın diye yükseliş var)."""
    yukselme = np.clip(t / yukselis, 0.0, 1.0)
    return yukselme * np.exp(-sonum * t)


def ton(frekans, sure, sonum=6.0, harmonikler=(1.0, 0.3, 0.1)):
    """Hafif harmonikli yumuşak bir ton."""
    t = zaman(sure)
    dalga = sum(g * np.sin(2 * math.pi * frekans * (i + 1) * t) for i, g in enumerate(harmonikler))
    return dalga * zarf(t, sonum=sonum)


def arka_arkaya(*parcalar, aralik=0.0):
    """Parçaları sırayla (isteğe bağlı aralıkla, üst üste binerek) birleştirir."""
    toplam = sum(len(p) for p in parcalar)
    sonuc = np.zeros(toplam)
    konum = 0
    for parca in parcalar:
        sonuc[konum:konum + len(parca)] += parca
        konum += max(1, len(parca) - int(aralik * ORNEKLEME))
    return sonuc[:konum + int(aralik * ORNEKLEME)]


def gurultu(sure, sonum=10.0, yumusatma=40):
    """Hareketli ortalamayla yumuşatılmış (alçak geçiren) gürültü."""
    t = zaman(sure)
    ham = np.random.default_rng(7).uniform(-1.0, 1.0, len(t))
    yumusak = np.convolve(ham, np.ones(yumusatma) / yumusatma, mode="same")
    return yumusak * zarf(t, sonum=sonum) * 3.0


def tiklama():
    return ton(1400.0, 0.05, sonum=80.0, harmonikler=(1.0,)) * 0.6


def onay():
    return arka_arkaya(ton(660.0, 0.09, 30.0), ton(990.0, 0.16, 18.0), aralik=0.03)


def hata():
    return arka_arkaya(ton(392.0, 0.11, 22.0, (1.0, 0.4, 0.2)), ton(294.0, 0.18, 14.0, (1.0, 0.4, 0.2)),
                       aralik=0.02) * 0.8


def emir():
    t = zaman(0.14)
    # Yukarı kayan kısa bir "vın": frekans 500'den 900'e çıkar.
    faz = 2 * math.pi * np.cumsum(500.0 + 400.0 * t / t[-1]) / ORNEKLEME
    return np.sin(faz) * zarf(t, sonum=20.0) * 0.7


def muharebe():
    t = zaman(0.45)
    # Davul benzeri, perdesi düşen alçak bir vuruş ve biraz gürültü.
    frekans = 110.0 * np.exp(-6.0 * t) + 45.0
    faz = 2 * math.pi * np.cumsum(frekans) / ORNEKLEME
    vurus = np.sin(faz) * zarf(t, sonum=7.0)
    return vurus + gurultu(0.45, sonum=18.0) * 0.35


def ele_gecirme():
    return arka_arkaya(ton(523.3, 0.12, 14.0), ton(659.3, 0.12, 14.0), ton(784.0, 0.3, 8.0), aralik=0.04)


def savas_ilani():
    t = zaman(0.75)
    titresim = 1.0 + 0.004 * np.sin(2 * math.pi * 5.0 * t)
    dalga = (np.sin(2 * math.pi * 220.0 * titresim * t) + 0.6 * np.sin(2 * math.pi * 330.0 * titresim * t)
             + 0.25 * np.sin(2 * math.pi * 440.0 * titresim * t))
    zarfi = np.clip(t / 0.06, 0.0, 1.0) * np.exp(-3.0 * t)
    return dalga * zarfi * 0.6


def uretim():
    # Çan: temel frekans ve uyumsuz üst kısmilerle uzun bir sönüm.
    t = zaman(0.6)
    dalga = (np.sin(2 * math.pi * 1046.5 * t) + 0.5 * np.sin(2 * math.pi * 2093.0 * t)
             + 0.25 * np.sin(2 * math.pi * 2794.0 * t))
    return dalga * zarf(t, sonum=6.0) * 0.6


def zafer():
    notalar = [523.3, 659.3, 784.0, 1046.5]
    return arka_arkaya(*[ton(f, 0.18 if i < 3 else 0.6, 10.0 if i < 3 else 3.5) for i, f in enumerate(notalar)],
                       aralik=0.03)


def kaybetme():
    notalar = [440.0, 392.0, 349.2, 261.6]
    return arka_arkaya(*[ton(f, 0.22 if i < 3 else 0.7, 8.0 if i < 3 else 3.0, (1.0, 0.2)) for i, f in enumerate(notalar)],
                       aralik=0.03) * 0.8


def baris():
    # Yumuşak, yükselen üç nota (Re majör üçlüsü), uzun sönümlü.
    return arka_arkaya(ton(587.3, 0.25, 6.0), ton(740.0, 0.25, 6.0), ton(880.0, 0.8, 3.0), aralik=0.12) * 0.8


def deniz_muharebesi():
    t = zaman(0.8)
    # Alçak, uzun bir top gürlemesi ve dalga benzeri yumuşak gürültü.
    frekans = 70.0 * np.exp(-4.0 * t) + 32.0
    faz = 2 * math.pi * np.cumsum(frekans) / ORNEKLEME
    gurleme = np.sin(faz) * zarf(t, sonum=4.5)
    return gurleme + gurultu(0.8, sonum=5.0, yumusatma=120) * 0.5


def isyan():
    # Yarım ses aralıklı iki tonun iki kez tekrarı: tedirgin bir uyarı.
    parcalar = [ton(f, 0.12, 16.0, (1.0, 0.5, 0.2)) for f in (466.2, 493.9, 466.2, 493.9)]
    return arka_arkaya(*parcalar, aralik=0.01) * 0.7


def gorev():
    # Kısa, parlak üç notalık bir fanfar.
    return arka_arkaya(ton(784.0, 0.1, 18.0), ton(987.8, 0.1, 18.0), ton(1174.7, 0.35, 7.0), aralik=0.02)


def basarim():
    # Hızlı yükselen ışıltı: dört nota ve hafif titreşimli son nota.
    notalar = [1046.5, 1318.5, 1568.0, 2093.0]
    parcalar = [ton(f, 0.07, 25.0, (1.0, 0.2)) for f in notalar[:3]]
    t = zaman(0.6)
    son = np.sin(2 * math.pi * notalar[3] * t * (1.0 + 0.003 * np.sin(2 * math.pi * 7.0 * t))) * zarf(t, sonum=5.0)
    return arka_arkaya(*parcalar, son, aralik=0.0) * 0.6


def teslim():
    # Alçak bir gong: temel ton ve uyumsuz üst kısmiler, uzun sönüm.
    t = zaman(1.1)
    dalga = (np.sin(2 * math.pi * 196.0 * t) + 0.6 * np.sin(2 * math.pi * 196.0 * 2.76 * t)
             + 0.35 * np.sin(2 * math.pi * 196.0 * 5.4 * t))
    return dalga * zarf(t, yukselis=0.01, sonum=3.0) * 0.6


SESLER = {
    "click": tiklama,
    "confirm": onay,
    "error": hata,
    "order": emir,
    "battle": muharebe,
    "capture": ele_gecirme,
    "war": savas_ilani,
    "production": uretim,
    "victory": zafer,
    "defeat": kaybetme,
    "peace": baris,
    "naval": deniz_muharebesi,
    "unrest": isyan,
    "mission": gorev,
    "achievement": basarim,
    "surrender": teslim,
}


def yaz(yol, dalga):
    dalga = np.asarray(dalga, dtype=float)
    tepe = np.max(np.abs(dalga))
    if tepe > 0:
        dalga = dalga / tepe * TEPE
    # Sonda kısa bir sönümle sıfıra in (son örnekte tık olmasın).
    son = min(len(dalga), int(0.01 * ORNEKLEME))
    dalga[-son:] *= np.linspace(1.0, 0.0, son)
    ornekler = (dalga * 32767).astype(np.int16)
    with wave.open(str(yol), "wb") as dosya:
        dosya.setnchannels(1)
        dosya.setsampwidth(2)
        dosya.setframerate(ORNEKLEME)
        dosya.writeframes(ornekler.tobytes())


# Seyir paketinde perde oranı (<1 pes) ve yankı gecikmeleri (sn, kazanç).
SEYIR_PERDE = 0.84
SEYIR_YANKI = ((0.045, 0.35), (0.083, 0.22), (0.131, 0.12))


def seyir(dalga):
    """Standart sesten Seyir paketi sesi: pes, yumuşak, hafif yankılı."""
    dalga = np.asarray(dalga, dtype=float)
    # Pesleştirme: örnekler 1/SEYIR_PERDE kat yavaş okunur (doğrusal ara değer).
    yeni_uzunluk = int(len(dalga) / SEYIR_PERDE)
    konum = np.arange(yeni_uzunluk) * SEYIR_PERDE
    pes = np.interp(konum, np.arange(len(dalga)), dalga)
    yumusak = np.convolve(pes, np.ones(5) / 5.0, mode="same")
    kuyruk = int(max(g for g, _ in SEYIR_YANKI) * ORNEKLEME) + 1
    sonuc = np.concatenate([yumusak, np.zeros(kuyruk)])
    for gecikme, kazanc in SEYIR_YANKI:
        g = int(gecikme * ORNEKLEME)
        sonuc[g:g + len(yumusak)] += kazanc * yumusak
    return sonuc


# Bozkır paketi (P12): hafifçe pes, kısa ahşap oda yansımaları (Seyir'den kuru).
BOZKIR_PERDE = 0.93
BOZKIR_YANSIMA = ((0.023, 0.35), (0.037, 0.25), (0.051, 0.18), (0.071, 0.1))


def bozkir(dalga):
    """Standart sesten Bozkır paketi sesi: biraz pes, hafif yumuşak, kısa oda yansımalı."""
    dalga = np.asarray(dalga, dtype=float)
    yeni_uzunluk = int(len(dalga) / BOZKIR_PERDE)
    konum = np.arange(yeni_uzunluk) * BOZKIR_PERDE
    pes = np.interp(konum, np.arange(len(dalga)), dalga)
    yumusak = np.convolve(pes, np.ones(3) / 3.0, mode="same")
    kuyruk = int(max(g for g, _ in BOZKIR_YANSIMA) * ORNEKLEME) + 1
    sonuc = np.concatenate([yumusak, np.zeros(kuyruk)])
    for gecikme, kazanc in BOZKIR_YANSIMA:
        g = int(gecikme * ORNEKLEME)
        sonuc[g:g + len(yumusak)] += kazanc * yumusak
    return sonuc


def main():
    CIKTI.mkdir(exist_ok=True)
    (CIKTI / "seyir").mkdir(exist_ok=True)
    (CIKTI / "bozkir").mkdir(exist_ok=True)
    for ad, uretici in SESLER.items():
        dalga = uretici()
        yaz(CIKTI / (ad + ".wav"), dalga)
        yaz(CIKTI / "seyir" / (ad + ".wav"), seyir(dalga))
        yaz(CIKTI / "bozkir" / (ad + ".wav"), bozkir(dalga))
        print("%-11s %.2f sn" % (ad + ".wav", len(dalga) / ORNEKLEME))


if __name__ == "__main__":
    main()
