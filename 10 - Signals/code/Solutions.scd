////////////////////////////////////////////////////////////////
//
//                      Signals: Solutions
//
////////////////////////////////////////////////////////////////


/* 1. Create a SynthDef that has different envelopes for amplitude and
frequency. The amplitude envelope should use a gate argument that makes
sure it stays in the sustain mode until the gate is opened. */

(
SynthDef(\ex1, { |gate = 1, amp = 0.2|
	var ampEnv, freqEnv, sig;
	ampEnv = EnvGen.kr(Env.adsr(0.1, 0.3, 0.5, 2), gate, doneAction: 2);
	freqEnv = EnvGen.kr(Env([200, 800, 400, 600], [1, 0.5, 0.5], \exp), gate);
	sig = SinOsc.ar(freqEnv) * ampEnv * amp;
	Out.ar(0, sig ! 2);
}).add;
)

a = Synth(\ex1);
a.set(\gate, 0);




/* 2. Create a SynthDef that mixes at least four UGens together using
multichannel expansion where each of those is controlled with an envelope
that has different settings. */

(
SynthDef(\ex2, { |amp = 0.1|
	var envs, sig;
	envs = EnvGen.kr(Env([0, 1, 0], [[0.1, 2, 4, 0.5], [3, 1, 4, 6]], [[-4, 2, 0, 4]]), doneAction: 0);
	sig = Mix([SinOsc.ar(300), Saw.ar(150), Pulse.ar(90), PinkNoise.ar] * envs);
	sig = sig * EnvGen.kr(Env([1, 1], [10]), doneAction: 2);
	Out.ar(0, sig * amp ! 2);
}).add;
)

Synth(\ex2);




/* 3. Create a SynthDef where one UGen modulates the frequency of another
one. The amount of modulation should vary in time using an envelope. */

(
SynthDef(\ex3, { |freq = 400, modFreq = 7, amp = 0.2|
	var depth, sig;
	depth = EnvGen.kr(Env([0, 300, 20, 0], [4, 2, 4]), doneAction: 2);
	sig = SinOsc.ar(freq + SinOsc.ar(modFreq, 0, depth));
	Out.ar(0, sig * amp ! 2);
}).add;
)

Synth(\ex3);
Synth(\ex3, [\modFreq, 120]);




/* 4. Create a SynthDef using multichannel expansion with at least 10
different oscillators. */

(
SynthDef(\ex4, { |amp = 0.2|
	var freqs, sig;
	freqs = [97, 131, 211, 307, 419, 563, 709, 863, 1031, 1279];
	sig = Mix([
		SinOsc.ar(freqs[0]), Saw.ar(freqs[1]), Pulse.ar(freqs[2]), LFTri.ar(freqs[3]), LFPar.ar(freqs[4]),
		LFCub.ar(freqs[5]), VarSaw.ar(freqs[6]), Blip.ar(freqs[7], 5), FSinOsc.ar(freqs[8]), SyncSaw.ar(freqs[9], freqs[9] * 1.5)
	]) / 10;
	sig = sig * EnvGen.kr(Env.linen(1, 6, 2), doneAction: 2);
	Out.ar(0, sig * amp ! 2);
}).add;
)

Synth(\ex4);




/* 5. Create a sound where an envelope shapes the amplitude of a noise,
with a short attack and a long release. */

(
SynthDef(\ex5, { |amp = 0.3|
	var env = EnvGen.kr(Env.perc(0.01, 4), doneAction: 2);
	Out.ar(0, PinkNoise.ar(amp) * env ! 2);
}).add;
)

Synth(\ex5);




/* 6. Create a sound where an envelope moves the cutoff frequency of a
filter over 10 seconds. */

(
SynthDef(\ex6, { |amp = 0.2|
	var freq, env, sig;
	freq = EnvGen.kr(Env([200, 8000, 400], [6, 4], \exp));
	env = EnvGen.kr(Env([0, 1, 1, 0], [0.5, 9, 0.5]), doneAction: 2);
	sig = RLPF.ar(WhiteNoise.ar(amp), freq, 0.2) * env;
	Out.ar(0, sig ! 2);
}).add;
)

Synth(\ex6);




/* 7. Create a sound movement that starts with a sine wave and
ends with a noise. */

(

SynthDef(\ex7, {|out=0, freq=800|
	var sine, noise, sig;
	sine = SinOsc.ar(freq) * EnvGen.kr(Env([0, 1, 0], [4, 4]));
	noise = PinkNoise.ar(0.5) * EnvGen.kr(Env([0, 0, 1, 0], [2, 4, 8]), doneAction:2);
	sig = (sine + noise) * 0.4 ! 2;
	Out.ar(out, sig);
}).add;

)

Synth(\ex7)




/* 8. Create a cluster of sine wave (10 or more) going from low
frequencies to high ones. */

(

SynthDef(\ex8, {|out=0, mul=0.01|
	var highs, lows, sig;
	lows = Mix.new(Array.fill(20, {SinOsc.ar(rrand(100, 400), mul:mul)}));
	highs = Mix.new(Array.fill(20, {SinOsc.ar(rrand(4000, 6000), mul:mul)}));
	lows = lows * EnvGen.kr(Env([0, 1, 0], [5, 10]));
	highs = highs * EnvGen.kr(Env([0, 0, 1, 0], [5, 10, 5]));
	sig = (lows + highs) * EnvGen.kr(Env([0, 1, 0], [0.1, 20, 0.1]), doneAction:2);
	Out.ar(out, sig ! 2);
}).add;

)

Synth(\ex8)




/* 9. Create a slow sound movement lasting 30 seconds or more
using at least 20 sine waves. */

(

SynthDef(\ex9, {|out=0, mul=0.005|
	var sig, sines;
	sines = Mix.new(Array.fill(50, {
	SinOsc.ar(rrand(100, 4000), mul:mul) *
	EnvGen.kr(Env([0, 1, 0], [5 + 25.rand, 25.rand]))}));
	sig = sines * EnvGen.kr(Env([0, 1, 0], [0.1, 50, 0.1]), doneAction:2);
	Out.ar(out, sig ! 2);
}).add;

)

Synth(\ex9)
