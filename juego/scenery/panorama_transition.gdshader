shader_type canvas_item;
render_mode blend_premul_alpha;

uniform sampler2D outgoing : source_color, filter_linear, repeat_disable;
uniform sampler2D incoming : source_color, filter_linear, repeat_disable;
uniform float outgoing_x;
uniform float incoming_x;
uniform float span;
uniform float progress;
uniform float screen_x;
uniform float screen_span;
uniform vec4 outgoing_tint : source_color = vec4(1.0);
uniform vec4 incoming_tint : source_color = vec4(1.0);
// 0: camino, 1: tramo original, 2/3: extremo del tramo redibujado.
uniform int outgoing_detail = 0;
uniform int incoming_detail = 0;

vec4 panorama_sample(sampler2D art, vec2 uv, int detail) {
	if (detail != 0 && uv.y > 765.0 / 864.0) {
		return vec4(0.0);
	}
	vec4 base = texture(art, uv);
	if (detail == 0 || base.a < 0.7) {
		return base;
	}
	float strength = 1.65;
	if (detail == 2) {
		strength *= 1.0 - smoothstep(0.0, 0.16, uv.x);
	} else if (detail == 3) {
		strength *= smoothstep(0.84, 1.0, uv.x);
	}
	if (strength < 0.01) {
		return base;
	}

	// Preserve transparent silhouettes and avoid sampling past tile boundaries.
	vec2 pixel = 1.0 / vec2(textureSize(art, 0));
	vec2 radius = pixel * 3.0;
	vec4 left = texture(art, uv - vec2(radius.x, 0.0));
	vec4 right = texture(art, uv + vec2(radius.x, 0.0));
	vec4 above = texture(art, uv - vec2(0.0, radius.y));
	vec4 below = texture(art, uv + vec2(0.0, radius.y));
	vec3 blur = (mix(base.rgb, left.rgb, left.a) + mix(base.rgb, right.rgb, right.a)
		+ mix(base.rgb, above.rgb, above.a) + mix(base.rgb, below.rgb, below.a)) * 0.25;
	float edge = dot(base.rgb - blur, vec3(0.2126, 0.7152, 0.0722));
	// A bounded luminance adjustment keeps the palette and controls halos.
	base.rgb = clamp(base.rgb + vec3(clamp(edge * strength, -0.14, 0.14)), 0.0, 1.0);
	return base;
}

void fragment() {
	float edge = mix(1.14, -0.14, progress);
	float reveal = smoothstep(edge - 0.14, edge + 0.14, screen_x + UV.x * screen_span);
	vec4 from = vec4(0.0);
	vec4 to = vec4(0.0);
	if (reveal < 1.0) {
		from = panorama_sample(outgoing, vec2(outgoing_x + UV.x * span, UV.y), outgoing_detail) * outgoing_tint;
	}
	if (reveal > 0.0) {
		to = panorama_sample(incoming, vec2(incoming_x + UV.x * span, UV.y), incoming_detail) * incoming_tint;
	}
	COLOR = mix(vec4(from.rgb * from.a, from.a), vec4(to.rgb * to.a, to.a), reveal);
}
