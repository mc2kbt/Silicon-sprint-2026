# Attribution

## Code

The implementation in `rtl/xtc_coproc.sv` was written for this submission. It
implements all 12 Xtc instructions (XLD, XST, XBC.W, XMV.X, XMAC4, XRQ, XADD.B,
XMAX, XEXP, XSUM, XRCP, XISQRT), the PCPI handshake and the trace interface.

No third-party RTL, IP block, or code from another team was used. The remaining
files in the repository (`rtl/picorv32.v`, `rtl/soc_top.sv`, `rtl/tcm.sv`,
`rtl/mmio.sv`, the firmware, test benches and toolchain) are the unmodified
files supplied by the organisers.

The 256 EXP_LUT constants were transcribed from the frozen table in the
official `docs/ISA_SPEC.md` (section 6); they were not recomputed.

## AI tool disclosure

This design was developed with the assistance of the Hermes Agent AI
assistant. The assistant read the ISA specification and the reference model,
wrote the SystemVerilog coprocessor, debugged it against the supplied
verification tests, and performed synthesis/timing analysis. All results
quoted in the notes were produced by actually running `make test` and
`make perf` in the supplied toolchain container.
