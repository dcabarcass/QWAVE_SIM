#version 150

uniform mat4 projectionMatrix;
uniform mat4 modelviewMatrix;

in vec4 position;

void main() {
  gl_Position = projectionMatrix * modelviewMatrix * position;
}
