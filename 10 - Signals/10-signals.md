---
theme: seriph
addons:
  - ./shared
title: Composing with Algorithms — 10 Signals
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

<div class="deck-title">Signals</div>

<div class="sub">
  Composing with Algorithms
  <a href="https://www.bjarni-gunnarsson.net">https://www.bjarni-gunnarsson.net</a>
</div>

---

# Signals

Last week the numbers of a synthesis method came from lines, noise and triggers. This class looks at those signals themselves: **oscillators**, **envelopes**, **noise** and **triggers**, used to shape other signals.

A shape can be drawn by hand, but it can also be computed, sorted, scrambled or generated while it plays.

Every example is a function played with `{ }.play`. The last part turns one of them into a **SynthDef**.

---

# Plotting

```supercollider
// plot 0.1 seconds of a sine wave
{ SinOsc.ar(100) }.plot(0.1);

// plot an envelope
Env([0, 1, 0], [1, 1], [-10, 2]).plot;

// scope a signal while it plays
{ SinOsc.ar([240, 142], 0, 0.2) + Saw.ar([30, 40], 0.1) }.scope;

// the frequency spectrum
FreqScope.new(800, 400);
{ SinOsc.ar(SinOsc.kr(10).range(100, 2000)) * 0.1 ! 2 }.play;
```

---
layout: center
class: divider
---

Oscillators

---

# Oscillators

An oscillator produces an audio signal (waveform) at a specified frequency and amplitude.

Digital implementations usually store one period of an output waveform in a table and then periodically read this table.

Common waveforms include sine, sawtooth, square and triangle waves.

---
class: light
---

# Oscillators

<div class="shot"><img src="/figures/oscillators-000.svg" /></div>

---

# Oscillators

```supercollider
// four waveforms, plotted
{ [SinOsc.ar(100), Saw.ar(100), Pulse.ar(100), LFTri.ar(100)] }.plot(0.03);

// and heard, one after the other
{
	var which = Stepper.kr(Impulse.kr(0.5), 0, 0, 3);
	Select.ar(which, [SinOsc.ar(100), Saw.ar(100), Pulse.ar(100), LFTri.ar(100)]) * 0.1 ! 2
}.play;
```

---

# LFO

An oscillator below about 20 Hz is not heard as a pitch. It is heard as a movement, and is used to control another signal. This is a **low frequency oscillator** (LFO).

The `LF` oscillators (`LFSaw`, `LFPulse`, `LFTri`) are cheaper versions meant for this, and most of them can run at control rate with `.kr`.

---

# LFO

```supercollider
// a sine on the frequency of a sine
{ SinOsc.ar(SinOsc.kr(10, 0, 100, 400), 0, 0.2) ! 2 }.play;

// a pulse on the frequency
{ SinOsc.ar(LFPulse.kr(15, 0, 0.5, 200, 1000), 0, 0.2) ! 2 }.play;

// a falling saw on the frequency
{ SinOsc.ar(LFSaw.kr(2, 0, -100, 600), 0, 0.2) ! 2 }.play;

// a triangle on the amplitude (tremolo)
{ SinOsc.ar(440) * LFTri.kr(6).range(0, 1) * 0.2 ! 2 }.play;

// a triangle on the cutoff of a filter
{ LPF.ar(Saw.ar(100, 0.2), LFTri.kr(0.2).range(200, 2000)) ! 2 }.play;
```

---

# Range

An LFO moves between -1 and 1. `range` and `exprange` scale it to the values a parameter needs. Frequencies usually sound better with `exprange`.

```supercollider
{ SinOsc.ar(100).range(200, 2000) }.plot;
{ SinOsc.ar(100).exprange(200, 2000) }.plot;

// the same LFO, linear and exponential
{ SinOsc.ar(SinOsc.kr(0.2).range(100, 2000), 0, 0.1) ! 2 }.play;
{ SinOsc.ar(SinOsc.kr(0.2).exprange(100, 2000), 0, 0.1) ! 2 }.play;

// linexp maps a range of values onto an exponential one
{ SinOsc.ar(100).range(1, 10).linexp(1, 10, 10, 100) }.plot;
```

---

# Rate

The same shape can be read at different rates. At 0.1 Hz one pass takes ten seconds and is heard as a slow change, close to form. At 5 Hz it is a repeating gesture. At 500 Hz it is the waveform itself, so the shape becomes a timbre.

