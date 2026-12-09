---
theme: seriph
addons:
  - ./shared
title: Composing with Algorithms — 09 Synthesis
titleTemplate: '%s'
layout: default
class: title
transition: slide-left
colorSchema: dark
favicon: /favicon.ico
mdc: true
---

<div class="logos">
  <img src="/figures/logo-001.png" alt="Institute of Sonology" />
  <img src="/figures/logo-002.png" alt="Royal Conservatoire The Hague" />
</div>

<div class="deck-title">Synthesis</div>

<div class="sub">
  Composing with Algorithms
  <a href="https://www.bjarni-gunnarsson.net">https://www.bjarni-gunnarsson.net</a>
</div>

---
class: light
---

# Synthesis

**Jean-Claude Risset**: *Synthesis is primarily a psychoacoustic problem: what are the appropriate parameters for the imagined sound needed?*

**J.K. Randall**: *Sound synthesis is not a scientific problem but a compositional one: "Musical composition continues to play the central role in defining the current frontiers of the aurally perceptible."*

**Koenig**: *Digital synthesis does not need "referring to a given acoustic model but rather describing the waveform \[directly\] in terms of amplitude values and time values". This avoids the goal of emulating, modelling or imitating any other instrumental or electronic paradigm.*

---

# Synthesis

Synthesizing sound with signals and the transformation of those signals to create musical material.

Techniques discussed:

- **Additive** Synthesis
- **Noise**-based Synthesis
- **Subtractive** Synthesis
- **Modulation** Synthesis
- **Physical** Modelling

---

# Timbre as Process

Risset described digital synthesis as the possibility to *compose the sound itself, not merely composing with sounds*.

Every method in this class is a small algorithm that turns a few numbers into a spectrum: a **list of partials**, a **filter** setting, a **ratio** and an **index**.

The question followed through the class is what those numbers are, and what changes when a **process** supplies them instead of a hand. The answers come from the earlier classes: formulas, distributions and selection principles, here running inside the synthesis on the server.

---

# Functions

Every example in this class is a function played on the server with `{ }.play`. There are no SynthDefs, events or patterns.

Numbers that change in time come from UGens: **Line** and **XLine** for trajectories, **LFNoise1** for drift, **Impulse** and **Dust** as clocks, and **TRand** and **TExpRand** for a new random value on every tick of a clock.

A value computed in the language, such as an array of partials, is fixed when the function is evaluated. Evaluating it again gives another.

---

# Triggers

```supercollider
// a clock, a new frequency on every tick, and a decay
{
	var trig = Impulse.kr(4);
	var freq = TExpRand.kr(200, 2000, trig);
	SinOsc.ar(freq) * Decay2.kr(trig, 0.01, 0.2) * 0.2 ! 2
}.play

// Dust ticks at random times; every tick also chooses a position
{
	var trig = Dust.kr(6);
	var freq = TExpRand.kr(100, 4000, trig);
	Pan2.ar(SinOsc.ar(freq) * Decay2.kr(trig, 0.005, 0.3), TRand.kr(-1, 1, trig), 0.2)
}.play
```

---
layout: center
class: divider
---

Additive

---

# Additive synthesis

Additive synthesis is a sound synthesis technique that creates timbre by **adding sine waves** together.

According to **Fourier** theory any periodic waveform can be broken down into a series of sine waves at different frequencies, amplitudes, and phases.

The layering of sinusoidal waves and building sounds from individual **partials** requires many oscillators and large data specification in order to obtain complex sounds.

---
class: light
---

# Additive synthesis

<div class="shot"><img src="/figures/additive-000.svg" /></div>

---

# Additive synthesis

Three sines added by hand, then an array of frequencies: one `SinOsc` for each, added by `Mix`.

```supercollider
// three sine waves added
{ SinOsc.ar(100, 0, 0.2) + SinOsc.ar(1200, 0, 0.2) + SinOsc.ar(200, 0, 0.2) ! 2 }.play;

// an array of frequencies makes an array of sines, and Mix adds them
{ Mix(SinOsc.ar([100, 200, 1200])) * 0.1 ! 2 }.play;

// ten partials at random frequencies, with a decay
{
	var env = EnvGen.kr(Env.perc(0.01, 4), doneAction: 2);
	Mix(SinOsc.ar(Array.fill(10, { exprand(100, 2000) }))) * env * 0.03 ! 2
}.play
```

