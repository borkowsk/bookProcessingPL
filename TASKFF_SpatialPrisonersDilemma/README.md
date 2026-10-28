# "SPATIAL PRIZONERS DILEMMA" w PROCESSINGU

## Założenia modelu

Mamy wykonać taki model symulacyjny:

- Agenci rozmieszczeni w przestrzeni komórkowej
- Agenci grają z losowo wybranymi sąsiadami (sąsiedztwo Moore) 
  w dylemat więźnia
- Przy obustronnej współpracy zyskują energie, przy jednostronnej 
  zdradzie zdradzający zyskuje energie kosztem zdrodzonego a przy 
  obustronej zdradzie obaj tracą energię.
- Nie mają żadnej pamięci, w szczególności nie pamiętają z kim grali 
  poprzednio
- Są dwie albo więcej strategii: jedna klasa zawsze współpracuje, 
  druga zawsze zdradza, możliwe inne klasy zdradzaja z pewnym 
  prawdopodobieństwem.
- Agenci mogą migrować, jeśli w sąsiedztwie maja puste pole.
- Agenci mogą się rozmnażać jeśli mają dosyć energii i puste pole. 
  Przekazują strategie potomkowi.
- Dodatkową "wisienka" jest możliwość włączenia wpływu społecznego 
  Nowaka-Latane do przekazywania strategii (ilośc energii agenta jako 
  jego   siła przekonywania).
- CELEM MODELU JEST USTALENIE, KTÓRA STRATEGIA WYGRA W DANYCH WARUNKACH
  (będzie na stałe dominować) I W JAKIEJ STRUKTURZE PRZESTRZENNEJ.
  
## Tło naukowe

Model ten wpisuje się w bardzo znany i bogaty nurt badań z pogranicza 
fizyki statystycznej, biologii ewolucyjnej i informatyki, znany jako 
przestrzenna ewolucyjna teoria gier (Spatial Evolutionary Game Theory) 
a w szczególności przestrzenny dylemat więźnia 
(Spatial Prisoner's Dilemma – SPD).

Oto kluczowe kamienie milowe i autorzy, którzy badali bardzo podobne 
systemy:  

### 1. Fundament: Nowak i May (1992)

Pionierami w tej dziedzinie byli **Martin Nowak i Robert May**, którzy w 1992 
roku opublikowali w *Nature* przełomowy artykuł zatytułowany 
*„Evolutionary games and spatial chaos”*.

* Pokazali oni, że nawet najprostsze, pamięciowo ubogie strategie (
  czysta kooperacja i czysta zdrada) na siatce komórkowej z sąsiedztwem Moore'a 
  potrafią prowadzić do przetrwania kooperacji.
* W ich modelu agenci nie migrowali, ale dziedziczyli strategie od najlepiej 
  zarabiających sąsiadów w kolejnych rundach. Zamiast chaotycznej dominacji 
  jednej strony, na ekranie pojawiały się fascynujące, kalejdoskopowe struktury 
  przestrzenne (tzw. chaos przestrzenny).

### 2. Dodanie migracji i dynamiki populacji (Energia / Narodziny / Śmierć)

Wprowadzenie **migracji**, **energii** (jako akumulacji zysków) oraz 
**rozmnażania** zmienia model z czystego automatu komórkowego na tzw. 
*lattice-gas cellular automata* z teorią gier lub modele typu *
birth-death with mobility*.

* **Dirk Helbing** oraz **György Szabó i Attila Szolnoki** to czołowi badacze 
(głównie z kręgu fizyki statystycznej), którzy przez ostatnie 20–30 lat 
opublikowali setki prac o wpływie mobilności (migracji) na ewolucję kooperacji.
* Badano m. in. modele, w których agenci poruszają się po wolnych polach siatki, 
gromadzą energię z interakcji, a po przekroczeniu progu energii dzielą się 
(rozmnażają), zaś przy zerowej energii giną.


## Bibliografia
Oto wyselekcjonowana lista kluczowych pozycji bibliograficznych, które bezpośrednio 
dotykają zagadnień z tego modelu (przestrzenny dylemat więźnia, brak pamięci, 
proste strategie, migracja oraz dynamika narodzin/śmierci i energii).

---

### 1. Klasyczne fundamenty (Początki teorii)

* **Nowak, M. A., & May, R. M. (1992).** *Evolutionary games and spatial chaos.* **Nature**, 359(6390), 826–829.
	* *Dlaczego warto:* Absolutny klasyk, od którego wszystko się zaczęło. Pokazuje, jak proste strategie
	 (AllC vs. AllD) na siatce komórkowej z sąsiedztwem Moore'a generują złożone struktury przestrzenne
	 (tzw. chaos przestrzenny) i pozwalają kooperacji przetrwać bez pamięci.


* **Nowak, M. A., & May, R. M. (1993).** *The spatial dilemmas of evolution.* **International Journal of Bifurcation and Chaos**, 3(01), 35–78.
	* *Dlaczego warto:* Obszerniejsze rozwinięcie założeń z artykułu w *Nature*, zawierające 
	dokładniejszą analizę matematyczną i wizualizacje falowych struktur przestrzennych.


### 2. Wpływ migracji i mobilności agentów

* **Helbing, D., & Yu, W. (2009).** *The outbreak of cooperation among mobile agents under evolutionary pressure.* **Proceedings of the National Academy of Sciences (PNAS)**, 106(10), 3680–3685.
	* *Dlaczego warto:* Kluczowa pozycja badająca to, co dzieje się, gdy agenci 
	**potrafią się poruszać (migrować)** po siatce. Autorzy pokazują, jak mobilność może zarówno 
	stymulować kooperację (dzięki ucieczce od pasożytów), jak i ją niszczyć 
	(gdy ruch zbytnio miesza populację).

* **Vainstein, M. H., Silva, A. T. C., & Arenzon, J. J. (2007).** *Does mobility promote cooperation?* **Journal of Theoretical Biology**, 244(4), 722–728.
	* *Dlaczego warto:* Bardzo bliska temu modelowi praca łącząca dylemat więźnia na siatce
 	z ruchem agentów (gaz kratowy / lattice gas) i lokalną akumulacją zysków.


### 3. Kompleksowe kompendia wiedzy (Fizyka statystyczna i ewolucja)

* **Szabó, G., & Fáth, G. (2007).** *Evolutionary games on graphs: A review.* **Physics Reports**, 446(4–6), 97–216.
	* *Dlaczego warto:* „Biblia” dla każdego, kto modeluje gry ewolucyjne na siatkach i grafach z perspektywy 
	fizyki statystycznej. Znajdziesz tu szczegółowy przegląd tego, jak zasady aktualizacji stanów 
	(odpowiedniki użytej tu energii, narodzin i śmierci) wpływają na dominację strategii.


* **Perc, M., Gomez-Gardenes, J., Szolnoki, A., Floria, L. M., & Moreno, Y. (2017).** *Statistical physics of human cooperation.* **Physics Reports**, 687, 1–51.
	* *Dlaczego warto:* Nowszy, niezwykle gruntowny przegląd stanu badań nad kooperacją 
	przestrzenną, uwzględniający współczesne trendy (w tym dynamikę migracyjną i 
	stochastyczne strategie).


## @date 2026-10-28 (utworzono)
### @authors W.Borkowski & Google Gemini
### @see https://github.com/borkowsk/bookProcessingPL

