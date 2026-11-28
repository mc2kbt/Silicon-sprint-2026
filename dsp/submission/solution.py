"""
SiliconSprint 2026 - DSP Track submission
Phase 1: blind recovery of a message signal from narrowband/swept interference.
Phase 2: additional adaptive cancellation using a reference signal.

Public API (what the grader calls):
    solve(mixture, fs=16000, reference=None) -> numpy.ndarray (float32, 80000 samples)

The same function handles both phases: pass the reference signal for Phase 2,
omit it for Phase 1.  Inputs are 1-D numpy arrays; the returned array has the
same length as the mixture and contains only finite values.
"""

import numpy as np
from scipy.signal import stft, istft, medfilt

FS_DEFAULT = 16000


def _adaptive_notch(x, fs=FS_DEFAULT, nperseg=2048, hop=512, thresh_db=6.0,
                    width_hz=60.0, lo_hz=800.0, hi_hz=7000.0):
    """Track and suppress a time-varying narrowband interferer.

    For each STFT frame, the strongest spectral peak relative to its local
    median is taken as the interference frequency (the message is broadband,
    the interferer is a tonal/swept component).  Undetected frames are filled
    by nearest-neighbour interpolation and the track is median-filtered before
    applying a narrow notch with linear skirts.
    """
    f, t, Z = stft(x, fs, nperseg=nperseg, noverlap=nperseg - hop)
    power = np.abs(Z) ** 2
    nf, nt = power.shape

    k = 31
    padded = np.pad(power, ((k, k), (0, 0)), mode="edge")
    local_med = np.array([np.median(padded[i:i + 2 * k + 1], axis=0)
                          for i in range(nf)])
    prominence = 10 * np.log10((power + 1e-15) / (local_med + 1e-15))

    band = np.where((f >= lo_hz) & (f <= hi_hz))[0]
    track = np.full(nt, np.nan)
    for j in range(nt):
        seg = prominence[band, j]
        i = int(np.argmax(seg))
        if seg[i] > thresh_db:
            track[j] = f[band[i]]

    good = ~np.isnan(track)
    if good.sum() > 3:
        for j in np.where(~good)[0]:
            before = np.where(good[:j])[0]
            after = np.where(good[j:])[0]
            if len(before):
                track[j] = track[before[-1]]
            elif len(after):
                track[j] = track[after[0] + j]
            else:
                track[j] = 2000.0
        track = medfilt(track, 7)
    else:
        track[:] = 2000.0

    gain = np.ones((nf, nt))
    for j in range(nt):
        d = np.abs(f - track[j])
        skirt = np.where(d <= width_hz / 2, 1.0,
                         np.maximum(0.0, 1.0 - (d - width_hz / 2) / width_hz))
        gain[:, j] = np.clip(1.0 - skirt, 0.0, 1.0)

    _, y = istft(Z * gain, fs, nperseg=nperseg, noverlap=nperseg - hop)
    y = np.real(y[:len(x)])
    return np.asarray(y, dtype=np.float32)


def _nlms(mixture, reference, order=256, mu=0.25, eps=1e-6):
    """Normalised least-mean-squares cancellation of reference-correlated noise.

    The reference is only representative of the interference, not an exact
    copy, so the filter is intentionally leaky/regularised and the step size is
    modest.  It is applied to the Phase-1 cleaned signal, which removes the
    narrowband component before the adaptive stage handles the rest.
    """
    x = np.asarray(reference, dtype=np.float64)
    d = np.asarray(mixture, dtype=np.float64)
    n = min(len(x), len(d))
    w = np.zeros(order)
    buf = np.zeros(order)
    out = np.zeros(n)
    for i in range(n):
        buf[1:] = buf[:-1]
        buf[0] = x[i]
        y = float(np.dot(w, buf))
        e = d[i] - y
        norm = float(np.dot(buf, buf)) + eps
        w += mu * e * buf / norm
        out[i] = e
    return out


def solve(mixture, fs=FS_DEFAULT, reference=None):
    """Recover the message signal from a noisy mixture.

    Parameters
    ----------
    mixture : 1-D array_like
        Noisy input signal (float32, 16000 Hz, 80000 samples in this challenge).
    fs : int
        Sampling frequency.
    reference : 1-D array_like or None
        Phase-2 reference signal.  When supplied, an NLMS stage is applied in
        addition to the blind adaptive notch.

    Returns
    -------
    numpy.ndarray
        Recovered signal, float32, same length as `mixture`.
    """
    mix = np.asarray(mixture, dtype=np.float64).ravel()
    if mix.size == 0:
        return np.zeros(0, dtype=np.float32)

    y = _adaptive_notch(mix, fs=fs)

    if reference is not None:
        ref = np.asarray(reference, dtype=np.float64).ravel()
        if ref.size:
            if ref.size < y.size:
                ref = np.pad(ref, (0, y.size - ref.size))
            elif ref.size > y.size:
                ref = ref[:y.size]
            y = _nlms(y, ref)

    y = np.nan_to_num(y, nan=0.0, posinf=0.0, neginf=0.0)
    y = np.clip(y, -1.0, 1.0)
    return y.astype(np.float32)
