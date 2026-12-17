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

Topics discussed:

- **Oscillators**
- **Envelopes**
- **SynthDefs**
- **Scaling** and **Rates**
- **Multichannel** expansion
- **Buses** and **Groups**
- **UGens**: oscillators and filters

---

# Plotting

```supercollider
// plot 0.1 seconds of a sine wave
{ SinOsc.ar(100) }.plot(0.1);

// plot a numerical dataset
[5, 10, 100, 50, 60].plot;

// plot an envelope
Env([0, 1, 0], [1, 1], [-10, 2]).plot;

// scope a sine wave
{ SinOsc.ar(50) }.scope;

// scope in stereo
{ [SinOsc.ar(240, 0, 0.2) + Saw.ar(30, 0.1), SinOsc.ar(142, 0, 0.2) + Saw.ar(40, 0.1)] }.scope;

// FreqScope visualizes the frequency spectrum
FreqScope.new(800, 800);
{ SinOsc.ar(SinOsc.kr(10).range(100, 2000)) * 0.2 }.play;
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
{ SinOsc.ar(1000) }.plot;
{ Pulse.ar(1000) }.plot;
{ Impulse.ar(1000) }.plot;
{ LFTri.ar(1000) }.plot;
{ Saw.ar(1000) }.plot;
{ WhiteNoise.ar }.plot;
```

---
layout: center
class: divider
---

Envelopes

---

# Envelopes

An **envelope generator** produces dynamically varying output over a specified duration. It is commonly used to vary the amplitude of an oscillator but also for controlling filters and many other synthesis parameters.

The main controls specify how the signal varies. An *ADSR* envelope has controls for **attack**, **decay**, **sustain** and **release** of the envelope.

---
class: light
---

# Envelopes

<div class="shot"><img src="/figures/envelopes-000.svg" /></div>

---

# Envelopes

```supercollider
// Linen for a simple fade in and out
{ PinkNoise.ar(0.5) * Linen.kr(Impulse.kr(1), 0.01, 1, 0.1) }.play;

// an amplitude envelope
{
	var env = Env([0, 1, 0.5, 1, 0], [2.01, 1.5, 0.2, 0.5]);
	SinOsc.ar([200, 201]) * EnvGen.kr(env, doneAction: 2)
}.play;

// an envelope that loops
{ Impulse.ar(80) * EnvGen.kr(Env([0, 0.5, 0], [1, 1]).circle) }.play;

// a frequency envelope
{ SinOsc.ar(EnvGen.kr(Env([100, 200, 80], [2, 4]).circle)) * 0.1 }.play;
```

---

# Envelopes

```supercollider
// envelopes can be generated using methods from Env
Env.linen(1, 2, 1).test.plot;
Env.triangle(1, 1).test.plot;
Env.sine(1, 1).test.plot;
Env.cutoff(1, 1, \sine).test.plot;
Env.perc(0.05, 1, 1).test.plot;
Env.adsr(0.01, 0.5, 0.5, 0.1, 1.0, 0).plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \exponential).test.plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \welch).test.plot;
```

---
class: light
---

# Envelopes

<div class="shot"><img src="/figures/env-shapes-000.svg" /></div>

---

# Envelopes

```supercollider
Env([0, 1], [1], 3).plot;                                           // ascent
Env([1, 0], [1], 3).plot;                                           // descent
Env([1, 0, 1], [1, 1], [-2, 2]).plot;                               // parabola
Env([0, 1, 0], [1, 1], [-3, 3]).plot;                               // inverse parabola
Env([0, 1].wrapExtend(41), 1 ! 40, \sine).plot;                     // oscillating
Env([0, 1, 0, 1, 0, 1, 0], [1, 3, 1, 3, 1, 3], -4).plot;            // undulation
Env([0, 1, 1, 0].wrapExtend(33), [0, 1, 0, 1].wrapExtend(32)).plot; // square
Env(Array.rand(60, 0.0, 1.0), 1 ! 59).plot;                         // random
Env((0..15).normalize.dupEach(2), [1, 0].wrapExtend(31)).plot;      // steps
```

---
class: light
---

# Envelopes

<div class="shot"><img src="/figures/env-operations-000.svg" /></div>

