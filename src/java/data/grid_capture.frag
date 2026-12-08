#version 150

uniform float uResolution;
uniform int uIs3D;
uniform float uTime;
uniform float uFrequency;
uniform vec3 uSigma;
uniform float uAmplitude;
uniform vec3 uWavePos;
uniform vec3 uWaveNumber;

out vec4 captureValue;

vec3 encodeValue(float value) {
  float encoded = floor(clamp(value, 0.0, 1.0) * 16777215.0 + 0.5);
  float red = floor(encoded / 65536.0);
  float green = floor((encoded - red * 65536.0) / 256.0);
  float blue = encoded - red * 65536.0 - green * 256.0;
  return vec3(red, green, blue) / 255.0;
}

void main() {
  int column = int(gl_FragCoord.x);
  int gridX = column / 2;
  int field = column - gridX * 2;
  int gridLayer = int(gl_FragCoord.y);
  int resolution = int(uResolution);
  int gridY = gridLayer % resolution;
  int gridZ = gridLayer / resolution;

  float center = floor(uResolution * 0.5);
  vec3 gridOffset = vec3(float(gridX), float(gridY), float(gridZ))
                  - vec3(center) - uWavePos;
  float sigmaX = max(uSigma.x * uResolution, 0.5);
  float sigmaY = max(uSigma.y * uResolution, 0.5);
  float sigmaZ = max(uSigma.z * uResolution, 0.5);

  float amplitude = exp(-(gridOffset.x * gridOffset.x) / (4.0 * sigmaX * sigmaX))
                  * exp(-(gridOffset.y * gridOffset.y) / (4.0 * sigmaY * sigmaY))
                  * uAmplitude;
  if (uIs3D != 0) {
    amplitude *= exp(-(gridOffset.z * gridOffset.z) / (4.0 * sigmaZ * sigmaZ));
  }

  float phase = dot(uWaveNumber, gridOffset) - uFrequency * uTime;
  float normalizedValue = field == 0
    ? amplitude / max(abs(uAmplitude), 0.000001)
    : fract(phase / (2.0 * 3.141592653589793));

  captureValue = vec4(encodeValue(normalizedValue), 1.0);
}
