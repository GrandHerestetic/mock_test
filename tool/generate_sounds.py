"""Render the two short UI sounds using only Python's standard library."""
from math import exp, pi, sin
from pathlib import Path
from struct import pack
import wave

RATE = 44100
OUT = Path(__file__).resolve().parents[1] / "assets" / "audio"


def note(t, hz, decay):
    if t < 0:
        return 0
    phase = 2 * pi * hz * t
    attack = 1 - exp(-t / 0.002)
    return attack * (sin(phase) * exp(-t / decay)
                     + 0.22 * sin(3.02 * phase) * exp(-4 * t / decay)
                     + 0.08 * sin(5.4 * phase) * exp(-8 * t / decay))


def render(name, duration, sound, peak):
    samples = [sound(i / RATE) * min(1, (duration - i / RATE) / 0.018)
               for i in range(round(RATE * duration))]
    gain = 32767 * peak / max(map(abs, samples))
    with wave.open(str(OUT / name), "wb") as wav:
        wav.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        wav.writeframes(b"".join(pack("<h", round(x * gain)) for x in samples))


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    render("tap.wav", 0.066,
           lambda t: note(t, 680, 0.011) + 0.42 * note(t, 1080, 0.008), 0.16)
    render("ready.wav", 0.58,
           lambda t: note(t, 659.25, 0.085) + 0.8 * note(t - 0.135, 987.77, 0.10), 0.12)
