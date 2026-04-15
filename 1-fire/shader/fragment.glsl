#version 330 core

out vec4 FragColor;

uniform vec2 iResolution;
uniform float iTime;
uniform vec2 iMouse;

void main()
{
    vec2 uv = (gl_FragCoord.xy * 2.0 - iResolution.xy) / iResolution.y;

    // 鼠标位置（放大影响）
    vec2 m = (iMouse.xy * 2.0 - iResolution.xy) / iResolution.y;

    // 距离（直接用鼠标）
    float d = length(uv - m);

    // 降低频率 + 放慢速度
    float wave = sin(0.3 * d - iTime * 2.0);

    // 强化波纹对颜色的影响
    vec3 base = vec3(0.6); // 灰色基础色
    vec3 color = base + 0.2*cos(iTime + d*1.0 + vec3(0,2,4));// 0.2是振幅，取色范围是0.4

    // 加一个明显的亮环（突出响应）
    float ring = smoothstep(0.02, 0.0, abs(d - 0.3 + 0.1*sin(iTime)));

    color += vec3(1.0, 0.5, 0.2) * ring;

    FragColor = vec4(color, 1.0);
}