////////////////////////////////////////////////////////////////
//
//                     Timbre as Process
//
////////////////////////////////////////////////////////////////

The class in slide order. Every synthesis method is a small algorithm that
turns a few numbers into a spectrum: a list of partials, a filter setting, a
ratio and an index. Every example is a function played on the server with
{ }.play: no SynthDefs, events or patterns. Numbers that change in time come
from UGens such as Line, LFNoise1, TRand and TExpRand. Evaluate any block on
its own.

The older files in this folder (Additive, Noises, Filters, Subtractive, FM,
Modeling, Environment) have more examples of each method.

StageLimiter.activate


////////////////////////// Triggers ///////////////////////////

(
// a clock, a new frequency on every tick, and a decay
{
	var trig = Impulse.kr(4);
	var freq = TExpRand.kr(200, 2000, trig);
	SinOsc.ar(freq) * Decay2.kr(trig, 0.01, 0.2) * 0.2 ! 2
}.play
)

(
// Dust ticks at random times; every tick also chooses a position
{
	var trig = Dust.kr(6);
	var freq = TExpRand.kr(100, 4000, trig);
	Pan2.ar(SinOsc.ar(freq) * Decay2.kr(trig, 0.005, 0.3), TRand.kr(-1, 1, trig), 0.2)
}.play
)


////////////////////////// Additive Synthesis ///////////////////////////

// three sine waves added
{ SinOsc.ar(100, 0, 0.2) + SinOsc.ar(1200, 0, 0.2) + SinOsc.ar(200, 0, 0.2) ! 2 }.play;

// an array of frequencies makes an array of sines, and Mix adds them
{ Mix(SinOsc.ar([100, 200, 1200])) * 0.1 ! 2 }.play;

(
// ten partials at random frequencies, with a decay
{
	var env = EnvGen.kr(Env.perc(0.01, 4), doneAction: 2);
	Mix(SinOsc.ar(Array.fill(10, { exprand(100, 2000) }))) * env * 0.03 ! 2
}.play
)


////////////////////////// Studie II ///////////////////////////

(
// 81 frequencies from 100 Hz, each 5 ** (1/25) times the one below
~step = 5 ** (1/25);
~scale = 100 * (~step ** (0..80));
)

~scale.first;   // 100.0
~scale.last;    // 17246.62...

(
// a mixture: five sines from one degree of the scale, spaced by one to five degrees
~mixture = { |root = 20, spacing = 1, dur = 4|
	{
		var env = EnvGen.kr(Env.perc(0.01, dur), doneAction: 2);
		Mix(SinOsc.ar(~scale[root + (spacing * (0..4))])) * env * 0.04 ! 2
	}.play
};
)

~mixture.(20, 1);   // narrow
~mixture.(20, 5);   // wide
~mixture.(45, 3, 8);


////////////////////////// The Partial Table ///////////////////////////

(
~f = 110;
~harmonic = ~f * (1..12);
~stretched = ~f * ((1..12) ** 1.05);       // each partial a little sharper than the last
~golden = ~f * (1.618 ** (0..7));          // powers of the golden ratio
~random = Array.fill(12, { exprand(110, 3000) }).sort;
)

// Klang plays a whole table in one UGen: frequencies, then amplitudes
{ Klang.ar(`[~harmonic, 0.1 / (1..12)]) * 0.2 ! 2 }.play;

{ Klang.ar(`[~stretched, 0.1 / (1..12)]) * 0.2 ! 2 }.play;

(
// the four tables in turn, three seconds each: Select chooses one with an index from a Line
{
	var tables = [~harmonic, ~stretched, ~golden, ~random].collect { |t| Mix(SinOsc.ar(t)) / t.size };
	Select.ar(Line.kr(0, 4, 12, doneAction: 2).min(3), tables) * 0.3 ! 2
}.play
)


////////////////////////// Risset's Bell ///////////////////////////

