**Session ID:** `7c07ba19-d5bf-498b-97db-11ce5ce73b8c`

# Performance check plan

**Legend:** **[Itzik]** = his suggestion, **[Haggai]** = Haggai's refinement or addition.

## 1. ISTA limit via Monte Carlo
- **[Itzik]** Find ISTA's resolution limit using Monte Carlo with a lot of random data.
- **[Itzik]** Use equal power for both targets. Then the minimum separation at which they are resolved is a clean, consistent measure.
- **[Itzik]** Add noise, and sweep SNR to find where ISTA breaks.
- **[Itzik]** Add dynamic range, meaning unequal target powers (a strong target next to a weak one).
- **[Haggai]** Run the experiment as a sweep:
  - Fix SNR and decrease the separation Δθ in small steps.
  - At each Δθ, run N trials (200 or more) and compute the probability of resolution.
  - Define the limit as the Δθ where P(resolve) crosses 50% or 90%.
  - Repeat for several SNR values to get a resolution-vs-SNR curve.
- **[Haggai]** Use the same random seeds for BF and ISTA, so the comparison is paired.
- **[Haggai]** For dynamic range, fix the strong target and lower the weak one in steps (0, 5, 10, 20 dB). Record the ratio at which the weak target is lost.

## 2. Detection criterion
- **[Itzik]** Use a **manual threshold** for detection. Then sweep SNR to find the level where detection breaks.
- **[Haggai]** Define the threshold relative to the peak (for example −X dB below the maximum) so it doesn't depend on absolute scale.
- **[Haggai]** Apply the same threshold rule to BF and ISTA.
- **[Haggai]** Report detection probability and false alarms (extra peaks above the threshold) separately.
- **[Haggai]** Show how sensitive the results are to the threshold, with two or three values. That keeps the choice defensible.

## 3. BF comparison and array size
- **[Itzik]** BF resolution is simple. Divide ±90° into M equal slices. For M = 8 that gives 180°/8 = 22.5° per slice.
- **[Itzik]** Increase the number of elements (16, 32, 64) and show that resolution improves.
- **[Haggai]** The 180°/M rule is a coarse approximation. The actual beamwidth is about 2/M in sin θ (about 14° for M = 8 at broadside) and widens away from broadside. Plot both the simple rule and the measured BF resolution.
- **[Haggai]** For each M, rerun the ISTA resolution sweep. This shows whether the ISTA gain over BF holds as the array grows. The advantage usually shrinks when the array is large.
- **[Haggai]** Keep the grid spacing fixed (0.1°) across M so the grid doesn't affect the comparison.

## 4. Scope
- **[Itzik]** Stay with 1D angle estimation. **Don't do 2D.**

## 5. Possible extensions [Haggai]
Listed in order of value for effort:
1. **Snapshots sweep:** L = 1, 5, 20, 100. It matters for ISTA, and single-snapshot is the hardest case.
2. **Coherent sources:** The README already defines the model. BF and ISTA behave differently here, and it's a strong result.
3. **ISTA parameter sensitivity:** Sweep λ and the iteration count. Compare against FISTA (faster convergence).
4. **CRB comparison:** RMSE vs SNR against the Cramér–Rao bound.
5. **Off-grid error:** Place targets between grid points and measure how ISTA degrades.
6. **MVDR/Capon as a third baseline:** It sits between BF and ISTA in resolution.
7. **Array imperfections:** Phase and gain errors, to test robustness.

## Suggested order of work
1. Build the Monte-Carlo framework with the resolution criterion.
2. Run the BF baseline (M = 8, then 16/32/64).
3. Run the ISTA separation vs SNR sweep.
4. Add dynamic range.
5. Do one or two extensions (snapshots and coherence are the best choices).

## Open questions for Itzik
- What should the manual threshold be fixed to (a dB level below the peak)?
- Is it fine to treat K = 2 as known when counting resolved targets?
