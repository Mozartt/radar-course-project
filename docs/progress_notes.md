# Progress notes

Last updated: 2026-12-30. All work is on `main`.

The plan is in [performance_check_plan.md](performance_check_plan.md). Tags: **[Itzik]** = lecturer's suggestion, **[Haggai]** = Haggai's refinement or addition.

## Who does what
- **Haggai:** section 3 of the plan, "BF comparison and array size". This covers the two [Itzik] items (the 180°/M rule, and M = 16/32/64) and the first [Haggai] item (simple rule vs measured resolution, off-broadside widening).
- **Partner:** everything else. Confirm the split for sections 1 and 2.

## Repo history so far (on `main`)
| Date | Change |
|---|---|
| Nov 24 | Initial README, signal generator, first beamformer, ISTA, 2-target beamformer plot. |
| Dec 9 | ISTA and beamformer in one comparison script. README parameter table and signal model. |
| Dec 24 | `simulator/generate_signal.m` rewritten (typo in the old filename fixed). Comparison plot x-axis changed to u = sin θ. |
| Dec 27 | **Beamformer steering-sign bug fixed** (`exp(-j…)` changed to `exp(+j…)`, to match the data). Old scripts removed. ISTA λ changed from 0.01 to 0.05 × λ_max in the fixed-angles script. |
| Dec 29 | Added `Plots/ISTA_angular_resolution_MC.m` (Monte-Carlo resolution test) and `Plots/Beamformer_psf_vs_apperture.m` (PSF for M = 8 and 20). |
| Dec 30 | Added the presentation `ISTA for Angular Super Resolution.pptx`. |

## Status against the plan
| Plan item | Status |
|---|---|
| 1. Monte-Carlo separation sweep, equal power [Itzik] | ✅ Done at one SNR (20 dB), M = 20, L = 1, 50 trials |
| 1. SNR sweep, find where ISTA breaks [Itzik] | ❌ Not started |
| 1. Dynamic range [Itzik] | ⚠️ `generate_signal` supports relative powers, no script uses it yet |
| 1. Paired seeds for BF and ISTA [Haggai] | ✅ Both methods use the same `X` |
| 2. Manual detection threshold [Itzik] | ❌ The Monte-Carlo script uses top-2 peaks plus an angle tolerance |
| 3. 180°/M rule, M = 8/16/32/64 [Itzik] | ⚠️ Script written, **not run yet** |
| 3. Simple rule vs measured, off-broadside [Haggai] | ⚠️ Same script, **not run yet** |
| 3. ISTA sweep for each M [Haggai] | ❌ Not started. Can reuse `ISTA_angular_resolution_MC.m` with M as input |
| 4. 1D only [Itzik] | ✅ |
| 5. Extensions | ❌ Not started |

## New: beamformer resolution vs M (Haggai)
### `Plots/Beamformer_resolution_vs_M.m` (Haggai, section 3)
- Sweeps M = 8, 16, 32, 64, with d = λ/2.
- Compares four resolution measures:
  - Itzik's 180/M rule.
  - Rayleigh limit (first null).
  - −3 dB beamwidth, from theory and measured from the PSF.
  - Measured two-target resolution, with the pair centred at 0°, 30° and 60°.
- **Measured resolution:** two equal-power, uncorrelated targets, no noise, many snapshots (the average spectrum). The separation goes up in 0.05° steps until the two are resolved. **Resolved** means the two highest peaks are each within Δ/2 of a target, and there's a dip of at least 3 dB between them.
- **Outputs:** a printed table, the PSF for every M, resolution vs M (log-log), and the two-target spectrum at the limit.
- **Results are saved to `docs/`** (set `save_results = false` to skip):
  - [`bf_resolution_table.md`](bf_resolution_table.md): the summary table (all resolution measures for each M, plus measured / Rayleigh)
  - `figures/bf_psf_vs_M.png`
  - `figures/bf_resolution_vs_M.png`
  - `figures/bf_two_targets_at_limit.png`
- Uses `beamformer.m` unchanged. Needs `findpeaks` (Signal Processing Toolbox). Run it from `Plots/`.
- **Status: not run yet** (MATLAB license was unavailable in the environment where it was written).
- **Expected results, by hand:**
  - The measured resolution is about 1.2× the Rayleigh limit: about 17° at M = 8 and about 2.1° at M = 64, at broadside.
  - At 60° it's about 2× worse, since the width grows as 1/cos θ.
  - All the curves scale as 1/M.

### Key points for the report
- **180/M is the average FFT beam width over ±90°.** The beams are evenly spaced in sin θ, not in degrees, so they're narrowest at broadside. For M = 8 the widths are 14.5°, 15.5°, 18.6° and 41.4°, going from broadside out to ±90°.
- **More antennas give a narrower main lobe, but the first sidelobe stays at −13.3 dB.** This matters for the dynamic-range test and for choosing the manual threshold.
- **The PSF nulls are not blind angles.** A target at a null is seen at full strength.

## To align between the scripts
The scripts differ in these settings. Agree on one choice for each, or results from different scripts can't be compared.

1. **SNR definition.** `generate_signal` scales the noise to the *total* received signal power. The README defines σ² *per source* (σ² = p·10^(−SNR/10)). With 2 targets they differ by about 3 dB.
2. **ISTA λ.** 0.1 × λ_max in `ISTA_angular_resolution_MC.m`, 0.05 × λ_max in `ISTA_vs_Beamformer_fixed_angles.m`.
3. **Angular grid.**
   - 0.25° in the partner's scripts.
   - 0.01° in `Beamformer_resolution_vs_M.m`, needed because M = 64 has a beamwidth of about 1.6°.
   - 0.1° in the README and plan.

   For ISTA vs BF comparisons, use the same grid for both methods. 0.25° is too coarse for M = 64.
4. **Default M.** README: 8. Monte-Carlo script: 20. Fixed-angles script: 32. PSF script: 8 and 20.
5. **Resolution criterion.**
   - Monte-Carlo script: top-2 peaks within Δ/2, no dip check.
   - `Beamformer_resolution_vs_M.m`: the same, plus a 3 dB dip.
   - Itzik asked for a manual threshold.

   Pick one, or report both and explain the difference.
6. **Snapshots and noise.** The Monte-Carlo script uses L = 1 at 20 dB. With one snapshot, the two echoes add coherently, so the result depends on their relative phase. `Beamformer_resolution_vs_M.m` is noise-free with many snapshots, the best case for BF. State this when the curves are shown together.
7. **Monte-Carlo trials.** 50 trials gives about ±7% uncertainty on each probability point. Use 200 or more for the final plots.

## Small cleanups (not urgent)
- `Algorithms/beamformer.m` header: it lists a `power` output that isn't returned, and uses the name `CLASSICAL_BEAMFORMER`.
- `ISTA_vs_Beamformer_fixed_angles.m` repeats the signal generation instead of calling `generate_signal`.
- `Plots/Beamformer_psf_vs_apperture.m` covers M = 8 and 20 only. The new script covers M = 8/16/32/64 and could replace it.
- The PSF plot title is cut off in the figure window.

## Next steps
1. Haggai: run `Beamformer_resolution_vs_M.m` and check the numbers against the expected values above.
2. Make `ISTA_angular_resolution_MC.m` a function of (SNR, M, power ratio, L), so that the SNR, M and dynamic-range sweeps are short loops around it.
3. Settle the points in "To align between the scripts".
