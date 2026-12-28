% Jakub Sedziak
clear; close all; clc;
fs = 125;
pac = 1:10;
D = struct();
for k = pac
    S = readtable(fullfile('data', sprintf('bidmc_%02d_Signals.csv',k)),'VariableNamingRule','preserve');
    N = readtable(fullfile('data', sprintf('bidmc_%02d_Numerics.csv',k)),'VariableNamingRule','preserve');
    sn = strtrim(S.Properties.VariableNames);
    nn = strtrim(N.Properties.VariableNames);
    D(k).ppg = S{:,strcmp(sn,'PLETH')};
    D(k).pulse = N{:,strcmp(nn,'PULSE')};
    D(k).hr = N{:,strcmp(nn,'HR')};
    D(k).t = (0:numel(D(k).ppg)-1)'/fs;
end
save('dane.mat','D','fs');

fprintf('Pac  Czas[s]   NaN  PULSE[bpm]  HR[bpm]\n');
for k = pac
    fprintf('%02d   %6.1f  %4d   %6.1f    %6.1f\n', k, D(k).t(end), sum(isnan(D(k).ppg)), ...
        mean(D(k).pulse,'omitnan'), mean(D(k).hr,'omitnan'));
end

figure('Name','Całe nagrania');
for k = pac
    subplot(5,2,k); plot(D(k).t, D(k).ppg); xlim([0 D(k).t(end)]);
    title(sprintf('bidmc\\_%02d',k));
end
figure('Name','Fragmenty 10 s');
for k = pac
    i = D(k).t>=60 & D(k).t<70;
    subplot(5,2,k); plot(D(k).t(i), D(k).ppg(i));
    title(sprintf('bidmc\\_%02d',k));
end
figure('Name','Widma');
for k = pac
    x = D(k).ppg(~isnan(D(k).ppg)); x = x - mean(x);
    L = numel(x); X = abs(fft(x))/L; f = (0:L-1)*fs/L;
    subplot(5,2,k); plot(f, X); xlim([0 5]);
    title(sprintf('bidmc\\_%02d',k));
end
