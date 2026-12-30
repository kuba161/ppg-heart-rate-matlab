# Wyznaczanie częstości pulsu z sygnału PPG (MATLAB)

Projekt z przedmiotu **Przetwarzanie sygnałów** (Politechnika Warszawska, Wydział Elektryczny).
Puls wyznaczam z optycznego sygnału fotopletyzmograficznego (PPG) dwiema metodami cyfrowego
przetwarzania sygnałów i porównuję je z pomiarem z monitora oraz z HR z EKG.

**Status:** w trakcie – gotowe kroki 1–7 z 8 (cały łańcuch przetwarzania działa dla 10 pacjentów).

## Metody

1. **Filtracja pasmowa 0,5–5 Hz** – filtr Butterwortha (IIR, rząd 8, postać SOS) oraz FIR rzędu 750 dla porównania, `filtfilt` (faza zerowa).
2. **Metoda pików** – `findpeaks`, interpolacja paraboliczna wierzchołka, odrzucanie błędnych odstępów (reguły mediany), brak interpolacji przez luki > 3 s.
3. **Metoda FFT** – okno Hanninga 10 s przesuwane co 1 s, uzupełnianie zerami (NFFT = 32768), szukanie prążka w paśmie 0,7–3 Hz, HR = 60 · f<sub>p</sub>.
4. **Kryterium jakości widma Q** – udział mocy wokół prążka (±2/T) w mocy całego pasma; okna z Q < 0,5 są odrzucane.

## Wyniki (stan po kroku 5)

Średni błąd bezwzględny (MAE) dla 10 pacjentów, liczony na wspólnych chwilach obu metod:

| Referencja | Metoda pików | FFT + kryterium Q |
| --- | --- | --- |
| PULSE z monitora | 1,07 bpm | 0,84 bpm |
| HR z EKG | 0,95 bpm | 0,65 bpm |

Każda metoda na własnym pokryciu względem PULSE:

| Metoda | MAE [bpm] | RMSE [bpm] | Pokrycie [%] |
| --- | --- | --- | --- |
| Metoda pików | 1,09 | 1,60 | 98,2 |
| FFT bez kryterium jakości | 1,23 | 3,21 | 97,9 |
| FFT + kryterium Q | 0,85 | 1,21 | 96,4 |

Najważniejsze obserwacje:

- FFT bez kryterium jakości zawsze zwraca jakąś wartość – przy długich artefaktach są to grube błędy (np. 42 bpm = dolna granica pasma). Kryterium Q zmniejsza RMSE z 3,21 do 1,21 bpm.
- Obie metody są średnio bliżej HR z EKG niż pulsu z monitora, który jest uśredniany i zaokrąglany do 1 bpm.
- Przy nieregularnych pobudzeniach puls z PPG jest niższy niż HR z EKG – część pobudzeń nie daje fali tętna (deficyt tętna).

## Struktura repozytorium

```
├── krok1_analiza.m      wczytanie danych, analiza wstępna, zapis dane.mat
├── krok2_filtracja.m    filtry IIR i FIR, charakterystyki, sygnał i widmo przed/po filtracji
├── krok3_piki.m         metoda pików (wersja 2)
├── krok3_piki_v1.m      metoda pików – wersja 1 (przed usprawnieniami, do porównania)
├── krok4_fft.m          metoda FFT w oknie przesuwnym, spektrogramy
├── krok5_porownanie.m   FFT z kryterium jakości Q, porównanie z PULSE i HR z EKG
├── krok6_parametry.m    badanie wpływu parametrów filtru, okna FFT i progu Q na błąd
├── krok7_zestawienie.m  tabela zbiorcza i wykres MAE dla 10 nagrań (piki, FFT+Q 10 s i 20 s)
├── wykresy_sprawozdanie.m  rysunki 1–9 do sprawozdania (korzysta z dane.mat po krokach 1–3)
│
│   Funkcje używane w krokach 6 i 7 oraz w wykresy_sprawozdanie.m:
├── filtr_ppg.m          filtracja pasmowa sygnału PPG (IIR lub FIR)
├── puls_piki.m          puls metodą pików
├── puls_fft.m           puls metodą FFT z kryterium jakości Q (zwraca też Q i środki okien tc)
├── bledy.m              MAE, RMSE i pokrycie względem referencji
│
├── data/                pliki CSV z bazy BIDMC (nie są w repozytorium – patrz data/README.md)
├── results/             wykresy (PNG) i tabela zbiorcza (CSV), m.in.:
│   ├── krok7_tabela_zbiorcza.csv   MAE, RMSE i pokrycie dla każdego nagrania oraz średnie
│   ├── krok7_mae_pacjenci.png      MAE względem PULSE i HR z EKG dla każdego nagrania
│   └── rys01_*.png … rys09_*.png   rysunki do sprawozdania (opis w results/README.md)
└── docs/                konspekt i raporty (PDF)
```

## Uruchomienie

1. Pobierz dane według instrukcji w [`data/README.md`](data/README.md).
2. W MATLAB-ie ustaw folder repozytorium jako bieżący (Current Folder).
3. Uruchom skrypty po kolei: `krok1_analiza` → `krok2_filtracja` → `krok3_piki` → `krok4_fft` → `krok5_porownanie` → `krok6_parametry` → `krok7_zestawienie`.
   Kroki 1–5 zapisują wyniki do `dane.mat`, z którego korzystają następne; kroki 6 i 7 zapisują wyniki do osobnych plików `.mat` oraz do `results/`.

Wymagania: MATLAB z **Signal Processing Toolbox**.

## Dane

Pimentel M.A.F. i in., „Towards a Robust Estimation of Respiratory Rate from Pulse Oximeters”,
IEEE Transactions on Biomedical Engineering, 64(8), s. 1914–1923, 2016.
[BIDMC PPG and Respiration Dataset v1.0.0](https://physionet.org/content/bidmc/1.0.0/), PhysioNet,
licencja Open Data Commons Attribution v1.0.

## Autor

Jakub Sedziak – Elektrotechnika, Politechnika Warszawska

Kod udostępniony na licencji MIT (patrz [`LICENSE`](LICENSE)).
