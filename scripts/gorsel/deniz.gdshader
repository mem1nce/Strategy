shader_type canvas_item;
render_mode unshaded;

// Denizi çizer: kıyıya yakın açık, açıkta koyu bir derinlik geçişi, karanın denize düşen yumuşak
// gölgesi, ince bir enlem-boylam ağı ve hafif dalgalar.
//
// Kıyıya yakınlık assets/relief.png'nin deniz piksellerinden okunur (bkz.
// tools/kabartma_uret.py): kıyıda düz değer, açık denizde 0. Harita alanının dışı açık denizdir.
// Dalgalar yalnızca iki sinüs dalgası katmanıdır (ucuz); ekranda çok sıkışacak kadar
// uzaklaşınca söner ki titreşmesin.

uniform sampler2D kabartma : filter_linear_mipmap, repeat_disable;
uniform vec2 harita_boyutu = vec2(4096.0, 2066.0);
// Dokudaki düz değer (206 / 255).
uniform float duz_deger = 0.808;
uniform vec4 derin_renk : source_color = vec4(0.051, 0.106, 0.165, 1.0);
uniform vec4 orta_renk : source_color = vec4(0.086, 0.208, 0.298, 1.0);
uniform vec4 kiyi_renk : source_color = vec4(0.200, 0.408, 0.494, 1.0);
// Dalgaların zamanı (saniye); oyun akarken harita günceller, dururken sabit kalır.
uniform float zaman = 0.0;
// Kameranın yakınlığı (dalgaların ekranda ne kadar sık görüneceğini bulmak için).
uniform float yakinlik = 1.0;
// 1 = Grafik: Yüksek; 0 = Düşük (dalga, gölge ve enlem-boylam ağı yok).
uniform float ayrinti = 1.0;
// Enlem-boylam ağının opaklığı ve aralığı (derece).
uniform float ag_opakligi = 0.075;
const float AG_DERECE = 15.0;
// Miller izdüşümü (tools/dunya_donustur.py): haritanın üst kenarı 84,5° kuzeydir.
const float UST_ENLEM_Y = 2.02433;

varying vec2 dunya;

void vertex() {
	dunya = VERTEX;
}

float yakinlik_oku(vec2 konum) {
	vec2 uv = konum / harita_boyutu;
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return 0.0;
	}
	return clamp(texture(kabartma, uv).r / duz_deger, 0.0, 1.0);
}

// Verilen periyottaki (harita birimi) dalga deseni: -1 ile 1 arası; ekranda 6 pikselden
// sıkışınca söner.
float dalga(vec2 p, float periyot, float hiz) {
	float sonum = smoothstep(6.0, 18.0, periyot * yakinlik);
	vec2 q = p / periyot;
	float w = sin(q.x + q.y * 0.6 + zaman * hiz) * sin(q.y * 1.3 - q.x * 0.5 - zaman * hiz * 0.7);
	return w * sonum;
}

float ag_cizgisi(vec2 p) {
	float birim = harita_boyutu.x / 360.0;
	float boylam = p.x / birim;
	float m = UST_ENLEM_Y - p.y * TAU / harita_boyutu.x;
	float enlem = degrees(2.5 * (atan(exp(m / 1.25)) - PI * 0.25));
	vec2 a = vec2(boylam, enlem) / AG_DERECE;
	vec2 uzak = abs(fract(a + 0.5) - 0.5) / max(fwidth(a), vec2(0.00001));
	return clamp(1.0 - min(uzak.x, uzak.y), 0.0, 1.0);
}

void fragment() {
	float yakin = yakinlik_oku(dunya);
	vec3 renk = mix(derin_renk.rgb, orta_renk.rgb, smoothstep(0.0, 0.5, yakin));
	renk = mix(renk, kiyi_renk.rgb, smoothstep(0.45, 1.0, yakin) * 0.92);
	if (ayrinti > 0.5) {
		float w = dalga(dunya, 90.0, 0.5) * 0.6 + dalga(dunya, 22.0, 0.9) * 0.4;
		renk *= 1.0 + w * 0.035 * (0.6 + 0.4 * yakin);
		// Işık kuzeybatıdan gelir: karanın güneydoğusundaki su biraz koyudur. Yakından adacıkların
		// arkasında leke gibi durduğu için söner.
		float golge_gucu = 1.0 - smoothstep(1.5, 5.0, yakinlik);
		if (golge_gucu > 0.0) {
			float golge = yakinlik_oku(dunya - vec2(1.8, 2.8)) - yakin;
			renk *= 1.0 - clamp(golge * 1.8, 0.0, 0.34) * golge_gucu;
		}
		renk += kiyi_renk.rgb * ag_cizgisi(dunya) * ag_opakligi * (1.0 - 0.6 * yakin);
	}
	COLOR = vec4(renk, 1.0);
}
