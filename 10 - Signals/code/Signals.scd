////////////////////////////////////////////////////////////////
//
//                      Signals
//
////////////////////////////////////////////////////////////////

// The class in slide order: oscillators, envelopes, noise and triggers used
// to shape other signals, and at the end a SynthDef. Evaluate any block on its own.
// Randomness.scd and SynthDefs.scd in this folder have more examples.

s.boot;


////////////////////////// Plotting ///////////////////////////

// plot 0.1 seconds of a sine wave
{ SinOsc.ar(100) }.plot(0.1);

// plot an envelope
Env([0, 1, 0], [1, 1], [-10, 2]).plot;

// scope a signal while it plays
{ SinOsc.ar([240, 142], 0, 0.2) + Saw.ar([30, 40], 0.1) }.scope;

// the frequency spectrum
FreqScope.new(800, 400);
{ SinOsc.ar(SinOsc.kr(10).range(100, 2000)) * 0.1 ! 2 }.play;


////////////////////////// Oscillators ///////////////////////////

// four waveforms, plotted
{ [SinOsc.ar(100), Saw.ar(100), Pulse.ar(100), LFTri.ar(100)] }.plot(0.03);

(
// and heard, one after the other
{
	var which = Stepper.kr(Impulse.kr(0.5), 0, 0, 3);
	Select.ar(which, [SinOsc.ar(100), Saw.ar(100), Pulse.ar(100), LFTri.ar(100)]) * 0.1 ! 2
}.play;
)


////////////////////////// LFO ///////////////////////////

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


////////////////////////// Range ///////////////////////////

{ SinOsc.ar(100).range(200, 2000) }.plot;
{ SinOsc.ar(100).exprange(200, 2000) }.plot;

// the same LFO, linear and exponential
{ SinOsc.ar(SinOsc.kr(0.2).range(100, 2000), 0, 0.1) ! 2 }.play;
{ SinOsc.ar(SinOsc.kr(0.2).exprange(100, 2000), 0, 0.1) ! 2 }.play;

// linexp maps a range of values onto an exponential one
{ SinOsc.ar(100).range(1, 10).linexp(1, 10, 10, 100) }.plot;


////////////////////////// Rate ///////////////////////////

(
~shape = Env([0, 0.5, 0, 1, 0.1, 1, 0.1, 1, 0.1, 1, 0, 0.8, 0.8, 0],
	[1, 0.5, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 3, 1, 2] / 9.1);
)

// 0.1 Hz: one pass in ten seconds, on the frequency
{ SinOsc.ar(EnvGen.kr(~shape, timeScale: 10).linexp(0, 1, 200, 2000)) * 0.1 ! 2 }.play;

// 5 Hz: restarted five times a second
{ SinOsc.ar(EnvGen.kr(~shape, Impulse.kr(5), timeScale: 0.2).linexp(0, 1, 200, 2000)) * 0.1 ! 2 }.play;

// 500 Hz: the shape is the waveform
{ LeakDC.ar(EnvGen.ar(~shape, Impulse.ar(500), timeScale: 1/500)) * 0.2 ! 2 }.play;


////////////////////////// Modulation ///////////////////////////

// the rate of the vibrato is a slower sine
{ SinOsc.ar(400 + SinOsc.kr(SinOsc.kr(0.1).range(1, 12), 0, 30)) * 0.1 ! 2 }.play;

(
// rate and depth from two slow noises
{
	var rate = LFNoise1.kr(0.2).exprange(0.5, 30), depth = LFNoise1.kr(0.3).range(0, 300);
	SinOsc.ar(500 + SinOsc.kr(rate, 0, depth)) * 0.1 ! 2
}.play;
)

// the modulator goes from 1 to 200 Hz in twenty seconds
{ SinOsc.ar(500 + SinOsc.ar(XLine.kr(1, 200, 20), 0, 300)) * 0.1 ! 2 }.play;


////////////////////////// Envelopes ///////////////////////////

// Linen for a simple fade in and out, on every trigger
{ PinkNoise.ar(0.2) * Linen.kr(Impulse.kr(1), 0.01, 1, 0.1) ! 2 }.play;

(
// an amplitude envelope
{
	var env = Env([0, 1, 0.5, 1, 0], [2, 1.5, 0.2, 0.5]);
	SinOsc.ar([200, 201]) * EnvGen.kr(env, doneAction: 2) * 0.2
}.play;
)

// an envelope that loops
{ Impulse.ar(80) * EnvGen.kr(Env([0, 0.5, 0], [1, 1]).circle) ! 2 }.play;

// an envelope on the cutoff of a filter
{ RLPF.ar(Saw.ar(80, 0.2), EnvGen.kr(Env([100, 5000, 300], [0.2, 4], \exp)), 0.2) ! 2 }.play;

Env.linen(1, 2, 1).test.plot;
Env.triangle(1, 1).test.plot;
Env.sine(1, 1).test.plot;
Env.perc(0.05, 1, 1).test.plot;
Env.adsr(0.01, 0.5, 0.5, 0.1).plot;

// the same levels and times with three kinds of curve
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \lin).plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \exp).plot;
Env([0.01, 1, 0.3, 0.01], [1, 0.5, 2], \welch).plot;

