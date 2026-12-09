clear; clc; close all;
addpath('../Algorithms/')

% Array parameters
M = 8;
d = 0.5;
theta_true = [-15, -5];
theta_grid = -90:0.25:90;

% Generate N snapshots
m = (0:M-1).';
A_true = exp(-1j*2*pi*d*m*sind(theta_true)) / sqrt(M);

% Complex source amplitudes
K = length(theta_true);
N=10;
S = (randn(K,N) + 1j*randn(K,N)) / sqrt(2);

% Add noise
SNR_dB = 20;
x_clean = A_true*S;

signal_power = K / M;
noise_power = signal_power / 10^(SNR_dB/10);

W = sqrt(noise_power/2) * ...
        (randn(M,N) + 1j*randn(M,N));

x = x_clean + W;

% Run beamformer
[spectrum_bf, power_bf] = beamformer(x, theta_grid, d);

% Plot angular spectrum
% Plot angular spectrum
figure;
plot(theta_grid, spectrum_bf, 'LineWidth', 1.5);
hold on;

% Ground-truth DOAs
xline(theta_true, '--r', 'LineWidth', 1.5);

grid on;
xlabel('Angle (degrees)');
ylabel('Normalized power (dB)');
title('ISTA DOA Estimation');
legend('Estimated spectrum', 'True DOAs');

ylim([-60 5]);
xlim([-25 10]);