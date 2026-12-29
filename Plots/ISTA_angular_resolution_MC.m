% Monte Carlo comparison of the angular resolution of ISTA and the
% classical beamformer: two equal-power targets, fixed SNR, swept separation.
%
% The number of targets is known to both algorithms: the two highest spectrum
% peaks are the estimates. The targets are resolved if each one has its own
% peak within half the target separation.
clear; clc; close all;
addpath('../Algorithms/', '../simulator/');

%% Parameters
M = 20;                      % Number of antennas
d = 0.5;                    % Element spacing in wavelengths
L = 1;                     % Number of snapshots
SNR_dB = 20;                % Total received SNR (see generate_signal)

num_trials = 50;            % Monte Carlo trials per separation
max_iter = 20000;            % ISTA iterations
lambda_factor = 0.1;        % lambda = lambda_factor * lambda_max

grid_spacing = 0.25;           % Angular grid spacing (degrees)
theta_grid = -90:grid_spacing:90;

separations = (2:2:16); % Target separations (degrees)
max_center = 30;                     % Pair center drawn from +/- this (degrees)

%% Steering dictionary
m = (0:M-1).';
A = exp(1j*2*pi*d*m*sind(theta_grid));

%% Monte Carlo simulation
alg_names = {'ISTA', 'Beamformer'};
num_sep = numel(separations);
resolved = false(num_sep, num_trials, 2);

for i = 1:num_sep
    rng(42 + i);   % Reproducible, independent of the other separations
    for trial = 1:num_trials

        % Random continuous pair position, so targets are generally off the grid
        center = max_center*(2*rand - 1);
        theta_true = center + separations(i)*[-0.5, 0.5];

        % Both algorithms process the same measurements
        X = generate_signal(theta_true, M, d, L, SNR_dB);

        lambda = lambda_factor * max(vecnorm(A'*X, 2, 2));
        [~, P_ista] = ISTA(X, A, lambda, max_iter);
        P_bf = beamformer(X, theta_grid, d);

        spectra = [P_ista, P_bf];
        for a = 1:2
            theta_est = highest_peaks(spectra(:,a), theta_grid, 2);
            resolved(i,trial,a) = is_resolved(theta_est, theta_true);
        end
    end

    p = squeeze(mean(resolved(i,:,:), 2));
    fprintf('Separation %5.2f deg | P(resolved): ISTA %.2f, Beamformer %.2f\n', ...
            separations(i), p(1), p(2));
end

P_resolved = squeeze(mean(resolved, 2));

%% Plot results
figure;
colors = {'b', 'r'};
markers = {'-o', '-s'};

hold on; grid on;
for a = 1:2
    plot(separations, P_resolved(:,a), [colors{a} markers{a}], 'LineWidth', 1.5);
end
xlabel('Target separation (degrees)');
ylabel('Probability of resolution');
title(sprintf('ISTA vs Beamformer: SNR = %g dB, M = %d, L = %d, %d trials', ...
              SNR_dB, M, L, num_trials));
legend(alg_names, 'Location', 'best');
ylim([-0.05 1.05]);

%% Local functions
function theta_est = highest_peaks(P, theta_grid, D)
% Sorted angles of the D highest local maxima of the spectrum (fewer than D
% if the spectrum has fewer peaks).
    P = P(:).';

    % Pad so that a maximum at the edge of the grid also counts as a peak
    [~, locs] = findpeaks([min(P), P, min(P)], ...
                          'SortStr', 'descend', 'NPeaks', D);
    theta_est = sort(theta_grid(locs - 1));
end

function tf = is_resolved(theta_est, theta_true)
% True if each of the two targets has its own peak, closer than half the
% separation. theta_est and theta_true are sorted.
    tolerance = (theta_true(2) - theta_true(1))/2;
    tf = numel(theta_est) == 2 && all(abs(theta_est - theta_true) < tolerance);
end
