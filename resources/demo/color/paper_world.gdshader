shader_type canvas_item;
render_mode unshaded;

void fragment() {
	float shade=dot(COLOR.rgb,vec3(0.299,0.587,0.114));
	// 院落继续沿用原几何占位，只将绘制映射为纸灰；HUD不使用本材质。
	COLOR.rgb=mix(vec3(0.19,0.17,0.15),vec3(0.97,0.95,0.89),shade);
}
