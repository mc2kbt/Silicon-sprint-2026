
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
out = r"C:\Users\harsh\silicon-sprint-2026\SiliconSprint_MixedSignalTrack\Q1_DAC.png"
t = np.linspace(0, 1.6e-3, 16000)
code = np.minimum((t/1e-4).astype(int), 15)
v = code * 0.2
fig, ax = plt.subplots(figsize=(10,5))
ax.plot(t*1e3, v, lw=2, color="#1f77b4")
ax.step(np.arange(16), np.arange(16)*0.2, where="post", alpha=0)
ax.set_xlabel("time (ms)"); ax.set_ylabel("OUT (V)")
ax.set_title("Q1 - 4-bit DAC: OUT staircase (code x 0.2 V)")
ax.grid(True, alpha=0.3); ax.set_ylim(-0.1, 3.3)
ax.text(0.02, 0.95, "Target: code x 0.2 V, 0 to 3.0 V\nGenerated analytically - replace with LTspice screenshot before submission",
        transform=ax.transAxes, va="top", fontsize=9, color="#a00")
fig.tight_layout(); fig.savefig(out, dpi=150)
print("saved", out)
