shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// Haritadaki 3B modeller (TASARIM.md 10d-1). CUSTOM0: köşe rengi (sRGB, ortam gölgesi içinde) ve ülke rengi
// payı; COLOR: MultiMesh örneğinin rengi (ülke rengi).

varying vec4 taban;

void vertex() {
	taban = CUSTOM0;
}

void fragment() {
	ALBEDO = pow(taban.rgb * mix(vec3(1.0), COLOR.rgb, taban.a), vec3(2.2)) * 1.08;
	ROUGHNESS = 0.62;
	SPECULAR = 0.35;
}
