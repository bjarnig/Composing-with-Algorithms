////////////////////////////////////////////////////////////////
//
//                     Synthesis: Solutions
//
////////////////////////////////////////////////////////////////

// One simple answer to each exercise, each a function played with { }.play.
// Exercise 3 uses the cluster from 1, so evaluate 1 first.

StageLimiter.activate


////////////////////////// Additive ///////////////////////////

(
// 1. twenty-four sines at random frequencies
~freqs = Array.fill(24, { exprand(100, 3000) });

{ Mix(SinOsc.ar(~freqs)) * 0.02 ! 2 }.play;
)


(
// 2. eight partials, each with its own amplitude
{
	var freqs = [97, 211, 389, 503, 787, 1201, 1543, 2207];
	var amps = [0.3, 1, 0.5, 0.8, 0.2, 0.6, 0.1, 0.4];
	Mix(SinOsc.ar(freqs) * amps) * 0.05 ! 2
}.play
)


(
// 3. every sine of the cluster drifting by up to two percent around its frequency
{
	var drift = LFNoise1.kr(0.2 ! ~freqs.size).range(0.98, 1.02);
	Mix(SinOsc.ar(~freqs * drift)) * 0.02 ! 2
}.play
)


////////////////////////// Noise, Filters and Subtractive ///////////////////////////

(
// 4. a band of pink noise that wanders and narrows; the gain keeps it audible as it narrows
{
	var rq = XLine.kr(1, 0.01, 10, doneAction: 2);
	BPF.ar(PinkNoise.ar(0.3), LFNoise1.kr(0.5).exprange(200, 5000), rq) * rq.reciprocal.sqrt ! 2
}.play
)


// 5. a high pass filter whose cutoff jumps twice a second; the short lag keeps the resonance stable
{ RHPF.ar(WhiteNoise.ar(0.1), LFNoise0.kr(2).exprange(100, 8000).lag(0.05), 0.3) ! 2 }.play;


(
// 6. a new cutoff and resonance on every tick
{
	var trig = Dust.kr(4);
	var env = EnvGen.kr(Env.perc(0.01, 0.4), trig);
	var saw = Saw.ar(55 * [1, 1.007]).sum;
	RLPF.ar(saw, TExpRand.kr(200, 8000, trig), TExpRand.kr(0.05, 0.8, trig)) * env * 0.1 ! 2
}.play
)


////////////////////////// Modulation ///////////////////////////

// 7. the sidebands of ring modulation are the difference and the sum
[700 - 130, 700 + 130];   // [570, 830]

{ SinOsc.ar(700) * SinOsc.ar(130) * 0.2 ! 2 }.play;

{ Mix(SinOsc.ar([570, 830])) * 0.1 ! 2 }.play;   // the same two frequencies


(
// 8. integer and irrational ratios in turn, the index rising underneath
{
	var ratios = [1, 2.76, 3, 1.414, 5, 1.618];
	var trig = Impulse.kr(1 / 1.2);
	var ratio = Select.kr((PulseCount.kr(trig) - 1) % ratios.size, ratios);
	var env = EnvGen.kr(Env.perc(0.01, 1.2), trig);
	var index = Line.kr(0, 12, 20, doneAction: 2);
	PMOsc.ar(180, 180 * ratio, index * env) * env * 0.1 ! 2
}.play
)


////////////////////////// With Earlier Classes ///////////////////////////

(
// 9. a Gaussian mass of partials whose centre rises
{
	var centre = XLine.kr(300, 3000, 15, doneAction: 2);
	var freqs = centre * Array.fill(60, { 1.gauss(0.1) });
	Mix(SinOsc.ar(freqs)) * 0.005 ! 2
}.play
)


(
// 10. a tendency mask on the cutoff
{
	var trig = Impulse.kr(1 / 0.15);
	var cutoff = TExpRand.kr(XLine.kr(2000, 100, 20), XLine.kr(2200, 10000, 20), trig);
	var env = EnvGen.kr(Env.perc(0.01, 0.3), trig);
	RLPF.ar(Saw.ar(55 * [1, 1.007]).sum, cutoff, 0.2) * env * 0.1 ! 2
}.play
)


(
// 11. a choice between three methods on every tick
{
	var trig = Impulse.kr(5);
	var freq = TExpRand.kr(100, 2000, trig);
	var env = EnvGen.kr(Env.perc(0.01, 0.6), trig);
	var burst = WhiteNoise.ar(0.5) * EnvGen.ar(Env.perc(0, 0.01), trig);
	var string = LeakDC.ar(CombL.ar(burst, 0.05, freq.reciprocal, 0.6));
	var fm = PMOsc.ar(freq, freq * 1.414, 3 * env) * env * 0.3;
	var band = BPF.ar(WhiteNoise.ar, freq, 0.02) * env * 4;
	Select.ar(TIRand.kr(0, 2, trig), [string, fm, band]) * 0.3 ! 2
}.play
)


////////////////////////// Longer exercises ///////////////////////////

(
// 12. three moments: white noise high passed, pink noise band passed, brown noise low passed
{
	var t = Line.kr(0, 3, 12, doneAction: 2);
	var a = RHPF.ar(WhiteNoise.ar(0.1), 6000, 0.5) * (t < 1);
	var b = BPF.ar(PinkNoise.ar(0.8), 1000, 0.05) * ((t >= 1) * (t < 2));
	var c = RLPF.ar(BrownNoise.ar(0.3), 200, 0.3) * (t >= 2);
	(a + b + c) ! 2
}.play
)


(
// 13. two carriers, each with its own modulator
{
	var a = SinOsc.ar(300 + SinOsc.ar(71, 0, 200), 0, 0.1);
	var b = SinOsc.ar(470 + SinOsc.ar(1013, 0, LFNoise1.kr(0.5).range(0, 900)), 0, 0.1);
	[a, b]
}.play
)


(
// 14. a minute in four sections, a different method in each
{
	var window = { |start| EnvGen.kr(Env([0, 0, 1, 1, 0], [start, 0.5, 14, 0.5])) };
	var trig, freq, env, partials, bands, fm, strings;

	trig = Impulse.kr(2);
	env = Decay2.kr(trig, 0.01, 2);
	partials = Mix.fill(12, { SinOsc.ar(TExpRand.kr(200, 4000, trig)) }) * env * 0.01;

	trig = Impulse.kr(5);
	env = EnvGen.kr(Env.sine(0.5), trig);
	bands = BPF.ar(WhiteNoise.ar, LFNoise1.kr(0.5).exprange(300, 6000), TExpRand.kr(0.005, 0.5, trig)) * env * 0.3;

	trig = Impulse.kr(7);
	env = EnvGen.kr(Env.perc(0.01, 0.3), trig);
	freq = TExpRand.kr(80, 600, trig);
	fm = PMOsc.ar(freq, freq * LFNoise1.kr(0.5).range(0.5, 3), Line.kr(1, 10, 45) * env) * env * 0.1;

	trig = Dust.kr(5);
	freq = TExpRand.kr(60, 900, trig);
	strings = CombL.ar(LPF.ar(WhiteNoise.ar, Line.kr(16000, 300, 60)) * EnvGen.ar(Env.perc(0, 0.01), trig),
		0.05, freq.reciprocal, 3);
	strings = LeakDC.ar(strings) * 0.2;

	Line.kr(0, 0, 61, doneAction: 2);
	(partials * window.(0)) + (bands * window.(15)) + (fm * window.(30)) + (strings * window.(45)) ! 2
}.play
)