---

# Cologne

The **Cologne** studio in the 1950s made much use of its sine wave oscillator. Additive synthesis was done by summing the partials on tape after recording them.

By using the sine wave as a starting point serial methods could be realized where *"everything to the last element of the note is subjected to serial permutation"* (Eimert, 1955).

This extremely laborious and time-consuming activity resulted in various developments in electronic music and for composing sound.

---

# Studie II

**Stockhausen**, *Studie II* (1954). The frequencies come from a number system rather than from a scale of the tradition: 81 frequencies from 100 Hz, each the one below times the 25th root of 5.

Every sound is a **mixture** of five sines at equal steps of that scale. The step can be one to five scale degrees, so the mixtures range from narrow to wide.

The spectrum of each sound is computed from the same rule as the material of the piece.

---
class: light
---

# Studie II

<div class="shot"><img src="/figures/studie-ii-000.svg" /></div>

---

# Studie II

The scale is one line. A mixture is five indices into it: a starting degree and a spacing.

```supercollider
// 81 frequencies from 100 Hz, each 5 ** (1/25) times the one below
~step = 5 ** (1/25);
~scale = 100 * (~step ** (0..80));

~scale.first;   // 100.0
~scale.last;    // 17246.62...

// a mixture: five sines from one degree of the scale, spaced by one to five degrees
~mixture = { |root = 20, spacing = 1, dur = 4|
	{
		var env = EnvGen.kr(Env.perc(0.01, dur), doneAction: 2);
		Mix(SinOsc.ar(~scale[root + (spacing * (0..4))])) * env * 0.04 ! 2
	}.play
};

~mixture.(20, 1);   // narrow
~mixture.(20, 5);   // wide
```

---

# The Partial Table

A spectrum is a list of numbers. In additive synthesis the list of partials is the **score** of the sound, and it can be generated by a formula instead of typed:

- **harmonic**: the fundamental times 1, 2, 3 and so on
- **stretched**: the partial numbers raised to a power a little above 1, as in piano strings
- **golden**: powers of the golden ratio, 1.618, as in Chowning's *Stria* (1977)
- **random**: values drawn from a distribution, as in the classes on Xenakis

---
class: light
---

# The Partial Table

<div class="shot"><img src="/figures/partial-tables-000.svg" /></div>

---

# The Partial Table

```supercollider
~f = 110;
~harmonic = ~f * (1..12);
~stretched = ~f * ((1..12) ** 1.05);       // each partial a little sharper than the last
~golden = ~f * (1.618 ** (0..7));          // powers of the golden ratio
~random = Array.fill(12, { exprand(110, 3000) }).sort;

// Klang plays a whole table in one UGen: frequencies, then amplitudes
{ Klang.ar(`[~stretched, 0.1 / (1..12)]) * 0.2 ! 2 }.play;

// the four tables in turn, three seconds each: Select chooses one with an index from a Line
{
	var tables = [~harmonic, ~stretched, ~golden, ~random].collect { |t| Mix(SinOsc.ar(t)) / t.size };
	Select.ar(Line.kr(0, 4, 12, doneAction: 2).min(3), tables) * 0.3 ! 2
}.play
```

---

# Risset's Bell

**Risset**, *An Introductory Catalogue of Computer Synthesized Sounds* (1969). Twenty-five sounds published with the Music V data that regenerates them.

The bell is **four parallel lists**: the ratio of each partial to the fundamental, a small detuning in Hz, an amplitude and a decay time.

Each partial has its **own decay**. The high partials die first, so the spectrum changes as the sound fades. The timbre is a process in time rather than a fixed state.

---
class: light
---

# Risset's Bell

<div class="shot"><img src="/figures/risset-bell-000.svg" /></div>

---

# Risset's Bell

Eleven sines, each with its own envelope. An array of decay times in `Env.perc` makes an array of envelopes.

```supercollider
// four parallel lists: ratio, detuning in Hz, amplitude and decay of each partial
~ratios = [0.56, 0.56, 0.92, 0.92, 1.19, 1.7, 2, 2.74, 3, 3.76, 4.07];
~detune = [0, 1, 0, 1.7, 0, 0, 0, 0, 0, 0, 0];
~amps = [1, 0.67, 1, 1.8, 2.67, 1.67, 1.46, 1.33, 1.33, 1, 1.33];
~decays = [1, 0.9, 0.65, 0.55, 0.325, 0.35, 0.25, 0.2, 0.15, 0.1, 0.075];

