% Jakub Sedziak
clear; close all; clc;
load('dane.mat');
pac = 1:10;
t0 = [60 60 335 145];
kp = 0.5;
fprintf('Pac  Piki  Odrzucone  Pokrycie[%%]  MAE_PULSE[bpm]\n');
for i = pac
    y = D(i).yI; t = D(i).t;
    [~,locs] = findpeaks(y, 'MinPeakDistance', round(0.33*fs), 'MinPeakProminence', kp*std(y));
    d = 0.5*(y(locs-1)-y(locs+1)) ./ (y(locs-1)-2*y(locs)+y(locs+1));
    tp = t(locs) + d/fs;
    hr = 60./diff(tp); th = tp(2:end);
    ok = hr>=40 & hr<=180;
    mm = movmedian(hr,5);
    mg = median(hr(ok));
    ok = ok & abs(hr-mm)./mm <= 0.2 & abs(hr-mg)/mg <= 0.3;
    tv = th(ok); hv = hr(ok);
    tg = (0:numel(D(i).pulse)-1)';
    hrP = interp1(tv, hv, tg, 'linear', NaN);
    luki = find(diff(tv) > 3);
    for q = luki'
        hrP(tg>tv(q) & tg<tv(q+1)) = NaN;
    end
    D(i).locs = locs; D(i).tg = tg; D(i).hrP = hrP;
    pk = 100*mean(~isnan(hrP));
    e = mean(abs(hrP - D(i).pulse),'omitnan');
    fprintf('%02d   %4d   %4d       %5.1f        %5.2f\n', i, numel(locs), sum(~ok), pk, e);
end
save('dane.mat','D','fs','sel');

figure('Name','Wykryte piki');
for j = 1:4
    i = sel(j); t = D(i).t; m = t>=t0(j) & t<t0(j)+10;
    lp = D(i).locs(t(D(i).locs)>=t0(j) & t(D(i).locs)<t0(j)+10);
    subplot(4,1,j); plot(t(m), D(i).yI(m)); hold on;
    plot(t(lp), D(i).yI(lp), 'rv', 'MarkerFaceColor','r'); hold off;
    title(sprintf('bidmc\\_%02d',i)); xlabel('t [s]');
end

figure('Name','Puls - metoda pików');
for j = 1:4
    i = sel(j);
    subplot(4,1,j); plot(D(i).tg, D(i).pulse, D(i).tg, D(i).hrP);
    title(sprintf('bidmc\\_%02d',i)); xlabel('t [s]'); ylabel('HR [bpm]'); legend('PULSE','piki');
end
