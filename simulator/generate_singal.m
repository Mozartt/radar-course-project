
function X = generate_signal(theta_true, M, d, L, SNR_dB)
% Generate multi-snapshot ULA measurements.
%
% theta_true : Vector of source DOAs (degrees)
% M          : Number of array elements
% d          : Element spacing (in wavelengths)
% L          : Number of snapshots
% SNR_dB     : Signal-to-noise ratio (dB)
%
% X          : M x L received signal matrix
%
% Model: X = A(theta_true)*S + W
% S ~ CN(0,1), W ~ CN(0,sigma^2)

    D = numel(theta_true);

    % Steering matrix
    m = (0:M-1).';
    A_true = exp(1j*2*pi*d*m*sind(theta_true(:).'));

    % Independent complex Gaussian source signals
    S = (randn(D,L) + 1j*randn(D,L)) / sqrt(2);

    % Clean received signal
    X_clean = A_true * S;

    % AWGN
    signal_power = mean(abs(X_clean(:)).^2);
    noise_power = signal_power / 10^(SNR_dB/10);

    W = sqrt(noise_power/2) * ...
        (randn(M,L) + 1j*randn(M,L));

    % Received measurements
    X = X_clean + W;
end