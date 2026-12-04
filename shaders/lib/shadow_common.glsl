// Shadow map distortion, shared by shadow.vsh and the terrain vertex shader.
// Gives more resolution near the camera, so 1024 is enough.
vec3 distortShadow(vec3 p) {
    float d = length(p.xy) + 0.1;
    p.xy = p.xy * (1.1 / d);
    p.z *= 0.5;
    return p;
}
