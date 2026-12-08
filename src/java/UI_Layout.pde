class Button implements actionButton {
  int index;
  boolean config, delete;
  actionButton parent;
  String name = "";
  boolean showName = true;
  boolean show = true, update = true;

  //Interface variables
  float radio = 10, actionRange = radio;
  PVector pos, size;

  color mainColor = color(128);

  Button(actionButton parent, PVector pos, float radio) {
    this.parent = parent;
    this.pos = pos;
    this.radio = radio;
    actionRange = radio;

    buttons.add(this);
  }
  Button(actionButton parent, PVector pos, PVector size) {
    this.parent = parent;

    this.pos = pos;
    this.size = size;

    buttons.add(this);
  }
  void config() {
    if (update) update();
    if (show) show();

    config = true;
  }
  void update() {
    //
  }
  void show() {
    pushMatrix();
    translate(pos.x, pos.y);

    fill(mainColor);
    if (size == null) ellipse(0, 0, 2 * radio, 2 * radio);
    else rect(-size.x, -size.y, size.x, size.y, 10);

    if (inRange(mouseX, mouseY, radio) && name != "" && showName) {
      float textBoxX = textWidth(name) / 2 + 5;
      float textBoxY = size == null ? radio + 5 : size.y + 5;
      fill(50);
      rect(-textBoxX, textBoxY, textBoxX, textBoxY + 15);
      fill(255);
      text(name, 0, textBoxY + 5);
    }
    resetGraphics(null);

    popMatrix();
  }
  void justPressed(MouseEvent event, Button currentButton) {
    //Call the specific function in each object that contains a button
    parent.justPressed(event, this);
  }
  void justReleased(MouseEvent event, Button currentButton) {
    //Call the specific function in each object that contains a button
    parent.justReleased(event, this);
  }
  boolean inRange(float x, float y, float range) {
    if (size == null) {
      return dist(pos.x, pos.y, x, y) <= range;
    } else {
      boolean inRangeX = x > pos.x - size.x && x < pos.x + size.x;
      boolean inRangeY = y > pos.y - size.y && y < pos.y + size.y;
      return inRangeX && inRangeY;
    }
  }
  boolean isPressing() {
    return inRange(mouseX, mouseY, radio) && mousePressed;
  }
}

class Slider implements actionButton {
  int index;
  boolean config, delete;
  actionButton parent;
  String name = "";
  boolean show = true, update = true;
  
  Button button;
  PVector pos, limits;
  PVector size = Vector(150, 3);
  public float value;
  boolean draggingButton;

  Slider(actionButton parent, PVector pos, PVector limits) {
    this.parent = parent;
    this.pos = pos;
    this.limits = limits;
    this.value = lerp(limits.x, limits.y, 0.5);

    button = new Button(this, pos.copy(), 7);
    button.showName = false;
    buttons.add(this.button);
  }

  Slider(actionButton parent, PVector pos, PVector limits, PVector size) {
    this.parent = parent;
    this.pos  = pos;
    this.size = size;
    this.limits = limits;
    this.value = lerp(limits.x, limits.y, 0.5);

    button = new Button(this, pos.copy(), 7);
    button.showName = false;
    buttons.add(this.button);
  }

  void config() {
    if (update) update();
    if (show) show();

    button.name = name;
    button.config();
    config = true;
  }
  void update() {
    if (draggingButton && mousePressed) {
      button.pos.x = lerp(button.pos.x, (float)mouseX, 0.1);
    } else if (draggingButton && !mousePressed) {
      draggingButton = false;
    }

    button.pos.x = constrain(button.pos.x, pos.x - size.x, pos.x + size.x);
    value = map(button.pos.x, pos.x - size.x, pos.x + size.x, limits.x, limits.y);
  }
  void show() {
    pushMatrix();
    translate(pos.x, pos.y);
    fill(255);
    rect(-size.x, -size.y, size.x, size.y, 3);
    resetGraphics(null);
    popMatrix();
  }
  void justPressed(MouseEvent event, Button currentButton) {
    //Call the specific function in each object that contains a button
    draggingButton = true;
    parent.justPressed(event, button);
  }
  void justReleased(MouseEvent event, Button currentButton) {
    //Call the specific function in each object that contains a button
    parent.justReleased(event, button);
  }
}

class TextInput implements actionButton {
  int index;
  boolean config, delete;
  actionButton parent;
  String name = "";
  boolean show = true, update = true;

  //Interface variables
  Button inputButton;
  boolean selected;
  PVector pos, size;

  color mainColor = color(50);

