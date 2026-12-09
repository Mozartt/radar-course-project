# Angular Super-Resolution Using ISTA

## Introduction

This project compares conventional FFT beamforming with ISTA for direction-of-arrival (DOA) estimation using a uniform linear array (ULA). Angular resolution and estimation accuracy are evaluated as functions of SNR, number of snapshots, target separation, and source coherence.

Instead of simulating the full FMCW radar chain, we use a narrowband random complex-envelope model, assuming far-field targets in the same range–Doppler cell.

## Simulation Parameters

| Parameter | Symbol | Default value |
|---|---|---|
| Speed of light | $c$ | $3\times10^8$ m/s |
| Carrier frequency | $f_c$ | 77 GHz |
| Wavelength | $\lambda$ | $c/f_c$ |
| Number of virtual antenna elements | $M$ | 8 |
| Element spacing | $d$ | $\lambda/2$ |
| Number of targets | $K$ | 2 |
| Target angles | $\theta_k$ | $-15^\circ, -5^\circ$ |
| Number of snapshots | $L$ | 20 |
| Power per source | $p_k$ | 1 |
| Angular search interval | | $[-90^\circ,90^\circ]$ |
| Angular grid spacing | $\Delta\theta$ | $0.1^\circ$ |

The ULA elements are located at $x_m=md$, for $m=0,\ldots,M-1$. Angles are measured relative to array broadside. All default values are configurable.


## Signal Model

The steering vector for a target at angle $\theta$ is

$$
\mathbf a(\theta)=[e^{j2\pi md\sin(\theta)/\lambda}]_{m=0}^{M-1}.
$$

The received signal at antenna $m$ and snapshot $\ell$ is

$$
y_m[\ell]=\sum_{k=1}^{K}a_m(\theta_k)s_k[\ell]+w_m[\ell].
$$

For independent targets, the random complex envelopes and additive noise are generated as

$$
s_k[\ell]\sim\mathcal{CN}(0,p_k),\qquad w_m[\ell]\sim\mathcal{CN}(0,\sigma_w^2),
$$

independently across targets and snapshots (and antennas for noise). Each source envelope is shared across all antennas. Noise is independent of the sources. For equal source powers $p$, define

$$
\sigma_w^2=p\,10^{-\mathrm{SNR}_{\mathrm{dB}}/10}.
$$

Stacking all snapshots yields

$$
\mathbf Y=\mathbf A\mathbf S+\mathbf W,
\qquad \mathbf A=[\mathbf a(\theta_1),\ldots,\mathbf a(\theta_K)].
$$

The dimensions are $\mathbf Y,\mathbf W\in\mathbb C^{M\times L}$, $\mathbf A\in\mathbb C^{M\times K}$, and $\mathbf S\in\mathbb C^{K\times L}$.

For coherent targets, use a common random envelope $z[\ell]\sim\mathcal{CN}(0,1)$ with $s_k[\ell]=\sqrt{p_k}e^{j\phi_k}z[\ell]$, where $\phi_k$ is constant across snapshots.

### simple MATLAB implantation 

```matlab
c = 3e8;
fc = 77e9;
lambda = c/fc;
M = 8; d = lambda/2;
theta = [-2, 2];
K = numel(theta);
L = 32; p = 1; SNR_dB = 10;

A = exp(1j*2*pi*d/lambda*(0:M-1).' * sind(theta));
S = sqrt(p/2)*(randn(K,L) + 1j*randn(K,L));
sigma2 = p*10^(-SNR_dB/10);
W = sqrt(sigma2/2)*(randn(M,L) + 1j*randn(M,L));
Y = A*S + W;
```

## 1. Classical Beamformer

The classical beamformer estimates the spatial power spectrum by projecting the received measurements onto each candidate steering vector:

$$
P_{\mathrm{BF}}(\theta_k)=
\frac{1}{NM^2}\sum_{n=1}^{N}
|\mathbf{a}^{H}(\theta_k)\mathbf{x}_n|^2
$$

Equivalently, using the sample covariance matrix:

$$
\hat{\mathbf{R}}_x=\frac{1}{N}\mathbf{X}\mathbf{X}^{H}
$$

$$
P_{\mathrm{BF}}(\theta_k)=
\frac{1}{M^2}\mathbf{a}^{H}(\theta_k)
\hat{\mathbf{R}}_x\mathbf{a}(\theta_k)
$$

## 2. ISTA — Iterative Shrinkage-Thresholding Algorithm

ISTA formulates DOA estimation as a joint sparse recovery problem:

$$
\hat{\mathbf{S}}=
\arg\min_{\mathbf{S}}
\frac{1}{2}|\mathbf{X}-\mathbf{A}\mathbf{S}|F^2
+\lambda|\mathbf{S}|{2,1}
$$

where $\lambda$ is the regularization parameter and

$$
|\mathbf{S}|{2,1}=
\sum{k=1}^{K}\sqrt{\sum_{n=1}^{N}|S_{k,n}|^2}
$$

The mixed norm promotes row-wise sparsity, enforcing a common angular support across snapshots.

ISTA Iteration

Initialize $\mathbf{S}^{(0)}=\mathbf{0}$.

Gradient descent step:

$$
\mathbf{Z}^{(t)}=\mathbf{S}^{(t)}
-\eta\mathbf{A}^{H}
(\mathbf{A}\mathbf{S}^{(t)}-\mathbf{X})
$$

where the step size is

$$
\eta=\frac{1}{|\mathbf{A}^{H}\mathbf{A}|_2}
$$

Group soft-thresholding step:

$$
\mathbf{S}{k,:}^{(t+1)}=
\left(1-\frac{\eta\lambda}
{|\mathbf{Z}{k,:}^{(t)}|2}\right)+
\mathbf{Z}_{k,:}^{(t)}
$$

where $(x)_+=\max(0,x)$, with zero-norm rows mapped to zero.

The resulting spatial power spectrum is

$$
P_{\mathrm{ISTA}}(\theta_k)=
\frac{1}{N}\sum_{n=1}^{N}|\hat{S}_{k,n}|^2
$$

For $N=1$, the formulation reduces to standard single-snapshot ISTA with $\ell_1$ regularization.