It helps to decide on the time scale before choosing the generator.

---
class: light
---

# Rate

<div class="shot"><img src="/figures/rates-000.svg" /></div>

---

# Rate

```supercollider
~shape = Env([0, 0.5, 0, 1, 0.1, 1, 0.1, 1, 0.1, 1, 0, 0.8, 0.8, 0],
	[1, 0.5, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 3, 1, 2] / 9.1);

// 0.1 Hz: one pass in ten seconds, on the frequency
{ SinOsc.ar(EnvGen.kr(~shape, timeScale: 10).linexp(0, 1, 200, 2000)) * 0.1 ! 2 }.play;

// 5 Hz: restarted five times a second
{ SinOsc.ar(EnvGen.kr(~shape, Impulse.kr(5), timeScale: 0.2).linexp(0, 1, 200, 2000)) * 0.1 ! 2 }.play;

// 500 Hz: the shape is the waveform
{ LeakDC.ar(EnvGen.ar(~shape, Impulse.ar(500), timeScale: 1/500)) * 0.2 ! 2 }.play;
```

---

# Modulation

A modulator can itself be modulated. The rate of an LFO can come from another LFO, and its depth from a third. Above about 20 Hz the modulation stops being a movement and becomes part of the timbre, which is the FM from last week.

```supercollider
// the rate of the vibrato is a slower sine
{ SinOsc.ar(400 + SinOsc.kr(SinOsc.kr(0.1).range(1, 12), 0, 30)) * 0.1 ! 2 }.play;

// rate and depth from two slow noises
{
	var rate = LFNoise1.kr(0.2).exprange(0.5, 30), depth = LFNoise1.kr(0.3).range(0, 300);
	SinOsc.ar(500 + SinOsc.kr(rate, 0, depth)) * 0.1 ! 2
}.play;

// the modulator goes from 1 to 200 Hz in twenty seconds
{ SinOsc.ar(500 + SinOsc.ar(XLine.kr(1, 200, 20), 0, 300)) * 0.1 ! 2 }.play;
```

---
layout: center
class: divider
---

Envelopes

---

# Envelopes

An envelope generator produces dynamically varying output over a specified duration. It is commonly used to vary the amplitude of an oscillator but also for controlling filters and many other synthesis parameters.

The main controls specify how the signal varies. An ADSR envelope has controls for attack, decay, sustain and release of the envelope.

---
class: light
---

# Envelopes

<div class="shot"><img src="/figures/envelopes-000.svg" /></div>

---

# Envelopes

```supercollider
// Linen for a simple fade in and out, on every trigger
{ PinkNoise.ar(0.2) * Linen.kr(Impulse.kr(1), 0.01, 1, 0.1) ! 2 }.play;

// an amplitude envelope
{
	var env = Env([0, 1, 0.5, 1, 0], [2, 1.5, 0.2, 0.5]);
	SinOsc.ar([200, 201]) * EnvGen.kr(env, doneAction: 2) * 0.2
}.play;

// an envelope that loops
{ Impulse.ar(80) * EnvGen.kr(Env([0, 0.5, 0], [1, 1]).circle) ! 2 }.play;

// an envelope on the cutoff of a filter
{ RLPF.ar(Saw.ar(80, 0.2), EnvGen.kr(Env([100, 5000, 300], [0.2, 4], \exp)), 0.2) ! 2 }.play;
```

---

# Envelopes

`Env` has methods for the common shapes. `test` plays an envelope on a sine and `plot` draws it.

```supercollider
Env.linen(1, 2, 1).test.plot;
Env.triangle(1, 1).test.plot;
Env.sine(1, 1).test.plot;
Env.perc(0.05, 1, 1).test.plot;
Env.adsr(0.01, 0.5, 0.5, 0.1).plot;

// the same levels and times with three kinds of curve
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \lin).plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \exp).plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \welch).plot;
```

---
class: light
---

# Envelopes

<div class="shot"><img src="/figures/env-shapes-000.svg" /></div>

---

# Envelopes