---

# Envelopes

```supercollider
// custom array manipulations
~levels = [0, 1, 0.3, 0.4, 0, 0.6, 0.7, 0.95, 0.2, 0.7, 0];
~times = [0.3, 0.2, 0.6, 0.6, 0.6, 0.2, 0.8, 0.5, 0.3, 0.2];
~curves = [-3, 3, -3, -3, -3, 3, -2, 3, -3, 3];

Env(~levels, ~times, ~curves).test.plot;              // handmade
Env(~levels.copy.sort, ~times, ~curves).test.plot;    // sort levels (sort changes the array itself)
Env(~levels.scramble, ~times, ~curves).test.plot;     // scramble levels
Env(~levels.reverse, ~times, ~curves).test.plot;      // reverse levels
Env(~levels, ~times.reverse, ~curves).test.plot;      // reverse times
Env(~levels.rotate(5), ~times, ~curves).test.plot;    // shift by 5

// pyramid makes a longer array, so the times are made to fit
~pyramid = [0, 1, 0.2, 0.8, 0].pyramid;
Env(~pyramid, 1 ! (~pyramid.size - 1)).plot;
```

---

# Envelopes

```supercollider
// envelopes for each partial
(
200.do {
	{
		SinOsc.ar(rrand(50.0, 12000.0), rrand(-1, 1), 0.01)
		* EnvGen.kr(Env([0, 1, 0], [rrand(2, 20), rrand(2, 8)]), doneAction: 2)
	}.play
}
)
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

The standard way of generating sounds in SuperCollider is by writing **SynthDefs** that result in a **synthesis graph** being created on the SuperCollider Server.

A synth definition is data about **UGens** and how they're connected. This is sent in a kind of special optimized form, called 'byte code', which the server can deal with very efficiently.

Once the server has a synth definition, it can very efficiently use it to make a number of synths based on it. Synths on the server are basically just things that make or process sound, or produce control signals to drive other synths.

---

# SynthDefs

The SynthDef class encapsulates the client-side representation of a given synthesis definition. It also provides methods for creating new definitions, writing them to disk, and streaming them to a server.

It is important to understand that although a single def can provide a great deal of flexibility it is nevertheless a static entity. A def's UGen graph function is evaluated only when the def is created.

Statements like `while`, `do`, `collect` etc. will have no further effect at the time the def is used to create a Synth, and it is important to understand that a UGen graph function should not be designed in the same way as functions in the language. It will be evaluated once and only once.

---

# Adding SynthDefs

In SuperCollider there are different ways of adding SynthDefs to the server.

The default one is `.add` and in most cases this one should be used. It sends the SynthDef to the server at the moment it is called and does not create any additional file. This requires the program to always add SynthDefs before it uses them.

For permanent existence on disk one could use either `.writeDefFile` or `.store`. The former only writes the definition to disk while the second one does so but additionally adds it to the server. In most cases `.store` should be used for persistent storage.

---

# SynthDefs

```supercollider
SynthDef(\mySynth, {                          // name of the synth
	|amp = 0.1, freq = 440, pan = 0|          // arguments for the synth (inputs)
	var env, sig;                             // variables for the synth (storage boxes)
	env = EnvGen.kr(Env.perc, doneAction: 2); // UGens that generate and modify signals
	sig = SinOsc.ar(freq) * env;
	sig = Pan2.ar(sig, pan, amp);
	Out.ar(0, sig);                           // the final signal is sent to an output bus
}).add;                                       // SynthDefs need to be added to the server

Synth(\mySynth, [\freq, 900]);
```

---

# SynthDefs

```supercollider
// using { }.play is a shortcut for creating a SynthDef and playing it
{ Resonz.ar(Saw.ar(100), LFNoise1.kr(2).range(200, 2000), 0.2) }.play;

// the usual workflow is to add the SynthDef and create multiple Synths from it
(
SynthDef(\sawFilter, { |frequency = 50|
	Out.ar(0, Resonz.ar(Saw.ar(frequency), LFNoise1.kr(2).range(200, 2000), 0.2) ! 2);
}).add;
)

