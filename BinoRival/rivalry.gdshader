shader_type spatial;

uniform vec4 left_color : source_color;
uniform vec4 right_color : source_color;

void vertex() {

}


void fragment() {
    if (VIEW_INDEX == VIEW_MONO_LEFT) {
        ALBEDO = left_color.rgb;
    } else {
        ALBEDO = right_color.rgb;
    }
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
