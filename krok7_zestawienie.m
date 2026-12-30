% Jakub Sedziak
clear; close all; clc;
load('dane.mat');
pac = 1:10;
NFFT = 32768;
fd = 0.5; fg = 5; n = 4; qmin = 0.5;
Tw = [10 20];

R = zeros(numel(pac), 12);
for i = pac
    y  = filtr_ppg(D(i).x, fs, fd, fg, 'IIR', n);
    hp = puls_piki(y, D(i).t, fs, D(i).tg);
    [R(i,1), R(i,2), R(i,3)] = bledy(hp, D(i).pulse);
    R(i,4) = bledy(hp, D(i).hr);
    for k = 1:2
        hf = puls_fft(y, fs, Tw(k), NFFT, qmin, D(i).tg);
        c = 4*k;
        [R(i,c+1), R(i,c+2), R(i,c+3)] = bledy(hf, D(i).pulse);
        R(i,c+4) = bledy(hf, D(i).hr);
    end
end
Rs = [R; mean(R,1)];

fprintf('Konfiguracja: IIR n=%d, %.1f-%.0f Hz, qmin=%.1f\n', n, fd, fg, qmin);
fprintf('Nagr. |        piki: MAE RMSE pokr EKG |  FFT+Q 10 s: MAE RMSE pokr EKG |  FFT+Q 20 s: MAE RMSE pokr EKG\n');
for r = 1:size(Rs,1)
    if r <= numel(pac), et = sprintf('%02d', pac(r)); else, et = 'śr'; end
    fprintf('%-5s | %17.2f %4.2f %4.1f %4.2f | %16.2f %4.2f %4.1f %4.2f | %16.2f %4.2f %4.1f %4.2f\n', et, Rs(r,:));
end

nazwy = {'piki_MAE_PULSE','piki_RMSE_PULSE','piki_pokrycie','piki_MAE_EKG', ...
         'FFT10_MAE_PULSE','FFT10_RMSE_PULSE','FFT10_pokrycie','FFT10_MAE_EKG', ...
         'FFT20_MAE_PULSE','FFT20_RMSE_PULSE','FFT20_pokrycie','FFT20_MAE_EKG'};
tab = array2table(round(Rs,2), 'VariableNames', nazwy);
tab = addvars(tab, [compose('%02d', pac(:)); {'srednio'}], 'Before', 1, 'NewVariableNames', 'nagranie');
if ~exist('results','dir'), mkdir('results'); end
writetable(tab, fullfile('results','krok7_tabela_zbiorcza.csv'));
save('wyniki_koncowe.mat', 'R', 'tab');

figure('Name','MAE dla pacjentów', 'Position',[100 100 1000 650]);
subplot(2,1,1);
bar(pac, [R(:,1) R(:,5) R(:,9)]); grid on;
xlabel('Nagranie'); ylabel('MAE vs PULSE [bpm]');
legend('piki','FFT+Q 10 s','FFT+Q 20 s','Location','northoutside','Orientation','horizontal');
subplot(2,1,2);
bar(pac, [R(:,4) R(:,8) R(:,12)]); grid on;
xlabel('Nagranie'); ylabel('MAE vs HR EKG [bpm]');
legend('piki','FFT+Q 10 s','FFT+Q 20 s','Location','northoutside','Orientation','horizontal');
exportgraphics(gcf, fullfile('results','krok7_mae_pacjenci.png'), 'Resolution', 200);