~bell = { |freq = 400, dur = 8|
	{
		var env = EnvGen.kr(Env.perc(0.005, ~decays * dur));
		Line.kr(0, 0, dur, doneAction: 2);
		Mix(SinOsc.ar((freq * ~ratios) + ~detune) * env * ~amps) * 0.01 ! 2
	}.play
};

~bell.(400);

~bell.(97, 20);
```

---

# Risset's Bell

The four lists stay the same. Each of three voices has its own clock, and every tick strikes a bell with a new fundamental and length.

```supercollider
{
	Mix.fill(3, {
		var trig = Dust.kr(0.4);
		var freq = TExpRand.kr(100, 1200, trig);
		var env = EnvGen.kr(Env.perc(0.005, ~decays), trig, timeScale: TExpRand.kr(1, 10, trig));
		Pan2.ar(Mix(SinOsc.ar((freq * ~ratios) + ~detune) * env * ~amps), Rand(-1, 1), 0.006)
	})
}.play
```

---

# Mutations

**Risset**, *Mutations* (1969), realized at Bell Labs for the GRM.

The opening presents the same pitches as a **melody**, then as a **chord**, then as a single **gong**-like sound whose partials are those pitches.

Because synthesis specifies every partial, the border between harmony and timbre becomes a parameter: one list can be heard as a line, a chord or a sound colour.

---

# Mutations

The frequencies of the bell on 200 Hz, read three ways. Each partial starts at its own onset: apart they are a line, together a chord, and with the bell's decays a gong.

```supercollider
~list = (200 * ~ratios) + ~detune;

~mutation = { |onsets, decays, amp|
	{
		var env = EnvGen.kr(Env([0, 0, 1, 0], [onsets, 0.005, decays]));
		Line.kr(0, 0, (onsets + decays).asArray.maxItem + 0.1, doneAction: 2);
		Mix(SinOsc.ar(~list) * env * amp) ! 2
	}.play
};

~mutation.((0..10) * 0.25, 0.6, 0.08);        // a line
~mutation.(0, 4, 0.02);                       // a chord
~mutation.(0, ~decays * 8, ~amps * 0.01);     // a gong
```

---

# Mass Additive

With many partials the individual values stop mattering, and the **distribution** they are drawn from becomes the parameter.

This is the stochastic thinking of the class on **Xenakis** applied inside the sound: a cloud of partials described by its centre and spread, which can move over time.

---

# Mass Additive

```supercollider
// sixty partials from a Gaussian distribution around 1000 Hz
{
	var env = EnvGen.kr(Env.perc(0.01, 6), doneAction: 2);
	Mix(SinOsc.ar(Array.fill(60, { 1000.gauss(200) }))) * env * 0.008 ! 2
}.play

// forty partials wandering inside a band around 1500 Hz that narrows over twenty seconds
{
	var spread = XLine.kr(8, 1.01, 20);
	var freqs = Array.fill(40, { 1500 * (spread ** LFNoise1.kr(rrand(0.2, 1.0))) });
	Mix(SinOsc.ar(freqs)) * 0.008 * EnvGen.kr(Env.linen(1, 18, 1), doneAction: 2) ! 2
}.play
```

---

# Partial Tables

<AudioEmbed src="/demos/spectra/" height="28rem" label="partial tables, interactive" />

---
layout: center
class: divider
---

Noise

---

# Noises

The **color** of a noise signal (a signal produced by a stochastic process) is generally understood to be some broad characteristic of its power spectrum.

This sense of "color" for noise signals is similar to the concept of **timbre** in music.

---

# Noise

Noises are usually named after colors. This started with **"white noise"**, a signal whose spectrum has equal power within any equal interval of frequencies. That name was given by analogy with "white light", which was (incorrectly) assumed to have such a "flat" power spectrum over the visible range.

Other color names, like **"pink"**, **"red"**, and **"blue"** were then given to noise with other spectral profiles; often (but not always) in reference to the color of light with similar spectra.

---

# Noise

```supercollider
// equal power at every frequency
{ WhiteNoise.ar(0.2) ! 2 }.play;