a = Synth(\sawFilter, [\frequency, 10]);
a.set(\frequency, 200);
a.free;
```

---

# SynthDefs

```supercollider
// a good practice is to use envelopes to free synths using doneActions
(
SynthDef(\envSawFilter, { |from = 100, to = 1500, freq = 100|
	var resfreq, sig;
	resfreq = LFNoise1.kr(1).range(from, to);
	sig = Saw.ar(freq);
	sig = Resonz.ar(sig, resfreq, 0.1);
	sig = sig * EnvGen.ar(Env(), doneAction: 2);
	Out.ar(0, sig ! 2);
}).add;
)

Synth(\envSawFilter, [\to, 500]);

(
Routine({
	32.do {
		Synth(\envSawFilter, [\from, rrand(100, 1000), \to, rrand(1001, 2000), \freq, rrand(50, 500)]);
		rrand(0.2, 2).wait;
	}
}).play
)
```

---

# SynthDefs

```supercollider
// SynthDescLib can be used to organize SynthDefs
SynthDef(\sonology, { |freq = 200, amp = 0.1|
	var sig = SinOsc.ar(freq) * Line.ar(1, 0, 1, doneAction: 2);
	Out.ar(0, sig * amp ! 2)
}).store;

Synth(\sonology);
SynthDescLib.global.synthDescs[\sonology];
SynthDescLib.global.browse;

// SynthDefs have an additional argument for lag times
(
SynthDef(\dust, { |density = 100, amp = 0.75|
	var env = EnvGen.ar(Env([0, 1, 0], [10, 100]), doneAction: 2);
	Out.ar(0, Dust.ar(density) * amp * env ! 2)
}, [10, 100]).add
)

a = Synth(\dust);
a.set(\density, 10);
a.set(\density, 1000);
```

---
layout: center
class: divider
---

Scaling

---

# Scaling

Unit generators come in slightly different ranges. Most generate signals between -1 and 1. These are called **Bipolar** UGens while others generate signals between 0 and 1. These are called **Unipolar** UGens.

Many UGens contain special arguments that are used to scale their output, `mul` and `add`. `mul` specifies a value used to multiply the signal and `add` a value that will be added to the signal.

For Bipolar UGens it is easy to think of add as the **center value** of the range and mul the **deviation** above and below the center. To obtain the lowest value we use add minus mul, the highest is add plus mul.

For Unipolar UGens add represents the low end of the range, mul + add the high end and mul the deviation.

---

# Scaling

The `range` method can also be used to scale the output of a UGen where it is enough to specify the low and high limits of the destination range.

Mapping from one range to another can be done using various methods such as `linlin`, `linexp`, `explin`, `expexp`.

```supercollider
{ SinOsc.ar(100, add: 1000, mul: 500) }.plot;
{ SinOsc.ar(100).range(4000, 4500) }.plot;
{ SinOsc.ar(100).range(1, 10).linexp(1, 10, 10, 100) }.plot;
{ SinOsc.ar(100).range(1, 10).explin(1, 10, 10, 100) }.plot;

// using envelopes for mapping allows defining custom curves
~map = Env([0, 0.1, 0.7, 0.8, 1.0], 0.25 ! 4);
~map.plot;
~map.at(0.5);
```

---

# Rates

There are two rates of calculation in SuperCollider, **audio rate** and **control rate**. Audio rate is indicated with `.ar` and control rate with `.kr`.

The amount of numbers calculated per second with `.kr` is much lower. With a sample rate of 44100, `.ar` generates 44100 numbers per second while `.kr` generates about 700 values per second. The `.kr` amount is the sample rate divided by the control period (64).

The choice of whether to use audio or control rate depends on the application. Control rate uses less resources but some claim the slower rate causes stepwise motion and that things do not sound as well.

---

# Multichannel Expansion

Using arrays for single value arguments inside UGens will cause the entire patch to be **duplicated** for each value of the array. Each resulting value will be routed to a different channel, meaning this is a very useful process for multichannel audio.

Using UGens such as `Mix` and `Splay` several channels can be mixed together so that multichannel expansion can also be used expressively for mono and stereo signals.

---

# Multichannel Expansion

```supercollider
// Mix can be used with multichannel expansion to combine sounds
{ Mix.new(Blip.ar(Array.series(16, 100, 10), 50, 0.04)) ! 2 }.play;

