% Beamformer angular resolution vs number of antennas (M = 8/16/32/64).
%
% Compares three resolution measures:
%   1. Simple rule: 180/M degrees. This is the AVERAGE width of the M FFT
%      beams over [-90, 90] degrees. The beams are equally spaced in
%      u = sin(theta), not in degrees, so they are narrowest at broadside.
%   2. Theory (PSF of a uniform ULA): -3 dB beamwidth and first null
%      (Rayleigh limit).
%   3. Measured: smallest separation at which two equal-power targets are
%      resolved, meaning two peaks with a dip of at least dip_dB between them.
%
% The measured resolution is repeated at several pair centers to show that
% the beam widens away from broadside (width ~ 1/cos(theta)).
%
% Two-target spectrum: noise-free, uncorrelated, equal-power sources, many
% snapshots (expected spectrum). It is computed by passing the two steering
% vectors to the beamformer as two separate snapshots. The beamformer averages
% the power over snapshots, so the result is |B(theta-theta1)|^2 + |B(theta-theta2)|^2.
clear; clc; close all;
addpath('../Algorithms/');

%% Parameters
M_values = [8, 16, 32, 64];  % Number of antennas
d = 0.5;                     % Element spacing in wavelengths
centers = [0, 30, 60];       % Pair center angles (degrees)
dip_dB = 3;                  % Required dip between the two peaks (dB)

grid_spacing = 0.01;         % Fine grid: M = 64 has a beamwidth of ~1.6 deg
theta_grid = -90:grid_spacing:90;
sep_step = 0.05;             % Separation sweep step (degrees)
max_sep = 60;                % Stop the sweep here (degrees)

save_results = true;         % Save the figures (PNG) and the summary table (markdown)
% docs/ in the repo, found from this script's location (Plots/)
docs_dir = fullfile(fileparts(mfilename('fullpath')), '..', 'docs');
fig_dir = fullfile(docs_dir, 'figures');

%% Resolution vs M
num_M = numel(M_values);
num_c = numel(centers);

simple_rule = 180 ./ M_values;                        % Simple rule (180/M)
rayleigh    = asind(1 ./ (M_values*d));               % First null, broadside
hpbw_theory = 2*asind(0.4429 ./ (M_values*d));        % -3 dB width, broadside
hpbw_meas   = zeros(1, num_M);                        % -3 dB width from PSF
res_meas    = nan(num_c, num_M);                      % Two-target resolution

psf = zeros(numel(theta_grid), num_M);

