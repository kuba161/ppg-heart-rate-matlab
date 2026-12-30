function [hrF, Q, tc] = puls_fft(y, fs, T, NFFT, qmin, tg)
% Jakub Sedziak
N = round(T*fs);
w = hann(N);
f = (0:NFFT-1)'*fs/NFFT;
b = f>=0.7 & f<=3;
fb = f(b);
st = 1:fs:numel(y)-N+1;
h = zeros(numel(st),1); Q = h;
for q = 1:numel(st)
    s = y(st(q):st(q)+N-1);
    Y = abs(fft((s-mean(s)).*w, NFFT));
    P = Y(b).^2;
    [~,im] = max(P);
    h(q) = 60*fb(im);
    Q(q) = sum(P(abs(fb-fb(im)) <= 2/T)) / sum(P);
    if Q(q) < qmin
        h(q) = NaN;
    end
end
tc = (st' - 1 + N/2)/fs;
hrF = interp1(tc, h, tg, 'linear', NaN);
end
