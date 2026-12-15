/// Model rozproszonego kodowania a la sieć Hopfielda.
/// @date 2026-12-15 (ostatnie modyfikacje)
/// @author GEMINI
///   prompt 4: Teraz trudniejsze zadanie. Cechy pozostają te same, ale model rozpoznania ma być atraktorowy, 
///             czyli coś w rodzaju sieci Hopfielda. Masz jakiś pomysł jak się do tego zabrać? 
///             Zwłaszcza jak informowac o rozpoznaniu... Chyba neurony wyjściowe i tak muszą zostać.
///   prompt 5: Rozumiem, że połączenia między neuronami policzysz ze wzoru dla sieci Hopfielda, na podstawie zestawu cech.
///   prompt 6: Zatem startujmy z tym kodem. Dodaj kilka schematycznych cech, tak żeby pojemność sieci była wystarczająca. 
///             Np. Babcia używa drutów lub szydełka, dziadek siedzi przed telewizorem, mama przygotowuje posiłki, 
///             tata rzadko jest w domu, brat zasypia do szkoły. Przy okazji będą to cechy dobre do odzyskiwania przez sieć.
///             Pamiętaj o komentarzach Doxygena i w ogóle nieco więcej komentuj, bo to już nie jest taki oczywisty program. 
///   prompt 7: Dodaj do tego szkicu w Processingu obliczanie i wykres funkcji energii sieci Hopfielda E = -0.5 * sum(w_ij * s_i * s_j) w czasie.
///   dialog: https://gemini.google.com/app/3905a273056d1d76?hl=pl
///
/// Jak działa rozpoznawanie w tym szkicu?
/// * Warstwa 18 cech ({-1, +1}): tworzy sieć rekurencyjną o wagach 
///   $w_{ij} = \frac{1}{P} \sum_{\mu=1}^{P} s_i^{(\mu)} s_j^{(\mu)}$ 
///   (z zerową przekątną $w_{ii} = 0$).
/// * Aktualizacja asynchroniczna krok po kroku: w każdym kroku losowany jest neuron cechy; 
///   liczy się jego pole lokalne $h_i = \sum_{j} w_{ij} s_j$ i ustawia nowy stan 
///   (+1 dla $h_i \ge 0$, -1 dla $h_i < 0$).
/// * 6 neuronów wyjściowych (osoby): liczą dopasowanie aktualnego wektora cech do każdego 
///   z 6 wzorców (w skali 0%–100%) oraz wskazują najbliższy wzorzec.
/// * Informacja o rozpoznaniu: na górze i przy neuronach wyjściowych widać, czy sieć jeszcze ewoluuje 
///   (Szukanie atraktora...), czy osiągnęła stabilny atraktor (Rozpoznano: ...), 
///   a na lewej kolumnie obwódką odróżniono cechy kliknięte przez użytkownika od tych, 
///   które dociągnęła sama sieć.
/// * Wykres historii energii w czasie:
///   - Przechowuje ostatnie 240 próbek energii 
///     (np. ArrayList<Float> energyHistory), rysuje linię z cieniowaniem 
///    pod spodem, oś zerową E = 0, wartość bieżącą oraz zmianę 
///    $\Delta E$ z ostatniego kroku.
/// * Klawisz N (pojedynczy krok) na pauzie pozwala teraz zobaczyć 
///   „schodkowy” spadek energii po każdym kliknięciu.

// Liczba cech wejściowych (zwiększona dla lepszej pojemności sieci atraktorowej)
final int NUM_FEATURES = 18;
// Liczba osób (wzorców / neuronów wyjściowych)
final int NUM_PERSONS = 6;

String[] featureNames = {
  "Siwe włosy",               // 0
  "Okulary",                  // 1
  "Ciepły uśmiech",           // 2
  "Wąsy / broda",             // 3
  "Niski wzrost",             // 4
  "Krawat / koszula",         // 5
  "Kucyk / długie włosy",     // 6
  "Plecak szkolny",           // 7
  "Mundur i torba",           // 8
  "Głęboki głos",             // 9
  "Druty lub szydełko",       // 10 (Babcia)
  "Siedzi przed telewizorem", // 11 (Dziadek)
  "Przygotowuje posiłki",      // 12 (Mama)
  "Rzadko jest w domu",       // 13 (Tata)
  "Zasypia do szkoły",        // 14 (Młodszy brat)
  "Przynosi listy i paczki",  // 15 (Pan listonosz)
  "Zna domowe historie",      // 16 (Babcia / Dziadek)
  "Spieszy się rano"          // 17 (Tata / Młodszy brat / Listonosz)
};

