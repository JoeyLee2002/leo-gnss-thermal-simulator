# LEOTherm 1.6 | Numerical verification and reproducibility

- Expose orbital forcing and temperature amplitudes and fit errors in scenario metrics. Suppress a half-window stability score if a fitted half has an unresolved fundamental.
- Add three-resolution forcing, initialization and solver comparisons, a tetrahedral transient benchmark, analytical network errors and a SATMO regeneration adapter. See docs/v1.6.md for commands.
- Add tools/check_paper_run.ps1 for unattended runs, regenerated example projects and per-file MIT attribution in src.
- Windows MATLAB R2021b: 88/88 targeted tests, 40/40 paper jobs with English PDF, code 0. The gate accepted this run and rejected a simulated nonzero exit. Recomputed SATMO temperatures matched the archived external CSV at 6001 epochs across seven nodes. See studies/softwarex/evidence16.
- Windows standalone: --smoke ran a 120 s simulation and generated an English PDF with the separate R2021b Runtime on the development host, exit 0. This is not a full-suite, clean-machine or cross-platform result. Historical R2021b native failures remain documented.
- Free MATLAB Runtime R2021b is required for Windows. Extract the complete package, open START_HERE.html and launch LEOTherm.exe. Illustrated manuals retain 1.5 screens; tutorial recordings are historical.
