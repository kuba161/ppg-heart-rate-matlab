% Jakub Sedziak
clear; close all; clc;
load('dane.mat');
pac = 1:10;
sel = [7 9 4 10];
t0 = [60 60 335 145];
fd = 0.5; fg = 5;
[z,p,kz] = butter(4, [fd fg]/(fs/2), 'bandpass');
[sos,g] = zp2sos(z,p,kz);
NF = 750;
bF = fir1(NF, [fd fg]/(fs/2), 'bandpass');

for i = pac
    D(i).x = D(i).ppg - mean(D(i).ppg);
    D(i).yI = filtfilt(sos, g, D(i).x);
    D(i).yF = filtfilt(bF, 1, D(i).x);
end
save('dane.mat','D','fs','sel');

[HI,f] = freqz(sos, 8192, fs); HI = HI*g;
HF = freqz(bF, 1, 8192, fs);
figure('Name','Charakterystyki filtrów');
subplot(2,1,1); plot(f,20*log10(abs(HI)), f,20*log10(abs(HF)));
xlim([0 10]); ylim([-80 5]); grid on;
xlabel('f [Hz]'); ylabel('|H| [dB]'); legend('IIR Butterworth','FIR'); title('Charakterystyka amplitudowa');
subplot(2,1,2); plot(f,unwrap(angle(HI)), f,unwrap(angle(HF)));
xlim([0 10]); grid on;
xlabel('f [Hz]'); ylabel('\phi [rad]'); legend('IIR Butterworth','FIR'); title('Charakterystyka fazowa');

figure('Name','Sygnał przed i po filtracji');
for j = 1:4
    i = sel(j); t = D(i).t; m = t>=t0(j) & t<t0(j)+10;
    subplot(4,1,j); plot(t(m),D(i).x(m), t(m),D(i).yI(m), t(m),D(i).yF(m));
    title(sprintf('bidmc\\_%02d',i)); xlabel('t [s]'); legend('przed','IIR','FIR');
end

figure('Name','Widmo przed i po filtracji');
for j = 1:4
    i = sel(j); L = numel(D(i).x); f2 = (0:L-1)*fs/L;
    X = abs(fft(D(i).x))/L; Y = abs(fft(D(i).yI))/L;
    subplot(4,1,j); plot(f2,X, f2,Y); xlim([0 10]);
    title(sprintf('bidmc\\_%02d',i)); xlabel('f [Hz]'); legend('przed','po IIR');
end
