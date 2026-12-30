# Wyniki

Wykresy wyeksportowane z MATLAB-a (PNG) dla kolejnych etapów projektu.
Tam, gdzie pokazano czterech pacjentów, są to nagrania 07, 09, 04 i 10.

| Krok | Plik | Zawartość |
| --- | --- | --- |
| 1 | [krok1_1_cale_nagrania.png](krok1_1_cale_nagrania.png) | całe nagrania PPG, pacjenci 01–10 |
| 1 | [krok1_2_fragmenty_10_s.png](krok1_2_fragmenty_10_s.png) | fragmenty 10 s sygnału PPG |
| 1 | [krok1_3_widma.png](krok1_3_widma.png) | widma amplitudowe całych nagrań |
| 2 | [krok2_1_charakterystyki_filtrow.png](krok2_1_charakterystyki_filtrow.png) | charakterystyki amplitudowe i fazowe filtrów IIR i FIR |
| 2 | [krok2_2_sygnal_przed_i_po_filtracji.png](krok2_2_sygnal_przed_i_po_filtracji.png) | sygnał przed i po filtracji |
| 2 | [krok2_3_widmo_przed_i_po_filtracji.png](krok2_3_widmo_przed_i_po_filtracji.png) | widmo przed i po filtracji |
| 3 | [krok3_1_wykryte_piki.png](krok3_1_wykryte_piki.png) | piki wykryte w sygnale po filtracji |
| 3 | [krok3_2_puls_metoda_pikow.png](krok3_2_puls_metoda_pikow.png) | puls z metody pików na tle PULSE |
| 4 | [krok4_1_spektrogramy.png](krok4_1_spektrogramy.png) | spektrogramy z wyznaczoną częstotliwością pulsu (biała linia) |
| 4 | [krok4_2_puls_porownanie_metod.png](krok4_2_puls_porownanie_metod.png) | puls z metody pików i FFT na tle PULSE |
| 5 | [krok5_1_puls_w_czasie_porownanie.png](krok5_1_puls_w_czasie_porownanie.png) | piki i FFT+Q na tle PULSE i HR z EKG |
| 5 | [krok5_2_wskaznik_jakosci_q.png](krok5_2_wskaznik_jakosci_q.png) | wskaźnik jakości Q z progiem 0,5 |
| 6 | [krok6_parametry.png](krok6_parametry.png) | wpływ parametrów filtru, długości okna FFT i progu Q na MAE względem PULSE (średnia dla 10 pacjentów) |
| 7 | [krok7_tabela_zbiorcza.csv](krok7_tabela_zbiorcza.csv) | tabela zbiorcza: MAE, RMSE i pokrycie dla każdego nagrania oraz średnie |
| 7 | [krok7_mae_pacjenci.png](krok7_mae_pacjenci.png) | MAE względem PULSE i HR z EKG dla każdego nagrania |

Rysunki do sprawozdania (skrypt `wykresy_sprawozdanie.m`, okno FFT 10 s, próg Q 0,5):

| Rysunek | Plik | Zawartość |
| --- | --- | --- |
| 1 | [rys01_przebiegi_nagran.png](rys01_przebiegi_nagran.png) | przebiegi PPG wszystkich 10 nagrań |
| 2 | [rys02_widma_nagran.png](rys02_widma_nagran.png) | widma amplitudowe wszystkich 10 nagrań |
| 3 | [rys03_charakterystyki_filtrow.png](rys03_charakterystyki_filtrow.png) | charakterystyki amplitudowe i fazowe filtrów IIR i FIR |
| 4 | [rys04_sygnal_przed_po_filtracji.png](rys04_sygnal_przed_po_filtracji.png) | sygnał przed i po filtracji IIR i FIR |
| 5 | [rys05_widmo_przed_po_filtracji.png](rys05_widmo_przed_po_filtracji.png) | widmo przed i po filtracji IIR |
| 6 | [rys06_wykryte_piki.png](rys06_wykryte_piki.png) | piki wykryte w sygnale po filtracji |
| 7 | [rys07_spektrogramy.png](rys07_spektrogramy.png) | spektrogramy z wyznaczoną częstotliwością pulsu (biała linia) |
| 8 | [rys08_wskaznik_Q.png](rys08_wskaznik_Q.png) | wskaźnik jakości Q z progiem 0,5 |
| 9 | [rys09_puls_w_czasie.png](rys09_puls_w_czasie.png) | piki i FFT+Q na tle PULSE i HR z EKG |
