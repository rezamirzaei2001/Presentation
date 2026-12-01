clc;
clear all;
close all;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Parameter
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SNR_dB = 20;

[data,fs] = audioread('Sound.wav');
 
% fprintf('Fs : %d \n',fs);
% fprintf('channel : %d \n',size(data,2));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% section one
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% channel one
data = data(:,1);

% normalize
dataNormal = data / max(abs(data));

dataLen = length(dataNormal);

timeDomain = 0:dataLen-1;
t = timeDomain/fs;


% figure; plot(t.',dataNormal);xlabel('Time'); ylabel('');xlim([0.5 0.6]);grid on;

fftData = fftshift(fft(dataNormal));
f = (-floor(dataLen/2):ceil(dataLen/2)-1) * (fs/dataLen);

% figure;plot(f.',abs(fftData)/dataLen);

Magnitude = abs(fftData) / dataLen;
PhaseFftData = angle(fftData);

% figure;subplot(2,1,1);
% plot(f, Magnitude, 'b');
% xlabel('Frequency (Hz)');ylabel('Magnitude');
% title('Magnitude Spectrum of Original Audio');grid on;
% subplot(2,1,2);
% plot(f, PhaseFftData, 'r');
% xlabel('Frequency (Hz)');ylabel('Phase (rad)');
% title('Phase Spectrum of Original Audio');grid on;

dataPower = mean(dataNormal.^2);
noisePower = dataPower / (10^(SNR_dB/10));

rng(1);
noise = sqrt(noisePower) * randn(size(dataNormal));

dataNoisy = dataNormal + noise;

% sound(dataNoisy, fs);

SNR_dataNoisy = 10*log10(sum(dataNormal.^2) / sum(noise.^2));

% figure;plot(abs(dataNoisy));

fftDataNoisy = fftshift(fft(dataNoisy));

% figure;plot(f,abs(fftDataNoisy)/dataLen);

% Magnitude spectrum
MagnitudeNoisy = abs(fftDataNoisy) / dataLen;
% 
% figure;subplot(2,1,1);
% plot(t, dataNoisy, 'b');
% xlabel('Time (s)');ylabel('Amplitude');
% title('Noisy Audio Signal - Time Domain');grid on;
% 
% subplot(2,1,2);
% plot(f, MagnitudeNoisy, 'r');
% xlabel('Frequency (Hz)');ylabel('Magnitude');
% title('Noisy Audio Signal - Frequency Domain');grid on;

% diff
% figure;plot(abs(abs(dataNormal) - abs(dataNoisy)));
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% section two (Filter)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

fp = 5e3;       % Passband edge (Hz)
fstop = 6e3;    % Stopband edge (Hz)
Rp = 0.1;       % Passband ripple (dB)
As = 60;        % Stopband attenuation (dB)

Wp = fp / (fs/2);
Ws = fstop / (fs/2);


[n, Wn] = ellipord(Wp, Ws, Rp, As);

% fprintf('Filter Order = %d\n', n);

[b, a] = ellip(n, Rp, As, Wn, 'low');

% پاسخ فرکانسی فیلتر
[H, fer] = freqz(b, a, 8192, fs);

dataFiltered = filter(b,a,dataNoisy);
 
% figure;plot(dataFiltered);
% sound(dataFiltered, fs);

% این کد برا اینه ببینیم واقعا دیتا از فیلتر رد شده تغییر کرده یانه
% difference = dataNoisy - dataFiltered;
% MSE = mean(difference.^2);


Magnitude_dB = 20*log10(abs(H) + eps);
Phase = unwrap(angle(H));

% figure;subplot(2,1,1);
% plot(Magnitude_dB, 'b', 'LineWidth', 1.5);
% xlabel('Frequency (Hz)');
% ylabel('Magnitude (dB)');
% title('Anti-Aliasing Filter Magnitude Response');
% grid on;
% 
% subplot(2,1,2);
% plot(Phase, 'r', 'LineWidth', 1.5);
% xlabel('Frequency (Hz)');
% ylabel('Phase (rad)');
% title('Anti-Aliasing Filter Phase Response');
% grid on;

ifftDataFiltered = fftshift(fft(dataFiltered));
ifftDataNoisy = fftshift(fft(dataNoisy));

% figure;plot(abs(ifftDataFiltered));
% hold on;plot(abs(ifftDataNoisy));

% Magnitude spectrum
MagnitudeFiltered = abs(ifftDataFiltered) / dataLen;

% figure;subplot(2,1,1);
% plot(t, dataFiltered, 'b');
% xlabel('Time (s)');ylabel('Amplitude');
% title('Filtered Audio Signal - Time Domain');grid on;
% 
% subplot(2,1,2);
% plot(f, MagnitudeFiltered, 'r');
% xlabel('Frequency (Hz)');ylabel('Magnitude');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% section three (Sampling)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fsNew = 12000;

[P, Q] = rat(fsNew/fs);

dataSampled = resample(dataFiltered, P, Q);


Nsampled = length(dataSampled);
tSampled = (0:Nsampled-1)' / fsNew;

% figure;plot(t, dataFiltered, 'b', 'LineWidth', 1);
% hold on;stem(tSampled, dataSampled, 'r','MarkerSize', 3, 'LineWidth', 0.8);
% 
% xlabel('Time (s)');ylabel('Amplitude');
% title('Filtered Signal and Samples at 12 kHz');
% % Zoom to 5 milliseconds
% xlim([0.5 0.505]);
% grid on;

NResample = length(dataSampled);

fftSampled = fftshift(fft(dataSampled));
fSampled = (-floor(NResample/2):ceil(NResample/2)-1)' * fsNew/NResample;
magSampled = 20*log10(abs(fftSampled)/NResample);

% figure;plot(fSampled, magSampled, 'b');
% xlabel('Frequency (Hz)');ylabel('Magnitude (dB)');
% title('Spectrum of Sampled Signal at 12 kHz');
% grid on;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% section four (Digital Bandpass Filter)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

fL = 1000;
fH = 3000;
filterOrder = 60;

x = dataSampled(:);
freqDomain = [fL fH] / (fsNew/2);
 
h = fir1(filterOrder, freqDomain, 'bandpass', hamming(filterOrder+1));

% پاسخ فرکانسی فیلتر
[H, fResponse] = freqz(h, 1, 8192, fsNew);

Magnitude_dB = 20*log10(abs(H));
Phase = unwrap(angle(H));

% figure;subplot(2,1,1);
% plot(fResponse, Magnitude_dB, 'b');
% xlabel('Frequency (Hz)');ylabel('Magnitude (dB)');
% title('FIR Bandpass Filter - Magnitude Response');grid on;
% 
% subplot(2,1,2);plot(fResponse, Phase, 'r');
% xlabel('Frequency (Hz)');ylabel('Phase (rad)');
% title('FIR Bandpass Filter - Phase Response');grid on;

% figure;stem(0:filterOrder, h, 'filled');
% xlabel('Sample Index');ylabel('Amplitude');
% title('Impulse Response of FIR Bandpass Filter');grid on;

dataBandpass = filter(h, 1, x);


N = length(x);
tNew = (0:N-1)' / fsNew;

% figure;subplot(2,1,1);
% plot(tNew, x, 'b');
% xlabel('Time (s)');ylabel('Amplitude');
% title('Input Signal - Time Domain');grid on;
% 
% subplot(2,1,2);
% plot(tNew, dataBandpass, 'r');
% xlabel('Time (s)');ylabel('Amplitude');
% title('Bandpass Filter Output - Time Domain');grid on;

X = fftshift(fft(x));
Y = fftshift(fft(dataBandpass));

f = (-floor(N/2):ceil(N/2)-1)' * fsNew/N;

magX = 20*log10(abs(X)/N + eps);
magY = 20*log10(abs(Y)/N + eps);

% figure;plot(f, magX, 'b');
% hold on;
% plot(f, magY, 'r');
% 
% xline(fL, '--k', '1 kHz');xline(fH, '--k', '3 kHz');
% 
% xlabel('Frequency (Hz)');ylabel('Magnitude (dB)');
% title('Input vs Output Spectrum');
% legend('Input', 'Bandpass Output');xlim([0 fsNew/2]);grid on;


orders = [40 60 80];

% figure;hold on;
% 
% for k = 1:length(orders)
% 
%     n = orders(k);
% 
%     hk = fir1(n, Wn, 'bandpass', hamming(n+1));
% 
%     [Hk, fk] = freqz(hk, 1, 8192, fsNew);
% 
%     plot(fk, 20*log10(abs(Hk) + eps), ...
%          'LineWidth', 1.2);
% 
% end
% 
% xlabel('Frequency (Hz)');ylabel('Magnitude (dB)');
% title('Effect of FIR Filter Order');
% legend('Order 40', 'Order 60', 'Order 80');xlim([0 5000]);ylim([-100 10]);grid on;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% section five (DAC and Signal Reconstruction)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

fsDAC = 12000;
fsHigh = 44100;

xDAC = dataBandpass(:);

tDAC = (0:N-1)' / fsDAC;

tHigh = (0:floor(tDAC(end)*fsHigh))' / fsHigh;

yZOH = interp1(tDAC, xDAC, tHigh, ...
               'previous', 'extrap');

yFOH = interp1(tDAC, xDAC, tHigh, ...
               'linear', 'extrap');

% figure;subplot(3,1,1);
% plot(tHigh, yZOH, 'r');
% title('Zero-Order Hold (ZOH)');
% ylabel('Amplitude');
% xlim([0.5 0.505]);grid on;
% 
% subplot(3,1,2);
% plot(tHigh, yFOH, 'g');
% title('First-Order Hold (FOH)');
% xlabel('Time (s)');ylabel('Amplitude');
% xlim([0.5 0.505]);grid on;

Nfft = length(tHigh);

fHigh = (-floor(Nfft/2):ceil(Nfft/2)-1)' ...
        * fsHigh/Nfft;

YZOH = fftshift(fft(yZOH));
YFOH = fftshift(fft(yFOH));

magZOH = 20*log10(abs(YZOH)/Nfft + eps);
magFOH = 20*log10(abs(YFOH)/Nfft + eps);

% figure;plot(fHigh, magZOH, 'r');
% hold on;plot(fHigh, magFOH, 'g');
% 
% xlabel('Frequency (Hz)');ylabel('Magnitude (dB)');
% title('DAC Reconstruction Spectrum Comparison');
% legend('ZOH', 'FOH');grid on;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% FFT Spectrum Comparison of All Processing Stages
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

signals = {
    dataNormal(:)
    dataNoisy(:)
    dataFiltered(:)
    dataBandpass(:)
    yFOH(:)
};

samplingRates = [fs, fs, fs, fsNew, fsHigh];
titles = {
    'Original Audio'
    'Noisy Audio'
    'Anti-Aliasing Filter Output'
    'Digital FIR Bandpass Output'
    'DAC Reconstructed Output (FOH)'
};

% figure;
% for k = 1:5
% 
%     xSignal = signals{k};
%     N = length(xSignal);
% 
%     Fs = samplingRates(k);
%     X = fftshift(fft(xSignal));
% 
%     fAxis = (-floor(N/2):ceil(N/2)-1)' * Fs/N;
%     Mag = 20*log10(abs(X)/N + eps);
% 
%     subplot(5,1,k);
%     plot(fAxis, Mag, 'b');
% 
%     xlabel('Frequency (Hz)');ylabel('Magnitude (dB)');پ
%     title(titles{k});xlim([0 10000]);grid on;
% end
% sgtitle('FFT Spectrum Comparison of Processing Stages');




