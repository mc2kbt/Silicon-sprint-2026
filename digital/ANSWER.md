# Digital Design track — solution and measured answer

## What was implemented
A dedicated VALU functional unit integrated into CVA6 for the five mandatory
packed-SIMD instructions (VADD, VSUB, VAND, VOR, VXOR) at SEW = 32. It uses a
new fu type, a custom-0 decode path with illegal traps for reserved encodings,
issue-stage valid/busy plumbing, an execute-stage result mux and a lane-wise
2 x 32-bit arithmetic module.

## Gate 1 result — organizers' own grader
- G1.0 Build .................. PASS
- G1.1 VADD end to end ........ 1/1
- G1.2 Mandatory set .......... 5/5 (required >= 4/5)
- G1.3 Dependency chain ....... 1/1 (self-check + Spike)
- G1.4 Scalar smoke ........... 53/53
- G1.5 Viva ................... MANUAL
- **Required criteria met: YES**

## Files changed (nine)
`cva6/core/valu.sv` (new), `cva6/core/include/ariane_pkg.sv`,
`cva6/core/decoder.sv`, `cva6/core/issue_read_operands.sv`,
`cva6/core/issue_stage.sv`, `cva6/core/ex_stage.sv`, `cva6/core/cva6.sv`,
`cva6/core/Flist.cva6`, and this answer file.

## Not implemented
Stage 2: vcfg/vstat CSRs, SEW 8/16 and precise overflow status under speculation.

## What still needs your account
Create the private team repo from this template, add collaborators
`SiliconSprint2026` and `silicon-sprint-bphc`, register it through the WhatsApp
channel, push, and submit your final commit SHA before 28 Nov, 5:00 PM IST.
Nothing has been submitted on your behalf.

## AI tool disclosure
This work was produced with assistance from the Hermes Agent AI assistant:
data analysis, algorithm/RTL writing, debugging, and verification. All numbers
quoted here were produced by actually executing the supplied tests and graders.
