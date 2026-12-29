% Beamformer point spread function (PSF) for a small and a large ULA aperture.
% Demonstrates that the aperture limits the angular resolution.
clear; clc; close all;
addpath('../Algorithms/');

%% Parameters
M_values = [8, 20];         % Number of antennas: low and high aperture
d = 0.5;                    % Element spacing in wavelengths
theta_psf = 0;              % Source angle for the PSF (degrees)
theta_grid = -90:0.05:90;   % Fine grid, for display only

%% Compute the PSF (noise free)
num_arrays = numel(M_values);
psf = zeros(numel(theta_grid), num_arrays);
names = cell(1, num_arrays);

for i = 1:num_arrays
    M = M_values(i);
    m = (0:M-1).';
    steer = @(theta) exp(1j*2*pi*d*m*sind(theta));

    psf(:,i) = beamformer(steer(theta_psf), theta_grid, d);

    % -3 dB width of the main lobe (the only part of the PSF above -3 dB)
    main_lobe = theta_grid(psf(:,i) >= -3);
    beamwidth = main_lobe(end) - main_lobe(1);

    names{i} = sprintf('M = %d, aperture = %g\\lambda', M, (M-1)*d);
    fprintf('M = %2d | aperture %4.1f wavelengths | -3 dB beamwidth %5.2f deg\n', ...
            M, (M-1)*d, beamwidth);
end

%% Plot results
colors = {'r', 'b'};
figure; hold on; grid on;
for i = 1:num_arrays
    plot(theta_grid, psf(:,i), colors{i}, 'LineWidth', 1.5);
end
yline(-3, '--k', '-3 dB', 'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
xlim([-30 30]);              % Zoom on the main lobe
ylim([-40 2]);
xlabel('Angle (degrees)');
ylabel('Power (dB)');
title(sprintf('Beamformer PSF: single target at %g^\\circ', theta_psf));
legend(names, 'Location', 'northeast');
