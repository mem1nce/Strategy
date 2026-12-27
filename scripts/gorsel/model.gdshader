shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// Haritadaki 3B modeller (TASARIM.md 10d-1). CUSTOM0: köşe rengi (sRGB, ortam gölgesi içinde) ve ülke rengi
// payı; COLOR: MultiMesh örneğinin rengi (ülke rengi). COLOR.a = 0 oyuncunun örneğidir: ülke renginde boyanan
// yerleri seçili ordu görünümüyle boyanır (10e-4).

// 0: ülke rengi, 1: kamuflaj, 2: köşeli kamuflaj, 3: metal
uniform int desen = 0;
uniform float olcek = 1.0;
uniform vec4 renk_1 : source_color = vec4(1.0);
uniform vec4 renk_2 : source_color = vec4(1.0);
uniform vec4 renk_3 : source_color = vec4(1.0);

varying vec4 taban;
varying vec3 yer;
varying vec3 yon;

void vertex() {
	taban = CUSTOM0;
	yer = VERTEX;
	yon = NORMAL;
}

float kare_degeri(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float leke(vec3 p) {
	vec3 k = floor(p);
	vec3 a = fract(p);
	a = a * a * (3.0 - 2.0 * a);
	return mix(
		mix(mix(kare_degeri(k), kare_degeri(k + vec3(1.0, 0.0, 0.0)), a.x),
			mix(kare_degeri(k + vec3(0.0, 1.0, 0.0)), kare_degeri(k + vec3(1.0, 1.0, 0.0)), a.x), a.y),
		mix(mix(kare_degeri(k + vec3(0.0, 0.0, 1.0)), kare_degeri(k + vec3(1.0, 0.0, 1.0)), a.x),
			mix(kare_degeri(k + vec3(0.0, 1.0, 1.0)), kare_degeri(k + vec3(1.0, 1.0, 1.0)), a.x), a.y), a.z);
}

void fragment() {
	ROUGHNESS = 0.62;
	SPECULAR = 0.35;
	vec3 boya = pow(COLOR.rgb, vec3(2.2));
	if (desen > 0 && COLOR.a < 0.5) {
		if (desen == 3) {
			// Yansıtacak çevre yok: parlaklık yüzeyin yönünden gelir.
			float isik = clamp(yon.y * 0.5 + 0.5, 0.0, 1.0);
			boya = mix(renk_2.rgb, renk_1.rgb, smoothstep(0.2, 0.75, isik));
			boya = mix(boya, renk_3.rgb, smoothstep(0.86, 1.0, isik) * 0.55);
			ROUGHNESS = 0.28;
			SPECULAR = 0.9;
		} else {
			vec3 p = yer * olcek + 7.3;
			float a = desen == 1 ? leke(p) : kare_degeri(floor(p));
			float b = desen == 1 ? leke(p * 1.35 + 19.7) : kare_degeri(floor(p * 0.5) + 19.0);
			boya = a > 0.56 ? renk_2.rgb : renk_1.rgb;
			boya = b > 0.66 ? renk_3.rgb : boya;
		}
	}
	ALBEDO = pow(taban.rgb, vec3(2.2)) * mix(vec3(1.0), boya, taban.a) * 1.08;
}
