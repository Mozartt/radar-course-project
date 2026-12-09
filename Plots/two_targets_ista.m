clear; clc; close all;
addpath('../Algorithms/')
rng(42);

%% Parameters
theta_true = [-10, -5];
theta_grid = -90:0.25:90;

M = 8;                  % Number of array elements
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
max_iter = 30000;

[S_est, P, cost] = ISTA(X, A, lambda, max_iter);

%% Normalize angular spectrum
P = P / max(P);

%% Plot angular spectrum
figure;
plot(theta_grid, P, 'LineWidth', 1.5);
hold on;

xline(theta_true, '--r', 'LineWidth', 1.5);

xlabel('Angle [deg]');
ylabel('Normalized power');
title('Multi-snapshot ISTA');
legend('ISTA', 'True DOAs');
xlim([-30, 20]);
grid on;

%% Plot convergence
figure;
semilogy(1:max_iter, cost, 'LineWidth', 1.5);
xlabel('Iteration');
ylabel('Objective function');
title('ISTA convergence');
grid on;