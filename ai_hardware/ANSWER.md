# Hardware for AI track — solution and measured answer

## What was implemented
`rtl/xtc_coproc.sv` implements all 12 Xtc instructions: XLD, XST, XBC.W, XMV.X,
XMAC4, XRQ (and XRQ.R), XADD.B, XMAX, XEXP, XSUM, XRCP and XISQRT, including
PCPI handshaking, DTCM port-B timing, trace reporting and reserved-encoding
traps. Expensive instructions are spread across several PCPI cycles so the
synthesised area stays low.

## Verification (`make test`, supplied toolchain)
- 1. instructions .............. PASS 12/12 groups
- 2. one attention head ........ PASS
- 3. full tiny GPT model ....... PASS, byte-exact, 15,758,242 cycles
- 4. load/store ordering ....... PASS
- 5. reserved encodings ........ PASS 28/28
- Result: **5/5 passed**

## Synthesis (`make perf`)
Area 428,103 um^2 against a cap of 1,063,495 um^2 (OK). Clock 43.625 ns,
T = 687 ms against T0 = 442.94 ms, so the Phase 2 speed score is 0/40.
Phase 1 is complete; speed optimisation was not achieved.

## Files changed
`rtl/xtc_coproc.sv`, `FEATURES.md`, `ATTRIBUTION.md`.

## What still needs your account
Create the private team repo from this template, add collaborators
`SiliconSprint2026` and `silicon-sprint-bphc`, register it through the WhatsApp
channel, push, and submit your final commit SHA before 28 Nov, 5:00 PM IST.
Nothing has been submitted on your behalf.

## AI tool disclosure
This work was produced with assistance from the Hermes Agent AI assistant:
data analysis, algorithm/RTL writing, debugging, and verification. All numbers
quoted here were produced by actually executing the supplied tests and graders.
