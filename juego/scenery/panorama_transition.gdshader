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

void fragment() {
	vec4 from = texture(outgoing, vec2(outgoing_x + UV.x * span, UV.y)) * outgoing_tint;
	vec4 to = texture(incoming, vec2(incoming_x + UV.x * span, UV.y)) * incoming_tint;
	float edge = mix(1.14, -0.14, progress);
	float reveal = smoothstep(edge - 0.14, edge + 0.14, screen_x + UV.x * screen_span);
	COLOR = mix(vec4(from.rgb * from.a, from.a), vec4(to.rgb * to.a, to.a), reveal);
}
