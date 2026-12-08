void execute_simulation() {
  //String os = System.getProperty("os.name");

  String simulationPath = cleanRoot + "numeric.exe";
  File simulationFile = dataFile(simulationPath);

  boolean isFile = simulationFile.isFile();
  if (!isFile) {
    println("The file doesn't exist at: " + simulationPath);
    return;
  }

  String num_path = cleanRoot + "numeric.exe";
  String sim_name = data.sim_name + ".h5";

  ProcessBuilder pb = new ProcessBuilder(
      num_path,
      sim_name
  );

  String ucrt64Bin = "C:\\msys64\\ucrt64\\bin";
  String inheritedPath = pb.environment().get("PATH");
  pb.environment().put("PATH", ucrt64Bin + File.pathSeparator +
      (inheritedPath == null ? "" : inheritedPath));

  pb.redirectErrorStream(true);

  int exitCode = -1;
  String output = "";
  try {
    Process process = pb.start();
    exitCode = process.waitFor();
    
    output = new String(process.getInputStream().readAllBytes());
  } catch (Exception e) {
    println("Unable to run: " + e);
  }
  
  if (output != "") println(output);
  isSimulating = false;
  println("Process exited with code: " + exitCode);
}