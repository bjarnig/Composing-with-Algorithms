////////////////////////////////////////////////////////////////
//
//                     Synthesis: Solutions
//
////////////////////////////////////////////////////////////////

// One simple answer to each exercise. Evaluate the SynthDefs and the bell lists first.

StageLimiter.activate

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
// Risset's bell, as in Synthesis.scd
~ratios = [0.56, 0.56, 0.92, 0.92, 1.19, 1.7, 2, 2.74, 3, 3.76, 4.07];
~detune = [0, 1, 0, 1.7, 0, 0, 0, 0, 0, 0, 0];
~amps = [1, 0.67, 1, 1.8, 2.67, 1.67, 1.46, 1.33, 1.33, 1, 1.33];
~decays = [1, 0.9, 0.65, 0.55, 0.325, 0.35, 0.25, 0.2, 0.15, 0.1, 0.075];
)


////////////////////////// Additive ///////////////////////////

// 1. four partials in one event
(instrument: \partial, freq: [97, 211, 389, 1543], amp: 0.05, sus: 3).play;


// 2. a harmonic table on 55 Hz
(instrument: \partial, freq: 55 * (1..16), amp: 0.1 / (1..16), sus: 4).play;


// 3. the same table, stretched
(instrument: \partial, freq: 55 * ((1..16) ** 1.1), amp: 0.1 / (1..16), sus: 4).play;


// 4. a geometric series of partials
Array.geom(10, 200, 1.3).round(0.1);   // [200.0, 260.0, 338.0, 439.4, 571.2, 742.6, 965.4, 1255.0, 1631.5, 2120.9]

(instrument: \partial, freq: Array.geom(10, 200, 1.3), amp: 0.02, sus: 4).play;


// 5. a long bell on 150 Hz
(instrument: \partial, freq: (150 * ~ratios) + ~detune, amp: ~amps * 0.01, sus: ~decays * 15).play;


// 6. bells on a walking fundamental
(
Pbind(\instrument, \partial,
	\base, Pbrown(100, 1000, 80),
	\freq, Pkey(\base) * ~ratios + ~detune,
	\amp, ~amps * 0.006, \sus, ~decays * 4, \dur, 0.8).play
)


////////////////////////// Noise, Filters and Subtractive ///////////////////////////

// 7. a band of pink noise that wanders
{ BPF.ar(PinkNoise.ar(0.8), LFNoise1.kr(0.5).exprange(200, 5000), 0.1) ! 2 }.play;


// 8. a band that narrows to almost a tone
Pbind(\instrument, \band, \freq, 800, \rq, Pseg([1, 0.005], [10], \exp), \sus, 0.5, \dur, 0.25).play;


