#version 330 core

layout (location = 0) in vec2 aPos;

void main()
{
    // 直接输出到屏幕
    gl_Position = vec4(aPos, 0.0, 1.0);
}