for i = 1:num_M
    M = M_values(i);
    m = (0:M-1).';
    steer = @(theta) exp(1j*2*pi*d*m*sind(theta(:).'));

    % PSF: single noise-free target at broadside
    psf(:,i) = beamformer(steer(0), theta_grid, d);
    main_lobe = theta_grid(psf(:,i) >= -3);
    hpbw_meas(i) = main_lobe(end) - main_lobe(1);

    % Two targets: increase the separation until they are resolved
    for c = 1:num_c
        sep = sep_step;
        while sep <= max_sep
            theta_true = centers(c) + sep*[-0.5, 0.5];
            P = beamformer(steer(theta_true), theta_grid, d);
            if is_resolved_dip(P, theta_grid, theta_true, dip_dB)
                res_meas(c,i) = sep;
                break;
            end
            sep = sep + sep_step;
        end
    end
end

%% Summary table (markdown format: printed here and saved to docs/)
% Measured / Rayleigh ratio at broadside (NaN if 0 deg is not in centers)
ratio_rayleigh = nan(1, num_M);
if any(centers == 0)
    ratio_rayleigh = res_meas(find(centers == 0, 1), :) ./ rayleigh;
end

table_lines = strings(num_M + 2, 1);
table_lines(1) = "| M | 180/M (simple rule) | Rayleigh (first null) | -3 dB width, theory | -3 dB width, measured |" ...
                 + join(compose(" Measured @ %d deg |", centers), "") ...
                 + " Measured / Rayleigh @ 0 deg |";
table_lines(2) = "|" + join(repmat("---:|", 1, 6 + num_c), "");
for i = 1:num_M
    table_lines(i+2) = sprintf("| %d | %.2f | %.2f | %.2f | %.2f |", M_values(i), ...
                       simple_rule(i), rayleigh(i), hpbw_theory(i), hpbw_meas(i)) ...
                       + join(compose(" %.2f |", res_meas(:,i).'), "") ...
                       + sprintf(" %.2f |", ratio_rayleigh(i));
end
table_note = sprintf(['All values in degrees. d = %g wavelengths, %g dB dip criterion, ' ...
                      'grid %g deg, separation step %g deg. ' ...
                      'Rayleigh and -3 dB width are at broadside. ' ...
                      'Measured = smallest separation at which two equal-power, ' ...
                      'noise-free targets are resolved.'], d, dip_dB, grid_spacing, sep_step);

fprintf('Beamformer resolution vs M\n%s\n\n', table_note);
fprintf('%s\n', table_lines);

%% Figure 1: PSF for every M
fig_psf = figure; hold on; grid on;
colors = lines(num_M);
for i = 1:num_M
    plot(theta_grid, psf(:,i), 'Color', colors(i,:), 'LineWidth', 1.5);
end
yline(-3, '--k', '-3 dB', 'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
xlim([-30 30]); ylim([-40 2]);
xlabel('Angle (degrees)'); ylabel('Power (dB)');
title('Beamformer PSF, target at 0^\circ');
legend(compose('M = %d', M_values), 'Location', 'northeast');

%% Figure 2: resolution vs M
fig_res = figure; hold on; grid on;
plot(M_values, simple_rule, 'k--o', 'LineWidth', 1.5, 'DisplayName', '180/M (simple rule)');
plot(M_values, rayleigh, 'g--^', 'LineWidth', 1.5, 'DisplayName', 'Rayleigh (first null), 0^\circ');
plot(M_values, hpbw_theory, ':', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5, ...
     'DisplayName', '-3 dB beamwidth (theory), 0^\circ');
markers = {'-s', '-d', '-v'};
for c = 1:num_c
    plot(M_values, res_meas(c,:), markers{mod(c-1,3)+1}, 'LineWidth', 1.5, ...
         'DisplayName', sprintf('Measured, center %d^\\circ', centers(c)));
end
set(gca, 'XScale', 'log', 'YScale', 'log');
xticks(M_values);
xlabel('Number of antennas M'); ylabel('Resolution (degrees)');
title(sprintf('Beamformer resolution vs M (d = %g\\lambda, %g dB dip)', d, dip_dB));
legend('Location', 'northeast');

%% Figure 3: two-target spectrum at the measured limit (broadside)
fig_two = figure;
for i = 1:num_M
    M = M_values(i);
    m = (0:M-1).';
    theta_true = res_meas(1,i)*[-0.5, 0.5];
    P = beamformer(exp(1j*2*pi*d*m*sind(theta_true)), theta_grid, d);

    subplot(2, 2, i); hold on; grid on;
    plot(theta_grid, P, 'b', 'LineWidth', 1.5);
    xline(theta_true, '--k');
    xlim(3*res_meas(1,i)*[-1, 1]); ylim([-20 1]);
    xlabel('Angle (degrees)'); ylabel('Power (dB)');
    title(sprintf('M = %d, separation %.2f^\\circ', M, res_meas(1,i)));
end
sgtitle('Two targets at the resolution limit (broadside)');

%% Save figures and summary table
if save_results
    if ~exist(fig_dir, 'dir')
        mkdir(fig_dir);
    end
    exportgraphics(fig_psf, fullfile(fig_dir, 'bf_psf_vs_M.png'), 'Resolution', 200);
    exportgraphics(fig_res, fullfile(fig_dir, 'bf_resolution_vs_M.png'), 'Resolution', 200);
    exportgraphics(fig_two, fullfile(fig_dir, 'bf_two_targets_at_limit.png'), 'Resolution', 200);
    fprintf('Figures saved to %s\n', fig_dir);

    table_file = fullfile(docs_dir, 'bf_resolution_table.md');
    fid = fopen(table_file, 'w');
    if fid < 0
        error('Cannot write %s', table_file);
    end
    fprintf(fid, '# Beamformer resolution vs M\n\n');
    fprintf(fid, 'Generated by `Plots/Beamformer_resolution_vs_M.m` on %s.\n\n', ...
            string(datetime('today'), 'yyyy-MM-dd'));
    fprintf(fid, '%s\n\n', table_note);
    fprintf(fid, '%s\n', table_lines);
    fprintf(fid, '\n![Resolution vs M](figures/bf_resolution_vs_M.png)\n');
    fclose(fid);
    fprintf('Summary table saved to %s\n', table_file);
end

%% Local functions
function tf = is_resolved_dip(P, theta_grid, theta_true, dip_dB)
% True if the two highest peaks are each within half the separation of their
% target, and the spectrum dips at least dip_dB below the lower peak between
% them. theta_true is sorted.
    P = P(:).';
    [~, locs] = findpeaks(P, 'SortStr', 'descend', 'NPeaks', 2);
    tf = false;
    if numel(locs) < 2
        return;
    end
    locs = sort(locs);
    tolerance = (theta_true(2) - theta_true(1))/2;
    if any(abs(theta_grid(locs) - theta_true) >= tolerance)
        return;
    end
    dip = min(P(locs(1):locs(2)));
    tf = min(P(locs)) - dip >= dip_dB;
end