String[] personNames = {
  "Babcia",
  "Dziadek",
  "Tata",
  "Mama",
  "Młodszy brat",
  "Pan listonosz"
};

/**
 * Wzorce osób w zapisie zero-jedynkowym (0 = cecha nieobecna, 1 = cecha obecna).
 * Przed wyznaczeniem wag Hopfielda są przeliczane na stany bipolarne {-1, +1}.
 */
int[][] binaryPatterns = {
  // 0    1    2    3    4    5    6    7    8    9   10   11   12   13   14   15   16   17
  {  1,   1,   1,   0,   1,   0,   1,   0,   0,   0,   1,   0,   1,   0,   0,   0,   1,   0 }, // Babcia
  {  1,   1,   0,   1,   0,   1,   0,   0,   0,   1,   0,   1,   0,   0,   0,   0,   1,   0 }, // Dziadek
  {  0,   1,   0,   1,   0,   1,   0,   0,   0,   1,   0,   0,   0,   1,   0,   0,   0,   1 }, // Tata
  {  0,   1,   1,   0,   0,   0,   1,   0,   0,   0,   0,   0,   1,   0,   0,   0,   1,   0 }, // Mama
  {  0,   0,   1,   0,   1,   0,   0,   1,   0,   0,   0,   0,   0,   0,   1,   0,   0,   1 }, // Młodszy brat
  {  0,   0,   0,   1,   0,   0,   0,   0,   1,   1,   0,   0,   0,   0,   0,   1,   0,   1 }  // Pan listonosz
};

// Macierz wag połączeń między neuronami cech: w[i][j]
float[][] hopfieldWeights = new float[NUM_FEATURES][NUM_FEATURES];

// Bipolarne wzorce zapamiętane przez sieć: patternsBipolar[osoba][cecha] w {-1, +1}
int[][] patternsBipolar = new int[NUM_PERSONS][NUM_FEATURES];

// Aktualny stan sieci (bipolarny: -1 lub +1) oraz informacja, które cechy zadał użytkownik
int[] stateBipolar = new int[NUM_FEATURES];
boolean[] userPinned = new boolean[NUM_FEATURES];

// Dopasowanie (0.0 .. 1.0) każdego neuronu wyjściowego do aktualnego stanu cech
float[] matchScores = new float[NUM_PERSONS];

// Historia funkcji energii sieci Hopfielda w czasie
ArrayList<Float> energyHistory = new ArrayList<Float>();
final int MAX_ENERGY_HISTORY = 240; // Maksymalna liczba próbek na wykresie
float currentEnergy = 0.0;          // Bieżąca wartość funkcji energii E
float lastDeltaEnergy = 0.0;        // Zmiana energii w ostatnim kroku (dE)

// Parametry dynamiki i rozpoznania
boolean autoRun = true;
int stepCounter = 0;
int stepsWithoutChange = 0;
final int CONVERGENCE_STEPS = 25;
int bestPersonIdx = -1;
float bestMatchScore = 0.0;
final float RECOGNITION_THRESHOLD = 0.72;

/**
 * @brief Inicjalizuje okno, czcionkę, wzorce bipolarne, macierz wag Hopfielda oraz wykres energii.
 */
void setup() {
  size(1080, 740);
  textFont(createFont("SansSerif", 12));
  frameRate(60);

  // 1. Konwersja wzorców {0, 1} -> {-1, +1}
  for (int p = 0; p < NUM_PERSONS; p++) {
    for (int f = 0; f < NUM_FEATURES; f++) {
      patternsBipolar[p][f] = toBipolar(binaryPatterns[p][f]);
    }
  }

  // 2. Wyznaczenie wag Hopfielda (reguła Hebba dla stanów bipolarnych)
  computeHopfieldWeights();

  // 3. Ustawienie przykładowego niepełnego wejścia (fragment wzorca Babci)
  resetNetworkToEmpty();
  setFeatureActive(10, true, true); // Druty lub szydełko
  setFeatureActive(0,  true, true); // Siwe włosy
  evaluateOutputNeurons();
}

/**
 * @brief Główna pętla programu: aktualizuje stan sieci, rejestruje energię i rysuje interfejs.
 */
