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


% figure; plot(t.',dataNormal);xlabel('Time'); ylabel(''); grid on;

fftData = fftshift(fft(dataNormal));
f = (-floor(dataLen/2):ceil(dataLen/2)-1) * (fs/dataLen);

% figure;plot(f.',abs(fftData)/dataLen);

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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% section two (Filter)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

fp = 5e3;       % Passband edge (Hz)
fstop = 6e3;    % Stopband edge (Hz)
Rp = 0.1;       % Passband ripple (dB)
As = 60;        % Stopband attenuation (dB)

newfS = 12000;

Wp = fp / (fs/2);
Ws = fstop / (fs/2);


[n, Wn] = ellipord(Wp, Ws, Rp, As);

% fprintf('Filter Order = %d\n', n);

[b, a] = ellip(n, Rp, As, Wn, 'low');

% پاسخ فرکانسی فیلتر
[H, fer] = freqz(b, a, 8192, fs);

dataFiltered = filter(b,a,dataNoisy);
 
% figure;plot(dataFiltered);
% sound(dataFiltered, 12e3);

% این کد برا اینه ببینیم واقعا دیتا از فیلتر رد شده تغییر کرده یانه
% difference = dataNoisy - dataFiltered;
% MSE = mean(difference.^2);


Magnitude_dB = 20*log10(abs(H) + eps);
Phase = unwrap(angle(H));

% figure;subplot(2,1,1);
% plot(f, Magnitude_dB, 'b', 'LineWidth', 1.5);
% xlabel('Frequency (Hz)');
% ylabel('Magnitude (dB)');
% title('Anti-Aliasing Filter Magnitude Response');
% grid on;
% 
% subplot(2,1,2);
% plot(f, Phase, 'r', 'LineWidth', 1.5);
% xlabel('Frequency (Hz)');
% ylabel('Phase (rad)');
% title('Anti-Aliasing Filter Phase Response');
% grid on;
