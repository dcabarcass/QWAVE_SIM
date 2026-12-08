float delta, timeSinceBeginning;
PGraphics canvas;

ArrayList<Button>    buttons;
ArrayList<TextInput> textInputs;
Layout mainLayout;

String version = "1.0.0";

String cleanRoot;
JSONObject config;

Metadata data = new Metadata();
File sim_selection;
PImage potential_image;

void setup() {
  fullScreen(P2D);
  frameRate(60);
  surface.setSize(windowsSize + 40, windowsSize);
  surface.setLocation(surfacePos.x, surfacePos.y);
  resetGraphics(null);

  canvas = createGraphics(height, height, P3D);
  initializeProfileRenderer();
  profile_Mesh();

  buttons    = new ArrayList<Button>();
  textInputs = new ArrayList<TextInput>();
  mainLayout = new Layout(null);

  // Create the App configuration file
  cleanRoot = sketchPath("");
  prepareFiles();

  // Initialize simulation metadata
  data.sim_name = "QWAVE_SIM" + "_" + day() + month() + year();
  data.f = 3600;
  data.t = 1.0 * 1e-14;
  data.m = electron_mass;
  data.q = electron_charge;
  data.dr = 1e-10;
  data.dt = 1e-17;

  mainLayout.menu.TextInputs.get(4).text = data.sim_name;

  System.setProperty("slf4j.internal.verbosity", "WARN");
  println("Processing is online!");
}

void draw() {
  configProgram();
  setupCanvas();

  mainLayout.config();
}