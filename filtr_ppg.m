function y = filtr_ppg(x, fs, fd, fg, typ, n)
% Jakub Sedziak
switch typ
    case 'IIR'
        [z,p,k] = butter(n, [fd fg]/(fs/2), 'bandpass');
        [sos,g] = zp2sos(z,p,k);
        y = filtfilt(sos, g, x);
    case 'FIR'
        b = fir1(n, [fd fg]/(fs/2), 'bandpass');
        y = filtfilt(b, 1, x);
end
end
