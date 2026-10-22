shader_type canvas_item;
render_mode unshaded;

uniform sampler2D line_tex : source_color, filter_linear, repeat_disable;
uniform sampler2D fill_tex : source_color, filter_linear, repeat_disable;
// 两图共同取景，去掉的是显示留白，原始PNG不裁剪或覆盖。
uniform vec4 source_rect = vec4(268.0, 274.0, 280.0, 274.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 origin = vec2(0.5);
uniform vec2 world_cell = vec2(0.0);
uniform vec4 paper : source_color = vec4(0.8667, 0.8392, 0.7882, 1.0);
uniform vec4 soil : source_color = vec4(0.6549, 0.4824, 0.3451, 1.0);

float random_value(vec2 p) {
	return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453);
}
float noise_value(vec2 p) {
	vec2 i=floor(p), f=fract(p), u=f*f*(3.0-2.0*f);
	return mix(mix(random_value(i),random_value(i+vec2(1.0,0.0)),u.x),
		mix(random_value(i+vec2(0.0,1.0)),random_value(i+vec2(1.0)),u.x),u.y);
}
void fragment() {
	vec2 uv=(source_rect.xy+UV*source_rect.zw)/vec2(1024.0);
	vec4 fill=texture(fill_tex,uv);
	vec4 ink=texture(line_tex,uv);
	vec2 farthest=max(origin,vec2(1.0)-origin);
	float radius=progress*(length(farthest)+0.08);
	float irregular=(noise_value(UV*9.0+world_cell*13.0)-0.5)*0.065;
	float distance_to_origin=length(UV-origin)+irregular;
	float reveal=1.0-smoothstep(radius-0.022,radius+0.022,distance_to_origin);
	float rim=max(0.0,1.0-abs(distance_to_origin-(radius-0.018))/0.035)*reveal;
	if (progress<=0.0) { reveal=0.0; rim=0.0; }
	if (progress>=1.0) { reveal=1.0; rim=0.0; }
	// 连续田地底面承接圆角/透明留白；只在本格授权范围内显露，不向邻格记色。
	vec3 original=mix(soil.rgb,fill.rgb,fill.a);
	vec3 color=mix(paper.rgb,original*(1.0-rim*0.10),reveal);
	COLOR=vec4(mix(color,ink.rgb,ink.a),1.0);
}
