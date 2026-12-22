shader_type canvas_item;
render_mode unshaded;

// Çerçeveler (seçili bölge, oyuncunun ülkesi, savaştığı ülkeler...): sınır ağının bir parçasını ekranda
// sabit kalınlıkta renkli çizgi olarak çizer; altında onu haritadan ayıran koyu bir pay vardır.

uniform vec4 renk : source_color = vec4(1.0);
uniform float kalinlik = 2.5;
uniform vec4 alt_renk : source_color = vec4(0.0, 0.0, 0.0, 0.6);
uniform float alt_pay = 2.0;
uniform float yakinlik = 1.0;

varying float uzaklik;

void vertex() {
	bool a_yani = (int(CUSTOM0.g * 255.0 + 0.5) & 128) != 0;
	float yari = kalinlik * 0.5 + alt_pay + 1.0;
	uzaklik = a_yani ? yari : -yari;
	VERTEX += UV * yari / yakinlik;
}

void fragment() {
	float d = abs(uzaklik);
	float ust = renk.a * clamp(kalinlik * 0.5 + 0.5 - d, 0.0, 1.0);
	float alt = alt_renk.a * clamp(kalinlik * 0.5 + alt_pay + 0.5 - d, 0.0, 1.0) * (1.0 - ust);
	float opaklik = ust + alt;
	COLOR = vec4((renk.rgb * ust + alt_renk.rgb * alt) / max(opaklik, 0.0001), opaklik);
}
