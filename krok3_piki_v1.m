% Jakub Sedziak
% Metoda pików - wersja 1 (przed usprawnieniami), tylko do porównania z wersją 2.
% Nie zapisuje wyników do dane.mat.
clear; close all; clc;
load('dane.mat');
pac = 1:10;
kp = 0.5;
fprintf('Wersja 1 metody pików\n');
fprintf('Pac  Piki  Odrzucone  MAE_PULSE[bpm]\n');
for i = pac
    y = D(i).yI; t = D(i).t;
    [~,locs] = findpeaks(y, 'MinPeakDistance', round(0.33*fs), 'MinPeakProminence', kp*std(y));
    tp = t(locs);
    hr = 60./diff(tp); th = tp(2:end);
    ok = hr>=40 & hr<=180;
    mm = movmedian(hr,5);
    ok = ok & abs(hr-mm)./mm <= 0.2;
    tg = (0:numel(D(i).pulse)-1)';
    hrP = interp1(th(ok), hr(ok), tg, 'linear', NaN);
    e = mean(abs(hrP - D(i).pulse),'omitnan');
    fprintf('%02d   %4d   %4d       %5.2f\n', i, numel(locs), sum(~ok), e);
end
