shader_type canvas_item;
render_mode unshaded;

// Kara dolgusunu boyar: bölgenin rengi × gölgeli kabartma × hafif kâğıt dokusu; savaş sisi, seçili
// bölgenin aydınlığı ve komşu vurgusu üstüne biner.
//
// Ağ hiç değişmez. Köşenin CUSTOM0'ında bölgesinin sırası vardır; rengi ve durumu "durum" dokusundan
// okunur (bkz. HaritaZemini): 0. satır dolgu rengi, 1. satır sahip (rg), sis (b), vurgu (a).
//
// Kabartma assets/relief.png'nin kara piksellerinden okunur: düz arazi `duz_deger`, gölgeli yamaçlar
// daha koyu, ışık alanlar daha açık. Doku bir harita birimine bir pikseldir; yakından bakınca kare kare
// görünmesin diye kübik örneklenir ve dağlara ince, uydurma bir pürüz eklenir.

uniform sampler2D durum : filter_nearest, repeat_disable;
uniform sampler2D kabartma : filter_linear_mipmap, repeat_disable;
uniform vec2 harita_boyutu = vec2(4096.0, 2066.0);
uniform float duz_deger = 0.808;
// Kabartmanın ne kadar belirgin olacağı (1 = kaynaktaki kadar).
uniform float kabartma_gucu = 1.35;
uniform float kagit_gucu = 0.05;
uniform float yakinlik = 1.0;
// 1 = Grafik: Yüksek; 0 = Düşük (kabartma ve kâğıt dokusu kapalı, doku hiç okunmaz).
uniform float ayrinti = 1.0;
// Komşu ülkelerin ("Komşu ülkeler" karosu) ve seçili bölgenin vurgu renkleri; opaklık karışım oranıdır.
uniform vec4 kara_vurgusu : source_color = vec4(0.18, 0.88, 0.71, 0.62);
uniform vec4 deniz_vurgusu : source_color = vec4(1.0, 0.54, 0.17, 0.62);
uniform vec4 secim_vurgusu : source_color = vec4(1.0, 0.96, 0.8, 0.34);
// Savaş sisi: rengin griye çekilme oranı ve kalan ışığı (bkz. HaritaZemini.SIS_GRILIGI).
uniform float sis_griligi = 0.18;
uniform float sis_isigi = 0.78;

varying vec2 dunya;
varying flat vec3 bolge_rengi;
varying flat float sis;
varying flat float vurgu;

void vertex() {
	ivec4 k = ivec4(CUSTOM0 * 255.0 + 0.5);
	int bolge = k.r | (k.g << 8);
	vec4 bilgi = texelFetch(durum, ivec2(bolge, 1), 0);
	bolge_rengi = texelFetch(durum, ivec2(bolge, 0), 0).rgb;
	sis = bilgi.b;
	vurgu = floor((1.0 - bilgi.a) * 255.0 + 0.5);
	dunya = VERTEX;
}

// Sinüssüz karma (telefon ekran kartlarında da kararlı).
float karma(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float gurultu(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(karma(i), karma(i + vec2(1.0, 0.0)), u.x),
			mix(karma(i + vec2(0.0, 1.0)), karma(i + vec2(1.0, 1.0)), u.x), u.y);
}

vec4 kubik(float v) {
	vec4 n = vec4(1.0, 2.0, 3.0, 4.0) - v;
	vec4 s = n * n * n;
	float x = s.x;
	float y = s.y - 4.0 * s.x;
	float z = s.z - 4.0 * s.y + 6.0 * s.x;
	return vec4(x, y, z, 6.0 - x - y - z) / 6.0;
}

// Dört okumayla kübik (B-spline) örnekleme.
float kabartma_oku(vec2 uv) {
	vec2 boyut = vec2(textureSize(kabartma, 0));
	vec2 p = uv * boyut - 0.5;
	vec2 f = fract(p);
	p -= f;
	vec4 kx = kubik(f.x);
	vec4 ky = kubik(f.y);
	vec4 c = p.xxyy + vec4(-0.5, 1.5, -0.5, 1.5);
	vec4 s = vec4(kx.xz + kx.yw, ky.xz + ky.yw);
	vec4 k = (c + vec4(kx.yw, ky.yw) / s) / boyut.xxyy;
	float sx = s.x / (s.x + s.y);
	float sy = s.z / (s.z + s.w);
	return mix(mix(textureLod(kabartma, k.yw, 0.0).r, textureLod(kabartma, k.xw, 0.0).r, sx),
			mix(textureLod(kabartma, k.yz, 0.0).r, textureLod(kabartma, k.xz, 0.0).r, sx), sy);
}

void fragment() {
	vec3 renk = bolge_rengi;
	if (ayrinti > 0.5) {
		vec2 uv = dunya / harita_boyutu;
		float r = (yakinlik > 1.4 ? kabartma_oku(uv) : texture(kabartma, uv).r) / duz_deger;
		float egim = r - 1.0;
		float yakin = smoothstep(2.0, 6.0, yakinlik);
		// Dağlık yerde (kabartma düzden uzaklaştıkça) ince pürüz; düzlükte yoktur.
		float puruz = (gurultu(dunya * 1.7) - 0.5) + 0.5 * (gurultu(dunya * 4.3) - 0.5);
		// Doku çok yakından büyütülünce lekeye döner: yakınlaştıkça kabartma yumuşar, pürüz öne çıkar.
		float guc = kabartma_gucu * mix(1.0, 0.5, smoothstep(2.5, 10.0, yakinlik));
		float carpan = 1.0 + egim * guc + puruz * min(abs(egim) * 1.3, 0.16) * yakin;
		carpan = clamp(carpan, 0.45, 1.3);
		float ince = (gurultu(dunya * 0.4) - 0.5) * smoothstep(2.0, 6.0, 2.5 * yakinlik);
		float kaba = gurultu(dunya * 0.05) - 0.5;
		renk *= carpan * (1.0 + (ince * 0.6 + kaba) * kagit_gucu);
		// Gölge soğuk, ışık sıcak: kabartma düz karartma gibi durmaz.
		float golge = clamp(1.0 - carpan, 0.0, 0.6);
		renk *= mix(vec3(1.0), vec3(0.82, 0.93, 1.14), golge);
		renk += vec3(0.05, 0.035, 0.0) * clamp(carpan - 1.0, 0.0, 0.35);
	}
	// Savaş sisi: renk hem koyulaşır hem griye çekilir; sahibi yine anlaşılır.
	if (sis > 0.5) {
		float parlaklik = dot(renk, vec3(0.299, 0.587, 0.114));
		renk = mix(renk, parlaklik * vec3(0.80, 0.90, 1.08), sis_griligi) * sis_isigi;
	}
	if (vurgu > 0.5) {
		vec4 v = vurgu < 1.5 ? kara_vurgusu : (vurgu < 2.5 ? deniz_vurgusu : secim_vurgusu);
		renk = mix(renk, v.rgb, v.a);
	}
	COLOR = vec4(renk, 1.0);
}
