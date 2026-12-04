#version 120
// Selection outlines, leads, debug lines: flat colour
varying vec4 glcolor;

void main() {
    glcolor = gl_Color;
    gl_Position = ftransform();
}
