% Jakub Sedziak
clear; close all; clc;
load('dane.mat');
NFFT = 32768;
baza = struct('fd',0.5, 'fg',5, 'typ','IIR', 'n',4, 'T',10, 'qmin',0.5);
warianty = {
    'fd',    {0.3, 0.5, 0.8};
    'fg',    {3, 5, 8};
    'filtr', {{'IIR',2}, {'IIR',4}, {'IIR',6}, {'FIR',750}};
    'T',     {5, 10, 20, 30};
    'qmin',  {0.3, 0.4, 0.5, 0.6, 0.7}};
opis = {'Dolna częstotliwość graniczna [Hz]', 'Górna częstotliwość graniczna [Hz]', ...
        'Filtr (IIR: n prototypu, FIR: rząd)', 'Długość okna FFT [s]', 'Próg jakości q_{min}'};

W = struct('param',{},'etyk',{},'R',{});
for w = 1:size(warianty,1)
    nazwa = warianty{w,1}; vals = warianty{w,2}; nv = numel(vals);
    R = zeros(nv,8); et = cell(1,nv);
    fprintf('\n%s\n', opis{w});
    fprintf('Wartość     | vs PULSE  piki: MAE RMSE pokr | FFT+Q: MAE RMSE pokr | vs EKG MAE: piki FFT+Q\n');
    for v = 1:nv
        c = baza;
        if strcmp(nazwa,'filtr')
            c.typ = vals{v}{1}; c.n = vals{v}{2}; et{v} = sprintf('%s %d', c.typ, c.n);
        else
            c.(nazwa) = vals{v}; et{v} = num2str(vals{v});
        end
        R(v,:) = ocena(D, fs, c, NFFT);
        fprintf('%-11s | %18.2f %5.2f %5.1f | %10.2f %5.2f %5.1f | %10.2f %5.2f\n', et{v}, R(v,:));
    end
    W(w).param = nazwa; W(w).etyk = et; W(w).R = R;
end
save('wyniki_parametry.mat','W','baza');

figure('Name','Wpływ parametrów', 'Position',[100 100 1000 900]);
for w = 1:numel(W)
    nv = numel(W(w).etyk);
    subplot(3,2,w);
    plot(1:nv, W(w).R(:,1), '-o', 1:nv, W(w).R(:,4), '-s', 'LineWidth', 1.2);
    xticks(1:nv); xticklabels(W(w).etyk); xlim([0.5 nv+0.5]); grid on;
    xlabel(opis{w}); ylabel('MAE vs PULSE [bpm]'); legend('piki','FFT+Q','Location','best');
end
if ~exist('results','dir'), mkdir('results'); end
exportgraphics(gcf, fullfile('results','krok6_parametry.png'), 'Resolution', 200);

function r = ocena(D, fs, c, NFFT)
    n = numel(D); m = zeros(n,8);
    for i = 1:n
        y  = filtr_ppg(D(i).x, fs, c.fd, c.fg, c.typ, c.n);
        hp = puls_piki(y, D(i).t, fs, D(i).tg);
        hf = puls_fft(y, fs, c.T, NFFT, c.qmin, D(i).tg);
        [m(i,1), m(i,2), m(i,3)] = bledy(hp, D(i).pulse);
        [m(i,4), m(i,5), m(i,6)] = bledy(hf, D(i).pulse);
        m(i,7) = bledy(hp, D(i).hr);
        m(i,8) = bledy(hf, D(i).hr);
    end
    r = mean(m,1);
end
