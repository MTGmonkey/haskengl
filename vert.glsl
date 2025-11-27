#version 450 core

layout (location = 0) in vec4 vertexPosition;
layout (location = 1) in vec4 vertexColor;

out vec4 fragColor_in;

void main()
{
  gl_Position = vertexPosition;

  fragColor_in = vertexColor;
}