// -3 dB per octave
{ PinkNoise.ar(0.2) ! 2 }.play;

// -6 dB per octave
{ BrownNoise.ar(0.2) ! 2 }.play;

// random impulses, the argument is the density
{ Dust.ar(Line.kr(1, 2000, 10), 0.5) ! 2 }.play;

// a chaotic function
{ Crackle.ar(1.95, 0.3) ! 2 }.play;
```

---

# Filters

It is common to use **filters** during synthesis to shape a signal. This works best when the source being filtered has a rich spectrum.

**Low Pass**: allows all frequencies below the cutoff point to pass through.

**High Pass**: the opposite of the low pass filter, allows all frequencies above the cutoff point to pass through.

**Band Pass**: allows a band of frequencies to pass through in the centre, but stops all frequencies outside of this band.

**Band Notch/Reject**: stops a band of frequencies in the centre from passing through.

---

# Filters

`rq` is the reciprocal of Q: the bandwidth divided by the centre frequency. The smaller the `rq`, the narrower the band.

```supercollider
// low pass, the cutoff moved by a sine
{ RLPF.ar(WhiteNoise.ar(0.2), SinOsc.kr(0.5, 0, 450, 550), 0.5) ! 2 }.play;

// high pass
{ RHPF.ar(Dust.ar(1200, 0.5), Line.kr(10000, 100, 8), 0.3) ! 2 }.play;

// band pass, the band narrowing
{ BPF.ar(WhiteNoise.ar(0.5), 1000, Line.kr(1, 0.01, 8)) ! 2 }.play;

// band reject
{ BRF.ar(WhiteNoise.ar(0.2), Line.kr(100, 8000, 8), 0.5) ! 2 }.play;
```

---

# Noise Bands

Noise is the least determined spectrum, and the filter is the rule applied to it. In each of four voices every tick chooses the centre, the width and the length of a band.

```supercollider
{
	Mix.fill(4, {
		var trig = Dust.kr(1);
		var freq = TExpRand.kr(100, 8000, trig);
		var rq = TExpRand.kr(0.005, 1, trig);
		var env = EnvGen.kr(Env.sine(1), trig, timeScale: TExpRand.kr(0.1, 3, trig));
		var band = BPF.ar(WhiteNoise.ar, freq, rq) * (10000 / (freq * rq)).sqrt;   // as loud at any width
		Pan2.ar(band * env, Rand(-1, 1), 0.05)
	})
}.play

// one band narrowing from noise to almost a tone
{
	var rq = XLine.kr(1, 0.002, 12, doneAction: 2);
	BPF.ar(WhiteNoise.ar, 1200, rq) * (10000 / (1200 * rq)).sqrt * 0.05 ! 2
}.play
```

---

# Resonators

A **resonator** is a bank of narrow filters that ring when they are struck. Each **mode** is three numbers: a frequency, an amplitude and a ring time.

`Klank` takes the three lists. Like the partial table, they can be typed or computed, and a new computation gives a new object.

```supercollider
// six modes: frequencies, amplitudes and ring times, struck twice a second
{ Klank.ar(`[[211, 547, 1009, 1777, 2903, 4111], [1, 0.6, 0.5, 0.4, 0.3, 0.2],
	[3, 2, 1.5, 1, 0.7, 0.4]], Impulse.ar(0.5) * 0.1) ! 2 }.play

// twelve computed modes, struck by random impulses; evaluate again for another object
{
	var n = 12;
	Klank.ar(`[Array.fill(n, { exprand(150, 5000) }), Array.fill(n, { rrand(0.1, 1.0) }),
		Array.fill(n, { exprand(0.2, 3) })], Dust.ar(3) * 0.03) ! 2
}.play
```

---
layout: center
class: divider
---

Subtractive

---

# Subtractive Synthesis

A method of sound synthesis where partials of an audio signal (often one rich in harmonics) are **attenuated by a filter** to alter the timbre of the sound.

Can be applied to any source audio signal; the sound most commonly associated with the technique is that of analog synthesizers of the 1960s and 1970s, in which the harmonics of simple waveforms such as sawtooth, pulse or square waves are attenuated with a voltage-controlled resonant low-pass filter.

---
class: light
---

# Subtractive synthesis

<div class="shot"><img src="/figures/subtractive-000.svg" /></div>

---

# Subtractive Synthesis

On every tick a new fundamental, cutoff and resonance. The envelope also moves the cutoff, which falls to the fundamental as the sound fades.

```supercollider
// a sawtooth through a resonant low pass filter whose cutoff wanders
{ RLPF.ar(Saw.ar([97, 151], 0.2), LFNoise1.kr(0.1).range(100, 1200), 0.1) }.play;

