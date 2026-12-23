shader_type canvas_item;
uniform sampler2D night : source_color, filter_linear_mipmap;
uniform vec2 origin = vec2(640.0, 375.0);
uniform float radius = 1600.0;
uniform bool dusk = false;
uniform int district;
uniform float seconds;
uniform float pan = 0.0;
uniform float night_hue : hint_range(-3.14,3.14) = 0.0;

void fragment() {
    vec2 uv = (UV * vec2(1280.,720.) + vec2(50. + pan,42.)) / vec2(1380.,780.);
    // Reframe the harbor for each crossing.
    if (district == 1) uv = uv * .76 + vec2(.16, .014);
    if (district == 3) uv = uv * .56 + vec2(.022, .36);
    if (district == 4) {
        float water = smoothstep(.59,.76,uv.y) * (1.-smoothstep(.19,.43,abs(uv.x-.5)));
        uv.x += water * (.004*sin(uv.y*170.+seconds*1.4)+.002*sin(uv.y*83.-seconds*2.));
    }
    // Fixed mip levels keep the apparent depth stable as the camera pans.
    float lod = (district == 2 || district == 4) ? 1.05 : (district == 3 ? 1.7 : 2.15);
    vec3 sun = textureLod(TEXTURE, uv, lod).rgb;
    vec3 moon = textureLod(night, uv, lod).rgb;
    // Rotate Dusk colors around the gray axis for the city rooftops.
    vec3 axis = vec3(0.57735027);
    moon = moon*cos(night_hue) + cross(axis, moon)*sin(night_hue)
        + axis*dot(axis,moon)*(1.0-cos(night_hue));
    float dist = distance(UV * vec2(1280.,720.), origin) - radius;
    float f = smoothstep(-17.,17.,dist);
    vec3 sky = mix(sun,moon,dusk ? 1.-f : f);
    // Give the background a narrower range than the actors and the gold and violet ledges.
    float luma = dot(sky, vec3(.2126,.7152,.0722));
    float chroma = district == 2 ? .92 : .70;
    sky = mix(vec3(luma), sky, chroma);
    vec3 shade = vec3(.031,.069,.118);
    float depth = smoothstep(.19,.77,UV.y);
    float exposure = district == 2 ? .86 : mix(.70,.50,depth);
    sky = mix(shade, sky, exposure);
    if (district == 3) {
        float mist = .5+.25*sin(uv.x*17.+seconds*.17)+.18*sin(uv.x*33.+uv.y*19.-seconds*.23);
        sky = mix(sky,vec3(.16,.24,.32),mist * (.45-.3*UV.y));
    }
    sky += (1.-smoothstep(0.,3.,abs(dist))) * (dusk ? vec3(.51,.52,.98) : vec3(.95,.7,.32));
    float vignette = .92 * (1.-smoothstep(0.,.29,UV.y)) + .92 * smoothstep(.62,1.,UV.y);
    COLOR = vec4(mix(sky, vec3(.009,.032,.067),vignette),1.);
}
