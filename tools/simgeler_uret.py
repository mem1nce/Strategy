#!/usr/bin/env python3
"""Oyunun arayüz ve harita simgelerini tek bir stilde SVG olarak yazar (art/icons/).

Kullanım (proje klasöründen):
    python tools/simgeler_uret.py

Stil (bkz. STIL.md): 24 x 24 birimlik ızgara, tek çizgi kalınlığı (2 birim), yuvarlak uç ve
köşeler, dolgu yok (yalnızca birkaç küçük nokta/dolgu vurgusu), beyaz çizgi. Oyunda renk
`modulate` ile verilir. Dosyalar 96 x 96 piksel boyutlu yazılır ki Godot onları keskin içe
aktarsın. Hiçbir simge başka bir oyundan alınmamıştır; hepsi burada elle tanımlanmıştır.
"""

from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
CIKTI = KOK / "art" / "icons"
CIZGI = 2.0

# Her simge: SVG öğelerinin listesi (yalnızca şekil; stil aşağıda ortak verilir).
# "d:" ile başlayan öğeler dolgulu çizilir.
SIMGELER = {
    # --- Kaynaklar ve istatistikler ---
    "para": ['<circle cx="12" cy="12" r="8"/>', '<path d="M12 7v10M9.5 9.5h4a1.75 1.75 0 0 1 0 3.5h-3a1.75 1.75 0 0 0 0 3.5h4"/>'],
    "gelir": ['<path d="M4 17l5-5 4 3 7-7"/>', '<path d="M15 8h5v5"/>'],
    "sanayi": ['<path d="M3 20V10l5 3V10l5 3V6h4v14z"/>', '<path d="M7 17h2M12 17h2"/>'],
    "ordu": ['<path d="M12 3l7 3v5c0 5-3 8-7 10c-4-2-7-5-7-10V6z"/>'],
    "nufus": ['<circle cx="9" cy="8" r="3"/>', '<path d="M3 20c0-3.5 2.7-6 6-6s6 2.5 6 6"/>',
              '<circle cx="17" cy="9" r="2.5"/>', '<path d="M16 14.2c2.8.3 5 2.6 5 5.8"/>'],
    "tarih": ['<rect x="3.5" y="5" width="17" height="15" rx="2"/>', '<path d="M3.5 10h17M8 3v4M16 3v4"/>'],
    "alan": ['<path d="M4 7l5-3 6 3 5-3v13l-5 3-6-3-5 3z"/>', '<path d="M9 4v13M15 7v13"/>'],
    # --- Zaman denetimi ---
    "oynat": ['d:<path d="M8 5v14l11-7z"/>'],
    "duraklat": ['<path d="M9 5v14M15 5v14"/>'],
    # --- Oyun tekrarı ---
    "bastan": ['<path d="M6 5v14"/>', 'd:<path d="M19 5v14l-10-7z"/>'],
    "hiz": ['d:<path d="M3 6v12l8.5-6z"/>', 'd:<path d="M12 6v12l8.5-6z"/>'],
    "kamera": ['<path d="M3.5 8.5h3.5l1.8-2.5h6.4l1.8 2.5h3.5v10.5h-17z"/>', '<circle cx="12" cy="13.5" r="3.5"/>'],
    # --- Tümen türleri (çerçeve içinde sade işaret) ---
    "piyade": ['<rect x="3" y="6" width="18" height="12" rx="2"/>', '<path d="M3.5 6.5l17 11M20.5 6.5l-17 11"/>'],
    "zirhli": ['<rect x="3" y="6" width="18" height="12" rx="2"/>', '<rect x="7" y="9.5" width="10" height="5" rx="2.5"/>'],
    "topcu": ['<rect x="3" y="6" width="18" height="12" rx="2"/>', 'd:<circle cx="12" cy="12" r="2.6"/>'],
    # --- Harita işaretleri ---
    "muharebe": ['<path d="M4 4l10.5 10.5M11.3 17.7l6.4-6.4M15.8 15.8L20 20"/>',
                 '<path d="M20 4L9.5 14.5M12.7 17.7l-6.4-6.4M8.2 15.8L4 20"/>'],
    "tahkimat": ['<path d="M4 20V8h3v3h3V8h4v3h3V8h3v12z"/>', '<path d="M10 20v-4a2 2 0 0 1 4 0v4"/>'],
    "fabrika": ['<path d="M3 20V10l5 3V10l5 3V6h4v14z"/>', '<path d="M7 17h2M12 17h2"/>'],
    "baskent": ['<circle cx="12" cy="12" r="9"/>', 'd:<path d="M12 6.5l1.6 3.4 3.7.4-2.8 2.5.8 3.7L12 14.6l-3.3 1.9.8-3.7-2.8-2.5 3.7-.4z"/>'],
    "anit": ['<path d="M4 9l8-5 8 5z"/>', '<path d="M6.5 12.5v4.5M12 12.5v4.5M17.5 12.5v4.5"/>', '<path d="M4 20.5h16"/>'],
    # --- Paneller ve kipler ---
    "teknoloji": ['<path d="M9 3h6M10 3v6l-5 9a2 2 0 0 0 1.8 3h10.4a2 2 0 0 0 1.8-3l-5-9V3"/>', '<path d="M7.5 15h9"/>'],
    "siralama": ['<path d="M5 20V12M12 20V6M19 20v-5"/>', '<path d="M3 20h18"/>'],
    "ayarlar": ['<circle cx="12" cy="12" r="3"/>',
                '<path d="M12 2.5v3M12 18.5v3M21.5 12h-3M5.5 12h-3M18.7 5.3l-2.1 2.1M7.4 16.6l-2.1 2.1M18.7 18.7l-2.1-2.1M7.4 7.4L5.3 5.3"/>',
                '<circle cx="12" cy="12" r="6.5"/>'],
    "siyasi": ['<path d="M5 21V4"/>', '<path d="M5 4h11l-2 4 2 4H5"/>'],
    "diplomasi": ['<circle cx="9" cy="12" r="5"/>', '<circle cx="15" cy="12" r="5"/>'],
    "ekonomi": ['<path d="M4 20h16"/>', '<path d="M6 16v-3M10 16v-6M14 16v-4M18 16V7"/>'],
    "savas": ['<path d="M4 4l10.5 10.5M11.3 17.7l6.4-6.4M15.8 15.8L20 20"/>',
              '<path d="M20 4L9.5 14.5M12.7 17.7l-6.4-6.4M8.2 15.8L4 20"/>'],
    "baris": ['<path d="M5 21V4"/>', '<path d="M5 4c3-1.5 5 1.5 8 0s4-1 6 0v8c-2-1-3-1.5-6 0s-5-1.5-8 0"/>'],
    "bildirim": ['<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/>', '<path d="M10 20a2 2 0 0 0 4 0"/>'],
    "uretim": ['<circle cx="12" cy="12" r="3.5"/>', '<path d="M12 3v3M12 18v3M3 12h3M18 12h3"/>', '<circle cx="12" cy="12" r="7.5"/>'],
    "sis": ['<path d="M3 12s3.5-6 9-6 9 6 9 6-3.5 6-9 6-9-6-9-6z"/>', '<circle cx="12" cy="12" r="2.5"/>', '<path d="M4 4l16 16"/>'],
    "kapat": ['<path d="M6 6l12 12M18 6L6 18"/>'],
    "bilgi": ['<circle cx="12" cy="12" r="9"/>', '<path d="M12 11v6"/>', 'd:<circle cx="12" cy="7.5" r="1.2"/>'],
    "ses": ['<path d="M4 9h4l5-4v14l-5-4H4z"/>', '<path d="M17 9a4 4 0 0 1 0 6M19.5 6.5a7.5 7.5 0 0 1 0 11"/>'],
    "sessiz": ['<path d="M4 9h4l5-4v14l-5-4H4z"/>', '<path d="M17 9.5l5 5M22 9.5l-5 5"/>'],
    "lisans": ['<path d="M6 3h9l4 4v14H6z"/>', '<path d="M15 3v4h4M9 12h7M9 16h7"/>'],
    # --- Stratejik kaynaklar ---
    "petrol": ['<path d="M12 3c3 4.2 6 7.6 6 11a6 6 0 0 1-12 0c0-3.4 3-6.8 6-11z"/>', '<path d="M9.5 15a2.5 2.5 0 0 0 2.5 2.5"/>'],
    "maden": ['<path d="M5 9c3-4 11-4 14 0"/>', '<path d="M12 6v15"/>', '<path d="M3 19l4-4 3 2 4-3 3 2 4-2"/>'],
    # --- Ticaret ---
    "ticaret": ['<path d="M4 8h15M15 4l4 4-4 4"/>', '<path d="M20 16H5M9 12l-4 4 4 4"/>'],
    "liman": ['<circle cx="12" cy="5" r="2"/>', '<path d="M12 7v14M8 11h8"/>', '<path d="M5 14a7 7 0 0 0 14 0"/>'],
    "gecit": ['<path d="M4 3c3 4 3 14 0 18"/>', '<path d="M20 3c-3 4-3 14 0 18"/>', '<path d="M12 18V6M9 9l3-3 3 3"/>'],
    "gemi": ['<path d="M3 14h18l-3 6H6z"/>', '<path d="M6 14V9h12v5"/>', '<path d="M12 9V4"/>'],
    "kamyon": ['<path d="M2 6h12v10H2z"/>', '<path d="M14 10h4l3 3v3h-7"/>', '<circle cx="6" cy="18" r="2"/>',
               '<circle cx="17" cy="18" r="2"/>'],
    "ittifak": ['<path d="M10 14a4 4 0 0 1 0-5.66l3-3a4 4 0 0 1 5.66 5.66l-1.5 1.5"/>',
                '<path d="M14 10a4 4 0 0 1 0 5.66l-3 3a4 4 0 0 1-5.66-5.66l1.5-1.5"/>'],
    "ambargo": ['<circle cx="12" cy="12" r="8"/>', '<path d="M6.5 6.5l11 11"/>'],
    # --- Hava kuvvetleri ---
    "ucak": ['<path d="M12 3c.9 0 1.5.8 1.5 2v4.5l7 4v2l-7-2v4l2 1.5V21l-3.5-1-3.5 1v-2l2-1.5v-4l-7 2v-2l7-4V5c0-1.2.6-2 1.5-2z"/>'],
    # --- Dünya haberleri ---
    "haber": ['<path d="M4 5h13v14a1.5 1.5 0 0 0 1.5 1.5H5.5A1.5 1.5 0 0 1 4 19z"/>',
              '<path d="M17 9h3v10a1.5 1.5 0 0 1-3 0"/>', '<path d="M7 9h7M7 12.5h7M7 16h4"/>'],
    # --- Mağaza ---
    "magaza": ['<path d="M5 8h14l1 12H4z"/>', '<path d="M8.5 11V7a3.5 3.5 0 0 1 7 0v4"/>'],
    # --- Görevler ve başarımlar ---
    "gorev": ['<rect x="5" y="4" width="14" height="17" rx="2"/>', '<path d="M9 4V3h6v1"/>',
              '<path d="M8.5 12.5l2.5 2.5 4.5-5"/>'],
    "basarim": ['<circle cx="12" cy="15" r="5.5"/>', '<path d="M8.5 3l2 7.6M15.5 3l-2 7.6"/>',
                'd:<path d="M12 12.4l.9 1.8 2 .3-1.45 1.4.35 2-1.8-.95-1.8.95.35-2-1.45-1.4 2-.3z"/>'],
    # --- Genel arayüz ---
    "ok_sag": ['<path d="M9.5 5l7 7-7 7"/>'],
    "ok_sol": ['<path d="M14.5 5l-7 7 7 7"/>'],
    "geri_al": ['<path d="M4.5 9.5H14a5.5 5.5 0 0 1 0 11H8.5"/>', '<path d="M9 4.5l-5 5 5 5"/>'],
    "onay": ['<path d="M4.5 12.5l5 5L19.5 7"/>'],
    "arti": ['<path d="M12 5v14M5 12h14"/>'],
    "kilit": ['<rect x="5" y="11" width="14" height="9.5" rx="2"/>', '<path d="M8 11V8a4 4 0 0 1 8 0v3"/>'],
    "goz": ['<path d="M3 12s3.5-6 9-6 9 6 9 6-3.5 6-9 6-9-6-9-6z"/>', '<circle cx="12" cy="12" r="2.5"/>'],
    "dunya": ['<circle cx="12" cy="12" r="9"/>', '<path d="M3 12h18"/>',
              '<path d="M12 3c2.7 2.6 3.8 5.7 3.8 9s-1.1 6.4-3.8 9c-2.7-2.6-3.8-5.7-3.8-9S9.3 5.6 12 3z"/>'],
    "kitap": ['<path d="M12 6.2C10 4.6 7 4.2 4 4.6v13.2c3-.4 6 0 8 1.6 2-1.6 5-2 8-1.6V4.6c-3-.4-6 0-8 1.6z"/>', '<path d="M12 6.2v13.2"/>'],
    "rehber": ['<circle cx="12" cy="12" r="9"/>', '<path d="M15.8 8.2l-2.2 5.4-5.4 2.2 2.2-5.4z"/>'],
    "kural": ['<path d="M4 7h8M17.5 7H20M4 17h2.5M12 17h8"/>', '<circle cx="14.8" cy="7" r="2.5"/>', '<circle cx="9.2" cy="17" r="2.5"/>'],
    "gosterge": ['<path d="M4.6 17.5a8.7 8.7 0 1 1 14.8 0"/>', '<path d="M12 14.5l4-5.5"/>', 'd:<circle cx="12" cy="14.5" r="1.6"/>'],
    "dag": ['<path d="M2.5 19.5l6.5-12 4 7 2-3 6.5 8z"/>'],
    # --- Birlik eylemleri ---
    "ayir": ['<path d="M12 21v-6L6 9V4.5M12 15l6-6V4.5"/>', '<path d="M3 7l3-3 3 3M15 7l3-3 3 3"/>'],
    "terhis": ['<path d="M13 4h6v16h-6"/>', '<path d="M15 12H4M8 8l-4 4 4 4"/>'],
    "komutan": ['<circle cx="12" cy="7" r="3.6"/>', '<path d="M4.5 21c0-4.4 3.2-7.5 7.5-7.5s7.5 3.1 7.5 7.5"/>', '<path d="M9 18.5l3 2 3-2"/>'],
    # --- Ayarlar ---
    "muzik": ['<path d="M9 18V6l10-2v12"/>', '<circle cx="6.5" cy="18" r="2.5"/>', '<circle cx="16.5" cy="16" r="2.5"/>'],
    "titresim": ['<rect x="8" y="3.5" width="8" height="17" rx="1.5"/>', '<path d="M4.5 9v6M19.5 9v6"/>'],
    "yazi": ['<path d="M2.5 18.5L7.2 6l4.7 12.5M4.2 14.2h6"/>', '<circle cx="17.3" cy="15.3" r="3.2"/>', '<path d="M20.5 12v6.5"/>'],
    "cop": ['<path d="M4.5 7h15M9 7V4h6v3M6.5 7l1 13.5h9l1-13.5"/>', '<path d="M10.3 11v5.5M13.7 11v5.5"/>'],
    "renk": ['<path d="M12 3a9 9 0 1 0 0 18c1.6 0 2.1-1.1 1.7-2.4-.5-1.6.5-2.9 2.3-2.9H18a3 3 0 0 0 3-3C21 7 17 3 12 3z"/>',
             'd:<circle cx="8" cy="10" r="1.3"/>', 'd:<circle cx="12" cy="7.4" r="1.3"/>', 'd:<circle cx="16" cy="9.6" r="1.3"/>'],
    "kup": ['<path d="M12 3l8 4.5v9L12 21l-8-4.5v-9z"/>', '<path d="M4 7.5l8 4.5 8-4.5M12 12v9"/>'],
    "hareket": ['<path d="M3 8h8M5 12h5M3 16h8"/>', '<circle cx="17" cy="12" r="4.5"/>'],
    "ekran": ['<rect x="3" y="5" width="18" height="12" rx="2"/>', '<path d="M9 20.5h6M12 17v3.5"/>'],
    "kayit": ['<path d="M5 4h11l3.5 3.5V20H5z"/>', '<path d="M8.5 4v4.5h6.5V4M8.5 20v-6h7.5v6"/>'],
    # --- Mücadeleler ---
    "mucadele": ['<circle cx="12" cy="12" r="8.5"/>', '<circle cx="12" cy="12" r="4.5"/>', 'd:<circle cx="12" cy="12" r="1.6"/>'],
    "yildiz": ['<path d="M12.00 3.60L14.29 9.44L20.56 9.82L15.71 13.81L17.29 19.88L12.00 16.50L6.71 19.88L8.29 13.81L3.44 9.82L9.71 9.44z"/>'],
    "yildiz_dolu": ['d:<path d="M12.00 3.60L14.29 9.44L20.56 9.82L15.71 13.81L17.29 19.88L12.00 16.50L6.71 19.88L8.29 13.81L3.44 9.82L9.71 9.44z"/>', '<path d="M12.00 3.60L14.29 9.44L20.56 9.82L15.71 13.81L17.29 19.88L12.00 16.50L6.71 19.88L8.29 13.81L3.44 9.82L9.71 9.44z"/>'],
}


def svg(ogeler):
    govde = []
    for oge in ogeler:
        if oge.startswith("d:"):
            govde.append('<g fill="#ffffff" stroke="none">%s</g>' % oge[2:])
        else:
            govde.append(oge)
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 24 24" fill="none" '
            'stroke="#ffffff" stroke-width="%g" stroke-linecap="round" stroke-linejoin="round">%s</svg>\n'
            % (CIZGI, "".join(govde)))


def main():
    CIKTI.mkdir(parents=True, exist_ok=True)
    for ad, ogeler in SIMGELER.items():
        (CIKTI / (ad + ".svg")).write_text(svg(ogeler), encoding="utf-8")
    print("%d simge yazıldı: %s" % (len(SIMGELER), CIKTI.relative_to(KOK)))


if __name__ == "__main__":
    main()