void draw() {
  background(18, 22, 30);

  if (autoRun) {
    for (int k = 0; k < 2; k++) {
      stepHopfieldAsync();
    }
  }

  evaluateOutputNeurons();

  drawHeader();
  drawFeatureColumn();
  drawOutputNeuronsColumn();
  drawEnergyPlot();
  drawRecognitionBanner();
}

/**
 * @brief Przelicza wartość zero-jedynkową {0, 1} na stan bipolarny {-1, +1}.
 * @param bit Wartość wejściowa (0 lub 1).
 * @return -1 dla 0 oraz +1 dla 1.
 */
int toBipolar(int bit) {
  return (bit == 1) ? 1 : -1;
}

/**
 * @brief Oblicza symetryczną macierz wag sieci Hopfielda z wzorców bipolarnych.
 *
 * Wzór: w_ij = (1 / P) * sum_{mu=1..P} s_i^(mu) * s_j^(mu) dla i != j,
 * natomiast dla i == j waga wynosi 0.0 (brak połączeń zwrotnych z samym sobą).
 */
void computeHopfieldWeights() {
  for (int i = 0; i < NUM_FEATURES; i++) {
    for (int j = 0; j < NUM_FEATURES; j++) {
      if (i == j) {
        hopfieldWeights[i][j] = 0.0;
      } else {
        float sum = 0.0;
        for (int p = 0; p < NUM_PERSONS; p++) {
          sum += patternsBipolar[p][i] * patternsBipolar[p][j];
        }
        hopfieldWeights[i][j] = sum / (float) NUM_PERSONS;
      }
    }
  }
}

/**
 * @brief Oblicza bieżącą wartość funkcji energii sieci Hopfielda (funkcji Lapunowa).
 *
 * Wzór: E = -0.5 * sum_i sum_j (w_ij * s_i * s_j).
 * Podczas swobodnej asynchronicznej aktualizacji neuronów wartość E nigdy nie rośnie,
 * aż do osiągnięcia minimum lokalnego (atraktora).
 *
 * @return Aktualna energia stanu sieci.
 */
float computeHopfieldEnergy() {
  float doubleSum = 0.0;
  for (int i = 0; i < NUM_FEATURES; i++) {
    for (int j = 0; j < NUM_FEATURES; j++) {
      doubleSum += hopfieldWeights[i][j] * stateBipolar[i] * stateBipolar[j];
    }
  }
  return -0.5 * doubleSum;
}

/**
 * @brief Zapisuje bieżącą wartość energii do bufora historii wykresu i aktualizuje dE.
 */
void recordEnergySample() {
  float nextE = computeHopfieldEnergy();
  lastDeltaEnergy = nextE - currentEnergy;
  currentEnergy = nextE;

  energyHistory.add(currentEnergy);
  if (energyHistory.size() > MAX_ENERGY_HISTORY) {
    energyHistory.remove(0);
  }
}

/**
 * @brief Wykonuje pojedynczy asynchroniczny krok aktualizacji losowo wybranego neuronu cechy.
 * @return true, jeśli stan wybranego neuronu uległ zmianie; false w przeciwnym razie.
 */
boolean stepHopfieldAsync() {
  stepCounter++;
  int idx = int(random(NUM_FEATURES));

  float localField = 0.0;
  for (int j = 0; j < NUM_FEATURES; j++) {
    localField += hopfieldWeights[idx][j] * stateBipolar[j];
  }

  int newState = (localField >= 0.0) ? 1 : -1;
  boolean changed = (newState != stateBipolar[idx]);

  if (changed) {
    stateBipolar[idx] = newState;
    stepsWithoutChange = 0;
  } else {
    stepsWithoutChange++;
  }

  // Rejestrujemy energię po każdym kroku (widać zbieganie do minimum lokalnego)
  recordEnergySample();
  return changed;
}

/**
 * @brief Oblicza zgodność aktualnego wektora cech z każdym z 6 wzorców osób.
 */
void evaluateOutputNeurons() {
  bestPersonIdx = -1;
  bestMatchScore = -1.0;

  for (int p = 0; p < NUM_PERSONS; p++) {
    int matchingCount = 0;
    for (int f = 0; f < NUM_FEATURES; f++) {
      if (stateBipolar[f] == patternsBipolar[p][f]) {
        matchingCount++;
      }
    }
    matchScores[p] = matchingCount / (float) NUM_FEATURES;

    if (matchScores[p] > bestMatchScore) {
      bestMatchScore = matchScores[p];
      bestPersonIdx = p;
    }
  }
}