```supercollider
Env([0, 1], [1], 3).plot;                                         // ascent
Env([1, 0], [1], 3).plot;                                         // descent
Env([1, 0, 1], [1, 1], [-2, 2]).plot;                             // parabola
Env([0, 1, 0], [1, 1], [-3, 3]).plot;                             // inverse parabola
Env([0, 1].wrapExtend(41), 1 ! 40, \sine).plot;                   // oscillating
Env([0, 1, 0, 1, 0, 1, 0], [1, 3, 1, 3, 1, 3], -4).plot;          // undulation
Env([0, 1, 1, 0].wrapExtend(33), [0, 1, 0, 1].wrapExtend(32)).plot; // square
Env(Array.rand(60, 0.0, 1.0), 1 ! 59).plot;                       // random
Env((0..15).normalize.dupEach(2), [1, 0].wrapExtend(31)).plot;    // steps
```

---

# Lists

An envelope is made of lists: **levels**, **times** and **curves**. These can be typed in, but they can also be computed, and changed with the same methods as any other array: `reverse`, `rotate`, `mirror`, `scramble`, `sort`.

A small set of operations on one list gives a family of related shapes.

---
class: light
---

# Lists

<div class="shot"><img src="/figures/env-operations-000.svg" /></div>

---

# Lists

```supercollider
~levels = [0, 0.5, 0, 1, 0.1, 1, 0.1, 1, 0.1, 1, 0, 0.8, 0.8, 0];
~times = [1, 0.5, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 3, 1, 2];

Env(~levels, ~times).plot;                                    // composed
Env(~levels, ~times.reverse).plot;                            // reverse times
Env(~levels.reverse, ~times).plot;                            // reverse levels
Env(~levels.rotate(5), ~times).plot;                          // rotate by 5
Env(~levels.mirror, ~times ++ ~times.reverse).plot;           // mirror
Env(~levels.scramble, ~times).plot;                           // scramble levels
Env(~levels.copy.sort, ~times).plot;                          // sort levels (sort changes the list itself)
Env(~levels, ~times, Array.rand(13, -6, 6)).plot;             // random curves
Env(~levels, ~times * Array.geom(13, 0.3, 1.25)).plot;        // stretch
```

---

# Lists

The lists are made in the language, so they are fixed when the function is evaluated. Evaluating it again gives other ones.

```supercollider
// ten random levels and times, played on the cutoff of a filter
{
	var env = Env(Array.rand(10, 100, 4000), Array.rand(9, 0.1, 2), \exp);
	RLPF.ar(Saw.ar([60, 61], 0.2), EnvGen.kr(env, doneAction: 2), 0.1)
}.play;

// a hundred sines, each with its own envelope
{
	Mix.fill(100, {
		var env = Env([0, 1, 0], [rrand(2, 20), rrand(2, 8)]);
		SinOsc.ar(exprand(50, 12000), 0, 0.01) * EnvGen.kr(env)
	}) ! 2
}.play;
```

---
layout: center
class: divider
---

Noise

---

# Noise

Noise can be used as a shape too. `LFNoise0` picks a new random value at a given rate and holds it, `LFNoise1` draws straight lines between the values and `LFNoise2` curves.

A **random walk** takes a small step from the last value each time, so it remembers where it was. White noise does not, and a parameter driven by it tends to sound uniform.

---
class: light
---

# Noise

<div class="shot"><img src="/figures/noise-000.svg" /></div>

---

# Noise

```supercollider
// three kinds of slow noise
{ [LFNoise0.kr(10), LFNoise1.kr(10), LFNoise2.kr(10)] }.plot(1);

// the same noise on the frequency of a sine
{ SinOsc.ar(LFNoise0.kr(8).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise1.kr(8).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise2.kr(8).exprange(200, 2000)) * 0.1 ! 2 }.play;

// a random walk: a step of at most 30 Hz every 50 ms
{ SinOsc.ar(Duty.kr(0.05, 0, Dbrown(200, 2000, 30))) * 0.1 ! 2 }.play;

// several noises on one sound
{
	var freq = LFNoise0.kr(3).exprange(100, 300), cutoff = LFNoise1.kr(0.5).exprange(500, 3000);
	LPF.ar(Saw.ar(freq, LFNoise2.kr(2).range(0.05, 0.2)), cutoff) ! 2
}.play;
```

---

# Sample and Hold

`Latch` holds a value until it is triggered again. Sampling a noise with a clock gives a new random value on every tick, which is what `TRand` and `TChoose` also do.

