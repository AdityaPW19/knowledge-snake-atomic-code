shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;
uniform float radius = 6; // tweak: 0.5 to 3.0

void fragment() {
    vec2 px = SCREEN_PIXEL_SIZE * radius;

    vec4 sum = vec4(0.0);
    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(-px.x, -px.y));
    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2( 0.0, -px.y));
    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2( px.x, -px.y));

    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(-px.x,  0.0));
    sum += texture(SCREEN_TEXTURE, SCREEN_UV);
    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2( px.x,  0.0));

    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(-px.x,  px.y));
    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2( 0.0,  px.y));
    sum += texture(SCREEN_TEXTURE, SCREEN_UV + vec2( px.x,  px.y));

    COLOR = sum / 9.0;
}
