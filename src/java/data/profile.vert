#version 150

uniform mat4 projectionMatrix;
uniform mat4 modelviewMatrix;
uniform vec4 viewport;
uniform int perspective;
uniform float uResolution;
uniform int uIs3D;

uniform float uTime;
uniform float uFrequency;
uniform float uAmplitude;
uniform vec3 uWavePos;
uniform vec3 uWaveNumber;
uniform vec3 uSigma;
uniform int uUseSimulationData;
uniform sampler2D uPlaybackAmplitude;
uniform sampler2D uPlaybackPhase;
uniform float uPlaybackAmplitudeScale;
uniform float uMeshScale;
uniform float uPointScale;
uniform float uMaxMeshResolution;
uniform float uColorThreshold;

in vec4 position;
in vec2 offset;
out vec4 profileColor;

float decodeTextureValue(vec3 encodedValue) {
  return dot(encodedValue * 255.0, vec3(65536.0, 256.0, 1.0)) / 16777215.0;
}

vec3 hsvToRgb(float hue) {
  vec3 p = abs(fract(hue + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
  return clamp(p - 1.0, 0.0, 1.0);
}

void main() {
  vec3  grid = position.xyz;
  float center = floor(uResolution * 0.5);
  vec3  gridOffset = grid - vec3(center) - uWavePos;
  float sig_x = max(uSigma.x * uResolution, 0.5);
  float sig_y = max(uSigma.y * uResolution, 0.5);

  float distanceSquared = dot(gridOffset.xy, gridOffset.xy);
  if (uIs3D != 0) {
    distanceSquared += gridOffset.z * gridOffset.z;
    float sig_z = max(uSigma.z * uResolution, 0.5);
  }

  /////////////////////////////////////////////////////////////////////////////
  float phase;
  float amplt;
  float referenceAmplitude;
  if (uUseSimulationData != 0) {
    ivec2 textureCoordinate = ivec2(
      int(grid.x),
      int(grid.y + grid.z * uResolution)
    );
    vec3 encodedAmplitude = texelFetch(uPlaybackAmplitude, textureCoordinate, 0).rgb;
    vec3 encodedPhase = texelFetch(uPlaybackPhase, textureCoordinate, 0).rgb;
    phase = decodeTextureValue(encodedPhase) * (2.0 * 3.141592653589793) -
            3.141592653589793;
    amplt = decodeTextureValue(encodedAmplitude) * uPlaybackAmplitudeScale;
    referenceAmplitude = uPlaybackAmplitudeScale;
  } else {
    phase = dot(uWaveNumber, gridOffset) - uFrequency * uTime;
    amplt = uAmplitude * exp(-(gridOffset.x * gridOffset.x) / (4.0 * sig_x * sig_x))
                       * exp(-(gridOffset.y * gridOffset.y) / (4.0 * sig_y * sig_y));
    if (uIs3D != 0) {
      amplt *= exp(-(gridOffset.z * gridOffset.z) / (4.0 * uSigma.z * uSigma.z));
    }
    referenceAmplitude = uAmplitude;
  }
  /////////////////////////////////////////////////////////////////////////////

  float wave = cos(phase) * amplt;

  float normalized = clamp(
    abs(wave) / max(abs(referenceAmplitude), 0.000001),
    0.0,
    1.0
  );
  bool edgeX = grid.x == 0.0 || grid.x == uResolution - 1.0;
  bool edgeY = grid.y == 0.0 || grid.y == uResolution - 1.0;
  bool edgeZ = grid.z == 0.0 || grid.z == uResolution - 1.0;
  bool border = uIs3D == 0 ? (edgeX || edgeY)
                           : ((edgeX && edgeY) || (edgeX && edgeZ) || (edgeY && edgeZ));

  vec3 pointColor = vec3(1.0);
  float alpha = 1.0;
  float pointScale = 1.0;

  if (!border) {
    float hue = fract(phase / (2.0 * 3.141592653589793));
    pointColor = hsvToRgb(hue);

    float sigmoid_factor = 1.0 / (1.0 + exp(-10.0 * (normalized - uColorThreshold)));
    pointColor = mix(pointColor, vec3(1.0), sigmoid_factor);
    alpha = normalized;
    pointScale = min(
      normalized * uPointScale * uMaxMeshResolution / uResolution,
      6.0
    );

    if (uUseSimulationData == 1) {
      pointScale += 3;
      alpha += 0.1;
    }
  }

  vec3 localPosition = grid * uMeshScale;
  if (uIs3D == 0) {
    localPosition.z = wave;
  } else {
    float signedWave = wave / max(abs(referenceAmplitude), 0.000001);
    vec3 waveDirection = length(uWaveNumber) > 0.000001
      ? normalize(uWaveNumber)
      : vec3(0.0, 0.0, 1.0);
    localPosition += waveDirection * signedWave * (uMeshScale * 0.5);
  }

  vec4 viewPosition = modelviewMatrix * vec4(localPosition, 1.0);
  vec4 clipPosition = projectionMatrix * viewPosition;
  vec2 perspectiveScale = (projectionMatrix * vec4(1.0, -1.0, 0.0, 0.0)).xy;
  vec2 orthographicScale = clipPosition.w / (0.5 * viewport.zw);
  vec2 projectionScale = mix(orthographicScale, perspectiveScale, float(perspective > 0));

  gl_Position.xy = clipPosition.xy + offset * pointScale * projectionScale;
  gl_Position.zw = clipPosition.zw;
  profileColor = vec4(pointColor, alpha);
}