import java.awt.*;
import java.nio.file.Paths;
import io.jhdf.*;

interface actionButton {
  void justPressed(MouseEvent event, Button currentButton);
  void justReleased(MouseEvent event, Button currentButton);
}

class Metadata {
  String sim_name;
  int     S;
  int     f;
  double  A;
  double  t;
  double  m;
  double  q;
  double dr;
  double dt;
  boolean sim_3D;
}

final int windowsSize = 800;
boolean draggingScreen;
Point surfacePos = new Point(450, 100);
Point mouse      = new Point(0, 0);
Point pmouse     = new Point(0, 0);

double infinite = Double.POSITIVE_INFINITY;

int minMeshResolution = 10;
int maxMeshResolution = 100;
float pointScale;
float meshScale;
float meshZoom    = -600;
float newMeshZoom = meshZoom;
PVector meshPos = Vector(0, 0);
PVector meshRot = Vector(PI / 3, 0);
PVector wavePos = Vector(0, 0, 0);

float w, a, t;
PVector k = Vector(0, 0, 0);
PVector s = Vector(0, 0, 0);
double electron_charge = 1.602176634e-19;
double electron_mass = 9.1093837015e-31;
double h_bar = 1.054571817e-34;

float t_1 = 0;
boolean isTimeEvolving = false;
boolean isSimulating   = false;
boolean isPlaying  = false;
boolean canPlay    = false;
int reproductionFrame;

double[][][] Wave_Function_0_amplt;
double[][][] Wave_Function_0_phase;
double[][][][] Wave_Function_amplt;
double[][][][] Wave_Function_phase;

double[][][] V;
double potentialEnergy_eV;

void prepareFiles() {
  int lastSlash = cleanRoot.lastIndexOf("src");
  if (lastSlash != -1) {
    cleanRoot = cleanRoot.substring(0, lastSlash);
  }

  String configFilePath = cleanRoot + ".env\\config.json";
  File configFile = dataFile(configFilePath);

  boolean isFile = configFile.isFile();
  if (!isFile) println("The file doesn't exist at: " + configFilePath);
  for (int i = 1; !isFile && i <= 10; i++) {
    try {
      configFile.createNewFile();
      JSONObject init  = new JSONObject();
      JSONObject paths = new JSONObject();  
      paths.setString("SIMUPath", "");
      paths.setString("LOADPath", "");

      init.setJSONObject("Path", paths);
      saveJSONObject(init, configFilePath);
      println("Config.json file created successfully in try: " + i);
      break;
    } catch (Exception e) {
      println("Unable to create File in try: " + i);
    }
  }

  config = loadJSONObject(configFilePath);

  config.setString("Version", version);
  config.setString("Environment", "C++ | JAVA.Processing");
  String date_time = day() + "_" + month() + "_" + year() + "_" +
                     hour() + "_" + minute() + "_" + second();
  config.setString("LastRun", date_time);
  
  saveJSONObject(config, configFilePath);
}

