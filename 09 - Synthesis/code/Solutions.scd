////////////////////////////////////////////////////////////////
//
//                     Synthesis: Solutions
//
////////////////////////////////////////////////////////////////

// One simple answer to each exercise, each a function played with { }.play.
// Evaluate the bell lists first.

StageLimiter.activate

(
// Risset's bell, as in Synthesis.scd
~ratios = [0.56, 0.56, 0.92, 0.92, 1.19, 1.7, 2, 2.74, 3, 3.76, 4.07];
~detune = [0, 1, 0, 1.7, 0, 0, 0, 0, 0, 0, 0];
~amps = [1, 0.67, 1, 1.8, 2.67, 1.67, 1.46, 1.33, 1.33, 1, 1.33];
~decays = [1, 0.9, 0.65, 0.55, 0.325, 0.35, 0.25, 0.2, 0.15, 0.1, 0.075];
)


////////////////////////// Additive ///////////////////////////

// 1. four sines added
{ Mix(SinOsc.ar([97, 211, 389, 1543])) * 0.05 ! 2 }.play;


// 2. a harmonic table on 55 Hz
{ Klang.ar(`[55 * (1..16), 0.1 / (1..16)]) * 0.5 ! 2 }.play;


// 3. the same table, stretched
{ Klang.ar(`[55 * ((1..16) ** 1.1), 0.1 / (1..16)]) * 0.5 ! 2 }.play;


// 4. a geometric series of partials
Array.geom(10, 200, 1.3).round(0.1);   // [200.0, 260.0, 338.0, 439.4, 571.2, 742.6, 965.4, 1255.0, 1631.5, 2120.9]

{ Mix(SinOsc.ar(Array.geom(10, 200, 1.3))) * 0.02 ! 2 }.play;


(
// 5. a long bell on 150 Hz
{
	var env = EnvGen.kr(Env.perc(0.005, ~decays * 15));
	Line.kr(0, 0, 15, doneAction: 2);
	Mix(SinOsc.ar((150 * ~ratios) + ~detune) * env * ~amps) * 0.01 ! 2
}.play
)


(
// 6. bells on a drifting fundamental, held at every strike
{
	var trig = Impulse.kr(1);
	var freq = Latch.kr(LFNoise1.kr(0.2).exprange(100, 1000), trig);
	var env = EnvGen.kr(Env.perc(0.005, ~decays), trig, timeScale: 4);
	Mix(SinOsc.ar((freq * ~ratios) + ~detune) * env * ~amps) * 0.008 ! 2
}.play
)


////////////////////////// Noise, Filters and Subtractive ///////////////////////////

// 7. a band of pink noise that wanders
{ BPF.ar(PinkNoise.ar(0.8), LFNoise1.kr(0.5).exprange(200, 5000), 0.1) ! 2 }.play;


// 8. a band that narrows to almost a tone
{ BPF.ar(WhiteNoise.ar(0.3), 800, XLine.kr(1, 0.005, 10, doneAction: 2)) ! 2 }.play;


