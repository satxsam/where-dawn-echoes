shader_type canvas_item;
uniform sampler2D night : source_color, filter_linear;
uniform vec2 origin = vec2(640.0, 375.0);
uniform float radius = 1600.0;
uniform bool dusk = false;
uniform int district;
uniform float seconds;
uniform float pan = 0.0;
uniform float night_hue : hint_range(-3.14,3.14) = 0.0;

void fragment() {
    vec2 uv = (UV * vec2(1280.,720.) + vec2(50. + pan,42.)) / vec2(1380.,780.);
    // Change the skyline framing and animate the painted bells from their yokes.
    if (district == 1) uv = uv * .76 + vec2(.16, .014);
    if (district == 3) uv = uv * .56 + vec2(.022, .36);
    if (district == 4 && uv.y < .44) {
        float center = uv.x < .38 ? .26 : (uv.x > .68 ? .77 : .53);
        float dx = (uv.x - center)*1.77;
        float height = max(0.,uv.y-.04);
        float weight = 1.-smoothstep(.14,.228,abs(dx));
        weight *= 1.-smoothstep(.35,.44,uv.y);
        float angle = sin(seconds*1.54 + center*15.)*.10*weight;
        uv += vec2(height*angle/1.77,-dx*angle);
    }
    vec3 sun = texture(TEXTURE, uv).rgb * vec3(.92,.84,.78);
    vec3 moon = texture(night, uv).rgb * vec3(.7,.76,.91);
    // Rotate Dusk colors around the gray axis for the city rooftops.
    vec3 axis = vec3(0.57735027);
    moon = moon*cos(night_hue) + cross(axis, moon)*sin(night_hue)
        + axis*dot(axis,moon)*(1.0-cos(night_hue));
    float dist = distance(UV * vec2(1280.,720.), origin) - radius;
    float f = smoothstep(-17.,17.,dist);
    vec3 sky = mix(sun,moon,dusk ? 1.-f : f);
    if (district == 3) sky *= vec3(.68,.8,.9);
    if (district == 3 || district == 4) {
        float mist = .5+.25*sin(uv.x*17.+seconds*.17)+.18*sin(uv.x*33.+uv.y*19.-seconds*.23);
        sky = mix(sky,vec3(.16,.24,.32),mist * (.45-.3*UV.y));
    }
    sky += (1.-smoothstep(0.,3.,abs(dist))) * (dusk ? vec3(.51,.52,.98) : vec3(.95,.7,.32));
    float vignette = .92 * (1.-smoothstep(0.,.29,UV.y)) + .92 * smoothstep(.62,1.,UV.y);
    COLOR = vec4(mix(sky, vec3(.009,.032,.067),vignette),1.);
}
