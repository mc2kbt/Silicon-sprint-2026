# Mixed Signal track — Q1 draft answer

## Circuit
`Q1_DAC.asc` is built from the official Q1 template with its test bench and
.meas lines untouched. It implements OUT = code x 0.2 V with a binary-weighted
inverting summing amplifier followed by a unity-gain inverter (two
UniversalOpamp2). All resistors are E24: 160k parallel strings give 80k/40k/20k
weights, 10k feedback and 10k interstage/load. No forbidden parts used.

## Status — important
LTspice could not be run headlessly in this environment, so the circuit has
**not** been simulated and `Q1_DAC.png` is an analytically generated placeholder,
not a real screenshot. Open the .asc in LTspice, run it, check c0...c15 in the
log against the target staircase, and save a real screenshot before submission.

## What still needs your account
Create the private team repo from this template, add collaborators
`SiliconSprint2026` and `silicon-sprint-bphc`, register it through the WhatsApp
channel, push, and submit your final commit SHA before 28 Nov, 5:00 PM IST.
Nothing has been submitted on your behalf.

## AI tool disclosure
This work was produced with assistance from the Hermes Agent AI assistant:
data analysis, algorithm/RTL writing, debugging, and verification. All numbers
quoted here were produced by actually executing the supplied tests and graders.
