PShader profileShader;
PShape profileMesh;
int profileMeshResolution = -1;
boolean profileMesh3D;
PGraphics gridCaptureBuffer;
PShader gridCaptureShader;
int gridCaptureWidth = -1;
int gridCaptureHeight = -1;
PImage playbackAmplitudeTexture;
PImage playbackPhaseTexture;
int playbackTextureResolution = -1;
int playbackTextureDepth = -1;
int uploadedReproductionFrame = -1;
float playbackAmplitudeScale = 1;

void initializeProfileRenderer() {
  profileShader = canvas.loadShader("profile.frag", "profile.vert");
}

int reproductionFrameCount() {
  if (Wave_Function_amplt == null ||
      Wave_Function_amplt.length == 0 ||
      Wave_Function_amplt[0].length == 0 ||
      Wave_Function_amplt[0][0].length == 0 ||
      Wave_Function_amplt[0][0][0] == null) {
    return 0;
  }
  return Wave_Function_amplt[0][0][0].length;
}

void calculatePlaybackAmplitudeScale() {
  int resolution = data.S;
  int depth = data.sim_3D ? resolution : 1;
  double maxAmplitude = 0;
  for (int z = 0; z < depth; z++) {
    for (int y = 0; y < resolution; y++) {
      for (int x = 0; x < resolution; x++) {
        maxAmplitude = Math.max(
          maxAmplitude,
          Math.abs(Wave_Function_amplt[x][y][z][0]));
      }
    }
  }
  playbackAmplitudeScale = maxAmplitude > 0 ? (float)maxAmplitude : 1;
}

void uploadReproductionFrame() {
  int resolution = data.S;
  int depth = data.sim_3D ? resolution : 1;
  int frameCount = reproductionFrameCount();
  if (frameCount == 0 || reproductionFrame < 0 || reproductionFrame >= frameCount) {
    throw new IllegalStateException("The selected simulation frame is out of range.");
  }

  if (playbackAmplitudeTexture  == null ||
      playbackTextureResolution != resolution ||
      playbackTextureDepth      != depth) {
    playbackAmplitudeTexture = createImage(resolution, resolution * depth, RGB);
    playbackPhaseTexture = createImage(resolution, resolution * depth, RGB);
    playbackTextureResolution = resolution;
    playbackTextureDepth = depth;
    uploadedReproductionFrame = -1;
  }
  if (uploadedReproductionFrame == reproductionFrame) return;

  playbackAmplitudeTexture.loadPixels();
  playbackPhaseTexture.loadPixels();
  for (int z = 0; z < depth; z++) {
    for (int y = 0; y < resolution; y++) {
      int pixelRow = z * resolution + y;
      for (int x = 0; x < resolution; x++) {
        int pixelIndex = pixelRow * resolution + x;
        double amplitude = Math.abs(Wave_Function_amplt[x][y][z][reproductionFrame]);
        double phase = Wave_Function_phase[x][y][z][reproductionFrame];
        playbackAmplitudeTexture.pixels[pixelIndex] =
          encodeTextureValue(amplitude / playbackAmplitudeScale);
        playbackPhaseTexture.pixels[pixelIndex] =
          encodeTextureValue((phase + PI) / TWO_PI);
      }
    }
  }
  playbackAmplitudeTexture.updatePixels();
  playbackPhaseTexture.updatePixels();
  uploadedReproductionFrame = reproductionFrame;
}

int encodeTextureValue(double value) {
  double normalized = Math.max(0, Math.min(1, value));
  int encoded = (int)Math.round(normalized * 16777215.0);
  return 0xff000000 |
         (((encoded >> 16) & 0xff) << 16) |
         (((encoded >> 8) & 0xff) << 8) |
         (encoded & 0xff);
}

void render_Profile_GPU() {
  profile_Mesh();
  if (isPlaying) {
    uploadReproductionFrame();
  }

  canvas.colorMode(HSB);
  canvas.strokeWeight(2);
  canvas.noFill();

  canvas.pushMatrix();
  canvas.translate(height / 2, height / 2, meshZoom);
  canvas.translate(meshPos.x, meshPos.y);
  canvas.rotateX(meshRot.x);
  canvas.rotateZ(meshRot.y);

  if (data.sim_3D) {
    canvas.translate(-height / 2, -height / 2, -height / 2);
  } else {
    canvas.translate(-height / 2, -height / 2);
  }

  float colorThreshold = mainLayout.menu.sliders.get(3).value;

  ///////////////////////////////////////////////////////
  /*
  wavePos.x = -30;
  wavePos.y = 0;
  wavePos.z = 0;
  s.x = 0.03;
  s.y = 0.03;
  s.z = 0.03;
  */
  ///////////////////////////////////////////////////////

  profileShader.set("uResolution", (float)data.S);
  profileShader.set("uIs3D", data.sim_3D ? 1 : 0);
  profileShader.set("uUseSimulationData", isPlaying ? 1 : 0);
  if (isPlaying) {
    profileShader.set("uPlaybackAmplitude", playbackAmplitudeTexture);
    profileShader.set("uPlaybackPhase", playbackPhaseTexture);
    profileShader.set("uPlaybackAmplitudeScale", playbackAmplitudeScale);
  }
  profileShader.set("uFrequency", w);
  profileShader.set("uWaveNumber", k);
  profileShader.set("uSigma", s);
  profileShader.set("uAmplitude", a);
  profileShader.set("uTime", t);
  profileShader.set("uWavePos", wavePos);
  profileShader.set("uMeshScale", meshScale);
  profileShader.set("uPointScale", pointScale);
  profileShader.set("uMaxMeshResolution", (float)maxMeshResolution);
  profileShader.set("uColorThreshold", colorThreshold);

  canvas.shader(profileShader, POINTS);
  if (data.sim_3D) {
    canvas.hint(DISABLE_DEPTH_MASK);
  }
  try {
    canvas.shape(profileMesh);
  } finally {
    canvas.resetShader();
    if (data.sim_3D) {
      canvas.hint(ENABLE_DEPTH_MASK);
    }
  }
  
  if (data.sim_3D && !isPlaying) {
    pointScale = 10;
    drawProfileMarker3D();
  } else if (!isPlaying){
    pointScale = 5;
    drawProfileMarker2D();
  }

  if (potential_image != null) {
    canvas.pushMatrix();
    canvas.translate(0, 0, 5);
    canvas.image(potential_image, 0, 0, height - meshScale, height - meshScale);
    canvas.popMatrix();
  }

  resetGraphics(canvas);
  canvas.popMatrix();
}

