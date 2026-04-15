#version 330 core

out vec4 FragColor;

uniform vec2 iResolution;
uniform float iTime;
uniform vec2 iMouse;

// ----------------------
// hash noise
float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// ----------------------
// value noise
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);

    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));

    vec2 u = f * f * (3.0 - 2.0 * f);

    return mix(a, b, u.x)
         + (c - a) * u.y * (1.0 - u.x)
         + (d - b) * u.x * u.y;
}

// ----------------------
// FBM（核心！）
float fbm(vec2 p) { //p 是一个点（查询位置坐标）
    float v = 0.0; // 最终结果（颜色、亮度）
    float a = 0.5; // 每一层的影响力大小（权重）

    for (int i = 0; i < 5; i++) {// 重复五次加图层
        v += a * noise(p); //在当前位置 p 取一张“随机图的颜色”，然后加到v中
        p *= 2.0;// 把图“放大2倍再看” （改变尺度，相当于所有坐标放大），用更密的坐标去采样同一个 noise 函数，相当于看到更细节
        a *= 0.5;// 下一层影响力变小
    }
    return v;
}

// ----------------------
void main()
{
    vec2 uv = gl_FragCoord.xy / iResolution.xy; // 获取屏幕坐标，把当前像素的位置，变成 0~1 的比例坐标
    uv = uv * 2.0 - 1.0;// 转化成中心坐标，把坐标从 [0,1] → 变成 [-1,1]

    uv.x *= iResolution.x / iResolution.y; // 修正宽高比，防止画面被拉伸（保持比例）

    float t = iTime * 1.2; // 时间变量

    // =========================
    // 1. domain warp（重点）
    // =========================
    // 生成第一次扰动
    vec2 q = vec2( // q = 一个“随机方向偏移向量”
        fbm(uv + vec2(0.0, t)), // 在 uv 上加时间 → 噪声“往上流”
        fbm(uv + vec2(5.2, t)) // 换个偏移（5.2） → 生成另一张“不同的噪声”
    );

    // 生成第二次扰动，在已经被“扭曲过”的坐标上，再扭一次
    vec2 r = vec2(
        fbm(uv + 2.0 * q + vec2(1.7, 9.2) + 0.15 * t),
        fbm(uv + 2.0 * q + vec2(8.3, 2.8) + 0.126 * t)
    );

    // =========================
    // 火焰基础形状
    // =========================
    float f = fbm(uv + r * 1.5); // 在“被两次揉皱的空间”上，再生成一层噪声

    float flame = f; // 就是给它起个名字

    // 让火焰“往上收”
    flame *= smoothstep(1.2, -0.2, uv.y);

    // 中心更强
    flame *= smoothstep(1.0, 0.0, abs(uv.x));

    // =========================
    // 火焰颜色（分层🔥）
    // =========================
    vec3 col = vec3(0.0); // 黑色开始

    flame = clamp(flame * 1.8, 0.0, 1.0);

    // 暗红底
    col += vec3(0.6, 0.1, 0.02) * flame;

    // 橙色主体
    col += vec3(1.0, 0.4, 0.05) * pow(flame, 1.5);

    // 黄白高温区
    col += vec3(1.0, 0.9, 0.3) * pow(flame, 1.8);

    // =========================
    // 轻微闪烁
    // =========================
    col *= 0.9 + 0.1 * sin(iTime * 10.0 + uv.y * 5.0);

    FragColor = vec4(col, 1.0); // 把算出来的颜色画到屏幕上
}