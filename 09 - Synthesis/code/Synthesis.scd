////////////////////////////////////////////////////////////////
//
//                     Timbre as Process
//
////////////////////////////////////////////////////////////////

The class in slide order. Every synthesis method is a small algorithm that
turns a few numbers into a spectrum: a list of partials, a filter setting, a
ratio and an index. Here the numbers come from formulas, distributions and
patterns. Evaluate the SynthDefs first, then any block on its own.

The older files in this folder (Additive, Noises, Filters, Subtractive, FM,
Modeling, Environment) have more examples of each method.

StageLimiter.activate


////////////////////////// Instruments ///////////////////////////

(
// six instruments, one for each method, all with freq, amp, sus and pan
SynthDef(\partial, { |out=0, freq=440, amp=0.1, sus=1, pan=0|
	var env = EnvGen.kr(Env.perc(0.005, sus), doneAction: 2);
	Out.ar(out, Pan2.ar(SinOsc.ar(freq) * env, pan, amp));
}).add;

SynthDef(\band, { |out=0, freq=1000, rq=0.1, amp=0.2, sus=1, pan=0|
	var env = EnvGen.kr(Env.sine(sus), doneAction: 2);
	var sig = BPF.ar(WhiteNoise.ar, freq, rq) * (10000 / (freq * rq)).sqrt;   // as loud at any width
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;

SynthDef(\sub, { |out=0, freq=100, cutoff=4000, rq=0.3, amp=0.1, sus=1, pan=0|
	var env = EnvGen.kr(Env.perc(0.01, sus), doneAction: 2);
	var sweep = XLine.kr(cutoff, freq, sus);              // the cutoff falls to the fundamental
	var sig = RLPF.ar(Saw.ar(freq * [1, 1.007]).sum, sweep, rq);
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;

SynthDef(\ring, { |out=0, freq=400, mod=100, amp=0.1, sus=1, pan=0|
	var env = EnvGen.kr(Env.perc(0.01, sus), doneAction: 2);
	var sig = SinOsc.ar(freq) * SinOsc.ar(mod);
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;

SynthDef(\fm, { |out=0, freq=200, ratio=1, index=3, amp=0.1, sus=1, pan=0|
	var env = EnvGen.kr(Env.perc(0.01, sus), doneAction: 2);
	var sig = PMOsc.ar(freq, freq * ratio, index * env);   // the index follows the envelope
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;

SynthDef(\ks, { |out=0, freq=200, amp=0.2, sus=2, bright=0.5, pan=0|
	var burst = LPF.ar(WhiteNoise.ar, bright.linexp(0, 1, 300, 16000)) * EnvGen.ar(Env.perc(0, 0.01)) * 3;
	var sig = LeakDC.ar(CombL.ar(burst, 0.05, freq.reciprocal, sus));
	Line.kr(0, 0, sus + 0.1, doneAction: 2);
	Out.ar(out, Pan2.ar(sig, pan, amp));
}).add;
)

(
// each instrument once
Pbind(\instrument, Pseq([\partial, \band, \sub, \ring, \fm, \ks]),
	\freq, 300, \sus, 1, \dur, 1.2).play
)


////////////////////////// Additive Synthesis ///////////////////////////

// three sine waves added
{ SinOsc.ar(100, 0, 0.2) + SinOsc.ar(1200, 0, 0.2) + SinOsc.ar(200, 0, 0.2) ! 2 }.play;

// an array of frequencies is a chord of partials: additive synthesis from a Pbind
(instrument: \partial, freq: [100, 200, 1200], amp: 0.1, sus: 3).play;

// ten partials at random frequencies
(instrument: \partial, freq: Array.fill(10, { exprand(100, 2000) }), amp: 0.03, sus: 4).play;


////////////////////////// Studie II ///////////////////////////

(
// 81 frequencies from 100 Hz, each 5 ** (1/25) times the one below
~step = 5 ** (1/25);
~scale = 100 * (~step ** (0..80));
)

~scale.first;   // 100.0
~scale.last;    // 17246.62...

(
// a mixture of five sines, spaced by one to five steps of the scale
Pbind(\instrument, \partial,
	\root, Pwhite(0, 50),
	\spacing, Prand([1, 2, 3, 4, 5], inf),
	\freq, Pfunc { |e| ~scale[e[\root] + (e[\spacing] * (0..4))] },
	\sus, Pexprand(0.3, 3), \amp, 0.03, \dur, Pexprand(0.2, 1.5)).play
)


////////////////////////// The Partial Table ///////////////////////////

(
~f = 110;
~harmonic = ~f * (1..12);
~stretched = ~f * ((1..12) ** 1.05);       // each partial a little sharper than the last
~golden = ~f * (1.618 ** (0..7));          // powers of the golden ratio
~random = Array.fill(12, { exprand(110, 3000) }).sort;
)

(instrument: \partial, freq: ~harmonic, amp: 0.1 / (1..12), sus: 3).play;

(
// the four tables in turn
Pbind(\instrument, \partial,
	\freq, Pseq([~harmonic, ~stretched, ~golden, ~random]),
	\amp, 0.02, \sus, 2.5, \dur, 3).play
)

// Klang plays a whole table in one UGen
{ Klang.ar(`[~stretched, 0.1 / (1..12)]) * 0.2 ! 2 }.play;


////////////////////////// Risset's Bell ///////////////////////////

(
// four parallel lists: ratio, detuning in Hz, amplitude and decay of each partial
~ratios = [0.56, 0.56, 0.92, 0.92, 1.19, 1.7, 2, 2.74, 3, 3.76, 4.07];
~detune = [0, 1, 0, 1.7, 0, 0, 0, 0, 0, 0, 0];
~amps = [1, 0.67, 1, 1.8, 2.67, 1.67, 1.46, 1.33, 1.33, 1, 1.33];
~decays = [1, 0.9, 0.65, 0.55, 0.325, 0.35, 0.25, 0.2, 0.15, 0.1, 0.075];

~bell = { |freq = 400, dur = 8|
	(instrument: \partial, freq: (freq * ~ratios) + ~detune,
		amp: ~amps * 0.01, sus: ~decays * dur).play
};
)

~bell.(400);

~bell.(97, 20);

(
// bells from a pattern: the four lists stay, the fundamental and the length change
Pbind(\instrument, \partial,
	\base, Pexprand(100, 1200),
	\freq, Pkey(\base) * ~ratios + ~detune,
	\amp, ~amps * 0.006,
	\sus, Pexprand(1, 10) * ~decays,
	\dur, Pexprand(0.3, 3)).play
)


////////////////////////// Mutations ///////////////////////////

~list = 200 * ~ratios + ~detune;

(
// the same frequencies as a line, a chord and a gong
Pseq([
	Pbind(\instrument, \partial, \freq, Pseq(~list), \sus, 0.6, \dur, 0.25, \amp, 0.08),
	Pbind(\instrument, \partial, \freq, Pn(~list, 1), \sus, 4, \dur, 4, \amp, 0.02),
	Pbind(\instrument, \partial, \freq, Pn(~list, 1), \amp, ~amps * 0.01, \sus, ~decays * 8, \dur, 8)
]).play
)


////////////////////////// Mass Additive ///////////////////////////

// sixty partials from a Gaussian distribution around 1000 Hz
(instrument: \partial, freq: Array.fill(60, { 1000.gauss(200) }), amp: 0.008, sus: 6).play;

(
// forty partials every second, their spread narrowing over twenty seconds
Pbind(\instrument, \partial,
	\spread, Pseg([8, 1.01], [20], \exp),
	\freq, Pfunc { |e| Array.fill(40, { exprand(1500 / e[\spread], 1500 * e[\spread]) }) },
	\amp, 0.004, \sus, 3, \dur, 1).play
)


////////////////////////// Noises ///////////////////////////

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


////////////////////////// Filters ///////////////////////////

// low pass, the cutoff moved by a sine
{ RLPF.ar(WhiteNoise.ar(0.2), SinOsc.kr(0.5, 0, 450, 550), 0.5) ! 2 }.play;

// high pass
{ RHPF.ar(Dust.ar(1200, 0.5), Line.kr(10000, 100, 8), 0.3) ! 2 }.play;

// band pass, the band narrowing
{ BPF.ar(WhiteNoise.ar(0.5), 1000, Line.kr(1, 0.01, 8)) ! 2 }.play;

// band reject
{ BRF.ar(WhiteNoise.ar(0.2), Line.kr(100, 8000, 8), 0.5) ! 2 }.play;


////////////////////////// Noise Bands ///////////////////////////

(
// bands of any centre, width and length
Pbind(\instrument, \band,
	\freq, Pexprand(100, 8000), \rq, Pexprand(0.005, 1),
	\sus, Pexprand(0.1, 3), \dur, 0.2).play
)

(
// one band narrowing from noise to almost a tone
Pbind(\instrument, \band, \freq, 1200, \rq, Pseg([1, 0.002], [12], \exp),
	\sus, 0.4, \dur, 0.25).play
)


////////////////////////// Resonators ///////////////////////////

(
// six modes: frequencies, amplitudes and ring times, struck twice a second
{ Klank.ar(`[[211, 547, 1009, 1777, 2903, 4111], [1, 0.6, 0.5, 0.4, 0.3, 0.2],
	[3, 2, 1.5, 1, 0.7, 0.4]], Impulse.ar(0.5) * 0.1) ! 2 }.play
)

(
// twelve computed modes, struck by random impulses; evaluate again for another object
{
	var n = 12;
	Klank.ar(`[Array.fill(n, { exprand(150, 5000) }), Array.fill(n, { rrand(0.1, 1.0) }),
		Array.fill(n, { exprand(0.2, 3) })], Dust.ar(3) * 0.03) ! 2
}.play
)


////////////////////////// Subtractive Synthesis ///////////////////////////

// a sawtooth through a resonant low pass filter whose cutoff wanders
{ RLPF.ar(Saw.ar([100, 150], 0.5), LFNoise1.kr(0.1).range(100, 1200), 0.1) }.play;

(
// fundamental, cutoff and resonance from patterns
Pbind(\instrument, \sub,
	\freq, Pexprand(40, 300), \cutoff, Pexprand(300, 8000), \rq, Pwhite(0.05, 0.8),
	\sus, 0.6, \dur, 0.3).play
)

(
// one fundamental, the cutoff walking
Pbind(\instrument, \sub, \freq, 55, \cutoff, Pbrown(200, 6000, 400), \rq, 0.1,
	\sus, 0.2, \dur, 0.15).play
)


////////////////////////// Ring Modulation ///////////////////////////

// 400 Hz times 100 Hz: two sidebands, at 300 and 500 Hz
{ SinOsc.ar(400) * SinOsc.ar(100) * 0.2 ! 2 }.play;

// the modulator rising from 1 to 600 Hz: the sidebands move apart
{ SinOsc.ar(400) * SinOsc.ar(Line.kr(1, 600, 10)) * 0.2 ! 2 }.play;

(
// a computed list of modulators: sidebands at 1000 minus and plus each one
Pbind(\instrument, \ring, \freq, 1000, \mod, Pseq(Array.series(10, 50, 97), inf),
	\sus, 0.4, \dur, 0.3).play
)


////////////////////////// Amplitude Modulation ///////////////////////////

// a unipolar modulator: the carrier stays, at 400 Hz, with sidebands at 300 and 500 Hz
{ SinOsc.ar(400) * SinOsc.ar(100).range(0, 1) * 0.2 ! 2 }.play;

// below 20 Hz the modulation is heard as tremolo
{ SinOsc.ar(400) * SinOsc.ar(6).range(0, 1) * 0.2 ! 2 }.play;


////////////////////////// FM Synthesis ///////////////////////////

// a slow modulator is vibrato
{ SinOsc.ar(400 + SinOsc.kr(5, 0, 20), 0, 0.2) ! 2 }.play;

// an audio rate modulator gives sidebands
{ SinOsc.ar(400 + SinOsc.ar(50, 0, 100), 0, 0.2) ! 2 }.play;

// the index rising from 0 to 20 over eight seconds
{ PMOsc.ar(300, 550, Line.ar(0, 20, 8), 0, 0.1) ! 2 }.play;


////////////////////////// Ratio ///////////////////////////

(
// integer ratios are harmonic, the others inharmonic
Pbind(\instrument, \fm, \freq, 200, \ratio, Pseq([1, 2, 3, 1.414, 2.718, 1.618], inf),
	\index, 4, \sus, 1.5, \dur, 1.5).play
)


////////////////////////// Index ///////////////////////////

(
// the same ratio, the index from 0 to 16
Pbind(\instrument, \fm, \freq, 150, \ratio, 1.4, \index, Pseq([0, 1, 2, 4, 8, 16]),
	\sus, 1.5, \dur, 1.5).play
)

(
// a long sound: the index follows the envelope, so it darkens as it fades
(instrument: \fm, freq: 220, ratio: 1, index: 8, sus: 4).play
)


////////////////////////// Ratio and Index as Process ///////////////////////////

(
// both from patterns: a random walk for the ratio, an exponential range for the index
Pbind(\instrument, \fm,
	\freq, Pexprand(60, 1000), \ratio, Pbrown(0.5, 4.0, 0.2), \index, Pexprand(0.5, 12),
	\sus, Pexprand(0.1, 2), \dur, 0.2).play
)

(
// golden ratio frequencies and modulation, after Chowning's Stria
Pbind(\instrument, \fm,
	\freq, 300 * (1.618 ** Pwhite(-3, 3)), \ratio, 1.618, \index, Pwhite(1.0, 4.0),
	\sus, Pexprand(2, 8), \dur, Pexprand(0.3, 2), \amp, 0.05).play
)

(
// the index as a tendency mask that opens over twenty seconds
Pbind(\instrument, \fm, \freq, 110, \ratio, 2.76,
	\index, Pwhite(0, Pseg([0.1, 15], [20])), \sus, 0.3, \dur, 0.15).play
)


////////////////////////// Physical Modelling ///////////////////////////

(
// a noise burst through a delay line with feedback: Karplus-Strong
{
	var midiPitch = 40.3, delayDecay = 0.5;
	var delayTime = midiPitch.midicps.reciprocal;
	var burst = WhiteNoise.ar(EnvGen.kr(Env.perc(0, 0.001), Impulse.kr(1 / delayDecay)));
	CombL.ar(burst, delayTime, delayTime, delayDecay, add: burst) * 0.3 ! 2
}.play
)

// \ks: the delay time is 1 / freq, the burst brightness is bright
(instrument: \ks, freq: 97, bright: 0.8, sus: 4, amp: 0.6).play;

(
// strings of random length, brightness and decay
Pbind(\instrument, \ks,
	\freq, Pexprand(60, 1500), \bright, Pwhite(0.0, 1.0),
	\sus, Pexprand(0.5, 4), \dur, Pexprand(0.05, 0.5)).play
)


////////////////////////// Combining Methods ///////////////////////////

(
// noise bands throughout; strings, then FM, then a bell
Pspawner({ |sp|
	sp.par(Pfindur(22, Pbind(\instrument, \band, \freq, Pexprand(2000, 8000), \rq, 0.01,
		\sus, 2, \dur, 0.5, \amp, 0.1)));
	sp.seq(Pfindur(6, Pbind(\instrument, \ks, \freq, Pexprand(60, 400), \bright, Pwhite(0.0, 1.0),
		\sus, 2, \dur, 0.12)));
	sp.seq(Pfindur(6, Pbind(\instrument, \fm, \freq, Pexprand(100, 800),
		\ratio, Pbrown(0.5, 4.0, 0.3), \index, Pexprand(1, 10), \sus, 0.3, \dur, 0.1)));
	sp.seq(Pbind(\instrument, \partial, \freq, Pn(97 * ~ratios + ~detune, 1),
		\amp, ~amps * 0.01, \sus, ~decays * 10, \dur, 10));
}).play
)
