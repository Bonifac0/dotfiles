#version 300 es
// Night light: a warm tint over the whole screen, switched by the Night light tile in the
// Quickshell bar's control centre through modules/nightlight.lua. Written by
// services/NightLight.qml from the warmth and strength in Sleepysettings, Display:
// one multiplier for red, green and blue below. Edits here are overwritten.
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const vec3 tint = vec3(1.000, 0.856, 0.750);

void main() {
    vec4 c = texture(tex, v_texcoord);
    fragColor = vec4(c.rgb * tint, c.a);
}
