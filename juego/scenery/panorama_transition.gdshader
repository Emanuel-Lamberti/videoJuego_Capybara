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

const float GROUND_UV = 765.0 / 864.0;
const float BLUR_HEIGHT_UV = 352.0 / 864.0;
const vec3 ATMOSPHERE_TINT = vec3(0.60, 0.76, 0.89);

vec4 panorama_sample(sampler2D art, vec2 uv) {
	if (sharpen_landscape && uv.y > GROUND_UV) {
		return vec4(0.0);
	}
	vec4 base = texture(art, uv);
	if (!sharpen_landscape || base.a <= 0.0) {
		return base;
	}

	vec2 pixel = 1.0 / vec2(textureSize(art, 0));
	float height_mix = clamp(1.0 - (GROUND_UV - uv.y) / BLUR_HEIGHT_UV, 0.0, 1.0);
	// Feather both ends of the gradient and taper the effect at translucent edges.
	float coverage = smoothstep(0.05, 0.8, base.a);
	float lane = height_mix * height_mix * height_mix
		* (height_mix * (height_mix * 6.0 - 15.0) + 10.0) * coverage;
	vec2 radius = pixel * mix(3.8, 9.0, lane);
	// Turn the horizontal samples inward vertically at tile cuts.
	float side = smoothstep(0.0, radius.x, min(uv.x, 1.0 - uv.x));
	vec2 across = vec2(radius.x * side, radius.y * 0.5 * (1.0 - side));
	vec4 left = texture(art, uv - across);
	vec4 right = texture(art, vec2(uv.x + across.x, min(uv.y + across.y, GROUND_UV)));
	vec4 above = texture(art, uv - vec2(0.0, radius.y));
	vec4 below = texture(art, vec2(uv.x, min(uv.y + radius.y, GROUND_UV)));
	vec3 blur = (mix(base.rgb, left.rgb, left.a) + mix(base.rgb, right.rgb, right.a)
		+ mix(base.rgb, above.rgb, above.a) + mix(base.rgb, below.rgb, below.a)) * 0.25;
	if (lane > 0.0) {
		vec2 inner = radius * 0.45;
		inner.x *= side;
		vec4 near_left = texture(art, vec2(uv.x - inner.x, min(uv.y + inner.y, GROUND_UV)));
		vec4 near_right = texture(art, uv + vec2(inner.x, -inner.y));
		blur = mix(blur, (mix(base.rgb, near_left.rgb, near_left.a)
			+ mix(base.rgb, near_right.rgb, near_right.a)) * 0.5, 0.45 * lane);
	}
	float edge = dot(base.rgb - blur, vec3(0.2126, 0.7152, 0.0722));
	// Strengthen soft contours throughout the panorama with less gain on crisp edges.
	float magnitude = max(0.0, abs(edge) - 0.002);
	float detail = 3.4 * magnitude / (1.0 + magnitude * 14.0);
	base.rgb = clamp(base.rgb + vec3(sign(edge) * min(detail, 0.14) * (1.0 - lane) * coverage), 0.0, 1.0);
	base.rgb = mix(base.rgb, blur, lane * 0.72);
	base.rgb = mix(base.rgb, ATMOSPHERE_TINT, lane * 0.24);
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