// fill using a function
(
var times = 50, amp = 0.02;
{
	[
		Mix.fill(times, { Impulse.ar(rrand(10, 1000), mul: amp) }),
		Mix.fill(times, { Dust.ar(rrand(10, 1000), mul: amp) })
	]
}.play
)

// Splay works in a similar way but spreads over stereo
(
var times = 20;
{
	var sig = Formant.ar(Array.rand(times, 100, 200), Array.rand(times, 1000, 200), Array.rand(times, 400, 800));
	Splay.ar(sig, 1, 0.2)
}.play
)
```

---
layout: center
class: divider
---

Buses & Groups

---

# Buses & Groups

The server has 128 audio buses and 4096 control buses. A **bus** carries a signal from one synth to another.

A **group** on the server is a linked list of nodes. Nodes are synths or groups.

---
class: light
---

# Group

<div class="shot"><img src="/figures/group-000.svg" /></div>

---

# Group

```supercollider
~group = Group.new;
~bus = Bus.audio(s, 2);

// noise at the head of the group, written to the bus
~noise = { Out.ar(~bus, PinkNoise.ar(0.5) ! 2) }.play(~group, addAction: \addToHead);

// filter in the middle: read from the bus, write back to it
~filter = {
	ReplaceOut.ar(~bus, BPF.ar(In.ar(~bus, 2), LFNoise1.kr(1).exprange(300, 3000), 0.1, 10))
}.play(~noise, addAction: \addAfter);

// reverb at the tail, out to the speakers
~reverb = {
	Out.ar(0, FreeVerb.ar(In.ar(~bus, 2), 0.5, 0.9))
}.play(~group, addAction: \addToTail);

~group.free;
```

---
layout: center
class: divider
---

UGens

---

# Oscillators

Sine wave variants: `SinOsc`, `FSinOsc`, `LFCub`, `LFPar`, `LFTri`.

```supercollider
SinOsc.ar(freq: 440, phase: 0, mul: 1, add: 0)  // interpolating sine wavetable oscillator
FSinOsc.ar(freq: 440, iphase: 0, mul: 1, add: 0) // fast sine oscillator
LFCub.ar(freq: 440, iphase: 0, mul: 1, add: 0)   // a sine like shape made of two cubic pieces
LFPar.ar(freq: 440, iphase: 0, mul: 1, add: 0)   // parabolic oscillator
LFTri.ar(freq: 440, iphase: 0, mul: 1, add: 0)   // triangle oscillator

{ LFPar.ar(1000) }.plot;
```

---

# Oscillators

Saw wave variants: `Saw`, `VarSaw`, `SyncSaw`.

```supercollider
Saw.ar(freq: 440, mul: 1, add: 0)                            // band limited sawtooth
VarSaw.ar(freq: 440, iphase: 0, width: 0.5, mul: 1, add: 0)  // variable duty saw
SyncSaw.ar(syncFreq: 440, sawFreq: 440, mul: 1, add: 0)      // hard sync sawtooth wave

{ LFSaw.ar(1000) }.plot;
{ SyncSaw.ar(100, 1000) }.plot;
```

---

# Oscillators

Pulse and impulse variants: `Pulse`, `LFPulse`, `Impulse`, `Blip`, `Dust`.

```supercollider
LFPulse.ar(freq: 440, iphase: 0, width: 0.5, mul: 1, add: 0) // pulse oscillator
Pulse.ar(freq: 440, width: 0.5, mul: 1, add: 0)              // band limited pulse wave
Impulse.ar(freq: 440, phase: 0, mul: 1, add: 0)              // impulse oscillator
Dust.ar(density: 0, mul: 1, add: 0)                          // random impulses
Dust2.ar(density: 0, mul: 1, add: 0)                         // random impulses (-1 to 1)
Blip.ar(freq: 440, numharm: 200, mul: 1, add: 0)             // band limited impulse oscillator

