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

// Liczba cech wejściowych (zwiększona względem poprzednich wersji dla lepszej pojemności)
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
  "Przygotowuje posiłki",     // 12 (Mama)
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
 * Wzorce wzorcowe osób w zapisie zero-jedynkowym (0 = cecha nieobecna, 1 = cecha obecna).
 * Przed wyznaczeniem wag Hopfielda są przeliczane na stany bipolarne {-1, +1}.
 * Kolejność cech odpowiada tablicy featureNames.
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

// Macierz wag połączeń między neuronami cech: w[i][j] (rozmiar NUM_FEATURES x NUM_FEATURES)
float[][] hopfieldWeights = new float[NUM_FEATURES][NUM_FEATURES];

// Bipolarne wzorce zapamiętane przez sieć: patternsBipolar[osoba][cecha] w {-1, +1}
int[][] patternsBipolar = new int[NUM_PERSONS][NUM_FEATURES];

// Aktualny stan sieci (bipolarny: -1 lub +1) oraz informacja, które cechy zadał użytkownik
int[] stateBipolar = new int[NUM_FEATURES];
boolean[] userPinned = new boolean[NUM_FEATURES];

// Dopasowanie (0.0 .. 1.0) każdego neuronu wyjściowego do aktualnego stanu cech
float[] matchScores = new float[NUM_PERSONS];

// Parametry dynamiki i rozpoznania
boolean autoRun = true;             // Czy sieć automatycznie wykonuje kroki aktualizacji
int stepCounter = 0;          // Licznik wykonanych kroków aktualizacji
int stepsWithoutChange = 0;   // Ile kolejnych kroków nie zmieniło żadnego neuronu
final int CONVERGENCE_STEPS = 25; // Po tylu krokach bez zmian uznajemy atraktor za stabilny
int bestPersonIdx = -1;       // Indeks najlepiej dopasowanej osoby
float bestMatchScore = 0.0;   // Najwyższy wynik dopasowania (0.0 .. 1.0)
final float RECOGNITION_THRESHOLD = 0.72; // Próg pewności uznania rozpoznania

/**
 * @brief Inicjalizuje okno, czcionkę, wzorce bipolarne, macierz wag Hopfielda oraz stan startowy.
 */
void setup() {
  size(1060, 680);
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

  // 3. Ustawienie przykładowego niepełnego wejścia (np. fragment wzorca Babci)
  resetNetworkToEmpty();
  setFeatureActive(10, true, true); // Druty lub szydełko (zadane przez użytkownika)
  setFeatureActive(0,  true, true); // Siwe włosy (zadane przez użytkownika)
  evaluateOutputNeurons();
}

/**
 * @brief Główna pętla programu: wykonuje kroki sieci atraktorowej, przelicza wyjścia i rysuje widok.
 */
void draw() {
  background(18, 22, 30);

  // Wykonujemy kilka mikro-kroków asynchronicznych na klatkę, aby zbieżność była płynna i szybka
  if (autoRun) {
    for (int k = 0; k < 2; k++) {
      stepHopfieldAsync();
    }
  }

  // Aktualizacja ocen 6 neuronów wyjściowych na podstawie bieżącego stanu cech
  evaluateOutputNeurons();

  drawHeader();
  drawFeatureColumn();
  drawOutputNeuronsColumn();
  drawRecognitionBanner();
}

/**
 * @brief Przelicza wzorce z {0, 1} na {-1, +1}, gdzie 0 staje się -1, a 1 pozostaje +1.
 * @param bit Wartość zero-jedynkowa (0 lub 1).
 * @return Stan bipolarny (-1 lub +1).
 */
int toBipolar(int bit) {
  return (bit == 1) ? 1 : -1;
}

/**
 * @brief Oblicza symetryczną macierz wag sieci Hopfielda z wzorców bipolarnych.
 *
 * Wzór: w_ij = (1 / P) * sum_{mu=1..P} s_i^(mu) * s_j^(mu) dla i != j,
 * a dla i == j waga wynosi 0.0 (brak samosprzężenia).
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
 * @brief Wykonuje pojedynczy asynchroniczny krok aktualizacji losowo wybranego neuronu cechy.
 *
 * Aktualizacja asynchroniczna zmniejsza ryzyko dwukrokowych oscylacji znanych z aktualizacji
 * synchronicznej i ułatwia osiągnięcie stabilnego atraktora.
 *
 * @return true, jeśli stan wybranego neuronu uległ zmianie; false w przeciwnym razie.
 */
boolean stepHopfieldAsync() {
  stepCounter++;
  int idx = int(random(NUM_FEATURES));

  // Pole lokalne (pobudzenie netto) neuronu idx od pozostałych neuronów cech
  float localField = 0.0;
  for (int j = 0; j < NUM_FEATURES; j++) {
    localField += hopfieldWeights[idx][j] * stateBipolar[j];
  }

  // Funkcja progowa bipolarna: >= 0 daje +1, < 0 daje -1
  int newState = (localField >= 0.0) ? 1 : -1;
  boolean changed = (newState != stateBipolar[idx]);

  if (changed) {
    stateBipolar[idx] = newState;
    stepsWithoutChange = 0;
  } else {
    stepsWithoutChange++;
  }

  return changed;
}

