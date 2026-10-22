shader_type canvas_item;
render_mode unshaded;

uniform sampler2D line_tex : source_color, filter_linear, repeat_disable;
uniform sampler2D fill_tex : source_color, filter_linear, repeat_disable;
uniform sampler2D wet_fill_tex : source_color, filter_linear, repeat_disable;
uniform sampler2D dry_seed_tex : source_color, filter_linear, repeat_disable;
uniform bool water_only = false;
uniform bool show_water = false;
uniform float water_progress : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D boundary_mask : filter_linear, repeat_disable;
// 两图共同取景，去掉的是显示留白，原始PNG不裁剪或覆盖。
uniform vec4 source_rect = vec4(130.0, 164.0, 182.0, 182.0);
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
	vec2 source_pixel=source_rect.xy+UV*source_rect.zw;
	vec4 fill=texture(fill_tex,source_pixel/vec2(textureSize(fill_tex,0)));
	vec4 ink=texture(line_tex,source_pixel/vec2(textureSize(line_tex,0)));
	if (water_only) {
		// 空田先浇水/湿田收获后，只借用用户画的水痕，不显示不存在的种子。
		vec4 wet=texture(wet_fill_tex,source_pixel/vec2(textureSize(wet_fill_tex,0)));
		vec4 dry=texture(dry_seed_tex,source_pixel/vec2(textureSize(dry_seed_tex,0)));
		float water=smoothstep(0.015,0.06,length(wet.rgb-dry.rgb))*wet.a;
		fill=mix(fill,wet,water*water_progress);
	} else if (show_water) {
		// 用户干/湿色块只有水痕不同，土壤、种子和线稿保持稳定。
		vec4 dry=texture(dry_seed_tex,source_pixel/vec2(textureSize(dry_seed_tex,0)));
		fill=mix(dry,fill,water_progress);
	}
	vec2 farthest=max(origin,vec2(1.0)-origin);
	float radius=progress*(length(farthest)+0.08);
	float irregular=(noise_value(UV*9.0+world_cell*13.0)-0.5)*0.065;
	float distance_to_origin=length(UV-origin)+irregular;
	float reveal=1.0-smoothstep(radius-0.022,radius+0.022,distance_to_origin);
	float rim=max(0.0,1.0-abs(distance_to_origin-(radius-0.018))/0.035)*reveal;
	if (progress<=0.0) { reveal=0.0; rim=0.0; }
	if (progress>=1.0) { reveal=1.0; rim=0.0; }
	// 只有线稿封闭的内部参与墨洇，矩形四角/轮廓外保持原底色。
	// 色块即使超出线稿也会被裁住；内侧透明留白仍用原土色承接。
	float coverage=texture(boundary_mask,UV).r;
	vec3 original=mix(soil.rgb,fill.rgb,fill.a);
	vec3 color=mix(paper.rgb,original*(1.0-rim*0.10),reveal*coverage);
	COLOR=vec4(mix(color,ink.rgb,ink.a),1.0);
}
