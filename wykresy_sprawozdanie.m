% Jakub Sedziak
% Generuje wszystkie rysunki do sprawozdania w konfiguracji końcowej i zapisuje je do results/.
clear; close all; clc;
load('dane.mat');
pac = 1:10;
sel = [7 9 4 10];
t0  = [60 60 335 145];
fd = 0.5; fg = 5; n = 4; NF = 750; qmin = 0.5; T = 10; NFFT = 32768;
out = 'results';
if ~exist(out,'dir'), mkdir(out); end
zapisz = @(nazwa) exportgraphics(gcf, fullfile(out, nazwa), 'Resolution', 200);
nz = @(i) sprintf('Nagranie %02d', i);

for i = pac
    D(i).y  = filtr_ppg(D(i).x, fs, fd, fg, 'IIR', n);
    D(i).yF = filtr_ppg(D(i).x, fs, fd, fg, 'FIR', NF);
    D(i).hrP = puls_piki(D(i).y, D(i).t, fs, D(i).tg);
    [D(i).hrF, D(i).Q, D(i).tc] = puls_fft(D(i).y, fs, T, NFFT, qmin, D(i).tg);
end

% Rys. 1 - przebiegi wszystkich nagrań
figure('Color','w','Position',[50 50 1100 950]);
tiledlayout(5,2,'TileSpacing','compact','Padding','compact');
for i = pac
    nexttile; plot(D(i).t, D(i).ppg); xlim([0 D(i).t(end)]); grid on;
    title(nz(i)); xlabel('t [s]'); ylabel('PPG [j.u.]');
end
zapisz('rys01_przebiegi_nagran.png');

% Rys. 2 - widma wszystkich nagrań
figure('Color','w','Position',[50 50 1100 950]);
tiledlayout(5,2,'TileSpacing','compact','Padding','compact');
for i = pac
    x = D(i).x; L = numel(x); f = (0:L-1)*fs/L; X = abs(fft(x))/L;
    nexttile; plot(f, X); xlim([0 5]); grid on;
    title(nz(i)); xlabel('f [Hz]'); ylabel('|X(f)|');
end
zapisz('rys02_widma_nagran.png');

% Rys. 3 - charakterystyki filtrów
[z,p,kz] = butter(n, [fd fg]/(fs/2), 'bandpass'); [sos,g] = zp2sos(z,p,kz);
bF = fir1(NF, [fd fg]/(fs/2), 'bandpass');
[HI,f] = freqz(sos, 8192, fs); HI = HI*g;
HF = freqz(bF, 1, 8192, fs);
figure('Color','w','Position',[50 50 1000 650]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; plot(f,20*log10(abs(HI)), f,20*log10(abs(HF)), 'LineWidth',1.1);
xlim([0 10]); ylim([-80 5]); grid on; xlabel('f [Hz]'); ylabel('|H(f)| [dB]');
title('Charakterystyka amplitudowa');
legend('IIR Butterworth (rząd 8)','FIR (rząd 750)','Location','northoutside','Orientation','horizontal');
nexttile; plot(f,unwrap(angle(HI)), f,unwrap(angle(HF)), 'LineWidth',1.1);
xlim([0 10]); grid on; xlabel('f [Hz]'); ylabel('\phi(f) [rad]');
title('Charakterystyka fazowa (jedno przejście filtru)');
zapisz('rys03_charakterystyki_filtrow.png');

% Rys. 4 - sygnał przed i po filtracji
figure('Color','w','Position',[50 50 1000 900]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
for j = 1:4
    i = sel(j); t = D(i).t; m = t>=t0(j) & t<t0(j)+10;
    nexttile; plot(t(m),D(i).x(m), t(m),D(i).y(m), t(m),D(i).yF(m), 'LineWidth',1);
    grid on; title(nz(i)); xlabel('t [s]'); ylabel('PPG [j.u.]');
    if j == 1, legend('przed filtracją','IIR','FIR','Location','northoutside','Orientation','horizontal'); end
end
zapisz('rys04_sygnal_przed_po_filtracji.png');

% Rys. 5 - widmo przed i po filtracji
figure('Color','w','Position',[50 50 1000 900]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
for j = 1:4
    i = sel(j); L = numel(D(i).x); f = (0:L-1)*fs/L;
    nexttile; plot(f, abs(fft(D(i).x))/L, f, abs(fft(D(i).y))/L);
    xlim([0 10]); grid on; title(nz(i)); xlabel('f [Hz]'); ylabel('|X(f)|');
    if j == 1, legend('przed filtracją','po filtracji IIR','Location','northoutside','Orientation','horizontal'); end
end
zapisz('rys05_widmo_przed_po_filtracji.png');

% Rys. 6 - wykryte piki
figure('Color','w','Position',[50 50 1000 900]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
for j = 1:4
    i = sel(j); t = D(i).t; y = D(i).y; m = t>=t0(j) & t<t0(j)+10;
    [~,locs] = findpeaks(y, 'MinPeakDistance', round(0.33*fs), 'MinPeakProminence', 0.5*std(y));
    lp = locs(t(locs)>=t0(j) & t(locs)<t0(j)+10);
    nexttile; plot(t(m), y(m)); hold on;
    plot(t(lp), y(lp), 'rv', 'MarkerFaceColor','r'); hold off;
    grid on; title(nz(i)); xlabel('t [s]'); ylabel('PPG [j.u.]');
end
zapisz('rys06_wykryte_piki.png');

% Rys. 7 - spektrogramy z wykrytym prążkiem
N = T*fs;
figure('Color','w','Position',[50 50 1000 900]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
for j = 1:4
    i = sel(j);
    [S,F,Tt] = spectrogram(D(i).y, hann(N), N-fs, NFFT, fs);
    SdB = 20*log10(abs(S)); mx = max(SdB(:));
    nexttile; imagesc(Tt, F, SdB); axis xy; ylim([0 5]); caxis([mx-60 mx]);
    cb = colorbar; cb.Label.String = 'dB'; hold on;
    plot(D(i).tg, D(i).hrF/60, 'w', 'LineWidth', 1.2); hold off;
    title(nz(i)); xlabel('t [s]'); ylabel('f [Hz]');
end
zapisz('rys07_spektrogramy.png');

% Rys. 8 - wskaźnik jakości Q
figure('Color','w','Position',[50 50 1000 800]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
for j = 1:4
    i = sel(j);
    nexttile; plot(D(i).tc, D(i).Q); yline(qmin,'r--','LineWidth',1.2);
    ylim([0 1]); grid on; title(nz(i)); xlabel('t [s]'); ylabel('Q');
end
zapisz('rys08_wskaznik_Q.png');

% Rys. 9 - puls w czasie
figure('Color','w','Position',[50 50 1000 900]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
for j = 1:4
    i = sel(j);
    nexttile; plot(D(i).tg, D(i).pulse, D(i).tg, D(i).hr, D(i).tg, D(i).hrP, D(i).tg, D(i).hrF, 'LineWidth',1);
    grid on; title(nz(i)); xlabel('t [s]'); ylabel('HR [bpm]');
    if j == 1, legend('PULSE (monitor)','HR (EKG)','metoda pików','FFT+Q','Location','northoutside','Orientation','horizontal'); end
end
zapisz('rys09_puls_w_czasie.png');

fprintf('Zapisano 9 rysunków do folderu %s\n', out);
