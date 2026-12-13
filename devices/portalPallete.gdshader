shader_type canvas_item;

uniform sampler2D palette : filter_nearest;
uniform float palette_size = 4.0;   // columns (color indices)
uniform float variant_count = 7.0;  // rows (variants)
uniform float variant = 0.0;        // ← switch this to change variant

void fragment() {
    vec4 src = texture(TEXTURE, UV);
    float index = floor(src.r * 255.0 + 0.5);
    vec2 uv = vec2(
        (index + 0.5) / palette_size,
        (variant + 0.5) / variant_count
    );
    COLOR = vec4(texture(palette, uv).rgb, src.a);
}   