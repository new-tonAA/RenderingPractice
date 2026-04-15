#include <glad/glad.h>
#include <GLFW/glfw3.h>
#include <iostream>
#include <fstream>
#include <sstream>

// 读取文件
std::string loadShader(const char* path) {
    std::ifstream file(path);
    std::stringstream buffer;
    buffer << file.rdbuf();
    return buffer.str();
}

// 编译 shader
unsigned int compileShader(unsigned int type, const char* source) {
    unsigned int shader = glCreateShader(type);
    glShaderSource(shader, 1, &source, NULL);
    glCompileShader(shader);

    int success;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &success);
    if (!success) {
        char info[512];
        glGetShaderInfoLog(shader, 512, NULL, info);
        std::cout << "Shader compile error:\n" << info << std::endl;
    }
    return shader;
}

int main() {
    // 初始化 GLFW
    if (!glfwInit()) {
        std::cout << "GLFW init failed\n";
        return -1;
    }

    GLFWwindow* window = glfwCreateWindow(800, 600, "Shadertoy Demo", NULL, NULL);
    if (!window) {
        std::cout << "Window create failed\n";
        return -1;
    }

    glfwMakeContextCurrent(window);

    // 初始化 GLAD
    if (!gladLoadGLLoader((GLADloadproc)glfwGetProcAddress)) {
        std::cout << "GLAD failed\n";
        return -1;
    }

    // ===== 加载 shader =====
    std::string vertCode = loadShader("shader/vertex.glsl");
    std::string fragCode = loadShader("shader/fragment_fire.glsl");

    unsigned int vs = compileShader(GL_VERTEX_SHADER, vertCode.c_str());
    unsigned int fs = compileShader(GL_FRAGMENT_SHADER, fragCode.c_str());

    unsigned int program = glCreateProgram();
    glAttachShader(program, vs);
    glAttachShader(program, fs);
    glLinkProgram(program);

    glDeleteShader(vs);
    glDeleteShader(fs);

    // ===== 全屏矩形 =====
    float vertices[] = {
        -1.0f, -1.0f,
         1.0f, -1.0f,
         1.0f,  1.0f,
        -1.0f,  1.0f
    };

    unsigned int indices[] = { 0, 1, 2, 2, 3, 0 };

    unsigned int VAO, VBO, EBO;
    glGenVertexArrays(1, &VAO);
    glBindVertexArray(VAO);

    glGenBuffers(1, &VBO);
    glBindBuffer(GL_ARRAY_BUFFER, VBO);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);

    glGenBuffers(1, &EBO);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, EBO);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, sizeof(indices), indices, GL_STATIC_DRAW);

    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), (void*)0);
    glEnableVertexAttribArray(0);

    // ===== 获取 uniform 位置（只做一次）=====
    glUseProgram(program);
    int resLoc   = glGetUniformLocation(program, "iResolution");
    int timeLoc  = glGetUniformLocation(program, "iTime");
    int mouseLoc = glGetUniformLocation(program, "iMouse");

    // ===== 渲染循环 =====
    while (!glfwWindowShouldClose(window)) {
        glClear(GL_COLOR_BUFFER_BIT);

        glUseProgram(program);

        // 时间
        float timeValue = glfwGetTime();
        glUniform1f(timeLoc, timeValue);

        // 分辨率
        glUniform2f(resLoc, 800.0f, 600.0f);

        // 鼠标
        double x, y;
        glfwGetCursorPos(window, &x, &y);
        glUniform2f(mouseLoc, (float)x, (float)(600 - y));

        // 绘制
        glBindVertexArray(VAO);
        glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_INT, 0);

        glfwSwapBuffers(window);
        glfwPollEvents();
    }

    glfwTerminate();
    return 0;
}