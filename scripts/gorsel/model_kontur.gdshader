shader_type spatial;
render_mode unshaded, cull_front;
// Modeli zeminden ayıran koyu kontur: yüzey yumuşak normal (CUSTOM1) boyunca şişirilir.

uniform vec3 renk: source_color;
uniform float kalinlik;

void vertex() {
	VERTEX += CUSTOM1.xyz * kalinlik;
}

void fragment() {
	ALBEDO = renk;
}
