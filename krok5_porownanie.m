% Jakub Sedziak
clear; close all; clc;
load('dane.mat');
pac = 1:10;
T = 10; NFFT = 32768; qmin = 0.5;

fprintf('Porównanie z PULSE (każda metoda na własnym pokryciu)\n');
fprintf('Pac |  piki: MAE  RMSE  pokr |  FFT: MAE  RMSE  pokr | FFT+Q: MAE  RMSE  pokr | Q_med\n');
A = zeros(10,9);
for i = pac
    [hrF, tc, Q] = hr_fft(D(i).yI, fs, T, NFFT);
    hrF2 = hrF; hrF2(Q < qmin) = NaN;
    D(i).hrF  = interp1(tc, hrF,  D(i).tg, 'linear', NaN);
    D(i).hrF2 = interp1(tc, hrF2, D(i).tg, 'linear', NaN);
    D(i).Q = Q; D(i).tc = tc;
    [A(i,1),A(i,2),A(i,3)] = bledy(D(i).hrP,  D(i).pulse);
    [A(i,4),A(i,5),A(i,6)] = bledy(D(i).hrF,  D(i).pulse);
    [A(i,7),A(i,8),A(i,9)] = bledy(D(i).hrF2, D(i).pulse);
    fprintf('%02d  | %10.2f %5.2f %5.1f | %9.2f %5.2f %5.1f | %10.2f %5.2f %5.1f | %5.2f\n', i, A(i,:), median(Q));
end
fprintf('śr  | %10.2f %5.2f %5.1f | %9.2f %5.2f %5.1f | %10.2f %5.2f %5.1f |\n\n', mean(A));

fprintf('Porównanie na wspólnych chwilach (piki i FFT+Q)\n');
fprintf('Pac | vs PULSE: piki  FFT+Q | vs HR EKG: piki  FFT+Q | wspólne[%%]\n');
B = zeros(10,5);
for i = pac
    m = ~isnan(D(i).hrP) & ~isnan(D(i).hrF2) & ~isnan(D(i).pulse) & ~isnan(D(i).hr);
    B(i,1) = mean(abs(D(i).hrP(m)  - D(i).pulse(m)));
    B(i,2) = mean(abs(D(i).hrF2(m) - D(i).pulse(m)));
    B(i,3) = mean(abs(D(i).hrP(m)  - D(i).hr(m)));
    B(i,4) = mean(abs(D(i).hrF2(m) - D(i).hr(m)));
    B(i,5) = 100*mean(m);
    fprintf('%02d  | %15.2f %6.2f | %15.2f %6.2f | %6.1f\n', i, B(i,:));
end
fprintf('śr  | %15.2f %6.2f | %15.2f %6.2f | %6.1f\n', mean(B));
save('dane.mat','D','fs','sel');

figure('Name','Puls w czasie - porównanie');
for j = 1:4
    i = sel(j);
    subplot(4,1,j);
    plot(D(i).tg, D(i).pulse, D(i).tg, D(i).hr, D(i).tg, D(i).hrP, D(i).tg, D(i).hrF2);
    title(sprintf('bidmc\\_%02d',i)); xlabel('t [s]'); ylabel('HR [bpm]');
    legend('PULSE','HR EKG','piki','FFT+Q');
end

figure('Name','Wskaźnik jakości Q');
for j = 1:4
    i = sel(j);
    subplot(4,1,j); plot(D(i).tc, D(i).Q); yline(qmin,'r--');
    title(sprintf('bidmc\\_%02d',i)); xlabel('t [s]'); ylabel('Q'); ylim([0 1]);
end

function [hr, tc, Q] = hr_fft(y, fs, T, NFFT)
    N = round(T*fs);
    w = hann(N);
    f = (0:NFFT-1)'*fs/NFFT;
    b = f>=0.7 & f<=3;
    fb = f(b);
    st = 1:fs:numel(y)-N+1;
    hr = zeros(numel(st),1); Q = hr;
    for q = 1:numel(st)
        s = y(st(q):st(q)+N-1);
        Y = abs(fft((s-mean(s)).*w, NFFT));
        P = Y(b).^2;
        [~,im] = max(P);
        hr(q) = 60*fb(im);
        Q(q) = sum(P(abs(fb-fb(im)) <= 2/T)) / sum(P);
    end
    tc = (st' - 1 + N/2)/fs;
end

function [mae, rmse, pk] = bledy(x, ref)
    m = ~isnan(x) & ~isnan(ref);
    e = x(m) - ref(m);
    mae = mean(abs(e));
    rmse = sqrt(mean(e.^2));
    pk = 100*mean(~isnan(x));
end
