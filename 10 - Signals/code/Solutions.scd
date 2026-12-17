////////////////////////////////////////////////////////////////
//
//                      Signals: Solutions
//
////////////////////////////////////////////////////////////////

// One possible answer for every exercise. There are many others.

s.boot;


////////////////////////// Oscillators and Envelopes ///////////////////////////

// 1.
{ [SinOsc.kr(4), LFSaw.kr(4), LFPulse.kr(4), LFTri.kr(4)] }.plot(1);


// 2.
{ SinOsc.ar(SinOsc.kr(3).range(300, 700)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFSaw.kr(3).range(300, 700)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFPulse.kr(3).range(300, 700)) * 0.1 ! 2 }.play;


// 3.
{ SinOsc.ar(500) * SinOsc.kr(XLine.kr(1, 20, 10)).range(0, 1) * 0.2 ! 2 }.play;


// 4.
(
{
	var env = Env([100, 3000, 400, 6000, 200, 1500, 100], [0.5, 2, 0.1, 3, 1, 2], \exp);
	RLPF.ar(Saw.ar(70, 0.2), EnvGen.kr(env, doneAction: 2), 0.1) ! 2
}.play;
)


// 5.
~levels = Array.rand(8, 0.0, 1.0);
~times = Array.rand(7, 0.2, 1.0);

{ SinOsc.ar(EnvGen.kr(Env(~levels.reverse, ~times), doneAction: 2).linexp(0, 1, 200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(EnvGen.kr(Env(~levels.copy.sort, ~times), doneAction: 2).linexp(0, 1, 200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(EnvGen.kr(Env(~levels.scramble, ~times), doneAction: 2).linexp(0, 1, 200, 2000)) * 0.1 ! 2 }.play;


////////////////////////// Noise and Triggers ///////////////////////////

// 6.
{ SinOsc.ar(LFNoise0.kr(5).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise1.kr(5).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise2.kr(5).exprange(200, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(LFNoise0.kr(5).exprange(200, 2000).lag(0.1)) * 0.1 ! 2 }.play;


// 7.
(
{
	var trig = Dust.kr(4);
	var env = EnvGen.kr(Env.perc(0.005, TExpRand.kr(0.05, 1, trig)), trig);
	SinOsc.ar(TExpRand.kr(300, 3000, trig)) * env * 0.2 ! 2
}.play;
)


// 8.
{ SinOsc.ar(Duty.kr(Dseq([0.05, 0.05, 0.3, 0.15, 0.6, 0.1], inf), 0, Dwhite(150, 1500))) * 0.1 ! 2 }.play;


// 9.
{ SinOsc.ar(Latch.kr(WhiteNoise.kr, Impulse.kr(XLine.kr(1, 30, 20))).exprange(200, 2000)) * 0.1 ! 2 }.play;


////////////////////////// SynthDefs and Earlier Classes ///////////////////////////

// 10.
(
SynthDef(\drops, { |density = 4, lo = 300, hi = 3000|
	var trig = Dust.kr(density);
	var env = EnvGen.kr(Env.perc(0.005, TExpRand.kr(0.05, 1, trig)), trig);
	Out.ar(0, SinOsc.ar(TExpRand.kr(lo, hi, trig)) * env * 0.2 ! 2);
}).add;
)

a = Synth(\drops);
b = Synth(\drops, [\density, 20, \lo, 3000, \hi, 8000]);
a.set(\density, 1, \lo, 100, \hi, 300);
a.free; b.free;


// 11.
{ SinOsc.ar(DemandEnvGen.kr(Dbrown(200, 2000, 100), Dwhite(0.02, 0.3))) * 0.1 ! 2 }.play;
{ LeakDC.ar(DemandEnvGen.ar(Dbrown(-1, 1, 0.1), SampleDur.ir * Dwhite(10, 60))) * 0.1 ! 2 }.play;


////////////////////////// Longer ///////////////////////////

// 12. The sine fades out while the noise fades in.
(
{
	var sine = SinOsc.ar(800) * EnvGen.kr(Env([0, 1, 0], [4, 4]));
	var noise = PinkNoise.ar(0.5) * EnvGen.kr(Env([0, 0, 1, 0], [2, 4, 8]), doneAction: 2);
	(sine * 0.2) + (noise * 0.4) ! 2
}.play;
)


// 13. Fifty sines, each with its own slow envelope inside a fifty second window.
(
{
	var sines = Mix.fill(50, {
		SinOsc.ar(exprand(100, 4000), 0, 0.005) * EnvGen.kr(Env([0, 1, 0], [rrand(5, 30), rrand(1, 25)]))
	});
	sines * EnvGen.kr(Env([0, 1, 1, 0], [0.1, 50, 0.1]), doneAction: 2) ! 2
}.play;
)


// 14. One envelope, three rates.
~env = Env([0, 1, 0.2, 0.7, 0.1, 0.9, 0], [0.1, 0.3, 0.1, 0.2, 0.1, 0.2], [-4, 2, -2, 4, -4, 2]);

{ SinOsc.ar(EnvGen.kr(~env, timeScale: 60, doneAction: 2).linexp(0, 1, 100, 2000)) * 0.1 ! 2 }.play;
{ SinOsc.ar(EnvGen.kr(~env, Impulse.kr(3), timeScale: 1/3).linexp(0, 1, 100, 2000)) * 0.1 ! 2 }.play;
{ LeakDC.ar(EnvGen.ar(~env, Impulse.ar(300), timeScale: 1/300)) * 0.2 ! 2 }.play;
