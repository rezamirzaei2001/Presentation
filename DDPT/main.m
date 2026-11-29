clc;
clear all;
close all;

[data,fs] = audioread('Sound.wav');
 
% fprintf('Fs : %d \n',fs);
% fprintf('channel : %d \n',size(data,2));

% channel one
data = data(:,1);

% normalize
dataNormal = data / max(abs(data));

timeDomain = 0:length(dataNormal)-1;
t = timeDomain/fs;


figure; plot(t.',dataNormal);xlabel('Time'); ylabel(''); grid on;