  String text = "";
  int characterLimit;
  String[] accKeys = {};

  TextInput(actionButton parent, PVector pos, PVector size, String name) {
    this.parent = parent;

    this.pos = pos;
    this.size = size;
    this.name = name;

    inputButton = new Button(this, pos, size);
    inputButton.name = "Select";
    inputButton.show = false;
    textInputs.add(this);
  }

  void config() {
    if (update) update();
    if (show) show();

    config = true;
  }
  void update() {
    inputButton.config();

    if (isOut(mouseX, mouseY) && mousePressed) selected = false;
  }
  void show() {
    pushMatrix();
    translate(pos.x, pos.y);

    fill(mainColor);
    rect(-size.x, -size.y, size.x, size.y, 10);

    fill(255);
    textSize(16);
    text(text, 0, 0);

    resetGraphics(null);

    popMatrix();
  }
  void justPressed(MouseEvent event, Button currentButton) {
    //Call the specific function in each object that contains a button
    parent.justPressed(event, inputButton);

    switch(currentButton.name) {
    case "Select":
      selected = true;
      break;
    }
  }
  void justReleased(MouseEvent event, Button currentButton) {
    //Call the specific function in each object that contains a button
    parent.justReleased(event, inputButton);
  }
  boolean isOut(float x, float y) {
    boolean isOutX = x < pos.x - size.x || x > pos.x + size.x;
    boolean isOutY = y < pos.y - size.y || y > pos.y + size.y;
    return isOutX || isOutY;
  }
}

class Layout implements actionButton {
  int index;
  boolean delete;
  actionButton parent;
  String name = "";
  boolean show = true, update = true;
  boolean buttonsAvailables = true;

  Menu menu;
  ArrayList<Button> buttons = new ArrayList<Button>();

  Layout(actionButton parent) {
    this.parent = parent;

    addMenu();
    addButtons();
  }
  void config() {
    if (update) update();
    if (show) show();
  }
  void update() {
    if (buttonsAvailables) configButtons();
    menu.config();

    buttons.get(3).update = canPlay;
    buttons.get(3).show = canPlay;
  }
  void show() {
  }
  void justPressed(MouseEvent event, Button currentButton) {
    switch(currentButton.name) {
    case "MoveWindow":
      if (event.getButton() != LEFT) return;
      draggingScreen = true;
      break;
    case "DIM":
      if (event.getButton() != LEFT) return;
      if (isPlaying) {
        println("Wait for simulation playback to finish before changing dimensions.");
        return;
      }
      data.sim_3D = !data.sim_3D;
      break;
    case "PLAY":
      isPlaying = !isPlaying;

      if (!isPlaying) reproductionFrame = 0;
      break;
    default:
      break;
    }
  }
  void justReleased(MouseEvent event, Button currentButton) {
    switch(currentButton.name) {
    case "Exit":
      exit();
      break;
    case "Settings":
      menu.show = true;
      menu.update = true;
      buttonsAvailables = false;
      break;
    default:
      break;
    }
  }
  void addMenu() {
    // Setup Menu
    PVector settingsMenuPOS = Vector(width / 2, height / 2);
    PVector settingsMenuSIZ = Vector(windowsSize * 0.25, windowsSize * 0.45);
    menu = new Menu(this, settingsMenuPOS, settingsMenuSIZ);
    menu.configUI();
  }
  void addButtons() {
    // Close Button
    Button CloseWindow = new Button(this, Vector(windowsSize + 20, 20), 10);
    CloseWindow.name = "Exit";
    buttons.add(CloseWindow);
    // Button to drag the window
    Button MoveWindow = new Button(this, Vector(windowsSize / 2, 15), Vector(windowsSize / 2, 15));
    MoveWindow.name = "MoveWindow";
    MoveWindow.show = false;
    buttons.add(MoveWindow);
    // Button to change Dimensions
    Button DIMButton = new Button(this, Vector(windowsSize + 20, 50), 10);
    DIMButton.name = "DIM";
    buttons.add(DIMButton);
    // Play Button
    Button PlayButton = new Button(this, Vector(windowsSize + 20, 80), 10);
    PlayButton.name = "PLAY";
    buttons.add(PlayButton);
    // ProgramSetup Button
    Button programSetup = new Button(this, Vector(windowsSize + 20, height - 30), 10);
    programSetup.name = "Settings";
    buttons.add(programSetup);
  }
  void configButtons() {
    for (Button currentButton : buttons) {
      int currentIndex = buttons.indexOf(currentButton);
      currentButton.index = currentIndex;

      currentButton.config();
      if (currentButton.delete) buttons.remove(currentButton);
    }
  }
}

