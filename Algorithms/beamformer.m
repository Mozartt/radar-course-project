function [spectrum] = beamformer(X, theta_grid, d)
% CLASSICAL_BEAMFORMER Conventional Bartlett DOA estimation.
%
% Inputs:
%   X          - M x T received signal matrix
%   theta_grid - 1 x G candidate angles in degrees
%   d          - Antenna spacing in wavelengths
%
% Outputs:
%   spectrum   - G x 1 normalized power spectrum (dB)
%   power      - G x 1 linear power spectrum

    M = size(X, 1);

    % Construct ULA steering matrix
    m = (0:M-1).';
    A = exp(-1j * 2*pi*d*m*sind(theta_grid(:).'));
    A = A / sqrt(M);

    % Project received signals onto steering vectors
    Y = A' * X;

    % Average power across snapshots
    power = mean(abs(Y).^2, 2);

    % Normalized power spectrum in dB
    spectrum = 10*log10(power / max(max(power), eps) + eps);

end
