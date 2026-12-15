/// Model neuronów lokalnych ("Neurony babci")
/// @date 2026-12-15 (ostatnia modyfikacja)
/// @author GEMINI 
///   prompt 1: Będziemy w Processingu robić dydaktyczny model "Neuronów Babci"
///   prompt 2: Dobrze, tylko chciałbym mieć więcej cech i kilka wyjść. 
///             Nie tylko babcia, ale też dziadek, tata, mama, młodszy brat, pan listonosz.
///

String[] featureNames = {
  "Siwe włosy",
  "Okulary",
  "Ciepły uśmiech",
  "Wąsy / broda",
  "Niski wzrost",
  "Krawat / koszula",
  "Kucyk / długie włosy",
  "Plecak szkolny",
  "Mundur i torba",
  "Głęboki głos"
};

String[] personNames = {
  "Babcia",
  "Dziadek",
  "Tata",
  "Mama",
  "Młodszy brat",
  "Pan listonosz"
};

// Macierz wag: [osoba][cecha]
float[][] weights = {
  // Siwe, Okul, Uśm,  Wąsy, Niski, Kraw, DłWł, Plec, Mund, Głos
  { 0.35, 0.25, 0.30, 0.00, 0.15, 0.00, 0.10, 0.00, 0.00, 0.00 }, // Babcia
  { 0.35, 0.25, 0.15, 0.30, 0.00, 0.05, 0.00, 0.00, 0.00, 0.20 }, // Dziadek
  { 0.00, 0.15, 0.15, 0.25, 0.00, 0.30, 0.00, 0.00, 0.00, 0.30 }, // Tata
  { 0.00, 0.10, 0.25, 0.00, 0.00, 0.10, 0.35, 0.00, 0.00, 0.00 }, // Mama
  { 0.00, 0.00, 0.20, 0.00, 0.35, 0.00, 0.00, 0.40, 0.00, 0.00 }, // Młodszy brat
  { 0.05, 0.10, 0.15, 0.15, 0.00, 0.00, 0.00, 0.00, 0.50, 0.20 }  // Pan listonosz
};

boolean[] activeFeatures;
float threshold = 0.70;
boolean winnerTakesAll = false;
int inspectedPerson = -1; // -1 = brak wyróżnienia konkretnej osoby
float pulse = 0;

void setup() {
  size(980, 620);
  textFont(createFont("SansSerif", 13));
  activeFeatures = new boolean[featureNames.length];
  // Przykładowy stan startowy
  activeFeatures[0] = true; // Siwe włosy
  activeFeatures[1] = true; // Okulary
  activeFeatures[2] = true; // Ciepły uśmiech
}

