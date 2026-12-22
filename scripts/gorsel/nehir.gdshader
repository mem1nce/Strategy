shader_type canvas_item;
render_mode unshaded;

// Nehirler: CUSTOM0'ın ilk baytı nehrin sırasıdır (1 en büyük, 6 en küçük). Büyük nehir uzaktan da
// görünür ve kalındır; küçükler yakınlaştıkça belirir. Kalınlık ekran pikselidir.

uniform vec4 renk : source_color = vec4(0.33, 0.55, 0.72, 0.9);
uniform float yakinlik = 1.0;

varying float uzaklik;
varying flat float yari;
varying flat float gorunurluk;

void vertex() {
	float sira = floor(CUSTOM0.r * 255.0 + 0.5);
	float yan = CUSTOM0.g > 0.45 ? 1.0 : -1.0;
	float esik = mix(1.1, 3.2, clamp((sira - 1.0) / 5.0, 0.0, 1.0));
	gorunurluk = smoothstep(esik, esik * 1.6, yakinlik);
	yari = mix(1.5, 0.6, clamp((sira - 1.0) / 5.0, 0.0, 1.0)) * mix(0.8, 1.5, smoothstep(2.0, 9.0, yakinlik));
	float acik = gorunurluk > 0.0 ? yari + 1.0 : 0.0;
	VERTEX += UV * acik / yakinlik;
	uzaklik = yan * acik;
}

void fragment() {
	COLOR = vec4(renk.rgb, renk.a * gorunurluk * clamp(yari + 0.5 - abs(uzaklik), 0.0, 1.0));
}
