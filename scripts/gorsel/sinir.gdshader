shader_type canvas_item;
render_mode unshaded;

// Haritanın bütün sınır çizgilerini tek geçişte çizer: ülke sınırı (net koyu çizgi ve iki yanında o
// yandaki ülkenin renginden içe solan bant), bölge sınırı (ince, soluk) ve kıyı.
//
// Çizginin türü ağda yazmaz: köşenin CUSTOM0'ında iki yanındaki bölgelerin sıraları vardır; sahipleri
// "durum" dokusunda farklıysa ülke sınırıdır. Bir bölge el değiştirince ağ değil, yalnızca o doku
// değişir. Kalınlıklar ekran pikselidir: yakınlık değişince de ağ yeniden kurulmaz.

uniform sampler2D durum : filter_nearest, repeat_disable;
uniform float yakinlik = 1.0;
uniform bool kiyi = false;
// Savaş sisindeki bölgenin bandı da onun kadar koyulaşır (bkz. HaritaZemini.SIS_ISIGI).
uniform float sis_isigi = 0.78;

uniform vec4 ulke_cizgisi : source_color = vec4(0.03, 0.035, 0.05, 0.92);
uniform float ulke_kalinligi = 2.4;
uniform float bant_genisligi = 12.0;
uniform float bant_opakligi = 0.62;
uniform float bant_koyulugu = 0.46;
uniform float bolge_kalinligi = 1.3;
// Bölge sınırlarının görünürlüğü (uzakta 0: çizgi hiç açılmaz).
uniform float bolge_opakligi = 0.0;
uniform vec4 kiyi_cizgisi : source_color = vec4(0.03, 0.11, 0.17, 0.9);
uniform float kiyi_kalinligi = 1.4;
uniform float kiyi_banti = 7.0;

// İşaretli uzaklık (piksel): artı `a` yanı, eksi `b` yanı.
varying float uzaklik;
varying flat vec3 a_rengi;
varying flat vec3 b_rengi;
// 0 bölge sınırı, 1 ülke sınırı, 2 kıyı.
varying flat float tur;

void vertex() {
	ivec4 k = ivec4(CUSTOM0 * 255.0 + 0.5);
	int a = k.r | ((k.g & 127) << 8);
	int b = k.b | (k.a << 8);
	float yan = (k.g & 128) != 0 ? 1.0 : -1.0;
	a_rengi = texelFetch(durum, ivec2(a, 0), 0).rgb;
	float a_sisi = texelFetch(durum, ivec2(a, 1), 0).b;
	a_rengi *= mix(1.0, sis_isigi, a_sisi);
	float yari;
	if (kiyi) {
		tur = 2.0;
		b_rengi = vec3(0.0);
		// Denize yalnızca çizginin kendisi taşar; bant kara yanındadır.
		yari = yan > 0.0 ? kiyi_banti : kiyi_kalinligi * 0.5 + 1.0;
	} else {
		vec4 a_bilgi = texelFetch(durum, ivec2(a, 1), 0);
		vec4 b_bilgi = texelFetch(durum, ivec2(b, 1), 0);
		b_rengi = texelFetch(durum, ivec2(b, 0), 0).rgb * mix(1.0, sis_isigi, b_bilgi.b);
		bool ulke = distance(a_bilgi.rg, b_bilgi.rg) > 0.001;
		tur = ulke ? 1.0 : 0.0;
		yari = ulke ? bant_genisligi : (bolge_opakligi > 0.004 ? bolge_kalinligi * 0.5 + 1.0 : 0.0);
	}
	VERTEX += UV * yari / yakinlik;
	uzaklik = yan * yari;
}

float cizgi_ortusu(float d, float kalinlik) {
	return clamp(kalinlik * 0.5 + 0.5 - d, 0.0, 1.0);
}

void fragment() {
	float d = abs(uzaklik);
	vec3 taban = uzaklik >= 0.0 ? a_rengi : b_rengi;
	if (tur < 0.5) {
		COLOR = vec4(taban * 0.30, bolge_opakligi * cizgi_ortusu(d, bolge_kalinligi));
	} else {
		bool kiyida = tur > 1.5;
		vec4 cizgi = kiyida ? kiyi_cizgisi : ulke_cizgisi;
		float cizgi_opakligi = cizgi.a * cizgi_ortusu(d, kiyida ? kiyi_kalinligi : ulke_kalinligi);
		float genislik = kiyida ? kiyi_banti : bant_genisligi;
		float t = clamp(1.0 - d / genislik, 0.0, 1.0);
		float bant = (kiyida ? (uzaklik > 0.0 ? 0.34 : 0.0) : bant_opakligi) * t * t;
		float opaklik = cizgi_opakligi + bant * (1.0 - cizgi_opakligi);
		vec3 renk = cizgi.rgb * cizgi_opakligi + taban * bant_koyulugu * bant * (1.0 - cizgi_opakligi);
		COLOR = vec4(renk / max(opaklik, 0.0001), opaklik);
	}
}
