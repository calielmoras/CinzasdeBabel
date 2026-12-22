// Amplia o mundo 320x184 com pixels nítidos em qualquer tamanho de janela + vinheta suave.
shader_type canvas_item;
uniform sampler2D world : filter_linear, repeat_disable;
uniform float vig = 0.34;
void fragment() {
	vec2 sz = vec2(320.0, 184.0);
	vec2 px = UV * sz;
	vec2 fw = max(fwidth(px), vec2(1e-4));
	vec2 f = fract(px) - 0.5;
	vec2 s = clamp(f / min(fw, vec2(1.0)) + sign(f) * -0.5 / min(fw, vec2(1.0)) + sign(f) * 0.5, -0.5, 0.5);
	vec2 uv = (floor(px) + 0.5 + clamp((f - sign(f) * (0.5 - 0.5 * fw)) / fw, -0.5, 0.5) * step(0.5 - 0.5 * fw, abs(f))) / sz;
	vec3 c = texture(world, uv).rgb;
	vec2 q = UV - 0.5;
	c *= 1.0 - vig * smoothstep(0.25, 0.75, length(q * vec2(1.05, 0.95)));
	COLOR = vec4(c, 1.0);
}
