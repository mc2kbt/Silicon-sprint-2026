# DSP track — solution and measured answer

## Method
The interference in the supplied data is narrowband and time-varying: single
tones, multi-tone mixtures and swept chirps. The message is broadband. The
solution tracks the strongest STFT bin relative to a 31-bin local median in the
800-7000 Hz band, per frame, fills gaps by nearest-neighbour interpolation,
median-filters the track over 7 frames, and applies a 60 Hz notch with linear
skirts. STFT: nperseg 2048, hop 512, Hann. Phase 2 adds a regularised NLMS stage
driven by the optional reference signal.

## Measured results (exact grader metric, provided data)
- Validation: mean SNR improvement **+4.10 dB**; worst case +1.82 dB; best +8.45 dB; all 10 cases improved.
- Development: mean +4.43 dB (used for tuning only, never quoted as validation).
- Output contract verified: 80,000 samples, float32, finite, amplitude clipped to [-1, 1].

## Submission files
`submission/dsp_submission.zip` contains solution.py, requirements.txt,
validation_results.csv and technical_report.pdf. The four loose files are also
in `submission/` for inspection. Run with:
`python -c "import solution; y = solution.solve(mixture, 16000)"`
Pass a reference array as the third argument for Phase 2.

## What still needs your account
Create the private team repo from this template, add collaborators
`SiliconSprint2026` and `silicon-sprint-bphc`, register it through the WhatsApp
channel, push, and submit your final commit SHA before 28 Nov, 5:00 PM IST.
Nothing has been submitted on your behalf.

## AI tool disclosure
This work was produced with assistance from the Hermes Agent AI assistant:
data analysis, algorithm/RTL writing, debugging, and verification. All numbers
quoted here were produced by actually executing the supplied tests and graders.
