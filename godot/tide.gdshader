shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform float seconds;
uniform float night;

varying float shore;
void vertex() {
    shore = (CANVAS_MATRIX * MODEL_MATRIX * vec4(0.,0.,0.,1.)).y;
}
void fragment() {
	// Mirror the actual scene above this surface, including the hull and lights.
	vec2 p = SCREEN_UV;
	float y = UV.y;
	float t = seconds;

	float ripple = sin(y*92. + t*2.1 + 2.*sin(17.*p.x + y*11.))
		+ .5*sin(y*247. - t*3.2 + 5.*sin(32.*p.x + t));
	vec2 look = vec2(p.x + (.002+.008*y)*ripple, 2.*shore * SCREEN_PIXEL_SIZE.y - p.y + ripple*(.001+.012*y));
	vec3 reflection = texture(scene,look).rgb;
	vec3 deep = mix(vec3(.055,.21,.255), vec3(.02,.073,.152), night);
	vec3 water = mix(reflection * vec3(.84,.97,1.),deep,.32+.57*y);
	water += vec3(.55,.83,.87)*smoothstep(1.26,1.5,ripple)*.32;
	COLOR = vec4(water,1.);
}
