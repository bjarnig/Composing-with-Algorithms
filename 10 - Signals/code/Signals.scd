////////////////////////////////////////////////////////////////
//
//                      Signals
//
////////////////////////////////////////////////////////////////

// The examples from the slides in order, then LFO modulation, sample and hold
// and patterns. Randomness.scd and SynthDefs.scd have more examples.

s.boot;


////////////////////////// Plotting ///////////////////////////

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


////////////////////////// Oscillators ///////////////////////////

{ SinOsc.ar(1000) }.plot;
{ Pulse.ar(1000) }.plot;
{ Impulse.ar(1000) }.plot;
{ LFTri.ar(1000) }.plot;
{ Saw.ar(1000) }.plot;
{ WhiteNoise.ar }.plot;


////////////////////////// Envelopes ///////////////////////////

// Linen for a simple fade in and out
{ PinkNoise.ar(0.5) * Linen.kr(Impulse.kr(1), 0.01, 1, 0.1) }.play;

(
// an amplitude envelope
{
	var env = Env([0, 1, 0.5, 1, 0], [2.01, 1.5, 0.2, 0.5]);
	SinOsc.ar([200, 201]) * EnvGen.kr(env, doneAction: 2)
}.play;
)

// an envelope that loops
{ Impulse.ar(80) * EnvGen.kr(Env([0, 0.5, 0], [1, 1]).circle) }.play;

// a frequency envelope
{ SinOsc.ar(EnvGen.kr(Env([100, 200, 80], [2, 4]).circle)) * 0.1 }.play;

// envelopes can be generated using methods from Env
Env.linen(1, 2, 1).test.plot;
Env.triangle(1, 1).test.plot;
Env.sine(1, 1).test.plot;
Env.cutoff(1, 1, \sine).test.plot;
Env.perc(0.05, 1, 1).test.plot;
Env.adsr(0.01, 0.5, 0.5, 0.1, 1.0, 0).plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \exponential).test.plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \welch).test.plot;

Env([0, 1], [1], 3).plot;                                           // ascent
Env([1, 0], [1], 3).plot;                                           // descent
Env([1, 0, 1], [1, 1], [-2, 2]).plot;                               // parabola
Env([0, 1, 0], [1, 1], [-3, 3]).plot;                               // inverse parabola
Env([0, 1].wrapExtend(41), 1 ! 40, \sine).plot;                     // oscillating
Env([0, 1, 0, 1, 0, 1, 0], [1, 3, 1, 3, 1, 3], -4).plot;            // undulation
Env([0, 1, 1, 0].wrapExtend(33), [0, 1, 0, 1].wrapExtend(32)).plot; // square
Env(Array.rand(60, 0.0, 1.0), 1 ! 59).plot;                         // random
Env((0..15).normalize.dupEach(2), [1, 0].wrapExtend(31)).plot;      // steps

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

(
// envelopes for each partial
(
200.do {
	{
		SinOsc.ar(rrand(50.0, 12000.0), rrand(-1, 1), 0.01)
		* EnvGen.kr(Env([0, 1, 0], [rrand(2, 20), rrand(2, 8)]), doneAction: 2)
	}.play
}
)
)


////////////////////////// SynthDefs ///////////////////////////

(
SynthDef(\mySynth, {                          // name of the synth
	|amp = 0.1, freq = 440, pan = 0|          // arguments for the synth (inputs)
	var env, sig;                             // variables for the synth (storage boxes)
	env = EnvGen.kr(Env.perc, doneAction: 2); // UGens that generate and modify signals
	sig = SinOsc.ar(freq) * env;
	sig = Pan2.ar(sig, pan, amp);
	Out.ar(0, sig);                           // the final signal is sent to an output bus
}).add;                                       // SynthDefs need to be added to the server
)

Synth(\mySynth, [\freq, 900]);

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

// SynthDescLib can be used to organize SynthDefs
(
SynthDef(\sonology, { |freq = 200, amp = 0.1|
	var sig = SinOsc.ar(freq) * Line.ar(1, 0, 1, doneAction: 2);
	Out.ar(0, sig * amp ! 2)
}).store;
)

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


////////////////////////// Scaling ///////////////////////////

{ SinOsc.ar(100, add: 1000, mul: 500) }.plot;
{ SinOsc.ar(100).range(4000, 4500) }.plot;
{ SinOsc.ar(100).range(1, 10).linexp(1, 10, 10, 100) }.plot;
{ SinOsc.ar(100).range(1, 10).explin(1, 10, 10, 100) }.plot;

// using envelopes for mapping allows defining custom curves
~map = Env([0, 0.1, 0.7, 0.8, 1.0], 0.25 ! 4);
~map.plot;
~map.at(0.5);


////////////////////////// Multichannel Expansion ///////////////////////////

// Mix can be used with multichannel expansion to combine sounds
{ Mix.new(Blip.ar(Array.series(16, 100, 10), 50, 0.04)) ! 2 }.play;

(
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
)

