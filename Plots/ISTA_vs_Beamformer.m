clear; clc; close all;
addpath('../Algorithms/')
rng(42);

%% Parameters
theta_true = [-10, -5];
theta_grid = -90:0.25:90;

M = 20;                  % Number of array elements
d = 0.5;                % Element spacing in wavelengths
N = 20;                 % Number of snapshots
D = length(theta_true); % Number of sources
SNR_dB = 20;

%% Steering matrices
m = (0:M-1).';

A_true = exp(1j*2*pi*d*m*sind(theta_true));
A = exp(1j*2*pi*d*m*sind(theta_grid));

%% Generate source signals
% Independent complex Gaussian amplitudes, unit power per source
S_true = (randn(D,N) + 1j*randn(D,N))/sqrt(2);

%% Generate received signal
X_clean = A_true * S_true;

%% Add complex AWGN
signal_power = mean(abs(X_clean(:)).^2);
noise_power = signal_power / 10^(SNR_dB/10);

W = sqrt(noise_power/2) * ...
    (randn(M,N) + 1j*randn(M,N));

X = X_clean + W;

%% Multi-snapshot ISTA
lambda_max = max(vecnorm(A' * X, 2, 2));
lambda = 0.01 * lambda_max;
max_iter = 20000;

[s_ista, spectrum_ista, cost] = ISTA(X, A, lambda, max_iter);

[spectrum_bf] = beamformer(X, theta_grid, d);

%% Plot angular spectrum
figure;
hold on;

plot(sind(theta_grid), spectrum_ista, 'b', 'LineWidth', 1.5);
plot(sind(theta_grid), spectrum_bf, 'r', 'LineWidth', 1.5);

% Ground-truth DOAs
xline(sind(theta_true), '--k', 'LineWidth', 1.5);

grid on;
xlabel('Angle (degrees)');
ylabel('Normalized power (dB)');
title('ISTA vs Classical Beamformer');
legend('ISTA', 'Beamformer', 'True DOAs', 'Location', 'best');

ylim([-60 5]);
%xlim([min(sind(theta_true))-0.1 max(sind(theta_true))+0.1]);
hold off;

%% Plot convergence
figure;
semilogy(1:max_iter, cost, 'LineWidth', 1.5);
xlabel('Iteration');
ylabel('Objective function');
title('ISTA convergence');
grid on;