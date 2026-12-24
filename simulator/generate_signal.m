
function X = generate_signal(theta_true, M, d, L, SNR_dB, target_power_dB)
% Multi-snapshot ULA signal model: X = A*S + W
%
% theta_true      : Target angles (degrees)
% M               : Number of antennas
% d               : Spacing in wavelengths
% L               : Number of snapshots
% SNR_dB          : Total received signal SNR (dB)
% target_power_dB : Relative target powers (dB)

    D = numel(theta_true);

    if nargin < 6
        target_power_dB = zeros(1, D);
    end

    % Steering matrix
    m = (0:M-1).';
    A_true = exp(1j*2*pi*d*m*sind(theta_true(:).'));

    % Independent complex Gaussian sources
    S = (randn(D,L) + 1j*randn(D,L))/sqrt(2);

    % Apply relative target powers
    amplitudes = 10.^(target_power_dB(:)/20);
    S = amplitudes .* S;

    X_clean = A_true*S;

    % AWGN based on total signal power
    signal_power = mean(abs(X_clean(:)).^2);
    noise_power = signal_power/10^(SNR_dB/10);

    W = sqrt(noise_power/2) * ...
        (randn(M,L) + 1j*randn(M,L));

    X = X_clean + W;
end