```supercollider
// sample noise four times a second
{ SinOsc.ar(Latch.kr(WhiteNoise.kr, Impulse.kr(4)).exprange(200, 800)) * 0.2 ! 2 }.play;

// one clock, two parameters
{
	var trig = Impulse.kr(6);
	SinOsc.ar(TExpRand.kr(200, 1000, trig)) * TRand.kr(0.02, 0.2, trig) ! 2
}.play;

// a choice from a list on every tick
{ SinOsc.ar(TChoose.kr(Impulse.kr(4), [137, 211, 389, 557, 1031])) * 0.2 ! 2 }.play;
```

---

# Smoothing

A held value jumps. `lag` and `Slew` smooth the jump so the value glides to its new place, and `Lag` can be used on any signal that moves too fast.

```supercollider
// steps, then the same steps with a lag
{ SinOsc.ar(LFNoise0.kr(4).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise0.kr(4).exprange(200, 2000).lag(0.2)) * 0.1 ! 2 }.play;

// Slew limits how fast the value can rise and fall, here slowly up and fast down
{ SinOsc.ar(Slew.kr(LFNoise0.kr(2).exprange(200, 2000), 300, 6000)) * 0.1 ! 2 }.play;

// the lag time itself from a slow sine
{ SinOsc.ar(Lag.kr(LFNoise0.kr(6).exprange(200, 2000), SinOsc.kr(0.1).range(0, 0.3))) * 0.1 ! 2 }.play;
```

---
layout: center
class: divider
---

Triggers

---

# Triggers

`Impulse` and `Dust` can be used as clocks. `Impulse` ticks at a regular rate and `Dust` at random times with a given density. A trigger restarts an envelope, and `timeScale` stretches it.

`Duty` reads its durations and values from **demand** UGens such as `Dseq` and `Dwhite`, so a list or a distribution can drive the timing on the server.

---

# Triggers

```supercollider
// Dust restarts a percussive envelope; every trigger gets its own length and frequency
{
	var trig = Dust.kr(3);
	var env = EnvGen.kr(Env.perc(0.01, 0.5), trig, timeScale: TExpRand.kr(0.1, 3, trig));
	SinOsc.ar(TExpRand.kr(200, 2000, trig)) * env * 0.2 ! 2
}.play;

// Decay on a band of noise, the clock speeding up
{ BPF.ar(WhiteNoise.ar, 3000, 0.2) * Decay.kr(Impulse.kr(XLine.kr(2, 30, 20)), 0.1) ! 2 }.play;

// Duty steps through a list of durations; Dwhite gives the frequencies
{ SinOsc.ar(Duty.kr(Dseq([0.1, 0.1, 0.4, 0.2, 0.8], inf), 0, Dwhite(200, 2000))) * 0.1 ! 2 }.play;
```

---

# Demand

`DemandEnvGen` is an envelope whose levels and durations come from demand UGens. The shape is not stored anywhere: every segment is made when the last one ends.

With `Dbrown` the levels move as a random walk. At audio rate the same idea draws a waveform segment by segment, which is close to Xenakis' **GENDYN** (class 06).

```supercollider
// levels from a random walk, durations from a uniform distribution
{ SinOsc.ar(DemandEnvGen.kr(Dbrown(200, 2000, 150), Dwhite(0.05, 0.5))) * 0.1 ! 2 }.play;

// the same at audio rate: each segment lasts 5 to 40 samples
{
	var dur = SampleDur.ir * Dwhite(5, 40);
	LeakDC.ar(DemandEnvGen.ar(Dbrown(-1, 1, 0.2), dur)) * 0.1 ! 2
}.play;
```

---
layout: center
class: divider
---

SynthDefs

---

# SynthDefs

*SynthDef* = Synthesis Definition.

The normal workflow in SuperCollider is to create a **SynthDef**, add it to the server, then sequence musical events by creating new synths based on the SynthDef and changing the arguments of these synths.

The SuperCollider **server** has to be booted before SynthDefs can be added.

SynthDefs and audio code on the server are fixed once the SynthDef has been added. This means **loops** or **dynamic arrays** can not be used in SynthDefs.

---

# SynthDefs

The standard way of generating sounds in SuperCollider is by writing SynthDefs that result in a **synthesis graph** being created on the SuperCollider Server.

A synth definition is data about **UGens** and how they're connected. This is sent in a kind of special optimized form, called 'byte code', which the server can deal with very efficiently.

Once the server has a synth definition, it can very efficiently use it to make a number of synths based on it. Synths on the server are basically just things that make or process sound, or produce control signals to drive other synths.

---

# Adding SynthDefs

In SuperCollider there are different ways of adding SynthDefs to the server.