(
// four parallel lists: ratio, detuning in Hz, amplitude and decay of each partial
~ratios = [0.56, 0.56, 0.92, 0.92, 1.19, 1.7, 2, 2.74, 3, 3.76, 4.07];
~detune = [0, 1, 0, 1.7, 0, 0, 0, 0, 0, 0, 0];
~amps = [1, 0.67, 1, 1.8, 2.67, 1.67, 1.46, 1.33, 1.33, 1, 1.33];
~decays = [1, 0.9, 0.65, 0.55, 0.325, 0.35, 0.25, 0.2, 0.15, 0.1, 0.075];

// eleven sines, each with its own envelope
~bell = { |freq = 400, dur = 8|
	{
		var env = EnvGen.kr(Env.perc(0.005, ~decays * dur));
		Line.kr(0, 0, dur, doneAction: 2);
		Mix(SinOsc.ar((freq * ~ratios) + ~detune) * env * ~amps) * 0.01 ! 2
	}.play
};
)

~bell.(400);

~bell.(97, 20);

(
// three voices, each with its own clock: a new fundamental and length on every tick
{
	Mix.fill(3, {
		var trig = Dust.kr(0.4);
		var freq = TExpRand.kr(100, 1200, trig);
		var env = EnvGen.kr(Env.perc(0.005, ~decays), trig, timeScale: TExpRand.kr(1, 10, trig));
		Pan2.ar(Mix(SinOsc.ar((freq * ~ratios) + ~detune) * env * ~amps), Rand(-1, 1), 0.006)
	})
}.play
)


////////////////////////// Mutations ///////////////////////////

(
// the frequencies of the bell on 200 Hz; each partial starts at its own onset
~list = (200 * ~ratios) + ~detune;

~mutation = { |onsets, decays, amp|
	{
		var env = EnvGen.kr(Env([0, 0, 1, 0], [onsets, 0.005, decays]));
		Line.kr(0, 0, (onsets + decays).asArray.maxItem + 0.1, doneAction: 2);
		Mix(SinOsc.ar(~list) * env * amp) ! 2
	}.play
};
)

~mutation.((0..10) * 0.25, 0.6, 0.08);        // a line
~mutation.(0, 4, 0.02);                       // a chord
~mutation.(0, ~decays * 8, ~amps * 0.01);     // a gong


////////////////////////// Mass Additive ///////////////////////////

(
// sixty partials from a Gaussian distribution around 1000 Hz
{
	var env = EnvGen.kr(Env.perc(0.01, 6), doneAction: 2);
	Mix(SinOsc.ar(Array.fill(60, { 1000.gauss(200) }))) * env * 0.008 ! 2
}.play
)

(
// forty partials wandering inside a band around 1500 Hz that narrows over twenty seconds
{
	var spread = XLine.kr(8, 1.01, 20);
	var freqs = Array.fill(40, { 1500 * (spread ** LFNoise1.kr(rrand(0.2, 1.0))) });
	Mix(SinOsc.ar(freqs)) * 0.008 * EnvGen.kr(Env.linen(1, 18, 1), doneAction: 2) ! 2
}.play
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
// four voices of bands with any centre, width and length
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
)

