shader_type spatial;
render_mode cull_front, unshaded, depth_draw_never;

uniform vec3 outline_color : source_color = vec3(0.0, 0.0, 0.0);
uniform float outline_thickness : hint_range(0.0, 1.0, 0.01) = 0.05;

uniform float wave_amplitude : hint_range(0.0, 1.0) = 0.05;
uniform float wave_frequency : hint_range(0.0, 20.0) = 10.0;
uniform float wave_speed : hint_range(0.0, 10.0) = 1.0;
uniform bool vertical_wobble = true;

void vertex() {
    // Extrude along normal
    vec3 extruded = VERTEX + outline_thickness * NORMAL;

    // Apply sine-based wobble to the extruded vertex
    float wave = sin((vertical_wobble ? VERTEX.x : VERTEX.y) * wave_frequency + TIME * wave_speed) * wave_amplitude;

    if (vertical_wobble) {
        extruded.y += wave;
    } else {
        extruded.x += wave;
    }

    VERTEX = extruded;
}

void fragment() {
    ALBEDO = outline_color;
}