function hrP = puls_piki(y, t, fs, tg)
% Jakub Sedziak
[~,locs] = findpeaks(y, 'MinPeakDistance', round(0.33*fs), 'MinPeakProminence', 0.5*std(y));
d = 0.5*(y(locs-1)-y(locs+1)) ./ (y(locs-1)-2*y(locs)+y(locs+1));
tp = t(locs) + d/fs;
hr = 60./diff(tp); th = tp(2:end);
ok = hr>=40 & hr<=180;
mm = movmedian(hr,5);
mg = median(hr(ok));
ok = ok & abs(hr-mm)./mm <= 0.2 & abs(hr-mg)/mg <= 0.3;
tv = th(ok); hv = hr(ok);
hrP = interp1(tv, hv, tg, 'linear', NaN);
luki = find(diff(tv) > 3);
for q = luki'
    hrP(tg>tv(q) & tg<tv(q+1)) = NaN;
end
end
