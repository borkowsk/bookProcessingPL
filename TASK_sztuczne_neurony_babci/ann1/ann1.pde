/// Model "Neuronu babci"
/// @date 2026-12-15 (ostatnia modyfikacja)
/// @author GEMINI 
///   prompt 1: Będziemy w Processingu robić dydaktyczny model "Neuronów Babci"
///

int numFeatures = 4;
String[] featureNames = {
  "Siwe włosy",
  "Okulary",
  "Ciepły uśmiech",
  "Znajomy głos"
};

boolean[] active = {true, true, false, false};
float[] weights = {0.35, 0.25, 0.30, 0.35};
float threshold = 0.75;

float pulse = 0.0;

void setup() {
  size(820, 460);
  textFont(createFont("SansSerif", 14));
}

void draw() {
  background(22, 26, 34);

  float sum = 0;
  for (int i = 0; i < numFeatures; i++) {
    if (active[i]) {
      sum += weights[i];
    }
  }

  boolean fired = (sum >= threshold);
  if (fired) {
    pulse = (pulse + 0.04) % 1.0;
  } else {
    pulse = 0.0;
  }

  // Nagłówek
  fill(240);
  textSize(18);
  text("Model dydaktyczny: Neuron Babci (kodowanie lokalne)", 28, 34);
  textSize(13);
  fill(170, 180, 195);
  text("Kliknij cechy po lewej, aby testować próg aktywacji | Klawisz R: reset", 28, 56);

  float leftX = 200;
  float rightX = 560;
  float neuronY = 235;

  // Połączenia synaptyczne i impuls
  for (int i = 0; i < numFeatures; i++) {
    float fy = featureY(i);
    strokeWeight(active[i] ? 2 + weights[i] * 8 : 1);
    if (active[i]) {
      stroke(110, 210, 170);
    } else {
      stroke(70, 78, 92);
    }
    line(leftX + 22, fy, rightX - 52, neuronY);

    // Wędrujący impuls przy aktywnej cesze i zadziałaniu neuronu
    if (active[i] && fired) {
      float px = lerp(leftX + 22, rightX - 52, pulse);
      float py = lerp(fy, neuronY, pulse);
      noStroke();
      fill(255, 215, 90);
      ellipse(px, py, 10, 10);
    }

    // Węzeł cechy
    noStroke();
    fill(active[i] ? color(72, 185, 145) : color(52, 58, 70));
    ellipse(leftX, fy, 44, 44);

    fill(240);
    textAlign(RIGHT, CENTER);
    text(featureNames[i] + " (w=" + nf(weights[i], 1, 2) + ")", leftX - 32, fy);
  }

  // Neuron Babci
  float activationRatio = constrain(sum / threshold, 0, 1.3);
  float radius = 96 + (fired ? sin(frameCount * 0.25) * 6 : 0);

  noStroke();
  if (fired) {
    fill(255, 195, 65, 65);
    ellipse(rightX, neuronY, radius + 34, radius + 34);
    fill(255, 185, 50);
  } else {
    fill(65, 95, 140, map(activationRatio, 0, 1, 90, 220));
  }
  ellipse(rightX, neuronY, radius, radius);

  fill(255);
  textAlign(CENTER, CENTER);
  textSize(15);
  text("NEURON\nBABCI", rightX, neuronY - 8);
  textSize(12);
  text(fired ? "AKTYWNY!" : "Spoczynek", rightX, neuronY + 24);

  // Pasek pobudzenia i progu
  float barX = 450;
  float barY = 385;
  float barW = 240;
  float barH = 18;

  textAlign(LEFT, BASELINE);
  fill(220);
  textSize(13);
  text("Pobudzenie: " + nf(sum, 1, 2) + " / próg " + nf(threshold, 1, 2), barX, barY - 8);

  noStroke();
  fill(45, 52, 64);
  rect(barX, barY, barW, barH, 6);

  fill(fired ? color(255, 190, 55) : color(95, 165, 240));
  rect(barX, barY, min(barW, (sum / 1.3) * barW), barH, 6);

  // Linia progu
  float threshX = barX + (threshold / 1.3) * barW;
  stroke(245, 95, 95);
  strokeWeight(2);
  line(threshX, barY - 4, threshX, barY + barH + 4);
}

void mousePressed() {
  float leftX = 200;
  for (int i = 0; i < numFeatures; i++) {
    float fy = featureY(i);
    if (dist(mouseX, mouseY, leftX, fy) <= 24) {
      active[i] = !active[i];
    }
  }
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    for (int i = 0; i < numFeatures; i++) {
      active[i] = false;
    }
  }
}

float featureY(int i) {
  return 125 + i * 72;
}
