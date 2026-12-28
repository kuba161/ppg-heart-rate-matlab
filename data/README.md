# Dane

Pliki CSV nie są przechowywane w repozytorium. Pobierz je ręcznie z bazy
[BIDMC PPG and Respiration Dataset v1.0.0](https://physionet.org/content/bidmc/1.0.0/)
(katalog `bidmc_csv`) i umieść w tym folderze.

Potrzebne pliki (pacjenci 01–10):

- `bidmc_01_Signals.csv` … `bidmc_10_Signals.csv` – sygnały, kolumna `PLETH` to PPG (125 Hz)
- `bidmc_01_Numerics.csv` … `bidmc_10_Numerics.csv` – parametry z monitora: `PULSE` (puls z PPG) i `HR` (z EKG), 1 Hz

Serwer PhysioNet bywa wolny przy pojedynczym pobieraniu – najszybciej pobierać kilka plików naraz.

Dane udostępnione na licencji Open Data Commons Attribution License v1.0.