void configProgram() {
  delta = 1 / frameRate;
  timeSinceBeginning += delta;

  data.S = (int)mainLayout.menu.sliders.get(0).value;
  float sigma = mainLayout.menu.sliders.get(1).value;
  s = Vector(sigma, sigma, sigma);
  a = mainLayout.menu.sliders.get(2).value;
  data.A = a;

  if (isTimeEvolving) {
    if (mainLayout.menu.sliders.get(4).value - TWO_PI == 0) {
      mainLayout.menu.sliders.get(4).button.pos.x = -(float)infinite;
    }

    mainLayout.menu.sliders.get(4).button.pos.x += delta * mainLayout.menu.sliders.get(4).size.x / TWO_PI;
    mainLayout.menu.sliders.get(4).update();
  }
  t = mainLayout.menu.sliders.get(4).value;
  potentialEnergy_eV = mainLayout.menu.sliders.get(5).value;

  w   = mainLayout.menu.TextInputs.get(0).text == "" || mainLayout.menu.TextInputs.get(0).text.equals("-") ? 
        0 : float(mainLayout.menu.TextInputs.get(0).text);
  double eV_x = mainLayout.menu.TextInputs.get(1).text == "" || mainLayout.menu.TextInputs.get(1).text.equals("-") ? 
        0 : float(mainLayout.menu.TextInputs.get(1).text);
  double eV_y = mainLayout.menu.TextInputs.get(2).text == "" || mainLayout.menu.TextInputs.get(2).text.equals("-") ? 
        0 : float(mainLayout.menu.TextInputs.get(2).text);
  double eV_z = mainLayout.menu.TextInputs.get(3).text == "" || mainLayout.menu.TextInputs.get(3).text.equals("-") ? 
        0 : float(mainLayout.menu.TextInputs.get(3).text);

  k.x = (float)((Math.sqrt(2.0 * data.m * data.q * eV_x) / h_bar) * data.dr);
  k.y = (float)((Math.sqrt(2.0 * data.m * data.q * eV_y) / h_bar) * data.dr);
  k.z = (float)((Math.sqrt(2.0 * data.m * data.q * eV_z) / h_bar) * data.dr);

  String sim_name = mainLayout.menu.TextInputs.get(4).text;
  data.sim_name = sim_name != "" && !mainLayout.menu.show ? sim_name : data.sim_name;

  meshScale = (float)windowsSize / (float)data.S;
  meshZoom = lerp(meshZoom, newMeshZoom, 0.1);

  boolean inMenu = mainLayout.menu.show;
  if (mousePressed && mouseX < windowsSize && !inMenu && !draggingScreen) {
    float dMouseY = map(pmouseY - mouseY, -30, 30, -1, 1);
    float dMouseX = map(pmouseX - mouseX, -30, 30, -1, 1);
    switch (mouseButton) {
    case LEFT:
      t_1 = 1;
      float moveX = -20 * dMouseX;
      float moveY = -20 * dMouseY;
      if (isPlaying) return;
      if (data.sim_3D) {
        float cosX   = cos(meshRot.x);
        float sinX   = sin(meshRot.x);
        float localY =  moveY * cosX;
        float localZ = -moveY * sinX;
        float cosZ   = cos(meshRot.y);
        float sinZ   = sin(meshRot.y);
        float localX = moveX * cosZ + localY * sinZ;
        localY = -moveX * sinZ + localY * cosZ;

        wavePos.x = lerp(wavePos.x, wavePos.x + localX, 0.2);
        wavePos.y = lerp(wavePos.y, wavePos.y + localY, 0.2);
        wavePos.z = lerp(wavePos.z, wavePos.z + localZ, 0.2);
      } else {
        float localY = moveY * cos(meshRot.x);
        float cosZ = cos(meshRot.y);
        float sinZ = sin(meshRot.y);
        float localX = moveX * cosZ + localY * sinZ;
        localY = -moveX * sinZ + localY * cosZ;

        wavePos.x = lerp(wavePos.x, wavePos.x + localX, 0.2);
        wavePos.y = lerp(wavePos.y, wavePos.y + localY, 0.2);
      }
      break;
    case RIGHT:
      meshRot.x = lerp(meshRot.x, meshRot.x + dMouseY, 0.3);
      meshRot.y = lerp(meshRot.y, meshRot.y + dMouseX, 0.3);
      break;
    case CENTER:
      meshPos.x = lerp(meshPos.x, meshPos.x - 20 * dMouseX, 0.6);
      meshPos.y = lerp(meshPos.y, meshPos.y - 20 * dMouseY, 0.6);
      break;
    default:
      break;
    }
  }

  updateSurface();
  background(10);
}

void updateSurface() {
  pmouse = mouse;
  mouse = MouseInfo.getPointerInfo().getLocation();
  if (draggingScreen) {
    surfacePos.x += (mouse.x - pmouse.x);
    surfacePos.y += (mouse.y - pmouse.y);
    surface.setLocation(surfacePos.x, surfacePos.y);

    if (!mousePressed) draggingScreen = false;
  }
}

void setupCanvas() {
  canvas.beginDraw();
  resetGraphics(canvas);
  canvas.background(0);

  render_Profile_GPU();

  canvas.textAlign(LEFT, TOP);
  canvas.text(data.sim_name, 10, 10);

  if (isSimulating || sim_selection != null) {
    canvas.noFill();
    canvas.stroke(255, 128);
    canvas.strokeWeight(3);
    float loading_r = 10 * abs(sin(timeSinceBeginning)) + 5;
    canvas.ellipse(20, height - 20, loading_r, loading_r);
  }

  canvas.endDraw();
  image(canvas, 0, 0);

  advanceReproductionFrame();
}

void advanceReproductionFrame() {
  if (!isPlaying) return;

  int frameCount = reproductionFrameCount();
  if (frameCount <= 0) {
    isPlaying = false;
    return;
  }

  reproductionFrame++;
  if (reproductionFrame >= frameCount) {
    isPlaying = false;
    canPlay   = false;
  }
}

void resetGraphics(PGraphics canvas) {
  if (canvas == null) {
    fill(255, 255);
    strokeWeight(1);
    noStroke();
    colorMode(RGB);
    rectMode(CORNERS);
    imageMode(CORNER);
    textAlign(CENTER, CENTER);
    textSize(12);
  } else {
    canvas.fill(255, 255);
    canvas.strokeWeight(1);
    canvas.noStroke();
    canvas.colorMode(RGB);
    canvas.rectMode(CORNERS);
    canvas.imageMode(CORNER);
    canvas.textAlign(CENTER, CENTER);
    canvas.textSize(12);
  }
}

void mousePressed(MouseEvent event) {
  for (Button button : buttons) {
    if (!button.config) continue;

    float actionRange = button.actionRange;
    if (button.inRange(mouseX, mouseY, actionRange)) {
      button.justPressed(event, button);
    }
  }
}