(
// 9. five modes from a formula: the partial numbers raised to the power 1.4
{ Klank.ar(`[200 * ((1..5) ** 1.4), 1 / (1..5), [2, 1.5, 1, 0.7, 0.5]],
	Impulse.ar(0.5) * 0.1) ! 2 }.play
)


(
// 10. a low saw, a new cutoff four times a second
{
	var trig = Impulse.kr(4);
	RLPF.ar(Saw.ar(41, 0.2), TExpRand.kr(200, 10000, trig), 0.3) * Decay2.kr(trig, 0.01, 0.25) ! 2
}.play
)


// 11. the resonance drifting
{ RLPF.ar(Saw.ar(82, 0.1), 1500, LFNoise1.kr(1).range(0.05, 1)) ! 2 }.play;


////////////////////////// Modulation and Modelling ///////////////////////////

// 12. the sidebands of ring modulation are the difference and the sum
[700 - 130, 700 + 130];   // [570, 830]

{ SinOsc.ar(700) * SinOsc.ar(130) * 0.2 ! 2 }.play;

{ Mix(SinOsc.ar([570, 830])) * 0.1 ! 2 }.play;   // the same two frequencies


(
// 13. one carrier, many modulators
{
	var trig = Dust.kr(4);
	SinOsc.ar(900) * SinOsc.ar(TExpRand.kr(20, 2000, trig)) * Decay2.kr(trig, 0.01, 0.3) * 0.2 ! 2
}.play
)


(
// 14. two harmonic ratios and two inharmonic ones
{
	var trig = Impulse.kr(1 / 1.2);
	var ratio = Select.kr((PulseCount.kr(trig) - 1) % 4, [1, 2, 3.5, 1.414]);
	var env = EnvGen.kr(Env.perc(0.01, 1.2), trig);
	PMOsc.ar(180, 180 * ratio, 3 * env) * env * 0.1 ! 2
}.play
)


// 15. the index rising over twenty seconds
{ PMOsc.ar(120, 180, Line.kr(0, 12, 20, doneAction: 2)) * 0.1 ! 2 }.play;


// 16. the modulator is 200 * 1.5 = 300 Hz, and the sidebands lie 300 Hz apart
200 + (300 * (1..5));   // [500, 800, 1100, 1400, 1700]


(
// 17. six strings of your own, each with its own Dust
{
	var freqs = [73, 97, 151, 233, 389, 607];
	var trig = Dust.kr(0.5 ! 6);
	var burst = WhiteNoise.ar(0.5) * EnvGen.ar(Env.perc(0, 0.01), trig);
	var strings = CombL.ar(burst, 0.05, freqs.reciprocal, 3);
	Splay.ar(LeakDC.ar(strings))
}.play
)


(
// 18. higher strings are shorter
{
	var trig = Dust.kr(6);
	var freq = TExpRand.kr(60, 1200, trig);
	var burst = WhiteNoise.ar(0.5) * EnvGen.ar(Env.perc(0, 0.01), trig);
	LeakDC.ar(CombL.ar(burst, 0.05, freq.reciprocal, 200 / freq)) * 0.3 ! 2
}.play
)


////////////////////////// With Earlier Classes ///////////////////////////

(
// 19. Series: all four ratios before any comes back, eight rounds computed in the language
{
	var series = Array.fill(8, { [1.414, 2.76, 3.1, 1.618].scramble }).flat;
	var trig = Impulse.kr(1 / 0.6);
	var ratio = Select.kr((PulseCount.kr(trig) - 1) % series.size, series);
	var env = EnvGen.kr(Env.perc(0.01, 0.8), trig);
	PMOsc.ar(200, 200 * ratio, 3 * env) * env * 0.1 ! 2
}.play
)


(
// 20. a Gaussian mass of partials whose centre rises
{
	var centre = XLine.kr(300, 3000, 15, doneAction: 2);
	var freqs = centre * Array.fill(60, { 1.gauss(0.1) });
	Mix(SinOsc.ar(freqs)) * 0.005 ! 2
}.play
)


(
// 21. a tendency mask on the cutoff
{
	var trig = Impulse.kr(1 / 0.15);
	var cutoff = TExpRand.kr(XLine.kr(2000, 100, 20), XLine.kr(2200, 10000, 20), trig);
	var env = EnvGen.kr(Env.perc(0.01, 0.3), trig);
	RLPF.ar(Saw.ar(55 * [1, 1.007]).sum, cutoff, 0.2) * env * 0.1 ! 2
}.play
)


(
// 22. a choice between three methods on every tick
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
// 23. a sine and a noise band moving towards each other
{
	var sine = SinOsc.ar(XLine.kr(200, 1200, 10), 0, 0.1);
	var noise = BPF.ar(WhiteNoise.ar(0.5), XLine.kr(5000, 1200, 10), 0.1);
	(sine + noise) ! 2
}.play
)


// 24. twenty sines at random frequencies, each with its own slow amplitude
{ Mix.fill(20, { SinOsc.ar(exprand(100, 3000), 0, LFNoise1.kr(0.3).range(0, 0.02)) }) ! 2 }.play;


// 25. a saw through a low pass filter
{ LPF.ar(Saw.ar(70, 0.3), LFNoise1.kr(0.2).exprange(200, 4000)) ! 2 }.play;


(
// 26. three moments: white noise high passed, pink noise band passed, brown noise low passed
{
	var t = Line.kr(0, 3, 12, doneAction: 2);
	var a = RHPF.ar(WhiteNoise.ar(0.1), 6000, 0.5) * (t < 1);
	var b = BPF.ar(PinkNoise.ar(0.8), 1000, 0.05) * ((t >= 1) * (t < 2));
	var c = RLPF.ar(BrownNoise.ar(0.3), 200, 0.3) * (t >= 2);
	(a + b + c) ! 2
}.play
)


(
// 27. two carriers, each with its own modulator
{
	var a = SinOsc.ar(300 + SinOsc.ar(71, 0, 200), 0, 0.1);
	var b = SinOsc.ar(470 + SinOsc.ar(1013, 0, LFNoise1.kr(0.5).range(0, 900)), 0, 0.1);
	[a, b]
}.play
)


(
// 28. a minute in four sections, a different method in each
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