// 9. five modes from a formula: the partial numbers raised to the power 1.4
(
{ Klank.ar(`[200 * ((1..5) ** 1.4), 1 / (1..5), [2, 1.5, 1, 0.7, 0.5]],
	Impulse.ar(0.5) * 0.1) ! 2 }.play
)


// 10. a low saw, the cutoff chosen for every event
Pbind(\instrument, \sub, \freq, 41, \cutoff, Pexprand(200, 10000), \sus, 0.4, \dur, 0.3).play;


// 11. the resonance walking
Pbind(\instrument, \sub, \freq, 82, \rq, Pbrown(0.05, 1.0, 0.1), \sus, 0.3, \dur, 0.2).play;


////////////////////////// Modulation and Modelling ///////////////////////////

// 12. the sidebands of ring modulation are the difference and the sum
[700 - 130, 700 + 130];   // [570, 830]

{ SinOsc.ar(700) * SinOsc.ar(130) * 0.2 ! 2 }.play;

(instrument: \partial, freq: [570, 830], amp: 0.1, sus: 3).play;   // the same two frequencies


// 13. one carrier, many modulators
Pbind(\instrument, \ring, \freq, 900, \mod, Pexprand(20, 2000), \sus, 0.3, \dur, 0.25).play;


// 14. two harmonic ratios and two inharmonic ones
Pbind(\instrument, \fm, \freq, 180, \ratio, Pseq([1, 2, 3.5, 1.414], inf), \sus, 1.2, \dur, 1.2).play;


// 15. the index rising over twenty seconds
Pbind(\instrument, \fm, \freq, 120, \ratio, 1.5, \index, Pseg([0, 12], [20]), \sus, 0.4, \dur, 0.25).play;


// 16. the modulator is 200 * 1.5 = 300 Hz, and the sidebands lie 300 Hz apart
200 + (300 * (1..5));   // [500, 800, 1100, 1400, 1700]


// 17. six strings of your own
(
Pbind(\instrument, \ks, \freq, Prand([73, 97, 151, 233, 389, 607], inf),
	\bright, Pwhite(0.0, 1.0), \sus, 2, \dur, 0.2).play
)


// 18. higher strings are shorter
(
Pbind(\instrument, \ks, \freq, Pexprand(60, 1200), \sus, 200 / Pkey(\freq),
	\dur, 0.15).play
)


////////////////////////// With Earlier Classes ///////////////////////////

// 19. Series: all four ratios before any comes back
(
Pbind(\instrument, \fm, \freq, 200,
	\ratio, Pn(Plazy { Pseq([1.414, 2.76, 3.1, 1.618].scramble) }), \sus, 0.8, \dur, 0.6).play
)


// 20. a Gaussian mass of partials whose centre rises
(
Pbind(\instrument, \partial,
	\centre, Pseg([300, 3000], [15], \exp),
	\freq, Pfunc { |e| Array.fill(60, { e[\centre].gauss(e[\centre] * 0.1) }) },
	\amp, 0.004, \sus, 2, \dur, 0.5).play
)


// 21. a tendency mask on the cutoff
(
Pbind(\instrument, \sub, \freq, 55,
	\cutoff, Pexprand(Pseg([2000, 100], [20], \exp), Pseg([2200, 10000], [20], \exp)),
	\sus, 0.3, \dur, 0.15).play
)


// 22. a state machine over three instruments
(
Pbind(\instrument, Pfsm([
		[0],
		\ks, [0, 1],
		\fm, [1, 2],
		\band, [0]
	], inf),
	\freq, Pexprand(100, 2000), \sus, 0.6, \dur, 0.2).play
)


////////////////////////// Longer exercises ///////////////////////////

// 23. a sine and a noise band moving towards each other
(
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


// 26. three moments: white noise high passed, pink noise band passed, brown noise low passed
(
Pspawner({ |sp|
	sp.seq(Pfindur(4, Pbind(\instrument, \band, \freq, Pexprand(4000, 9000), \rq, 1, \dur, 0.1, \sus, 0.2)));
	sp.seq(Pfindur(4, Pbind(\instrument, \band, \freq, Pexprand(300, 3000), \rq, 0.02, \dur, 0.3, \sus, 1)));
	sp.seq(Pfindur(4, Pbind(\instrument, \band, \freq, Pexprand(60, 200), \rq, 0.5, \dur, 0.5, \sus, 2)));
}).play
)

(
// the same three moments with three noise colours in one function
{
	var t = Line.kr(0, 3, 12);
	var a = RHPF.ar(WhiteNoise.ar(0.1), 6000, 0.5) * (t < 1);
	var b = BPF.ar(PinkNoise.ar(0.8), 1000, 0.05) * ((t >= 1) * (t < 2));
	var c = RLPF.ar(BrownNoise.ar(0.3), 200, 0.3) * (t >= 2);
	(a + b + c) ! 2
}.play
)


// 27. two carriers, each with its own modulator
(
{
	var a = SinOsc.ar(300 + SinOsc.ar(71, 0, 200), 0, 0.1);
	var b = SinOsc.ar(470 + SinOsc.ar(1013, 0, LFNoise1.kr(0.5).range(0, 900)), 0, 0.1);
	[a, b]
}.play
)


// 28. a minute in four sections, a different method in each
(
Pspawner({ |sp|
	sp.seq(Pfindur(15, Pbind(\instrument, \partial,
		\freq, Pfunc { Array.fill(12, { exprand(200, 4000) }) }, \amp, 0.01, \sus, 2, \dur, 0.5)));
	sp.seq(Pfindur(15, Pbind(\instrument, \band, \freq, Pbrown(300, 6000, 300),
		\rq, Pexprand(0.005, 0.5), \sus, 0.5, \dur, 0.2)));
	sp.seq(Pfindur(15, Pbind(\instrument, \fm, \freq, Pexprand(80, 600),
		\ratio, Pbrown(0.5, 3.0, 0.2), \index, Pseg([1, 10], [15]), \sus, 0.3, \dur, 0.15)));
	sp.seq(Pfindur(15, Pbind(\instrument, \ks, \freq, Pexprand(60, 900),
		\bright, Pseg([1, 0], [15]), \sus, 3, \dur, Pexprand(0.05, 0.6))));
}).play
)