(
// one band narrowing from noise to almost a tone
{
	var rq = XLine.kr(1, 0.002, 12, doneAction: 2);
	BPF.ar(WhiteNoise.ar, 1200, rq) * (10000 / (1200 * rq)).sqrt * 0.05 ! 2
}.play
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
{ RLPF.ar(Saw.ar([97, 151], 0.2), LFNoise1.kr(0.1).range(100, 1200), 0.1) }.play;

(
// on every tick a fundamental, a cutoff and a resonance; the cutoff falls to the fundamental
{
	var trig = Impulse.kr(3);
	var freq = TExpRand.kr(40, 300, trig);
	var cutoff = TExpRand.kr(300, 8000, trig);
	var env = EnvGen.kr(Env.perc(0.01, 0.6), trig);
	var saw = Saw.ar(freq * [1, 1.007]).sum;
	RLPF.ar(saw, freq + (env * (cutoff - freq)), TRand.kr(0.05, 0.8, trig)) * env * 0.1 ! 2
}.play
)

(
// one fundamental, the cutoff drifting
{
	var trig = Impulse.kr(7);
	var env = EnvGen.kr(Env.perc(0.01, 0.2), trig);
	var cutoff = LFNoise1.kr(1).exprange(200, 6000);
	RLPF.ar(Saw.ar(55 * [1, 1.007]).sum, cutoff, 0.1) * env * 0.1 ! 2
}.play
)


////////////////////////// Ring Modulation ///////////////////////////

// 400 Hz times 100 Hz: two sidebands, at 300 and 500 Hz
{ SinOsc.ar(400) * SinOsc.ar(100) * 0.2 ! 2 }.play;

// the modulator rising from 1 to 600 Hz: the sidebands move apart
{ SinOsc.ar(400) * SinOsc.ar(Line.kr(1, 600, 10)) * 0.2 ! 2 }.play;

(
// a computed list of modulators, one per tick: sidebands at 1000 minus and plus each one
{
	var mods = Array.series(10, 50, 97);
	var trig = Impulse.kr(1 / 0.3);
	var mod = Select.kr((PulseCount.kr(trig) - 1) % 10, mods);
	SinOsc.ar(1000) * SinOsc.ar(mod) * Decay2.kr(trig, 0.01, 0.4) * 0.2 ! 2
}.play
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
// the ratio steps through the list: integer ratios are harmonic, the others inharmonic
{
	var trig = Impulse.kr(1 / 1.5);
	var ratio = Select.kr((PulseCount.kr(trig) - 1) % 6, [1, 2, 3, 1.414, 2.718, 1.618]);
	var env = EnvGen.kr(Env.perc(0.01, 1.5), trig);
	PMOsc.ar(200, 200 * ratio, 4 * env) * env * 0.1 ! 2
}.play
)


////////////////////////// Index ///////////////////////////

(
// the same ratio, the index stepping from 0 to 16
{
	var trig = Impulse.kr(1 / 1.5);
	var index = Select.kr((PulseCount.kr(trig) - 1) % 6, [0, 1, 2, 4, 8, 16]);
	var env = EnvGen.kr(Env.perc(0.01, 1.5), trig);
	PMOsc.ar(150, 150 * 1.4, index * env) * env * 0.1 ! 2
}.play
)

(
// a long sound: the index follows the envelope, so it darkens as it fades
{
	var env = EnvGen.kr(Env.perc(0.01, 4), doneAction: 2);
	PMOsc.ar(220, 220, 8 * env) * env * 0.1 ! 2
}.play
)


////////////////////////// Ratio and Index as Process ///////////////////////////

(
// a new fundamental, index and length on every tick; the ratio drifts slowly
{
	var trig = Impulse.kr(5);
	var freq = TExpRand.kr(60, 1000, trig);
	var ratio = LFNoise1.kr(0.3).range(0.5, 4);
	var env = EnvGen.kr(Env.perc(0.01, 1), trig, timeScale: TExpRand.kr(0.1, 2, trig));
	PMOsc.ar(freq, freq * ratio, TExpRand.kr(0.5, 12, trig) * env) * env * 0.1 ! 2
}.play
)

(
// the index as a tendency mask that opens over twenty seconds
{
	var trig = Impulse.kr(1 / 0.15);
	var index = TRand.kr(0, Line.kr(0.1, 15, 20), trig);
	var env = EnvGen.kr(Env.perc(0.01, 0.3), trig);
	PMOsc.ar(110, 110 * 2.76, index * env) * env * 0.1 ! 2
}.play
)


////////////////////////// Stria ///////////////////////////

(
// golden ratio frequencies and modulation in four voices, after Chowning's Stria
{
	Mix.fill(4, {
		var trig = Dust.kr(0.5);
		var freq = 300 * (1.618 ** TIRand.kr(-3, 3, trig));
		var env = EnvGen.kr(Env([0, 1, 0], [1, 3], [2, -4]), trig, timeScale: TExpRand.kr(0.7, 2.5, trig));
		var sig = PMOsc.ar(freq, freq * 1.618, TRand.kr(1, 4, trig) * env) * env;
		Pan2.ar(sig, Rand(-1, 1), 0.05)
	})
}.play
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

(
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
)


////////////////////////// Combining Methods ///////////////////////////

(
// strings, then FM, then a bell, each opened and closed by a window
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
)