/**
 * @brief Oblicza zgodność aktualnego wektora cech z każdym z 6 wzorców osób.
 *
 * Dla każdej osoby liczy ułamek cech (0.0 .. 1.0), których bieżący stan bipolarny
 * zgadza się ze wzorcem tej osoby, a następnie wyznacza najlepszego kandydata.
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
 * @brief Ustawia stan wybranej cechy i opcjonalnie oznacza ją jako wskazaną przez użytkownika.
 * @param f Indeks cechy w tablicy featureNames.
 * @param active True dla stanu +1 (obecna), false dla stanu -1 (nieobecna).
 * @param pinnedByUser True, jeśli stan ustawił bezpośrednio użytkownik kliknięciem.
 */
void setFeatureActive(int f, boolean active, boolean pinnedByUser) {
  if (f < 0 || f >= NUM_FEATURES) return;
  stateBipolar[f] = active ? 1 : -1;
  userPinned[f] = pinnedByUser;
  // Każda ingerencja w stan sieci resetuje licznik stabilności atraktora
  stepsWithoutChange = 0;
}

/**
 * @brief Resetuje wszystkie cechy do stanu nieobecnego (-1) i zeruje liczniki kroków.
 */
void resetNetworkToEmpty() {
  for (int f = 0; f < NUM_FEATURES; f++) {
    stateBipolar[f] = -1;
    userPinned[f] = false;
  }
  stepCounter = 0;
  stepsWithoutChange = 0;
}

/**
 * @brief Rysuje nagłówek oraz pasek sterowania i bieżącego stanu zbieżności sieci.
 */
void drawHeader() {
  fill(242);
  textAlign(LEFT, BASELINE);
  textSize(18);
  text("Model atraktorowy (sieć Hopfielda): 18 cech {-1, +1} -> 6 neuronów wyjściowych", 26, 30);

  textSize(12);
  fill(170, 182, 200);
  text("Kliknij cechę: przełącz stan (-1/+1) | [SPACJA] Pauza/Wznów | [N] 1 krok | [R] Wyczyść (-1)", 26, 50);

  boolean converged = (stepsWithoutChange >= CONVERGENCE_STEPS);
  String statusText = converged
    ? "STAN SIEĆ: ATRaktor STABILNY (brak zmian przez " + stepsWithoutChange + " kroków)"
    : (autoRun ? "STAN SIECI: EWOLUCJA / SZUKANIE ATRAKTORA..." : "STAN SIECI: PAUZA");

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

    // Węzeł cechy: kolor zależy od stanu (+1 vs -1)
    noStroke();
    fill(isPlus ? color(72, 190, 145) : color(52, 58, 72));
    ellipse(colX, fy, 24, 24);

    // Jasna obwódka oznacza cechę bezpośrednio klikniętą przez użytkownika
    if (userPinned[f]) {
      noFill();
      stroke(255, 220, 110);
      strokeWeight(2);
      ellipse(colX, fy, 30, 30);
    }

    // Etykieta cechy i wartość bipolarna
    textAlign(RIGHT, CENTER);
    fill(isPlus ? 250 : 175);
    textSize(12);
    String signLabel = isPlus ? "[+1]" : "[-1]";
    text(featureNames[f] + " " + signLabel, colX - 20, fy);

    // Krótka informacja po prawej stronie kółka, jeśli sieć zmieniła cechę samodzielnie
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

    // Połączenie z obszaru cech do neuronu wyjściowego (grubość i jasność wg dopasowania)
    stroke(isTopMatch ? color(255, 195, 65, 210) : color(95, 120, 155, int(40 + score * 140)));
    strokeWeight(1 + score * 5);
    line(360, featureY(min(NUM_FEATURES - 1, p * 3 + 1)), neuronX - 34, py);

    // Neuron osoby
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
    ellipse(neuronX, py, 56, 56);

    fill(isTopMatch && converged ? 25 : 245);
    textAlign(CENTER, CENTER);
    textSize(11);
    text(nf(score * 100.0, 0, 0) + "%", neuronX, py);

    // Nazwa osoby i pasek podobieństwa
    float barX = neuronX + 42;
    float barY = py + 4;
    float barW = 220;
    float barH = 12;

    textAlign(LEFT, BASELINE);
    fill(isTopMatch ? color(255, 215, 95) : 230);
    textSize(14);
    text(personNames[p], barX, py - 4);

    noStroke();
    fill(42, 48, 60);
    rect(barX, barY, barW, barH, 4);

    fill(isTopMatch ? color(255, 190, 55) : color(95, 165, 240));
    rect(barX, barY, barW * constrain(score, 0, 1), barH, 4);

    // Znacznik progu pewności rozpoznania
    float threshX = barX + RECOGNITION_THRESHOLD * barW;
    stroke(245, 95, 95);
    strokeWeight(2);
    line(threshX, barY - 3, threshX, barY + barH + 3);
  }
}

/**
 * @brief Rysuje dolny panel podsumowujący ostateczne rozpoznanie oraz legendę oznaczeń.
 */
void drawRecognitionBanner() {
  float boxX = 525;
  float boxY = 585;
  float boxW = 505;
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
  text("Żółta obwódka = cecha zadana przez kliknięcie | Niebieski napis = cecha dociągnięta przez sieć",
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
    // Pojedynczy krok ręczny — wygodne do omawiania dynamiki na tablicy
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
  return 118 + f * 30;
}

/**
 * @brief Wyznacza współrzędną pionową (Y) neuronu wyjściowego dla wskazanej osoby.
 * @param p Indeks osoby (0 .. NUM_PERSONS - 1).
 * @return Współrzędna Y środka neuronu osoby w pikselach.
 */
float personY(int p) {
  return 135 + p * 72;
}
