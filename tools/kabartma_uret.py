#!/usr/bin/env python3
"""Natural Earth "Shaded Relief" (SR_50M, kamu malı) rasterini oyunun Miller izdüşümüne çevirir.

Kullanım (proje klasöründen):
    python -m pip install -r tools/requirements.txt     (pillow, numpy)
    python tools/kabartma_uret.py

Kaynak: tools/kaynak/SR_50M.zip (https://naciscdn.org/naturalearth/50m/raster/SR_50M.zip;
depoya girmez, bu adresten indirilir). Eşdikdörtgen (enlem-boylam) 10800 x 5400 gri tonlu bir
gölgeli kabartmadır.

Çıktı: assets/relief.png — harita ile aynı boyutta (4096 x 2066; bir piksel bir harita birimi),
gri tonlu tek doku. İki iş görür (kara ve deniz ayrı gölgelendiricilerle çizildiği için
karışmazlar):
- Kara piksellerinde gölgeli kabartma: düz arazi DUZ_DEGER'dir; kara gölgelendiricisi dolguyu
  değer / DUZ_DEGER ile çarpar (dağlar ve vadiler).
- Deniz piksellerinde kıyıya yakınlık: kıyıda DUZ_DEGER, açık denizde 0. Deniz gölgelendiricisi
  bununla derinlik geçişi yapar (kıyı açık, açık deniz koyu). Kıyıdaki değer düz araziyle
  aynı olduğu için kıyı çizgisinde iki doku birbirine sızmaz.
Kara/deniz ayrımı oyunun çizdiği çokgenlerden (data/geometry.json) yapılır ki haritayla çakışsın; bu
yüzden tools/ayrinti_uret.py'den sonra çalıştırılır.
"""

import base64
import io
import json
import math
import sys
import zipfile
import zlib
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

KOK = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(KOK / "tools"))
import dunya_donustur as donustur  # noqa: E402

KAYNAK = KOK / "tools" / "kaynak" / "SR_50M.zip"
GEOMETRI = KOK / "data" / "geometry.json"
CIKTI = KOK / "assets" / "relief.png"
## Kaynaktaki düz arazinin (ve düz denizin) gri değeri. Gölgelendiriciler de bunu kullanır.
DUZ_DEGER = 206
## Kıyıya yakınlık üç ayrı genişlikte bulanıklaştırılmış kara maskesinin toplamıdır:
## (yarıçap piksel, ağırlık). Dar olan kıyı şeridini, geniş olan kıta sahanlığını verir.
KIYI_KATMANLARI = [(3, 0.45), (18, 0.35), (70, 0.20)]

Image.MAX_IMAGE_PIXELS = None


def main():
    if not KAYNAK.exists():
        sys.exit("Kaynak yok: %s (indirme adresi betiğin başında)" % KAYNAK)
    with zipfile.ZipFile(KAYNAK) as arsiv:
        tif = next(ad for ad in arsiv.namelist() if ad.lower().endswith(".tif"))
        kaynak = np.asarray(Image.open(io.BytesIO(arsiv.read(tif))).convert("L"), dtype=np.float32)
    kaynak_y, kaynak_x = kaynak.shape

    genislik = int(donustur.HARITA_GENISLIGI)
    yukseklik = int(donustur.HARITA_YUKSEKLIGI)
    # İki kat çözünürlükte örneklenip dörder piksel ortalanır: kaynak daha ayrıntılı olduğu için tek
    # örnek dağ sırtlarını kırçıllı gösteriyordu.
    kat = 2
    x = (np.arange(genislik * kat) + 0.5) / kat
    y = (np.arange(yukseklik * kat) + 0.5) / kat
    boylam = x / genislik * 360.0 - 180.0
    miller = donustur.UST_Y - y / donustur.OLCEK
    enlem = np.degrees(2.5 * (np.arctan(np.exp(miller / 1.25)) - math.pi / 4.0))

    # Kaynakta çift doğrusal örnekleme.
    kx = (boylam + 180.0) / 360.0 * kaynak_x - 0.5
    ky = (90.0 - enlem) / 180.0 * kaynak_y - 0.5
    kx0 = np.clip(np.floor(kx).astype(int), 0, kaynak_x - 2)
    ky0 = np.clip(np.floor(ky).astype(int), 0, kaynak_y - 2)
    fx = np.clip(kx - kx0, 0.0, 1.0)[None, :].astype(np.float32)
    fy = np.clip(ky - ky0, 0.0, 1.0)[:, None].astype(np.float32)
    a = kaynak[ky0[:, None], kx0[None, :]]
    b = kaynak[ky0[:, None], kx0[None, :] + 1]
    c = kaynak[ky0[:, None] + 1, kx0[None, :]]
    d = kaynak[ky0[:, None] + 1, kx0[None, :] + 1]
    sonuc = (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy
    sonuc = sonuc.reshape(yukseklik, kat, genislik, kat).mean(axis=(1, 3))

    kara = kara_maskesi(genislik, yukseklik)
    yakinlik = kiyi_yakinligi(kara)
    # Kıyı pikselinde iki değer örtme oranıyla karışır; kıyıda ikisi de düz değere yakındır.
    pay = kara.astype(np.float32) / 255.0
    sonuc = sonuc * pay + yakinlik * DUZ_DEGER * (1.0 - pay)

    CIKTI.parent.mkdir(exist_ok=True)
    Image.fromarray(np.clip(sonuc, 0, 255).astype(np.uint8), mode="L").save(CIKTI, optimize=True)
    print("Yazıldı: %s (%d x %d, kaynak %d x %d)" % (CIKTI.relative_to(KOK), genislik, yukseklik, kaynak_x, kaynak_y))


def kara_maskesi(genislik, yukseklik):
    """Oyunun çizdiği kara çokgenleri: kara 255, deniz 0, kıyı pikseli örtme oranı (numpy dizisi)."""
    with open(GEOMETRI, encoding="utf-8") as dosya:
        veri = json.load(dosya)

    def dizi(deger, tur):
        return np.frombuffer(zlib.decompress(base64.b64decode(deger[1])), dtype=tur)

    kat = 3
    maske = Image.new("L", (genislik * kat, yukseklik * kat), 0)
    kalem = ImageDraw.Draw(maske)
    parcalar = [dizi(p["kose"], "<f4").reshape(-1, 2) for p in veri["yakin"]["dolgu"]]
    for _bolge, parca, ilk, adet in dizi(veri["cokgenler"], "<i4").reshape(-1, 4):
        noktalar = parcalar[parca][ilk:ilk + adet] * kat - 0.5
        kalem.polygon([tuple(p) for p in noktalar.tolist()], fill=255)
    return np.asarray(maske.resize((genislik, yukseklik), Image.BOX))


def kiyi_yakinligi(kara):
    """Her piksel için 0 (açık deniz) ile 1 (kıyı) arası yakınlık."""
    maske = Image.fromarray(kara)
    toplam = np.zeros(kara.shape, dtype=np.float32)
    for yaricap, agirlik in KIYI_KATMANLARI:
        bulanik = np.asarray(maske.filter(ImageFilter.GaussianBlur(yaricap)), dtype=np.float32) / 255.0
        # Kıyıda bulanık maske ~0,5'tir; 2 ile çarpılınca kıyı tam yakınlık alır.
        toplam += agirlik * np.clip(bulanik * 2.0, 0.0, 1.0)
    return np.clip(toplam, 0.0, 1.0)


if __name__ == "__main__":
    main()
