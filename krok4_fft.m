% Jakub Sedziak
clear; close all; clc;
load('dane.mat');
pac = 1:10;
T = 10;
NFFT = 8192;
fprintf('Pac  Pokrycie[%%]  MAE_FFT[bpm]  MAE_piki[bpm]\n');
for i = pac
    [hrF, tc] = hr_fft(D(i).yI, fs, T, NFFT);
    D(i).hrF = interp1(tc, hrF, D(i).tg, 'linear', NaN);
    pk = 100*mean(~isnan(D(i).hrF));
    eF = mean(abs(D(i).hrF - D(i).pulse),'omitnan');
    eP = mean(abs(D(i).hrP - D(i).pulse),'omitnan');
    fprintf('%02d     %5.1f        %5.2f         %5.2f\n', i, pk, eF, eP);
end
save('dane.mat','D','fs','sel');

N = T*fs;
figure('Name','Spektrogramy');
for j = 1:4
    i = sel(j);
    [S,F,Tt] = spectrogram(D(i).yI, hann(N), N-fs, NFFT, fs);
    [hrF, tc] = hr_fft(D(i).yI, fs, T, NFFT);
    subplot(4,1,j); imagesc(Tt, F, 20*log10(abs(S))); axis xy; ylim([0 5]); colorbar; hold on;
    plot(tc, hrF/60, 'w', 'LineWidth', 1); hold off;
    title(sprintf('bidmc\\_%02d',i)); xlabel('t [s]'); ylabel('f [Hz]');
end

figure('Name','Puls - porównanie metod');
for j = 1:4
    i = sel(j);
    subplot(4,1,j); plot(D(i).tg, D(i).pulse, D(i).tg, D(i).hrP, D(i).tg, D(i).hrF);
    title(sprintf('bidmc\\_%02d',i)); xlabel('t [s]'); ylabel('HR [bpm]'); legend('PULSE','piki','FFT');
end

function [hr, tc] = hr_fft(y, fs, T, NFFT)
    N = round(T*fs);
    w = hann(N);
    f = (0:NFFT-1)'*fs/NFFT;
    b = f>=0.7 & f<=3;
    fb = f(b);
    st = 1:fs:numel(y)-N+1;
    hr = zeros(numel(st),1);
    for q = 1:numel(st)
        s = y(st(q):st(q)+N-1);
        Y = abs(fft((s-mean(s)).*w, NFFT));
        [~,im] = max(Y(b));
        hr(q) = 60*fb(im);
    end
    tc = (st' - 1 + N/2)/fs;
end
