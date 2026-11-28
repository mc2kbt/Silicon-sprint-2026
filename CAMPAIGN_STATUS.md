SILICONSPRINT 2026 - STATUS (updated 28 Nov 2026, ~9:35 AM IST)
================================================================

SECURITY AUDIT
- Walked all 1,678 files of the four track repos. No pipe-to-shell downloads,
  no hidden network calls, no credential/token theft, no obfuscated code.
  The only "socket" code is a standard JTAG debug module in the CVA6 testbench.
  Verdict: starter kits only, nothing malicious found.

INSTALLED / VERIFIED
- Docker Desktop 4.100.1, engine 29.9.3 running, WSL2 Ubuntu, 8 GB .wslconfig
- Python 3.12 + numpy/scipy/soundfile/pandas/matplotlib (DSP spec requires 3.12)
- LTspice 26.1.1.2, Audacity 3.7.9
- git core.autocrlf=false
- All four track templates + datasets cloned to C:\Users\harsh\silicon-sprint-2026\

TRACK 4 - DSP: SUBMISSION COMPLETE
- Folder: C:\Users\harsh\silicon-sprint-2026\submission\dsp\
- Files: solution.py, requirements.txt, validation_results.csv,
         technical_report.pdf, dsp_submission.zip (ready to upload)
- Algorithm: per-frame tracking of the swept narrowband interferer with a
  time-varying STFT notch. Phase 2 NLMS stage included (no Phase 2 data was
  released, so it is untested).
- Measured on provided data: +4.10 dB mean SNR improvement on the 10
  validation cases (min +1.82, max +8.45); +4.43 dB on development.
- ZIP contains the required AI-use disclosure in the report.

TRACK 3 - HARDWARE FOR AI: PHASE 1 COMPLETE
- Implemented all 12 Xtc instructions in
  SiliconSprint_AIHardwareTrack\rtl\xtc_coproc.sv
- `make test` result: 5/5 PASS (12/12 instruction groups, attention head,
  full tiny_gpt model byte-exact, ordering, 28/28 reserved encodings)
- `make perf`: 15,758,242 cycles, 43.625 ns clock, T = 687 ms,
  area 428,103 um^2 (cap 1,063,495 - OK). Performance points 0/40 because
  T > T0 (442.94 ms); Phase 1 score is the value here.
- FEATURES.md and ATTRIBUTION.md written (with AI-use disclosure).
- NOTE: these files are in the public template clone. They must be copied
  into your PRIVATE team repository created with "Use template".

TRACK 1 - DIGITAL DESIGN: GATE 1 PASSED (STAGE 1 COMPLETE)
- Prebuilt image is private, so it was built locally from the track Dockerfile.
  Two attempts failed (Docker daemon EOF, then a containerd lease error during
  image export); the third build succeeded.
- Image siliconsprint/cva6-simd:2026 (4.72 GB) verified: Verilator 5.008 (mod),
  Spike, RISC-V GCC 13.2.0, Python 3.12.3.
- Implemented a dedicated VALU in CVA6: new fu type, custom-0 decoder path,
  issue-stage valid/busy plumbing, execute-stage result mux, lane-wise 2x32-bit
  add/sub/and/or/xor.
- Organizers' grader, Gate 1: Build PASS, VADD 1/1, mandatory set 5/5,
  Spike dependency chain 1/1, scalar smoke 53/53. Required criteria met: YES.
  (G1.5 Viva is manual.)
- Nine files to copy are in C:\Users\harsh\silicon-sprint-2026\submission\digital\
  with a README describing where each one goes.
- Stage 2 (vcfg/vstat CSRs, SEW 8/16, precise overflow under speculation) is
  NOT implemented.

TRACK 2 - MIXED SIGNAL: Q1 DRAFT
- Read all 6 question PDFs. Q1 (4-bit DAC, 100 points) is tractable.
- Built C:\Users\harsh\silicon-sprint-2026\SiliconSprint_MixedSignalTrack\Q1_DAC.asc
  from the official template: binary-weighted summing amplifier with E24-only
  resistors (160k parallel strings for the weights, 10k feedback) followed by
  a unity-gain inverter. Test bench left untouched.
- Q1_DAC.png generated analytically as a placeholder staircase figure.
  IMPORTANT: LTspice would not run headlessly here, so the .asc has NOT been
  simulated and the PNG is NOT an LTspice screenshot. Open the .asc in LTspice,
  run it, check c0..c15 in the log, and save a real screenshot before submitting.

WHAT ONLY YOU CAN DO (needs your GitHub login / the WhatsApp channel)
1. Create private team repos from each track's "Use template" link:
   ss26-dsp-<team>, ss26-aihw-<team>, etc. No forks.
2. Add collaborators SiliconSprint2026 and silicon-sprint-bphc (Read is enough).
3. Register the repos through the WhatsApp channel.
4. Copy solution files into the private repos and push often.
5. Submit your final commit SHA before 28 Nov, 5:00 PM IST.
6. Confirm the AI-use disclosures in the DSP report and ATTRIBUTION.md.

WAKE-UP CHECKLIST (deadline is 28 Nov, 5:00 PM IST - about 7 hours)
1. Create the private DSP repo and upload
   C:\Users\harsh\silicon-sprint-2026\submission\dsp\dsp_submission.zip
   - that is the strongest finished artifact.
2. Create the private AI Hardware repo and copy the three files in
   C:\Users\harsh\silicon-sprint-2026\submission\aihw\ into it
   (xtc_coproc.sv goes in rtl/, the other two at the repo root).
3. Run LTspice on Q1_DAC.asc, save a real screenshot as Q1_DAC.png.
4. Push often, then submit the final commit SHA before 5:00 PM.

REVIEW SLOTS (IST): 27 Nov 10-11 PM Review 1; 28 Nov 9 AM Review 2;
28 Nov 1 PM Review 3 (optional); 28 Nov 5 PM finale / code freeze.