{
	var trig = Impulse.kr(3);
	var freq = TExpRand.kr(40, 300, trig);
	var cutoff = TExpRand.kr(300, 8000, trig);
	var env = EnvGen.kr(Env.perc(0.01, 0.6), trig);
	var saw = Saw.ar(freq * [1, 1.007]).sum;
	RLPF.ar(saw, freq + (env * (cutoff - freq)), TRand.kr(0.05, 0.8, trig)) * env * 0.1 ! 2
}.play
```

---
layout: center
class: divider
---

Modulation

---

# Ring modulation

A signal processing method that **multiplies** two signals, a carrier (C) and a modulator (M).

When both are sine waves the resulting spectrum contains two frequencies, one at **C+M** and the other at **C−M**.

For richer sounds many more sidebands occur. RM can be used to make a sound "richer" or appear more "electronic".

---
class: light
---

# Ring modulation

<div class="shot"><img src="/figures/ring-mod-000.svg" /></div>

---

# Ring modulation

The sidebands are arithmetic: a sum and a difference. Feed the modulator a computed list and the set of sidebands is computed too.

```supercollider
// 400 Hz times 100 Hz: two sidebands, at 300 and 500 Hz
{ SinOsc.ar(400) * SinOsc.ar(100) * 0.2 ! 2 }.play;

// the modulator rising from 1 to 600 Hz: the sidebands move apart
{ SinOsc.ar(400) * SinOsc.ar(Line.kr(1, 600, 10)) * 0.2 ! 2 }.play;

// a computed list of modulators, one per tick: sidebands at 1000 minus and plus each one
{
	var mods = Array.series(10, 50, 97);
	var trig = Impulse.kr(1 / 0.3);
	var mod = Select.kr((PulseCount.kr(trig) - 1) % 10, mods);
	SinOsc.ar(1000) * SinOsc.ar(mod) * Decay2.kr(trig, 0.01, 0.4) * 0.2 ! 2
}.play
```

---

# Amplitude modulation

Related to RM, it also uses a carrier wave modulated by a modulator.

The difference is that AM uses a **unipolar** modulator, which means it never goes below 0.

Tremolo effects in electronic music are often based on AM.

```supercollider
// a unipolar modulator: the carrier stays, at 400 Hz, with sidebands at 300 and 500 Hz
{ SinOsc.ar(400) * SinOsc.ar(100).range(0, 1) * 0.2 ! 2 }.play;

// below 20 Hz the modulation is heard as tremolo
{ SinOsc.ar(400) * SinOsc.ar(6).range(0, 1) * 0.2 ! 2 }.play;
```

---

# FM Synthesis

Discovered by **John Chowning** in 1967.

Frequency Modulation Synthesis (or FM synthesis) is a synthesis type where the timbre of a simple waveform (such as a square, triangle, or sawtooth) is altered by modulating its frequency with a modulation waveform that is also in the audio range.

FM can result in more complex waveforms and generate a great variety of different sounds with **economic means**.

---

# FM Synthesis

If the modulator frequency in FM synthesis is lower than 30 Hz the modulation will sound like a **vibrato**. If the frequency is higher, new frequencies (**sidebands**) appear in the signal.

The frequencies of the sidebands depend on the ratio of the carrier frequency to the modulation frequency. This ratio is called the **C : M ratio**.

If the ratio is a simple integer, a harmonic spectrum is produced; otherwise an inharmonic spectrum will result.

---

# FM Synthesis

The strength of the sidebands (bandwidth and brightness of spectrum) is controlled by the **modulation index** I.

I is defined as I = D / M, where D is the depth of modulation (measured in deviation of frequency) and M is the modulation frequency.

---
class: light
---

# FM synthesis

<div class="shot"><img src="/figures/fm-000.svg" /></div>

---

# FM Synthesis

```supercollider
// a slow modulator is vibrato
{ SinOsc.ar(400 + SinOsc.kr(5, 0, 20), 0, 0.2) ! 2 }.play;