class Menu implements actionButton {
  int index;
  boolean delete;
  Layout parent;
  String name = "";
  boolean show = false, update = false;

  PVector pos, size;

  ArrayList<Button> buttons = new ArrayList<Button>();
  ArrayList<Slider> sliders = new ArrayList<Slider>();
  ArrayList<TextInput> TextInputs = new ArrayList<TextInput>();

  boolean movingSlider;

  Menu(Layout parent, PVector pos, PVector size) {
    this.parent = parent;
    this.pos = pos;
    this.size = size;

    addButtons();
    addSliders();
    addTextInput();
  }
  void config() {
    if (update) update();
    if (show) show();
  }
  void update() {
    if (isOut(mouseX, mouseY) && !movingSlider && mousePressed) {
      show = false;
      update = false;
      parent.buttonsAvailables = true;
    } else if (!mousePressed) {
      movingSlider = false;
    }

    mainLayout.menu.sliders.get(5).update = false;
    mainLayout.menu.sliders.get(5).show = false;
    mainLayout.menu.sliders.get(5).button.show = false;
    if (potential_image != null) {
      mainLayout.menu.sliders.get(5).update = true;
      mainLayout.menu.sliders.get(5).show = true;
      mainLayout.menu.sliders.get(5).button.show = true;
    }
  }
  void show() {
    fill(0, 100);
    rect(0, 0, width, height);
    fill(120, 230);

    pushMatrix();
    translate(pos.x, pos.y);

    rect(-size.x, -size.y, size.x, size.y, 15);

    resetGraphics(null);
    popMatrix();

    configUI();
  }
  void justPressed(MouseEvent event, Button currentButton) {
    movingSlider = true;
    switch(currentButton.name) {
    case "TimeEvolution":
      if (event.getButton() != LEFT) return;
      isTimeEvolving = !isTimeEvolving;
      break;
    case "standardDeviation":
      
      break;
    default:
      break;
    }
  }
  void justReleased(MouseEvent event, Button currentButton) {
    switch(currentButton.name) {
    case "Simulate":
      if (event.getButton() != LEFT || isSimulating) return;

      if (potential_image != null) {
        loadPOT();
      }

      if (config.getJSONObject("Path").getString("SIMUPath") == "") {
        selectFolder("Select the Simulation Folder", "setSIMFolder");
      }

      String sim_path = config.getJSONObject("Path").getString("SIMUPath");
      File sim_file = new File(sim_path + data.sim_name + ".h5");
      if (!sim_file.exists()) {
        try {
          if (sim_file.createNewFile()) {
            println("File created at: " + sim_file.getAbsolutePath());
          } else {
            println("File already exist at: " + sim_file.getAbsolutePath());
          }
        } catch (Exception e) {
          println("Unable to create file: " + e);
        }
      } else {
        sim_file.delete();
      }

      captureIGridFromGPU();

      String sim_name = sim_path + data.sim_name + ".h5";
      try (WritableHdfFile hdfFile = HdfFile.write(Paths.get(sim_name))) {
        hdfFile.putAttribute("sim_name", data.sim_name);
        hdfFile.putAttribute("S", data.S);
        hdfFile.putAttribute("f", data.f);
        hdfFile.putAttribute("A", data.A);
        hdfFile.putAttribute("t", data.t);
        hdfFile.putAttribute("m", data.m);
        hdfFile.putAttribute("q", data.q);
        hdfFile.putAttribute("dr", data.dr);
        hdfFile.putAttribute("dt", data.dt);
        hdfFile.putAttribute("sim_3D", data.sim_3D ? 1 : 0);

        WritableGroup conditions = hdfFile.putGroup("conditions");
        WritableGroup solutions  = hdfFile.putGroup("solutions");

        conditions.putDataset("WaveProfile_amplt", Wave_Function_0_amplt);
        conditions.putDataset("WaveProfile_phase", Wave_Function_0_phase);
        if (potential_image != null) {
          conditions.putDataset("Potential", V);
        }
      }
      
      isSimulating = true;
      thread("execute_simulation");

      show = false;
      update = false;
      parent.buttonsAvailables = true;

      break;
    case "LoadFile":
      if (event.getButton() != LEFT) return;
      selectInput("Load A Simulation", "loadSIM");

      show = false;
      update = false;
      parent.buttonsAvailables = true;

      break;
    case "burst_simulation":
      if (event.getButton() != LEFT || isSimulating) return;

      if (potential_image != null) {
        loadPOT();
      }

      if (config.getJSONObject("Path").getString("SIMUPath") == "") {
        selectFolder("Select the Simulation Folder", "setSIMFolder");
      }

      String sim_burst_path = config.getJSONObject("Path").getString("SIMUPath");
      String sim_burst_base_name = data.sim_name;

      for (int i = 0; i < 50; i++) {
        File sim_burst_file = new File(sim_burst_path + sim_burst_base_name + "_" + i + ".h5");
        if (!sim_burst_file.exists()) {
          try {
            if (sim_burst_file.createNewFile()) {
              println("File created at: " + sim_burst_file.getAbsolutePath());
            } else {
              println("File already exist at: " + sim_burst_file.getAbsolutePath());
            }
          } catch (Exception e) {
            println("Unable to create file: " + e);
          }
        } else {
          sim_burst_file.delete();
        }

        //data.dt = map(i, 0, 19, 1e-17, 1e-15);
        captureIGridFromGPU();

        String sim_burst_name = sim_burst_path + sim_burst_base_name + "_" + i + ".h5";
        try (WritableHdfFile hdfFile = HdfFile.write(Paths.get(sim_burst_name))) {
          hdfFile.putAttribute("sim_name", data.sim_name);
          hdfFile.putAttribute("S", data.S);
          hdfFile.putAttribute("f", data.f);
          hdfFile.putAttribute("A", data.A);
          hdfFile.putAttribute("t", data.t);
          hdfFile.putAttribute("m", data.m);
          hdfFile.putAttribute("q", data.q);
          hdfFile.putAttribute("dr", data.dr);
          hdfFile.putAttribute("dt", data.dt);
          hdfFile.putAttribute("sim_3D", data.sim_3D ? 1 : 0);

          WritableGroup conditions = hdfFile.putGroup("conditions");
          WritableGroup solutions  = hdfFile.putGroup("solutions");

          conditions.putDataset("WaveProfile_amplt", Wave_Function_0_amplt);
          conditions.putDataset("WaveProfile_phase", Wave_Function_0_phase);
          if (potential_image != null) {
            conditions.putDataset("Potential", V);
          }
        }
      
        data.sim_name = sim_burst_base_name + "_" + i;
        isSimulating = true;
        execute_simulation();
        data.sim_name = sim_burst_base_name;
      }

      show = false;
      update = false;
      parent.buttonsAvailables = true;

      break;
    default:
      break;
    }
  }
  void addButtons() {
    // Button to Save a File
    Button SimulateButton = new Button(this, Vector(pos.x - size.x * 0.7, pos.y + size.y - 100), Vector(20, 20));
    SimulateButton.name = "Simulate";
    buttons.add(SimulateButton);
    // Button to Load a File
    Button LoadFileButton = new Button(this, Vector(pos.x - size.x * 0.35, pos.y + size.y - 100), Vector(20, 20));
    LoadFileButton.name = "LoadFile";
    buttons.add(LoadFileButton);
    // Button to make a burst of simulations
    Button burst_simulation = new Button(this, Vector(pos.x, pos.y + size.y - 100), Vector(20, 20));
    burst_simulation.name = "burst_simulation";
    buttons.add(burst_simulation);
    // Add two individually editable buttons on the same row
    Button FourthButton = new Button(this, Vector(pos.x + size.x * 0.35, pos.y + size.y - 100), Vector(20, 20));
    FourthButton.name = "FourthButton";
    buttons.add(FourthButton);
    Button FifthButton = new Button(this, Vector(pos.x + size.x * 0.7, pos.y + size.y - 100), Vector(20, 20));
    FifthButton.name = "FifthButton";
    buttons.add(FifthButton);
    // Button to evolve the time 
    Button TimeEvolutionButton = new Button(this, Vector(pos.x  + size.x * 0.78, pos.y - size.y + 330), 8);
    TimeEvolutionButton.name = "TimeEvolution";
    buttons.add(TimeEvolutionButton);
    
  }
  void addSliders() {
    // Resolution Slider
    Slider meshResolution = new Slider(this, 
                            Vector(pos.x, pos.y - size.y + 60), 
                            Vector(minMeshResolution, maxMeshResolution), 
                            Vector(size.x * 0.8, 3));
    meshResolution.name = "meshResolution";
    meshResolution.button.pos.x = (float)infinite;
    sliders.add(meshResolution);
    // Standard deviation Slider
    Slider standardDeviation = new Slider(this, 
                            Vector(pos.x, pos.y - size.y + 110), 
                            Vector(0, 0.2), 
                            Vector(size.x * 0.8, 3));
    standardDeviation.name = "standardDeviation";
    sliders.add(standardDeviation);
    // Amplitude Slider
    Slider amplitude = new Slider(this, 
                            Vector(pos.x, pos.y - size.y + 160), 
                            Vector(0, 800), 
                            Vector(size.x * 0.8, 3));
    amplitude.name = "amplitude";
    sliders.add(amplitude);
    // Color threshold Slider
    Slider colorThreshold = new Slider(this, 
                            Vector(pos.x, pos.y - size.y + 210), 
                            Vector(1, 0), 
                            Vector(size.x * 0.8, 3));
    colorThreshold.name = "colorThreshold";
    colorThreshold.button.pos.x = -(float)infinite;
    sliders.add(colorThreshold);
    // Time phase Slider
    Slider timePhase = new Slider(this, 
                            Vector(pos.x - 24, pos.y - size.y + 330), 
                            Vector(0, TWO_PI), 
                            Vector(size.x * 0.7, 3));
    timePhase.name = "timePhase";
    timePhase.button.pos.x = -(float)infinite;
    sliders.add(timePhase);
    // Potential Slider
    Slider potentialSlider = new Slider(this, 
                             Vector(pos.x, pos.y - size.y + 380), 
                             Vector(1, 100), 
                             Vector(size.x * 0.8, 3));
    potentialSlider.name = "potentialSlider";
    potentialSlider.button.pos.x = -(float)infinite;
    sliders.add(potentialSlider);
    sliders.add(timePhase);
  }
  void addTextInput() {
    String[] wave_Keys = {
      "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "-"
    };
    // Angular Velocity Input
    TextInput waveW = new TextInput(this, Vector(pos.x - 125, pos.y - size.y + 260), Vector(40, 20), "W");
    waveW.accKeys = wave_Keys;
    waveW.characterLimit = 8;
    waveW.text = "1.0";
    TextInputs.add(waveW);
    // Wave Number k_x Input
    TextInput waveK_x = new TextInput(this, Vector(pos.x - 41.5, pos.y - size.y + 260), Vector(40, 20), "k_x");
    waveK_x.accKeys = wave_Keys;
    waveK_x.characterLimit = 8;
    waveK_x.text = "0.0";
    TextInputs.add(waveK_x);
    // Wave Number k_y Input
    TextInput waveK_y = new TextInput(this, Vector(pos.x + 41.5, pos.y - size.y + 260), Vector(40, 20), "k_y");
    waveK_y.accKeys = wave_Keys;
    waveK_y.characterLimit = 8;
    waveK_y.text = "0.0";
    TextInputs.add(waveK_y);
    // Wave Number k_z Input
    TextInput waveK_z = new TextInput(this, Vector(pos.x + 125, pos.y - size.y + 260), Vector(40, 20), "k_z");
    waveK_z.accKeys = wave_Keys;
    waveK_z.characterLimit = 8;
    waveK_z.text = "0.0";
    TextInputs.add(waveK_z);
    // Simulation name Input
    TextInput TextIN1 = new TextInput(this, Vector(pos.x, pos.y + size.y - 30), Vector(180, 20), "Simulation Name");
    String[] TextIN1Keys = {
      "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "_",
      "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
      "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
      "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
      "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"
    };
    TextIN1.accKeys = TextIN1Keys;
    TextIN1.characterLimit = 40;
    TextInputs.add(TextIN1);
  }
  void configUI() {
    for (Button currentButton : buttons) {
      int currentIndex = buttons.indexOf(currentButton);
      currentButton.index = currentIndex;

      currentButton.config();
      if (currentButton.delete) buttons.remove(currentButton);
    }
    for (Slider currentSlider : sliders) {
      int currentIndex = sliders.indexOf(currentSlider);
      currentSlider.index = currentIndex;

      currentSlider.config();
      if (currentSlider.delete) sliders.remove(currentSlider);
    }
    for (TextInput currentTextInput : TextInputs) {
      int currentIndex = TextInputs.indexOf(currentTextInput);
      currentTextInput.index = currentIndex;

      currentTextInput.config();
      if (currentTextInput.delete) TextInputs.remove(currentTextInput);
    }
  }
  boolean isOut(float x, float y) {
    boolean isOutX = x < pos.x - size.x || x > pos.x + size.x;
    boolean isOutY = y < pos.y - size.y || y > pos.y + size.y;
    return isOutX || isOutY;
  }
}
