/**
 * 上生新所海军俱乐部泳池品牌艺术投影 - 斑驳圆群版 (Textured Circles)
 * 完美仿照参考图中的横条纹圆圈、半边错位机理与排版风格
 */

import java.net.HttpURLConnection;
import java.net.URL;
import java.io.InputStreamReader;
import java.io.BufferedReader;

String apiUrl = "https://api.open-meteo.com/v1/forecast?latitude=31.22&longitude=121.41&current_weather=true&hourly=relativehumidity_2m";

// 专属品牌色盘
int c_teal   = #2095A1; // 碧落青蓝
int c_amber  = #D89F7F; // 复古琥珀金
int c_dark   = #2B2421; // 炙焦深褐 (底色)
int c_white  = #EEEEEE; // 极简亮灰白

float realHumidity = 70.0;
float targetHumidity = 70.0;
float currentTemperature = 23.2;

int lastFetchTime = 0;
int fetchInterval = 300000;
boolean isFetching = false;

float timeStep = 0.0;
float breathPhase = 0.0;

// 用于控制多圆群落的静态随机位置和属性
int maxCircles = 12;
float[] cx = new float[maxCircles];
float[] cy = new float[maxCircles];
float[] baseSize = new float[maxCircles];
int[] circleColor = new int[maxCircles];
float[] breathOffset = new float[maxCircles];
float[] typeRand = new float[maxCircles]; // 用于决定圆圈是普通横纹还是半边错位纹

void setup() {
  size(1024, 576, P2D);
  smooth(8);

  // 初始化圆群的位置（模仿图中错落有致、相互重叠的优雅构图）
  randomSeed(1995); // 固定随机种子，保持品牌图案构图的标志性与稳定性
  for (int i = 0; i < maxCircles; i++) {
    cx[i] = random(width * 0.1, width * 0.9);
    cy[i] = random(height * 0.1, height * 0.9);
    baseSize[i] = random(90, 220); // 错落的大小
    breathOffset[i] = random(0, TWO_PI); // 错开呼吸节奏
    typeRand[i] = random(1.0); // 随机样式分类

    // 随机分配色盘颜色（青蓝、琥珀金、灰白）
    float r = random(1);
    if (r < 0.45) circleColor[i] = c_teal;
    else if (r < 0.85) circleColor[i] = c_amber;
    else circleColor[i] = c_white;
  }

  thread("fetchWeatherData");
  lastFetchTime = millis();
}