// an audio rate modulator gives sidebands
{ SinOsc.ar(400 + SinOsc.ar(50, 0, 100), 0, 0.2) ! 2 }.play;

// the index rising from 0 to 20 over eight seconds
{ PMOsc.ar(300, 550, Line.ar(0, 20, 8), 0, 0.1) ! 2 }.play;
```

---

# Ratio

The sidebands lie at the carrier plus and minus whole multiples of the modulator. With the modulator at the carrier times a **ratio**, the ratio decides where the sidebands fall.

Integer ratios put them on a harmonic series. Irrational ratios such as 1.414, 2.718 or 1.618 give inharmonic, bell-like spectra.

```supercollider
// the ratio steps through the list: integer ratios are harmonic, the others inharmonic
{
	var trig = Impulse.kr(1 / 1.5);
	var ratio = Select.kr((PulseCount.kr(trig) - 1) % 6, [1, 2, 3, 1.414, 2.718, 1.618]);
	var env = EnvGen.kr(Env.perc(0.01, 1.5), trig);
	PMOsc.ar(200, 200 * ratio, 4 * env) * env * 0.1 ! 2
}.play
```

---
class: light
---

# Index

<div class="shot"><img src="/figures/fm-sidebands-000.svg" /></div>

---

# Index

The amplitude of each sideband follows a **Bessel function** of the index. Raising the index spreads the energy over more sidebands, but each sideband rises and falls on the way, so a slider on the index does not behave linearly.

Risset found that the brightness of a brass tone follows its loudness. Chowning made that an algorithm: the index follows the **envelope**.

```supercollider
// the same ratio, the index stepping from 0 to 16
{
	var trig = Impulse.kr(1 / 1.5);
	var index = Select.kr((PulseCount.kr(trig) - 1) % 6, [0, 1, 2, 4, 8, 16]);
	var env = EnvGen.kr(Env.perc(0.01, 1.5), trig);
	PMOsc.ar(150, 150 * 1.4, index * env) * env * 0.1 ! 2
}.play

// a long sound: the index follows the envelope, so it darkens as it fades
{
	var env = EnvGen.kr(Env.perc(0.01, 4), doneAction: 2);
	PMOsc.ar(220, 220, 8 * env) * env * 0.1 ! 2
}.play
```

---

# Ratio and Index as Process

Two numbers give a whole family of spectra. Supplied by a process, the ratio and the index become material of their own: a drift, a distribution, a tendency mask.

```supercollider
// a new fundamental, index and length on every tick; the ratio drifts slowly
{
	var trig = Impulse.kr(5);
	var freq = TExpRand.kr(60, 1000, trig);
	var ratio = LFNoise1.kr(0.3).range(0.5, 4);
	var env = EnvGen.kr(Env.perc(0.01, 1), trig, timeScale: TExpRand.kr(0.1, 2, trig));
	PMOsc.ar(freq, freq * ratio, TExpRand.kr(0.5, 12, trig) * env) * env * 0.1 ! 2
}.play

