
function [S, P, cost] = ISTA(X, A, lambda, max_iter)
% Multi-snapshot ISTA with joint row sparsity
%
% X      : M x L measurement matrix
% A      : M x K steering dictionary
% lambda : sparsity regularization parameter
% S      : K x L estimated source coefficients
% P      : K x 1 estimated angular spectrum

    [~, K] = size(A);
    L = size(X, 2);

    S = complex(zeros(K, L));
    cost = zeros(max_iter, 1);

    % Lipschitz constant
    eta = 1 / (norm(A, 2)^2);

    for t = 1:max_iter

        % Gradient step
        Z = S - eta * (A' * (A*S - X));

        % Group soft thresholding
        row_norms = sqrt(sum(abs(Z).^2, 2));

        shrink = max(0, 1 - eta*lambda ./ ...
                     max(row_norms, eps));

        S = Z .* shrink;

        % Objective function
        residual = X - A*S;
        cost(t) = 0.5 * norm(residual, 'fro')^2 ...
                  + lambda * sum(sqrt(sum(abs(S).^2, 2)));
    end

    % Angular power spectrum
    P = sum(abs(S).^2, 2);
    P = 10*log10(P / max(P) + eps);

end