void draw() {
  // 1. 数据驱动与呼吸参数
  if (millis() - lastFetchTime > fetchInterval && !isFetching) {
    lastFetchTime = millis();
    thread("fetchWeatherData");
  }

  realHumidity = learn(realHumidity, targetHumidity, 0.02);
  timeStep += 0.005;
  breathPhase += 0.025;

  background(c_dark); // #2B2421 沉稳高级底色

  // 【数据控制】：湿度决定当前天空中苏醒活化出来的圆圈数量
  int activeCircles = (int)map(realHumidity, 30, 95, 4, maxCircles);
  activeCircles = constrain(activeCircles, 4, maxCircles);

  // 湿度同时决定每个圆内部横条纹的密集程度
  float lineSpacing = map(realHumidity, 30, 95, 14, 6); // 湿度越高，条纹越密
  lineSpacing = constrain(lineSpacing, 6, 14);

  // 2. 绘制仿图样式的圆群
  for (int i = 0; i < activeCircles; i++) {
    // 计算每个圆独立的深呼吸缩放
    float individualBreath = (sin(breathPhase + breathOffset[i]) + 1.0) / 2.0;
    float currentRadius = (baseSize[i] / 2.0) * map(individualBreath, 0, 1, 0.93, 1.07);

    // 随水波产生的幽微位移
    float xWobble = sin(timeStep + i) * 6;
    float yWobble = cos(timeStep * 0.8 + i) * 6;

    pushMatrix();
    translate(cx[i] + xWobble, cy[i] + yWobble);

    // 设置基础颜色与呼吸透明度
    int col = circleColor[i];
    float alpha = map(individualBreath, 0, 1, 130, 240);
    stroke(col, alpha);

    // 算法核心：通过在圆的边界内进行正弦不规则划线，完美复刻图中的“不规则手工斑驳感”
    float strokeW = map(baseSize[i], 90, 220, 2.5, 5.0); // 大圆粗线，小圆细线
    strokeWeight(strokeW);
    noFill();

    // 遍历圆的纵向跨度，逐行绘制横条纹
    for (float y = -currentRadius; y <= currentRadius; y += lineSpacing) {
      // 纯几何计算：算出当前 Y 高度下，圆的完美水平半弦长
      float halfChord = sqrt(currentRadius * currentRadius - y * y);

      // 引入柏林噪声 noise 产生类似图中“手工敲击/油墨印刷”的斑驳锯齿边缘
      float edgeNoiseLeft = map(noise(y * 0.05, timeStep * 0.1), 0, 1, -8, 8);
      float edgeNoiseRight = map(noise(y * 0.05 + 50, timeStep * 0.1), 0, 1, -8, 8);

      float xStart = -halfChord + edgeNoiseLeft;
      float xEnd = halfChord + edgeNoiseRight;

      // 分类仿制图中的特殊构图：
      if (typeRand[i] < 0.45) {
        // 样式 A：半边错位圆（参考图中左侧和中部的墨绿圆）
        if (y < 0) {
          // 上半边向左微移
          line(xStart - 8, y, 0, y);
          line(0 + 8, y, xEnd + 8, y);
        } else {
          // 下半边正常或向右微移
          line(xStart, y, xEnd, y);
        }
      } else if (typeRand[i] < 0.8) {
        // 样式 B：带有明显疏密对比、半镂空的现代感圆（参考图中顶部的圆）
        if (int(y / lineSpacing) % 2 == 0) {
          line(xStart, y, 0, y); // 间歇性右半边镂空
        } else {
          line(xStart, y, xEnd, y);
        }
      } else {
        // 样式 C：经典饱满的横纹圆
        line(xStart, y, xEnd, y);
      }
    }
    popMatrix();
  }

  // ==========================================
  // 3. 极简品牌标签（完美融于新图形风格）
  // ==========================================
  textFont(createFont("SansSerif", 11));
  fill(c_white, 160);
  textAlign(LEFT, TOP);
  text("COLUMBIA CIRCLE NAVY CLUB", 50, 45);

  // 湿度水汽感应进度条
  stroke(c_teal, 60);
  strokeWeight(1);
  line(50, 68, 200, 68);
  stroke(c_teal, 200);
  strokeWeight(2);
  line(50, 68, 50 + (150 * (realHumidity / 100.0)), 68);

  fill(c_amber, 200);
  text("HUMIDITY ECO-VISUALIZATION  |  " + nf(realHumidity, 2, 1) + "% RH", 50, 76);
}

float learn(float current, float target, float speed) {
  return current + (target - current) * speed;
}

// 后台异步获取真实天气湿度
void fetchWeatherData() {
  isFetching = true;
  try {
    URL url = new URL(apiUrl);
    HttpURLConnection conn = (HttpURLConnection) url.openConnection();
    conn.setRequestMethod("GET");
    conn.setConnectTimeout(4000);

    if (conn.getResponseCode() == 200) {
      BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
      StringBuilder response = new StringBuilder();
      String inputLine;
      while ((inputLine = in.readLine()) != null) response.append(inputLine);
      in.close();

      JSONObject json = parseJSONObject(response.toString());
      if (json != null) {
        JSONObject hourly = json.getJSONObject("hourly");
        if (hourly != null) {
          JSONArray humidityArray = hourly.getJSONArray("relativehumidity_2m");
          if (humidityArray != null && humidityArray.size() > 0) {
            targetHumidity = humidityArray.getFloat(0);
          }
        }
      }
    }
  }
  catch (Exception e) {
    // 保持静默运行
  }
  finally {
    isFetching = false;
  }
}