// the index as a tendency mask that opens over twenty seconds
{
	var trig = Impulse.kr(1 / 0.15);
	var index = TRand.kr(0, Line.kr(0.1, 15, 20), trig);
	var env = EnvGen.kr(Env.perc(0.01, 0.3), trig);
	PMOsc.ar(110, 110 * 2.76, index * env) * env * 0.1 ! 2
}.play
```

---

# Stria

Frequencies from powers of the golden ratio and a modulator 1.618 times the carrier, after Chowning's *Stria* (1977). Four voices, each with its own clock.

```supercollider
{
	Mix.fill(4, {
		var trig = Dust.kr(0.5);
		var freq = 300 * (1.618 ** TIRand.kr(-3, 3, trig));
		var env = EnvGen.kr(Env([0, 1, 0], [1, 3], [2, -4]), trig, timeScale: TExpRand.kr(0.7, 2.5, trig));
		var sig = PMOsc.ar(freq, freq * 1.618, TRand.kr(1, 4, trig) * env) * env;
		Pan2.ar(sig, Rand(-1, 1), 0.05)
	})
}.play
```

---

# Control

Each method has its own **parameters**, and they are where the model shows through. Additive needs a value for every partial; FM needs two numbers for a whole spectrum.

David Wessel (1979) proposed arranging timbres in a **space** whose axes are perceptual, and controlling synthesis by moving through it.

A method that is cheap to compute is not always easy to compose with. A process that supplies the parameters is one way of making the space playable.

---
layout: center
class: divider
---

Modelling

---

# Physical Modelling

Methods in which the waveform of the sound to be generated is computed by using a **mathematical model** to simulate a physical source of sound, usually a musical instrument.

Such a model is usually made of laws obtained from physics that control the sound production and will have several parameters a user will focus on.

The model often includes constants (for describing spaces or physical materials) but also time-dependent functions modeling the interaction with the external world (how an instrument is played).

---

# Physical Modelling

In many cases PM techniques can be split into **excitation** and **resonance** models.

Excitation is mostly generated by noise sources while the resonances use delay lines.

A well known example is the **Karplus-Strong** method where a short noise burst is fed through a filtered delay line to simulate the sound of a hammered or plucked string or percussion instrument.

---

# Physical Modelling

The delay time is one period of the pitch, `1 / freq`. The brightness of the burst is a parameter of its own, set by a low pass filter.

```supercollider
// a noise burst through a delay line with feedback: Karplus-Strong
{
	var midiPitch = 40.3, delayDecay = 0.5;
	var delayTime = midiPitch.midicps.reciprocal;
	var burst = WhiteNoise.ar(EnvGen.kr(Env.perc(0, 0.001), Impulse.kr(1 / delayDecay)));
	CombL.ar(burst, delayTime, delayTime, delayDecay, add: burst) * 0.3 ! 2
}.play

