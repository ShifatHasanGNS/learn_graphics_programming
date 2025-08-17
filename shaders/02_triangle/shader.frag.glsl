//-----------------
// FRAGMENT SHADER
//-----------------

#version 410 core

//------------------ Global Variables ------------------

// Inputs
uniform vec4 u_color;

// Outputs
layout (location = 0) out vec4 color;

//------------------------------------------------------


void main() {
    color = u_color;
}