/**
 * @brief Ustawia stan wybranej cechy, zapisuje zmianę energii i resetuje licznik zbieżności.
 * @param f Indeks cechy w tablicy featureNames.
 * @param active True dla stanu +1 (obecna), false dla stanu -1 (nieobecna).
 * @param pinnedByUser True, jeśli stan ustawił bezpośrednio użytkownik kliknięciem.
 */
void setFeatureActive(int f, boolean active, boolean pinnedByUser) {
  if (f < 0 || f >= NUM_FEATURES) return;
  stateBipolar[f] = active ? 1 : -1;
  userPinned[f] = pinnedByUser;
  stepsWithoutChange = 0;
  // Ręczna ingerencja użytkownika dostarcza energii do układu — rejestrujemy skok na wykresie
  recordEnergySample();
}

/**
 * @brief Resetuje wszystkie cechy do stanu nieobecnego (-1), czyści liczniki i historię energii.
 */
void resetNetworkToEmpty() {
  for (int f = 0; f < NUM_FEATURES; f++) {
    stateBipolar[f] = -1;
    userPinned[f] = false;
  }
  stepCounter = 0;
  stepsWithoutChange = 0;
  energyHistory.clear();
  currentEnergy = computeHopfieldEnergy();
  lastDeltaEnergy = 0.0;
  energyHistory.add(currentEnergy);
}

/**
 * @brief Rysuje nagłówek oraz pasek sterowania i bieżącego stanu zbieżności sieci.
 */
void drawHeader() {
  fill(242);
  textAlign(LEFT, BASELINE);
  textSize(18);
  text("Model atraktorowy (sieć Hopfielda) z funkcją energii E(t)", 26, 30);

  textSize(12);
  fill(170, 182, 200);
  text("Kliknij cechę: przełącz (-1/+1) | [SPACJA] Pauza/Wznów | [N] 1 krok | [R] Wyczyść (-1)", 26, 50);

  boolean converged = (stepsWithoutChange >= CONVERGENCE_STEPS);
  String statusText = converged
    ? "STAN SIECI: ATRAKTOR STABILNY (minimum lokalne energii)"
    : (autoRun ? "STAN SIECI: SPADEK ENERGII / SZUKANIE ATRAKTORA..." : "STAN SIECI: PAUZA (użyj [N], aby wykonać 1 krok)");

  fill(converged ? color(115, 225, 165) : color(255, 205, 85));
  text(statusText + "   |   Kroki: " + stepCounter, 26, 70);
}

/**
 * @brief Rysuje lewą kolumnę 18 cech wraz z rozróżnieniem na cechy zadane i dociągnięte przez sieć.
 */
void drawFeatureColumn() {
  float colX = 215;

  fill(210);
  textAlign(LEFT, CENTER);
  textSize(13);
  text("Cechy sieci Hopfielda (stan -1 / +1)", 26, 94);

  for (int f = 0; f < NUM_FEATURES; f++) {
    float fy = featureY(f);
    boolean isPlus = (stateBipolar[f] == 1);

    noStroke();
    fill(isPlus ? color(72, 190, 145) : color(52, 58, 72));
    ellipse(colX, fy, 24, 24);

    if (userPinned[f]) {
      noFill();
      stroke(255, 220, 110);
      strokeWeight(2);
      ellipse(colX, fy, 30, 30);
    }

    textAlign(RIGHT, CENTER);
    fill(isPlus ? 250 : 175);
    textSize(12);
    String signLabel = isPlus ? "[+1]" : "[-1]";
    text(featureNames[f] + " " + signLabel, colX - 20, fy);

    if (!userPinned[f] && isPlus) {
      textAlign(LEFT, CENTER);
      fill(130, 215, 255);
      textSize(10);
      text("dociągnięte", colX + 20, fy);
    }
  }
}

/**
 * @brief Rysuje prawą kolumnę 6 neuronów wyjściowych (osób) oraz paski dopasowania do wzorców.
 */
