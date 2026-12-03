"""Generate original, license-free short chiptune effects for the game."""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "assets" / "audio"
RATE = 22_050


def render(name: str, duration: float, sample_fn) -> None:
    count = round(duration * RATE)
    data = bytearray()
    for index in range(count):
        t = index / RATE
        envelope = min(1.0, t / 0.008) * max(0.0, min(1.0, (duration - t) / 0.035))
        sample = max(-1.0, min(1.0, sample_fn(t, duration) * envelope * 0.7))
        data.extend(struct.pack("<h", round(sample * 32767)))
    OUTPUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUTPUT / name), "wb") as sound:
        sound.setnchannels(1)
        sound.setsampwidth(2)
        sound.setframerate(RATE)
        sound.writeframes(data)


def oscillator(phase: float, shape: str = "square") -> float:
    if shape == "triangle":
        return 2.0 * abs(2.0 * ((phase / (2.0 * math.pi)) % 1.0) - 1.0) - 1.0
    return 1.0 if math.sin(phase) >= 0.0 else -1.0


def note_sequence(notes: list[tuple[float, float]], shape: str = "square"):
    boundaries: list[tuple[float, float, float]] = []
    cursor = 0.0
    for frequency, length in notes:
        boundaries.append((cursor, cursor + length, frequency))
        cursor += length

    def sample(t: float, _duration: float) -> float:
        for start, end, frequency in boundaries:
            if start <= t < end:
                local = t - start
                fade = min(1.0, local / 0.012, (end - t) / 0.02)
                phase = 2.0 * math.pi * frequency * local
                return oscillator(phase, shape) * fade
        return 0.0

    return sample


def main() -> None:
    render("ui_confirm.wav", 0.16, note_sequence([(660.0, 0.07), (990.0, 0.09)], "triangle"))
    render("jump.wav", 0.20, lambda t, duration: oscillator(2.0 * math.pi * (160.0 * t + 360.0 * t * t / (2.0 * duration)), "triangle"))
    render("repair.wav", 0.38, note_sequence([(523.25, 0.09), (659.25, 0.09), (783.99, 0.09), (1046.5, 0.11)], "triangle"))
    render("answer_correct.wav", 0.31, note_sequence([(784.0, 0.08), (988.0, 0.08), (1175.0, 0.15)], "square"))
    render("answer_wrong.wav", 0.24, note_sequence([(247.0, 0.11), (185.0, 0.13)], "triangle"))
    render("damage.wav", 0.24, lambda t, duration: 0.65 * oscillator(2.0 * math.pi * (430.0 * t - 600.0 * t * t / (2.0 * duration)), "square") + 0.2 * math.sin(2.0 * math.pi * 61.0 * t))
    rng = random.Random(71)

    def destruction(t: float, duration: float) -> float:
        frequency = 760.0 - 620.0 * (t / duration)
        return 0.55 * oscillator(2.0 * math.pi * frequency * t, "triangle") + 0.24 * rng.uniform(-1.0, 1.0)

    render("robot_destroy.wav", 0.42, destruction)
    print("Generated 7 original WAV effects in assets/audio (22.05 kHz, mono, 16-bit).")


if __name__ == "__main__":
    main()