The default one is `.add` and in most cases this one should be used. It sends the SynthDef to the server at the moment it is called and does not create any additional file. This requires the program to always add SynthDefs before it uses them.

For permanent existence on disk one could use either `.writeDefFile` or `.store`. The former only writes the definition to disk while the second one does so but additionally adds it to the server.

---

# From Function to SynthDef

`{ }.play` makes a SynthDef behind the scenes. Writing it ourselves gives it a name and **arguments**, so many synths can be made from it and changed while they play.

```supercollider
// as a function
{ Resonz.ar(Saw.ar(100), LFNoise1.kr(2).exprange(200, 2000), 0.2) ! 2 }.play;

// as a SynthDef with arguments
(
SynthDef(\sawFilter, { |freq = 100, from = 200, to = 2000, rate = 2|
	var sig = Resonz.ar(Saw.ar(freq), LFNoise1.kr(rate).exprange(from, to), 0.2);
	Out.ar(0, sig ! 2);
}).add;
)

a = Synth(\sawFilter);
b = Synth(\sawFilter, [\freq, 151, \from, 2000, \to, 6000, \rate, 10]);
a.set(\rate, 0.2);
a.free; b.free;
```

---

# Arguments in Time

An envelope with `doneAction: 2` frees the synth when it ends. A list of **lag times** after the function makes an argument glide to every new value it is set to.

```supercollider
(
SynthDef(\dust, { |density = 100, amp = 0.5|
	var env = EnvGen.kr(Env([0, 1, 0], [10, 50]), doneAction: 2);
	Out.ar(0, Dust.ar(density) * amp * env ! 2);
}, [10, 2]).add;
)

a = Synth(\dust);
a.set(\density, 10);     // takes ten seconds to get there
a.set(\density, 2000);
a.set(\amp, 0);          // fades out in two seconds
```

---

# Listening

- **Éliane Radigue**, *Adnos I-III* (1974-80): very slow changes on a modular synthesizer, where the drift is the material
- **Caterina Barbieri**, *Patterns of Consciousness* (2017): sequences on a modular synthesizer, slowly reshaped over long durations

---

# Next Steps

- Run *Signals.scd* from the top. It holds every example from the slides, in order
- **Plot** a control signal before you listen to it
- Take one of the envelope shapes and use it on something other than amplitude
- Replace a fixed value in one of last week's functions with `LFNoise1`, `Latch` or `DemandEnvGen`

---
layout: center
class: divider
---

Exercises

---

# Exercises

Eleven short ones first, then three longer ones, numbered on from 12.

*Exercises.scd* has all of them with space to write. Every answer is a function played with `{ }.play`, except exercise 10.

---

# Oscillators and Envelopes

1. Plot one second of `SinOsc`, `LFSaw`, `LFPulse` and `LFTri` at 4 Hz and compare them.
2. An LFO at 3 Hz on the frequency of a sine, between 300 and 700 Hz. Try it with three different LFOs.
3. A tremolo whose rate goes from 1 to 20 Hz over ten seconds with `XLine`.
4. An envelope of your own with at least six levels, on the cutoff of a saw through `RLPF`.
5. Make the levels of an envelope with `Array.rand`, then play it reversed, sorted and scrambled.

---

# Noise and Triggers

6. The same sine controlled by `LFNoise0`, `LFNoise1` and `LFNoise2`. Then smooth the `LFNoise0` version with `lag`.
7. `Dust` triggering a percussive envelope, with the frequency and the decay from `TExpRand` on every trigger.
8. `Duty` with a list of durations of your own and frequencies from `Dwhite`.
9. A sine whose frequency is sampled from noise with `Latch`, where the clock gets faster over twenty seconds.

---

# SynthDefs and Earlier Classes

10. Turn exercise 7 into a SynthDef with arguments for the density and the frequency range. Play two synths with different arguments and change one of them with `set`.
11. **Xenakis**: `DemandEnvGen` with levels from `Dbrown` and durations from `Dwhite` on the frequency of a sine. Then play it at audio rate as the waveform itself.

---

# Exercises

12. Create a sound movement that starts with a sine wave and ends with a noise.

13. Create a slow sound movement lasting 30 seconds or more using at least 20 sine waves.

14. Make one envelope of your own and use it at three rates: as a slow change over a minute, as a repeating gesture, and as a waveform.

<span class="workshop">- workshop -</span>