// four strings, each plucked at random times with a new length, brightness and decay
{
	Mix.fill(4, {
		var trig = Dust.kr(1.5);
		var freq = TExpRand.kr(60, 1500, trig);
		var burst = LPF.ar(WhiteNoise.ar, TExpRand.kr(300, 16000, trig)) * EnvGen.ar(Env.perc(0, 0.01), trig);
		var string = CombL.ar(burst, 0.05, freq.reciprocal, TExpRand.kr(0.5, 4, trig));
		Pan2.ar(LeakDC.ar(string), Rand(-1, 1), 0.15)
	})
}.play
```

---

# Combining Methods

One function can hold a form. Each method is multiplied by a **window**, an envelope that is open from its start time to its end: strings, then FM, then a bell.

```supercollider
{
	var window = { |start, len| EnvGen.kr(Env([0, 0, 1, 1, 0], [start, 0.05, len - 0.1, 0.05])) };
	var trig, env, freq, strings, fm, bell;

	trig = Impulse.kr(8);
	freq = TExpRand.kr(60, 400, trig);
	strings = CombL.ar(WhiteNoise.ar * EnvGen.ar(Env.perc(0, 0.01), trig), 0.05, freq.reciprocal, 2);

	trig = Impulse.kr(10);
	env = EnvGen.kr(Env.perc(0.01, 0.3), trig);
	freq = TExpRand.kr(100, 800, trig);
	fm = PMOsc.ar(freq, freq * LFNoise1.kr(1).range(0.5, 4), TExpRand.kr(1, 10, trig) * env) * env;

	env = EnvGen.kr(Env([0, 0, 1, 0], [12, 0.005, ~decays * 10]));
	bell = Mix(SinOsc.ar((97 * ~ratios) + ~detune) * env * ~amps);

	Line.kr(0, 0, 23, doneAction: 2);
	(LeakDC.ar(strings) * 0.3 * window.(0, 6)) + (fm * 0.1 * window.(6, 6)) + (bell * 0.01) ! 2
}.play
```

---

# Listening

- **Karlheinz Stockhausen**, *Studie II* (1954): sine mixtures from a scale of the 25th root of 5
- **Jean-Claude Risset**, *Mutations* (1969): one set of pitches as melody, chord and timbre
- **John Chowning**, *Stria* (1977): FM with frequencies and ratios from the golden ratio
- **Horacio Vaggione**, *Schall* (1995): textures built from very many small sounds

---

# Next Steps

- Run *Synthesis.scd* from the top. It holds every example from the slides, in order
- Write a partial table with a **formula** of your own and play it with `Klang`
- Give Risset's bell **another set of decays** and listen to how the sound fades
- Drive the **ratio** and **index** of `PMOsc` with `TRand`, `TExpRand` and a tendency mask
- Open the **Partial Tables** tool and copy a table you like into SuperCollider

---
layout: center
class: divider
---

Exercises

---

# Exercises

Twenty-two short ones first, one method at a time, then combined with the earlier classes. Then six longer ones, numbered on from 23, of which the first five are last year's.

*Exercises.scd* has all of them with space to write. Every answer is a function played with `{ }.play`.

---

# Additive

1. Four sines with the frequencies `[97, 211, 389, 1543]`, added with `Mix`.
2. A harmonic table of 16 partials on 55 Hz with `Klang`, each partial's amplitude 0.1 divided by its number.
3. The same table stretched with an exponent of 1.1.
4. Ten partials from 200 Hz, each 1.3 times the one below.
5. Risset's bell on a fundamental of 150 Hz, fifteen seconds long.
6. Risset's bell struck once a second by `Impulse`, its fundamental drifting with `LFNoise1` between 100 and 1000 Hz and held by `Latch`.

---

# Noise, Filters and Subtractive

7. Pink noise through a band pass filter whose centre moves with `LFNoise1`.
8. White noise through `BPF` with an `rq` that goes from 1 to 0.005 over ten seconds, with `XLine`.
9. `Klank` with five modes whose frequencies come from a formula of your own.
10. A saw on 41 Hz through `RLPF`, with a new cutoff from `TExpRand(200, 10000)` four times a second.
11. A saw on 82 Hz through `RLPF`, with an `rq` that drifts with `LFNoise1` between 0.05 and 1.

---

# Modulation and Modelling

12. Ring modulation of 700 Hz by 130 Hz. Compute the two sidebands, then play them as two sines.
13. A fixed carrier ring modulated by a modulator from `TExpRand(20, 2000)`, a new value on every tick of `Dust`.
14. `PMOsc` with a ratio that steps through `[1, 2, 3.5, 1.414]`, with `PulseCount` and `Select`.
15. `PMOsc` with an index that rises from 0 to 12 over twenty seconds, with `Line`.
16. Compute the first five sidebands above a carrier of 200 Hz with a ratio of 1.5.
17. Six Karplus-Strong strings with frequencies of your own, each plucked by its own `Dust`.
18. A string plucked at random frequencies in which higher strings are shorter: the decay time is 200 divided by the frequency.

---

# With Earlier Classes

19. **Koenig**: the ratio of `PMOsc` as a **Series** over `[1.414, 2.76, 3.1, 1.618]`, scrambled in the language and stepped through on the server.
20. **Xenakis**: sixty partials from a Gaussian distribution whose centre rises from 300 to 3000 Hz over fifteen seconds, with `XLine`.
21. **Koenig**: a **tendency mask** on the cutoff of a saw through `RLPF`, with `TExpRand` and two `XLine`s.
22. **Selection**: `Select.ar` chooses between a string, an FM sound and a noise band, with an index from `TIRand` on every tick.

---

# Exercises

23. Create a sound movement that contains a sine wave and a noise.

24. Create a cluster of sine waves (10 or more) at random frequencies.

25. Create a subtractive synthesis with a saw wave and a lowpass filter.

26. Combine different moments of noise types where each is filtered in a different way.

27. Create an FM sound using two carrier waves, each one being modulated by a different modulator.

28. A piece of one minute in one function in which each section uses another synthesis method, and every parameter comes from `Line`, `LFNoise1`, `TRand` or `TExpRand`.

<span class="workshop">- workshop -</span>