void mouseReleased(MouseEvent event) {
  for (Button button : buttons) {
    if (!button.config) continue;

    float actionRange = button.actionRange;
    if (button.inRange(mouseX, mouseY, actionRange)) {
      button.justReleased(event, button);
    }
  }
}

void mouseWheel(MouseEvent event) {
  float e = event.getCount();
  newMeshZoom = constrain(newMeshZoom - 20 * e, -2000, 550);
}

void keyPressed(KeyEvent event) {
  for (TextInput textInput : textInputs) {
    if (!textInput.config || !textInput.selected) continue;

    int textLength = textInput.text.length();
    if (key == 8 && textLength > 0) {
      textInput.text = textInput.text.substring(0, textLength - 1);
    }

    for (int i = 0; i < textInput.accKeys.length; i++) {
      if (textInput.accKeys[i].equals(str(key)) &&
        textLength < textInput.characterLimit) {
        textInput.text += key;
        break;
      }
    }
  }
}

void loadSIM(File selection) {
  println("File selectet: " + selection);

  if (selection == null) return;

  String file_name = selection.getName();
  boolean ish5  = file_name.endsWith(".h5");
  boolean ispng = file_name.endsWith(".png");

  if (ish5) {
    canPlay   = false;
    isPlaying = false;

    sim_selection = selection;
    thread("loadSIMThread");
  }
  if (ispng) {
    potential_image = loadImage(selection.getAbsolutePath());
  }
}

void loadSIMThread() {
  try (HdfFile hdfFile = new HdfFile(sim_selection.toPath())) {
    data.sim_name = (String)hdfFile.getAttribute("sim_name").getData();
    data.S =  (int)hdfFile.getAttribute("S").getData();
    data.f =  (int)hdfFile.getAttribute("f").getData();
    data.t =  (double)hdfFile.getAttribute("t").getData();
    data.m =  (double)hdfFile.getAttribute("m").getData();
    data.q =  (double)hdfFile.getAttribute("q").getData();
    data.dr = (double)hdfFile.getAttribute("dr").getData();
    data.dt = (double)hdfFile.getAttribute("dt").getData();
    data.sim_3D = (int)hdfFile.getAttribute("sim_3D").getData() == 1 ? true : false;

    Dataset amplt_dataset = hdfFile.getDatasetByPath("/solutions/Wave_amplt");
    Dataset phase_dataset = hdfFile.getDatasetByPath("/solutions/Wave_phase");

    Wave_Function_amplt = (double[][][][]) amplt_dataset.getData();
    Wave_Function_phase = (double[][][][]) phase_dataset.getData();
  }

  Slider resolutionSlider = mainLayout.menu.sliders.get(0);
  resolutionSlider.value = data.S;
  resolutionSlider.button.pos.x = map(
    data.S,
    resolutionSlider.limits.x,
    resolutionSlider.limits.y,
    resolutionSlider.pos.x - resolutionSlider.size.x,
    resolutionSlider.pos.x + resolutionSlider.size.x);

  reproductionFrame = 0;
  uploadedReproductionFrame = -1;
  calculatePlaybackAmplitudeScale();
  sim_selection = null;
  canPlay = true;
}

void loadPOT() {
  if (potential_image == null) return;
  
  potential_image.loadPixels();
  
  int resolution = data.S;
  if (data.sim_3D) {
    V = new double[resolution][resolution][resolution];
  } else {
    V = new double[resolution][resolution][1];
  }
  

  for (int j = 0; j < resolution; j++) {
    for (int i = 0; i < resolution; i++) {
      int indexX = (int)map(i, 0, resolution - 1, 0, potential_image.width - 1);
      int indexY = (int)map(j, 0, resolution - 1, 0, potential_image.height - 1);
      int index  = indexY * potential_image.width + indexX;

      color potential_color = potential_image.pixels[index];
      double normalized_value = canvas.alpha(potential_color) / 255.0;
      V[i][j][0] = normalized_value * electron_charge * potentialEnergy_eV;
    }
  }
  println("Potential is Ready ");
}

void setSIMFolder(File selection) {
  String configFilePath = cleanRoot + ".env\\config.json";
  String SIMUPath = selection == null ? cleanRoot + "simulations" : selection.getPath();
  config.getJSONObject("Path").setString("SIMUPath", SIMUPath + "\\");
  saveJSONObject(config, configFilePath);
  if (selection != null) captureIGridFromGPU();
}

PVector Vector(float x, float y) {
  return new PVector(x, y);
}

PVector Vector(float x, float y, float z) {
  return new PVector(x, y, z);
}

float mapConstrain(float value, float min0, float max0, float min1, float max1) {
  value = map(value, min0, max0, min1, max1);
  return constrain(value, min1, max1);
}

float lerpAngle(float start, float end, float t) {
  float difference = (end - start) % TWO_PI;
  if (difference > PI) {
    difference -= TWO_PI;
  } else if (difference < -PI) {
    difference += TWO_PI;
  }
  return start + difference * t;
}