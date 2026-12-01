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