void drawOutputNeuronsColumn() {
  float neuronX = 560;
  boolean converged = (stepsWithoutChange >= CONVERGENCE_STEPS);

  fill(210);
  textAlign(LEFT, CENTER);
  textSize(13);
  text("Neurony wyjściowe (zgodność ze wzorcem osoby)", neuronX - 35, 94);

  for (int p = 0; p < NUM_PERSONS; p++) {
    float py = personY(p);
    float score = matchScores[p];
    boolean isTopMatch = (p == bestPersonIdx) && (score >= RECOGNITION_THRESHOLD);

    stroke(isTopMatch ? color(255, 195, 65, 210) : color(95, 120, 155, int(40 + score * 140)));
    strokeWeight(1 + score * 5);
    line(360, featureY(min(NUM_FEATURES - 1, p * 3 + 1)), neuronX - 34, py);

    noStroke();
    if (isTopMatch && converged) {
      fill(255, 190, 55, 65);
      ellipse(neuronX, py, 78, 78);
      fill(255, 185, 50);
    } else if (isTopMatch) {
      fill(115, 195, 255);
    } else {
      fill(58, 68, 84);
    }
    ellipse(neuronX, py, 54, 54);

    fill(isTopMatch && converged ? 25 : 245);
    textAlign(CENTER, CENTER);
    textSize(11);
    text(nf(score * 100.0, 0, 0) + "%", neuronX, py);

    float barX = neuronX + 42;
    float barY = py + 3;
    float barW = 240;
    float barH = 11;

    textAlign(LEFT, BASELINE);
    fill(isTopMatch ? color(255, 215, 95) : 230);
    textSize(14);
    text(personNames[p], barX, py - 4);

    noStroke();
    fill(42, 48, 60);
    rect(barX, barY, barW, barH, 4);

    fill(isTopMatch ? color(255, 190, 55) : color(95, 165, 240));
    rect(barX, barY, barW * constrain(score, 0, 1), barH, 4);

    float threshX = barX + RECOGNITION_THRESHOLD * barW;
    stroke(245, 95, 95);
    strokeWeight(2);
    line(threshX, barY - 3, threshX, barY + barH + 3);
  }
}

/**
 * @brief Rysuje wykres funkcji energii sieci Hopfielda E = -0.5 * sum(w_ij * s_i * s_j) w czasie.
 */
void drawEnergyPlot() {
  float boxX = 525;
  float boxY = 485;
  float boxW = 525;
  float boxH = 152;

  // Tło panelu wykresu
  noStroke();
  fill(26, 31, 42);
  rect(boxX, boxY, boxW, boxH, 8);

  // Nagłówek wykresu z bieżącą wartością E oraz zmianą dE
  textAlign(LEFT, TOP);
  textSize(12);
  fill(225);
  text("Energia sieci Hopfielda: E = -0.5 * sum(w_ij * s_i * s_j)", boxX + 14, boxY + 10);

  textAlign(RIGHT, TOP);
  String deltaStr = (lastDeltaEnergy > 0.0001 ? "+" : "") + nf(lastDeltaEnergy, 1, 2);
  fill(lastDeltaEnergy > 0.0001 ? color(255, 120, 120) : color(115, 225, 165));
  text("E = " + nf(currentEnergy, 1, 2) + "   (dE = " + deltaStr + ")", boxX + boxW - 14, boxY + 10);

  // Obszar właściwy wykresu
  float plotX = boxX + 46;
  float plotY = boxY + 34;
  float plotW = boxW - 62;
  float plotH = boxH - 52;

  noStroke();
  fill(18, 22, 30);
  rect(plotX, plotY, plotW, plotH, 4);

  // Automatyczny zakres pionowy z bezpiecznym marginesem i uwzględnieniem zera
  float minE = -40.0;
  float maxE = 5.0;
  for (float e : energyHistory) {
    if (e < minE) minE = e - 4.0;
    if (e > maxE) maxE = e + 4.0;
  }

  // Linia odniesienia E = 0
  float zeroY = map(0.0, minE, maxE, plotY + plotH, plotY);
  if (zeroY >= plotY && zeroY <= plotY + plotH) {
    stroke(80, 92, 112);
    strokeWeight(1);
    line(plotX, zeroY, plotX + plotW, zeroY);
    fill(140, 152, 172);
    textAlign(RIGHT, CENTER);
    textSize(10);
    text("0", plotX - 6, zeroY);
  }

  // Etykiety skrajnych wartości osi Y
  fill(140, 152, 172);
  textAlign(RIGHT, TOP);
  textSize(10);
  text(nf(maxE, 0, 0), plotX - 6, plotY);
  textAlign(RIGHT, BOTTOM);
  text(nf(minE, 0, 0), plotX - 6, plotY + plotH);

  // Rysowanie krzywej energii
  if (energyHistory.size() > 1) {
    noFill();
    stroke(105, 205, 255);
    strokeWeight(2);
    beginShape();
    for (int i = 0; i < energyHistory.size(); i++) {
      float px = map(i, 0, MAX_ENERGY_HISTORY - 1, plotX, plotX + plotW);
      float py = map(energyHistory.get(i), minE, maxE, plotY + plotH, plotY);
      vertex(px, py);
    }
    endShape();

    // Kropka oznaczająca najnowszy punkt na wykresie
    int lastIdx = energyHistory.size() - 1;
    float lastX = map(lastIdx, 0, MAX_ENERGY_HISTORY - 1, plotX, plotX + plotW);
    float lastY = map(energyHistory.get(lastIdx), minE, maxE, plotY + plotH, plotY);
    noStroke();
    fill(255, 205, 85);
    ellipse(lastX, lastY, 7, 7);
  }
}