void draw() {
  background(20, 24, 32);
  pulse = (pulse + 0.03) % 1.0;

  int numF = featureNames.length;
  int numP = personNames.length;

  float[] sums = new float[numP];
  int bestIdx = -1;
  float bestVal = -1;

  for (int p = 0; p < numP; p++) {
    float s = 0;
    for (int f = 0; f < numF; f++) {
      if (activeFeatures[f]) {
        s += weights[p][f];
      }
    }
    sums[p] = s;
    if (s >= threshold && s > bestVal) {
      bestVal = s;
      bestIdx = p;
    }
  }

  // Sprawdzenie, czy mysz jest nad którąś osobą (podgląd połączeń)
  int hoveredPerson = -1;
  for (int p = 0; p < numP; p++) {
    float py = personY(p);
    if (dist(mouseX, mouseY, 720, py) <= 34) {
      hoveredPerson = p;
    }
  }
  int focusP = (hoveredPerson != -1) ? hoveredPerson : inspectedPerson;

  // Nagłówek
  fill(242);
  textAlign(LEFT, BASELINE);
  textSize(18);
  text("Wielowyjściowy model neuronów lokalnych (6 osób, 10 cech)", 28, 32);
  textSize(12);
  fill(165, 176, 192);
  String modeLabel = winnerTakesAll ? "Zwycięzca bierze wszystko (WTA)" : "Niezależne progi (" + nf(threshold, 1, 2) + ")";
  text("Kliknij cechę: wł./wył. | Kliknij lub najedź na osobę: podgląd wag | [C] Tryb: " + modeLabel + " | [R] Reset", 28, 52);

  float leftX = 210;
  float rightX = 720;

  // Rysowanie połączeń synaptycznych
  for (int p = 0; p < numP; p++) {
    boolean pFired = winnerTakesAll ? (p == bestIdx) : (sums[p] >= threshold);
    float py = personY(p);

    for (int f = 0; f < numF; f++) {
      float w = weights[p][f];
      if (w <= 0.01) continue; // Pomijamy zerowe wagi dla przejrzystości

      // Jeśli użytkownik wybrał osobę do podglądu, przygaszamy pozostałe
      if (focusP != -1 && focusP != p) {
        stroke(60, 68, 82, 35);
        strokeWeight(1);
      } else if (activeFeatures[f]) {
        stroke(pFired ? color(255, 195, 65, 220) : color(95, 205, 165, 180));
        strokeWeight(1.5 + w * 9);
      } else {
        stroke(90, 102, 122, focusP == p ? 140 : 55);
        strokeWeight(1 + w * 4);
      }

      float fy = featureY(f);
      line(leftX + 18, fy, rightX - 34, py);

      // Impuls dla aktywnej cechy i aktywnego neuronu
      if (activeFeatures[f] && pFired && (focusP == -1 || focusP == p)) {
        float ix = lerp(leftX + 18, rightX - 34, pulse);
        float iy = lerp(fy, py, pulse);
        noStroke();
        fill(255, 230, 120);
        ellipse(ix, iy, 7, 7);
      }
    }
  }

  // Rysowanie lewej kolumny (Cechy)
  for (int f = 0; f < numF; f++) {
    float fy = featureY(f);
    noStroke();
    fill(activeFeatures[f] ? color(72, 190, 145) : color(50, 56, 68));
    ellipse(leftX, fy, 34, 34);

    // Jeśli podglądamy konkretną osobę, pokazujemy wagę tej cechy dla niej
    textAlign(RIGHT, CENTER);
    fill(activeFeatures[f] ? 250 : 185);
    textSize(13);
    String label = featureNames[f];
    if (focusP != -1) {
      label += "  [" + nf(weights[focusP][f], 1, 2) + "]";
    }
    text(label, leftX - 24, fy);
  }

  // Rysowanie prawej kolumny (Neurony wyjściowe - Osoby)
  for (int p = 0; p < numP; p++) {
    float py = personY(p);
    boolean fired = winnerTakesAll ? (p == bestIdx) : (sums[p] >= threshold);
    float ratio = constrain(sums[p] / threshold, 0, 1.2);

    noStroke();
    if (fired) {
      fill(255, 190, 55, 65);
      ellipse(rightX, py, 84, 84);
      fill(255, 185, 50);
    } else {
      fill(65, 95, 145, map(ratio, 0, 1, 85, 220));
    }
    ellipse(rightX, py, 64, 64);

    // Obwódka wybranej do inspekcji osoby
    if (focusP == p) {
      noFill();
      stroke(130, 210, 255);
      strokeWeight(2);
      ellipse(rightX, py, 72, 72);
    }

    // Etykieta osoby i pasek pobudzenia obok
    textAlign(LEFT, CENTER);
    fill(fired ? color(255, 215, 95) : 235);
    textSize(14);
    text(personNames[p], rightX + 44, py - 10);

    // Mini pasek pobudzenia
    float bx = rightX + 44;
    float by = py + 6;
    float bw = 130;
    float bh = 10;

    noStroke();
    fill(42, 48, 60);
    rect(bx, by, bw, bh, 4);

    fill(fired ? color(255, 190, 55) : color(95, 165, 240));
    rect(bx, by, min(bw, (sums[p] / 1.2) * bw), bh, 4);

    // Znacznik progu
    float tx = bx + (threshold / 1.2) * bw;
    stroke(245, 95, 95);
    strokeWeight(2);
    line(tx, by - 3, tx, by + bh + 3);

    noStroke();
    fill(180);
    textSize(11);
    text(nf(sums[p], 1, 2), bx + bw + 8, py + 11);
  }
}

void mousePressed() {
  // Kliknięcie w cechę
  for (int f = 0; f < featureNames.length; f++) {
    if (dist(mouseX, mouseY, 210, featureY(f)) <= 20) {
      activeFeatures[f] = !activeFeatures[f];
      return;
    }
  }
  // Kliknięcie w neuron wyjściowy blokuje/odblokowuje podgląd jego wag
  for (int p = 0; p < personNames.length; p++) {
    if (dist(mouseX, mouseY, 720, personY(p)) <= 34) {
      inspectedPerson = (inspectedPerson == p) ? -1 : p;
      return;
    }
  }
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    for (int f = 0; f < activeFeatures.length; f++) activeFeatures[f] = false;
  } else if (key == 'c' || key == 'C') {
    winnerTakesAll = !winnerTakesAll;
  } else if (key == '+' || key == '=') {
    threshold = min(1.10, threshold + 0.05);
  } else if (key == '-') {
    threshold = max(0.20, threshold - 0.05);
  }
}

float featureY(int f) {
  return 95 + f * 50;
}

float personY(int p) {
  return 115 + p * 84;
}