void captureIGridFromGPU() {
  int resolution = data.S;
  int depth = data.sim_3D ? resolution : 1;
  int captureWidth = resolution * 2;
  int captureHeight = resolution * depth;

  if (gridCaptureBuffer == null ||
      gridCaptureWidth  != captureWidth ||
      gridCaptureHeight != captureHeight) {
    gridCaptureBuffer = createGraphics(captureWidth, captureHeight, P3D);
    gridCaptureShader = gridCaptureBuffer.loadShader("grid_capture.frag", "grid_capture.vert");
    gridCaptureWidth  = captureWidth;
    gridCaptureHeight = captureHeight;
  }

  gridCaptureShader.set("uResolution", (float)resolution);
  gridCaptureShader.set("uIs3D", data.sim_3D ? 1 : 0);
  gridCaptureShader.set("uFrequency", w);
  gridCaptureShader.set("uWaveNumber", k);
  gridCaptureShader.set("uSigma", s);
  gridCaptureShader.set("uAmplitude", a);
  gridCaptureShader.set("uTime", t);
  gridCaptureShader.set("uWavePos", wavePos);

  gridCaptureBuffer.beginDraw();
  gridCaptureBuffer.background(0);
  gridCaptureBuffer.noStroke();
  gridCaptureBuffer.shader(gridCaptureShader);
  gridCaptureBuffer.rect(0, 0, captureWidth, captureHeight);
  gridCaptureBuffer.resetShader();
  gridCaptureBuffer.endDraw();
  gridCaptureBuffer.loadPixels();

  Wave_Function_0_amplt = new double[resolution][resolution][depth];
  Wave_Function_0_phase = new double[resolution][resolution][depth];
  
  for (int z = 0; z < depth; z++) {
    for (int y = 0; y < resolution; y++) {
      int pixelY = captureHeight - 1 - (z * resolution + y);
      for (int x = 0; x < resolution; x++) {
        int pixelIndex = pixelY * captureWidth + x * 2;
        double amplt = decodeGridValue(gridCaptureBuffer.pixels[pixelIndex]) * abs(a);
        double phase = decodeGridValue(gridCaptureBuffer.pixels[pixelIndex + 1]) * TWO_PI;
        if (phase > PI) phase -= TWO_PI;
        Wave_Function_0_amplt[x][y][z] = amplt;
        Wave_Function_0_phase[x][y][z] = phase;
      }
    }
  }
}

float decodeGridValue(int pixel) {
  float encoded = ((pixel >> 16) & 0xFF) * 65536.0f
                + ((pixel >> 8) & 0xFF) * 256.0f
                + (pixel & 0xFF);
  return encoded / 16777215.0f;
}

void profile_Mesh() {
  if (profileMesh != null &&
      profileMeshResolution == data.S && profileMesh3D == data.sim_3D) {
    return;
  }

  profileMesh = canvas.createShape();
  profileMesh.beginShape(POINTS);
  profileMesh.noFill();
  profileMesh.stroke(255);
  profileMesh.strokeWeight(1);

  for (int k = 0; k < (data.sim_3D ? data.S : 1); k++) {
    for (int j = 0; j < data.S; j++) {
      for (int i = 0; i < data.S; i++) {
        profileMesh.vertex(i, j, k);
      }
    }
  }

  profileMesh.endShape();
  profileMeshResolution = data.S;
  profileMesh3D = data.sim_3D;
}

void drawProfileMarker2D() {
  if (t_1 <= 0) return;

  canvas.stroke(255, 0, 255, t_1 * 255);
  canvas.strokeWeight(2);
  float m_size = sqrt(s.copy().dot(s));
  float r = map(m_size, 0, 0.2, 0, meshScale * data.S);
  canvas.ellipse((data.S / 2.0 + wavePos.x) * meshScale,
                 (data.S / 2.0 + wavePos.y) * meshScale,
                 r, r);
  t_1 = max(0, t_1 - delta);
}

void drawProfileMarker3D() {
  if (t_1 <= 0) return;

  canvas.stroke(255, 0, 255, t_1 * 255);
  canvas.strokeWeight(2);
  canvas.pushMatrix();
  canvas.translate((data.S / 2.0 + wavePos.x) * meshScale,
                   (data.S / 2.0 + wavePos.y) * meshScale,
                   (data.S / 2.0 + wavePos.z) * meshScale);
  canvas.rotateZ(-meshRot.y);
  canvas.rotateX(-meshRot.x);
  float m_size = sqrt(s.copy().dot(s));
  float r = map(m_size, 0, 0.2, 0, meshScale * data.S);
  canvas.ellipse(0, 0, r, r);
  canvas.popMatrix();
  t_1 = max(0, t_1 - delta);
}