/**
 * @brief Rysuje dolny panel podsumowujący ostateczne rozpoznanie oraz legendę oznaczeń.
 */
void drawRecognitionBanner() {
  float boxX = 525;
  float boxY = 650;
  float boxW = 525;
  float boxH = 68;

  boolean converged = (stepsWithoutChange >= CONVERGENCE_STEPS);
  boolean confident = (bestPersonIdx != -1) && (bestMatchScore >= RECOGNITION_THRESHOLD);

  noStroke();
  fill(30, 36, 48);
  rect(boxX, boxY, boxW, boxH, 8);

  textAlign(LEFT, TOP);
  textSize(13);
  if (confident && converged) {
    fill(115, 225, 165);
    text("ROZPOZNANO WZORZEC: " + personNames[bestPersonIdx].toUpperCase() +
         " (" + nf(bestMatchScore * 100.0, 0, 1) + "% zgodności)", boxX + 14, boxY + 10);
  } else if (confident) {
    fill(130, 215, 255);
    text("Kandydat w trakcie zbiegania: " + personNames[bestPersonIdx] +
         " (" + nf(bestMatchScore * 100.0, 0, 1) + "%)", boxX + 14, boxY + 10);
  } else {
    fill(235, 155, 95);
    text("Brak pewnego rozpoznania (najbliżej: " +
         (bestPersonIdx != -1 ? personNames[bestPersonIdx] + " " + nf(bestMatchScore * 100.0, 0, 0) + "%" : "brak") + ")",
         boxX + 14, boxY + 10);
  }

  fill(175, 186, 204);
  textSize(11);
  text("Żółta obwódka = kliknięcie użytkownika (skok energii) | Niebieski napis = dociągnięte przez sieć",
       boxX + 14, boxY + 36);
}

/**
 * @brief Obsługuje kliknięcie myszą w kółko cechy, przełączając jej stan pomiędzy -1 i +1.
 */
void mousePressed() {
  float colX = 215;
  for (int f = 0; f < NUM_FEATURES; f++) {
    if (dist(mouseX, mouseY, colX, featureY(f)) <= 15) {
      boolean nextActive = (stateBipolar[f] != 1);
      setFeatureActive(f, nextActive, true);
      return;
    }
  }
}

/**
 * @brief Obsługuje skróty klawiszowe do sterowania symulacją sieci Hopfielda.
 */
void keyPressed() {
  if (key == ' ') {
    autoRun = !autoRun;
  } else if (key == 'n' || key == 'N') {
    autoRun = false;
    stepHopfieldAsync();
  } else if (key == 'r' || key == 'R') {
    resetNetworkToEmpty();
  }
}

/**
 * @brief Wyznacza współrzędną pionową (Y) węzła dla wskazanej cechy.
 * @param f Indeks cechy (0 .. NUM_FEATURES - 1).
 * @return Współrzędna Y środka węzła cechy w pikselach.
 */
float featureY(int f) {
  return 118 + f * 33;
}

/**
 * @brief Wyznacza współrzędną pionową (Y) neuronu wyjściowego dla wskazanej osoby.
 * @param p Indeks osoby (0 .. NUM_PERSONS - 1).
 * @return Współrzędna Y środka neuronu osoby w pikselach.
 */
float personY(int p) {
  return 125 + p * 60;
}


      