(
// Splay works in a similar way but spreads over stereo
(
var times = 20;
{
	var sig = Formant.ar(Array.rand(times, 100, 200), Array.rand(times, 1000, 200), Array.rand(times, 400, 800));
	Splay.ar(sig, 1, 0.2)
}.play
)
)


////////////////////////// Group ///////////////////////////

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


////////////////////////// Oscillators ///////////////////////////

SinOsc.ar(freq: 440, phase: 0, mul: 1, add: 0)  // interpolating sine wavetable oscillator
FSinOsc.ar(freq: 440, iphase: 0, mul: 1, add: 0) // fast sine oscillator
LFCub.ar(freq: 440, iphase: 0, mul: 1, add: 0)   // a sine like shape made of two cubic pieces
LFPar.ar(freq: 440, iphase: 0, mul: 1, add: 0)   // parabolic oscillator
LFTri.ar(freq: 440, iphase: 0, mul: 1, add: 0)   // triangle oscillator

{ LFPar.ar(1000) }.plot;

Saw.ar(freq: 440, mul: 1, add: 0)                            // band limited sawtooth
VarSaw.ar(freq: 440, iphase: 0, width: 0.5, mul: 1, add: 0)  // variable duty saw
SyncSaw.ar(syncFreq: 440, sawFreq: 440, mul: 1, add: 0)      // hard sync sawtooth wave

{ LFSaw.ar(1000) }.plot;
{ SyncSaw.ar(100, 1000) }.plot;

LFPulse.ar(freq: 440, iphase: 0, width: 0.5, mul: 1, add: 0) // pulse oscillator
Pulse.ar(freq: 440, width: 0.5, mul: 1, add: 0)              // band limited pulse wave
Impulse.ar(freq: 440, phase: 0, mul: 1, add: 0)              // impulse oscillator
Dust.ar(density: 0, mul: 1, add: 0)                          // random impulses
Dust2.ar(density: 0, mul: 1, add: 0)                         // random impulses (-1 to 1)
Blip.ar(freq: 440, numharm: 200, mul: 1, add: 0)             // band limited impulse oscillator

{ LFPulse.ar(1000) }.plot;
{ Blip.ar(1000, 20) }.plot;


////////////////////////// Filters ///////////////////////////

{ LPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);
{ HPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);
{ LPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);
{ HPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2) }.scope(1);

{ BPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.4, 0.4) }.scope(1);
{ BRF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.4, 0.2) }.scope(1);
{ BPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.4, 0.4) }.scope(1);
{ BRF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.4, 0.2) }.scope(1);

{ RLPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);
{ RHPF.ar(WhiteNoise.ar, MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);
{ RLPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);
{ RHPF.ar(Saw.ar(100), MouseX.kr(1e2, 2e4, 1), 0.2, 0.2) }.scope(1);

{ Resonz.ar(WhiteNoise.ar(0.5), XLine.kr(1000, 8000, 10), 0.05) }.scope(1);
{ Resonz.ar(WhiteNoise.ar(0.5), 2000, XLine.kr(1, 0.001, 8)) }.scope(1);
{ Resonz.ar(WhiteNoise.ar(0.5), 2000, XLine.kr(0.001, 1, 8)) }.scope(1);

{ Ringz.ar(Dust.ar(3, 0.3), 2000, 2) }.scope(1, zoom: 4);
{ Ringz.ar(WhiteNoise.ar(0.005), XLine.kr(100, 3000, 10), 0.5) }.scope(1, zoom: 4);

{ OnePole.ar(WhiteNoise.ar(0.5), MouseX.kr(-0.99, 0.99)) }.scope(1);
{ OneZero.ar(WhiteNoise.ar(0.5), MouseX.kr(-0.49, 0.49)) }.scope(1);

// a signal with impulse noise, then after a median filter and a slew rate limiter
{ Saw.ar(500, 0.1) + Dust2.ar(100, 0.9) }.scope(1);
{ Median.ar(3, Saw.ar(500, 0.1) + Dust2.ar(100, 0.9)) }.scope(1);
{ Slew.ar(Saw.ar(500, 0.1) + Dust2.ar(100, 0.9), 1000, 1000) }.scope(1);

{ Formlet.ar(Impulse.ar(MouseX.kr(2, 300, 1), 0, 0.4), 800, 0.01, 0.1) }.scope(1, zoom: 4);

{ Klank.ar(`[[200, 671, 1153, 1723], nil, [1, 1, 1, 1]], Impulse.ar(2, 0, 0.1)) }.play;
{ Klank.ar(`[[200, 671, 1153, 1723], nil, [1, 1, 1, 1]], Dust.ar(8, 0.1)) }.play;
{ Klank.ar(`[[200, 671, 1153, 1723], nil, [1, 1, 1, 1]], PinkNoise.ar(0.007)) }.play;



///////////////////////// LFO Modulation ////////////////////////////////


// Patches by D.Cottle

// SinOsc LFO (sci-fi)
(
{
	var lfo;
	lfo = SinOsc.ar(freq: 10, mul: 100, add: 400);
	SinOsc.ar(lfo, mul: 0.5)
}.play
)


// Pulse LFO (phone ring)
(
{
	var lfo;
	lfo = LFPulse.ar(freq: 15, mul: 200, add: 1000);
	SinOsc.ar(lfo, mul: 0.5)
}.play
)


// Saw LFO
(
{
	var lfo;
	lfo = LFSaw.ar(freq: 2, mul: -100, add: 600);
	SinOsc.ar(lfo, mul: 0.5)
}.play
)


// Noise LFO (computer)
(
{
	var lfo;
	lfo = LFNoise0.ar(freq: [28, 27], mul: 1000, add: 2000);
	SinOsc.ar(lfo, mul: 0.5)
}.play
)


// Triangle LFO - smooth modulation
(
{
	var lfo;
	lfo = LFTri.kr(freq: 0.5, mul: 200, add: 600);
	SinOsc.ar(lfo, mul: 0.3)
}.play
)


// LFO controlling amplitude (tremolo)
(
{
	var tremolo;
	tremolo = SinOsc.kr(freq: 6).range(0, 1);
	SinOsc.ar(440) * tremolo * 0.3
}.play
)


// LFO controlling filter cutoff
(
{
	var cutoff;
	cutoff = LFTri.kr(0.2).range(200, 2000);
	LPF.ar(Saw.ar(100, 0.5), cutoff)
}.play
)




///////////////////////// Sample and Hold ////////////////////////////////


// Latch holds a value until triggered - classic sample and hold
(
{
	var trigger, held;
	trigger = Impulse.kr(4);               // Trigger 4 times per second
	held = Latch.kr(WhiteNoise.kr, trigger); // Sample noise at each trigger
	SinOsc.ar(held.range(200, 800), mul: 0.3)
}.play
)


// Sample and hold with LFNoise0 (built-in sample and hold)
(
{
	var freq;
	freq = LFNoise0.kr(4).range(200, 800);
	SinOsc.ar(freq, mul: 0.3)
}.play
)


// Compare LFNoise types - plot them
{ LFNoise0.kr(10) }.plot(1);  // Step (sample and hold)
{ LFNoise1.kr(10) }.plot(1);  // Linear interpolation
{ LFNoise2.kr(10) }.plot(1);  // Cubic interpolation (smoothest)


// Sample and hold controlling multiple parameters
(
{
	var trigger, freqHeld, ampHeld;
	trigger = Impulse.kr(6);
	freqHeld = Latch.kr(WhiteNoise.kr, trigger).range(200, 1000);
	ampHeld = Latch.kr(WhiteNoise.kr, trigger).range(0.1, 0.5);
	SinOsc.ar(freqHeld, mul: ampHeld)
}.play
)


// TRand - triggered random number (another sample and hold approach)
(
{
	var trigger, freq;
	trigger = Impulse.kr(5);
	freq = TRand.kr(300, 900, trigger);  // Random freq on each trigger
	Saw.ar(freq, 0.2)
}.play
)


// TChoose - randomly choose from an array on trigger
(
{
	var trigger, freq;
	trigger = Impulse.kr(4);
	freq = TChoose.kr(trigger, [100, 200, 300, 400, 600, 800]);
	SinOsc.ar(freq, mul: 0.3)
}.play
)




////////////////////////// Patterns ////////////////////////////


// Pfindur can be used to play for a fixed amount of time
(
var pattern, duration = 5, clock;
clock = TempoClock.new(180/60);
pattern = Pbind(\midinote, Pwhite(60, 80), \dur, 0.1);
Pfindur(duration, pattern).play(clock);
)


// Pmono plays one instance of a synth while changing args
(
SynthDef(\gray, {|freq = 200, amp = 0.2|
	var env, sig;
	env = EnvGen.ar(Env.new([0, 1, 0], [10, 10]), doneAction: 2);
	sig = BPF.ar(GrayNoise.ar(amp), freq);
	Out.ar(0, sig * env ! 2)
}).add(nil, {
	Pmono(\gray,
		\dur, Penv([0.01, 0.5, 0.1], [10, 10]),
		\freq, Pwhite(200, 650, inf)
	).play
})
)


// EventStreamPlayer holds a reference to a playing pattern
(
SynthDef(\perc, {|freq = 1200, amp = 1.0|
	var enva, envb, sig;
	enva = EnvGen.ar(Env.perc, doneAction: 2);
	envb = EnvGen.ar(Env.new([150, 80, 60], [0.2, 1]), doneAction: 2);
	sig = SinOsc.ar(envb) * enva;
	Out.ar(0, sig * amp ! 2)
}).add(nil, {
	~pattern = Pbind(
		\instrument, \perc,
		\dur, 0.8
	).play
});
)

~pattern.stop

~pattern.play(TempoClock.new(140/60))

~sound = { Impulse.ar(10) * 0.5 ! 2 }.play

~sound.run(false)

~sound.run(true)
