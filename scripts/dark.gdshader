// Escuridão do andar Arfaxade: tudo escuro, exceto em volta das fontes de luz.
shader_type canvas_item;
uniform vec4 lights[32];
uniform float amount = 0.93;
void fragment() {
	vec2 pos = UV * vec2(320.0, 184.0);
	float a = amount;
	for (int i = 0; i < 32; i++) {
		vec4 l = lights[i];
		a *= floor(smoothstep(l.z * 0.3, l.z, distance(floor(pos), l.xy)) * 6.0 + 0.5) / 6.0;
	}
	COLOR = vec4(0.008, 0.008, 0.03, a);
}