{ LFPulse.ar(1000) }.plot;
{ Blip.ar(1000, 20) }.plot;
```

---

# Filters

Low Pass, High Pass: `LPF`, `HPF`, 12 dB / octave. Band Pass, Band Cut: `BPF`, `BRF`, where `rq` is the reciprocal of the Q of the filter, or in other words: the bandwidth in Hertz = rq * freq.

```supercollider
{ LPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);
{ HPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);
{ LPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);
{ HPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);

{ BPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.4, 0.4) }.scope(1);
{ BRF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.4, 0.2) }.scope(1);
{ BPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.4, 0.4) }.scope(1);
{ BRF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.4, 0.2) }.scope(1);
```

---

# Filters

Resonant Low Pass, High Pass: `RLPF`, `RHPF`. `Resonz` is a resonant band pass filter with uniform amplitude.

```supercollider
{ RLPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);
{ RHPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);
{ RLPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);
{ RHPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);

{ Resonz.ar(WhiteNoise.ar(0.5), XLine.kr(1000, 8000, 10), 0.05) }.scope(1);
{ Resonz.ar(WhiteNoise.ar(0.5), 2000, XLine.kr(1, 0.001, 8)) }.scope(1);
{ Resonz.ar(WhiteNoise.ar(0.5), 2000, XLine.kr(0.001, 1, 8)) }.scope(1);
```

---

# Filters

`Ringz` is a ringing filter. Internally it is the same as `Resonz` but the bandwidth is expressed as a ring time. `OnePole` and `OneZero` are simpler filters, 6 dB / octave.

```supercollider
{ Ringz.ar(Dust.ar(3, 0.3), 2000, 2) }.scope(1, zoom: 4);
{ Ringz.ar(WhiteNoise.ar(0.005), XLine.kr(100, 3000, 10), 0.5) }.scope(1, zoom: 4);

{ OnePole.ar(WhiteNoise.ar(0.5), MouseX.kr(-0.99, 0.99)) }.scope(1);
{ OneZero.ar(WhiteNoise.ar(0.5), MouseX.kr(-0.49, 0.49)) }.scope(1);
```

---

# Filters

Nonlinear filters: `Median`, `Slew`. `Formlet` is a filter whose impulse response is similar to a FOF grain. `Klank` is a resonant filter bank.

```supercollider
// a signal with impulse noise, then after a median filter and a slew rate limiter
{ Saw.ar(500, 0.1) + Dust2.ar(100, 0.9) }.scope(1);
{ Median.ar(3, Saw.ar(500, 0.1) + Dust2.ar(100, 0.9)) }.scope(1);
{ Slew.ar(Saw.ar(500, 0.1) + Dust2.ar(100, 0.9), 1000, 1000) }.scope(1);

{ Formlet.ar(Impulse.ar(MouseX.kr(2, 300, 1), 0, 0.4), 800, 0.01, 0.1) }.scope(1, zoom: 4);

{ Klank.ar(`[[200, 671, 1153, 1723], nil, [1, 1, 1, 1]], Impulse.ar(2, 0, 0.1)) }.play;
{ Klank.ar(`[[200, 671, 1153, 1723], nil, [1, 1, 1, 1]], Dust.ar(8, 0.1)) }.play;
{ Klank.ar(`[[200, 671, 1153, 1723], nil, [1, 1, 1, 1]], PinkNoise.ar(0.007)) }.play;
```

---
layout: center
class: divider
---

Exercises

---

# Exercises

1. Create a SynthDef that has different envelopes for amplitude and frequency. The amplitude envelope should use a gate argument that makes sure it stays in the sustain mode until the gate is opened. The frequency envelope should loop between two of its points after reaching them.

2. Create a SynthDef that mixes at least four UGens together using multichannel expansion where each of those is controlled with an envelope that has different settings.

3. Create a SynthDef where one UGen modulates the frequency of another one. The amount of modulation should vary in time using an envelope.

4. Create a SynthDef using multichannel expansion with at least 10 different oscillators.

---

# Exercises

5. Create a sound movement that starts with a sine wave and ends with a noise.

6. Create a cluster of sine waves (10 or more) going from low frequencies to high ones.

7. Create a slow sound movement lasting 30 seconds or more using at least 20 sine waves.

*Exercises.scd* has all of them with space to write, and *Solutions.scd* one possible answer for each.

<span class="workshop">- workshop -</span>