Env([0, 1], [1], 3).plot;                                         // ascent
Env([1, 0], [1], 3).plot;                                         // descent
Env([1, 0, 1], [1, 1], [-2, 2]).plot;                             // parabola
Env([0, 1, 0], [1, 1], [-3, 3]).plot;                             // inverse parabola
Env([0, 1].wrapExtend(41), 1 ! 40, \sine).plot;                   // oscillating
Env([0, 1, 0, 1, 0, 1, 0], [1, 3, 1, 3, 1, 3], -4).plot;          // undulation
Env([0, 1, 1, 0].wrapExtend(33), [0, 1, 0, 1].wrapExtend(32)).plot; // square
Env(Array.rand(60, 0.0, 1.0), 1 ! 59).plot;                       // random
Env((0..15).normalize.dupEach(2), [1, 0].wrapExtend(31)).plot;    // steps


////////////////////////// Lists ///////////////////////////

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

(
// ten random levels and times, played on the cutoff of a filter
{
	var env = Env(Array.rand(10, 100, 4000), Array.rand(9, 0.1, 2), \exp);
	RLPF.ar(Saw.ar([60, 61], 0.2), EnvGen.kr(env, doneAction: 2), 0.1)
}.play;
)

(
// a hundred sines, each with its own envelope
{
	Mix.fill(100, {
		var env = Env([0, 1, 0], [rrand(2, 20), rrand(2, 8)]);
		SinOsc.ar(exprand(50, 12000), 0, 0.01) * EnvGen.kr(env)
	}) ! 2
}.play;
)


////////////////////////// Noise ///////////////////////////

// three kinds of slow noise
{ [LFNoise0.kr(10), LFNoise1.kr(10), LFNoise2.kr(10)] }.plot(1);

// the same noise on the frequency of a sine
{ SinOsc.ar(LFNoise0.kr(8).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise1.kr(8).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise2.kr(8).exprange(200, 2000)) * 0.1 ! 2 }.play;

// a random walk: a step of at most 30 Hz every 50 ms
{ SinOsc.ar(Duty.kr(0.05, 0, Dbrown(200, 2000, 30))) * 0.1 ! 2 }.play;

(
// several noises on one sound
{
	var freq = LFNoise0.kr(3).exprange(100, 300), cutoff = LFNoise1.kr(0.5).exprange(500, 3000);
	LPF.ar(Saw.ar(freq, LFNoise2.kr(2).range(0.05, 0.2)), cutoff) ! 2
}.play;
)


////////////////////////// Sample and Hold ///////////////////////////

// sample noise four times a second
{ SinOsc.ar(Latch.kr(WhiteNoise.kr, Impulse.kr(4)).exprange(200, 800)) * 0.2 ! 2 }.play;

(
// one clock, two parameters
{
	var trig = Impulse.kr(6);
	SinOsc.ar(TExpRand.kr(200, 1000, trig)) * TRand.kr(0.02, 0.2, trig) ! 2
}.play;
)

// a choice from a list on every tick
{ SinOsc.ar(TChoose.kr(Impulse.kr(4), [137, 211, 389, 557, 1031])) * 0.2 ! 2 }.play;


////////////////////////// Smoothing ///////////////////////////

// steps, then the same steps with a lag
{ SinOsc.ar(LFNoise0.kr(4).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise0.kr(4).exprange(200, 2000).lag(0.2)) * 0.1 ! 2 }.play;

// Slew limits how fast the value can rise and fall, here slowly up and fast down
{ SinOsc.ar(Slew.kr(LFNoise0.kr(2).exprange(200, 2000), 300, 6000)) * 0.1 ! 2 }.play;

// the lag time itself from a slow sine
{ SinOsc.ar(Lag.kr(LFNoise0.kr(6).exprange(200, 2000), SinOsc.kr(0.1).range(0, 0.3))) * 0.1 ! 2 }.play;


////////////////////////// Triggers ///////////////////////////

(
// Dust restarts a percussive envelope; every trigger gets its own length and frequency
{
	var trig = Dust.kr(3);
	var env = EnvGen.kr(Env.perc(0.01, 0.5), trig, timeScale: TExpRand.kr(0.1, 3, trig));
	SinOsc.ar(TExpRand.kr(200, 2000, trig)) * env * 0.2 ! 2
}.play;
)

// Decay on a band of noise, the clock speeding up
{ BPF.ar(WhiteNoise.ar, 3000, 0.2) * Decay.kr(Impulse.kr(XLine.kr(2, 30, 20)), 0.1) ! 2 }.play;

// Duty steps through a list of durations; Dwhite gives the frequencies
{ SinOsc.ar(Duty.kr(Dseq([0.1, 0.1, 0.4, 0.2, 0.8], inf), 0, Dwhite(200, 2000))) * 0.1 ! 2 }.play;


////////////////////////// Demand ///////////////////////////

// levels from a random walk, durations from a uniform distribution
{ SinOsc.ar(DemandEnvGen.kr(Dbrown(200, 2000, 150), Dwhite(0.05, 0.5))) * 0.1 ! 2 }.play;

(
// the same at audio rate: each segment lasts 5 to 40 samples
{
	var dur = SampleDur.ir * Dwhite(5, 40);
	LeakDC.ar(DemandEnvGen.ar(Dbrown(-1, 1, 0.2), dur)) * 0.1 ! 2
}.play;
)


////////////////////////// From Function to SynthDef ///////////////////////////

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


////////////////////////// Arguments in Time ///////////////////////////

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
