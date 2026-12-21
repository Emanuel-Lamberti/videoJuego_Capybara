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
uniform bool sharpen_landscape = false;

vec4 panorama_sample(sampler2D art, vec2 uv) {
	if (sharpen_landscape && uv.y > 765.0 / 864.0) {
		return vec4(0.0);
	}
	vec4 base = texture(art, uv);
	if (!sharpen_landscape || base.a < 0.7) {
		return base;
	}

	// Preserve transparent silhouettes and avoid sampling past tile boundaries.
	vec2 pixel = 1.0 / vec2(textureSize(art, 0));
	vec2 radius = pixel * 3.8;
	vec4 left = texture(art, uv - vec2(radius.x, 0.0));
	vec4 right = texture(art, uv + vec2(radius.x, 0.0));
	vec4 above = texture(art, uv - vec2(0.0, radius.y));
	vec4 below = texture(art, uv + vec2(0.0, radius.y));
	vec3 blur = (mix(base.rgb, left.rgb, left.a) + mix(base.rgb, right.rgb, right.a)
		+ mix(base.rgb, above.rgb, above.a) + mix(base.rgb, below.rgb, below.a)) * 0.25;
	float edge = dot(base.rgb - blur, vec3(0.2126, 0.7152, 0.0722));
	// Strengthen soft contours throughout the panorama with less gain on crisp edges.
	float magnitude = max(0.0, abs(edge) - 0.002);
	float detail = 3.4 * magnitude / (1.0 + magnitude * 14.0);
	base.rgb = clamp(base.rgb + vec3(sign(edge) * min(detail, 0.14)), 0.0, 1.0);
	return base;
}

void fragment() {
	float edge = mix(1.14, -0.14, progress);
	float reveal = smoothstep(edge - 0.14, edge + 0.14, screen_x + UV.x * screen_span);
	vec4 from = vec4(0.0);
	vec4 to = vec4(0.0);
	if (reveal < 1.0) {
		from = panorama_sample(outgoing, vec2(outgoing_x + UV.x * span, UV.y)) * outgoing_tint;
	}
	if (reveal > 0.0) {
		to = panorama_sample(incoming, vec2(incoming_x + UV.x * span, UV.y)) * incoming_tint;
	}
	COLOR = mix(vec4(from.rgb * from.a, from.a), vec4(to.rgb * to.a, to.a), reveal);
}
