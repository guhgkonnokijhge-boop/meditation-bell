#!/usr/bin/env python3
"""Synthesize the three meditation bell sounds into MeditationBell/.

The .wav files are generated at CI build time instead of being committed,
because GitHub's web upload rejects large binaries. Pure stdlib, so it runs
anywhere Python 3 does (including the GitHub macOS runner).

Each bell is a sum of sine partials with exponential decay:
  temple.wav  low temple bell,  ~196 Hz fundamental, 7 s, long decay
  bowl.wav    singing bowl,     ~432 Hz fundamental, 8 s, slow beating
  chime.wav   high chime,      ~1568 Hz fundamental, 4 s, short decay
Format matches the originals: 44.1 kHz, mono, 16-bit PCM.
"""

import math
import os
import struct
import wave

SAMPLE_RATE = 44100
OUTPUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "MeditationBell")

# (filename, duration_s, [(freq_hz, amplitude, decay_tau_s), ...])
# Partials use bell-like inharmonic ratios; higher partials decay faster.
BELLS = [
    (
        "temple.wav",
        7.0,
        [
            (98.0, 0.35, 3.5),    # hum tone (octave below prime)
            (196.0, 1.00, 2.8),   # prime
            (233.0, 0.45, 1.6),   # tierce (~minor third)
            (294.0, 0.55, 2.0),   # quint
            (392.0, 0.65, 1.4),   # nominal (octave)
            (587.0, 0.25, 0.8),
            (784.0, 0.18, 0.5),
            (1175.0, 0.08, 0.25),
        ],
    ),
    (
        "bowl.wav",
        8.0,
        [
            (432.0, 1.00, 3.2),
            (434.0, 0.55, 3.0),   # slight detune -> slow beating shimmer
            (864.0, 0.50, 2.2),
            (1296.0, 0.28, 1.5),
            (1728.0, 0.14, 0.9),
            (2160.0, 0.07, 0.5),
        ],
    ),
    (
        "chime.wav",
        4.0,
        [
            (1568.0, 1.00, 1.1),
            (2093.0, 0.55, 0.8),
            (2637.0, 0.35, 0.55),
            (3136.0, 0.30, 0.45),
            (4186.0, 0.12, 0.25),
        ],
    ),
]

PEAK = 0.92  # normalize to just under full scale


def synthesize(duration, partials):
    n = int(SAMPLE_RATE * duration)
    attack = int(SAMPLE_RATE * 0.005)       # 5 ms fade-in, avoids click
    release = int(SAMPLE_RATE * 0.05)       # 50 ms fade-out at the tail
    samples = [0.0] * n
    for freq, amp, tau in partials:
        step = 2.0 * math.pi * freq / SAMPLE_RATE
        decay = math.exp(-1.0 / (tau * SAMPLE_RATE))
        env = amp
        phase = 0.0
        for i in range(n):
            samples[i] += env * math.sin(phase)
            phase += step
            env *= decay
    for i in range(attack):
        samples[i] *= i / attack
    for i in range(release):
        samples[n - 1 - i] *= i / release
    peak = max(abs(s) for s in samples) or 1.0
    scale = PEAK * 32767.0 / peak
    return [max(-32768, min(32767, int(round(s * scale)))) for s in samples]


def write_wav(path, samples):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(struct.pack("<%dh" % len(samples), *samples))


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    for filename, duration, partials in BELLS:
        path = os.path.join(OUTPUT_DIR, filename)
        write_wav(path, synthesize(duration, partials))
        print("wrote %s (%.1fs, %d bytes)" % (path, duration, os.path.getsize(path)))


if __name__ == "__main__":
    main()
