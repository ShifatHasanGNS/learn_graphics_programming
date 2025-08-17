#version 410 core

#shader vertex

layout (location = 0) in vec4 position;
layout (location = 1) in vec4 color;

out vec4 v_Color;

void main() {
    gl_Position = position;
    v_Color = color;
}

// -------------------------------------------- //

#shader fragment

in vec4 v_Color;

layout (location = 0) out vec4 color;

void main() {
    color = v_Color;
}

