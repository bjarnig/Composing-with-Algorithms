////////////////////////////////////////////////////////////////
//
//                     Examples: Solutions
//
////////////////////////////////////////////////////////////////

// One simple answer to each exercise. Evaluate the SynthDefs first.

(
// the seven instruments from class 07, all with freq, amp, sus, pan and slide
SynthDef(\sine, { |out=0, freq=440, amp=0.2, sus=0.05, pan=0|
	var env = EnvGen.kr(Env.perc(0.01, sus), doneAction: 2);
	Out.ar(out, Pan2.ar(SinOsc.ar(freq) * env, pan, amp));
}).add;

SynthDef(\gliss, { |out=0, freq=440, amp=0.1, sus=0.8, slide=12, pan=0|
	var line = Line.kr(freq, freq * slide.midiratio, sus);
	var env = EnvGen.kr(Env.linen(0.01, sus, 0.05), doneAction: 2);
	Out.ar(out, Pan2.ar(LFSaw.ar(line) * env, pan, amp));
}).add;

SynthDef(\pluck, { |out=0, freq=440, amp=0.2, sus=1, pan=0, slide=0|
	var line = Line.kr(freq, freq * slide.midiratio, sus);
	var sig = Pluck.ar(WhiteNoise.ar, Impulse.kr(0), 0.05, line.reciprocal, sus, 0.3);
	var env = EnvGen.kr(Env.linen(0, sus, 0.05), doneAction: 2);
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;

SynthDef(\bell, { |out=0, freq=440, amp=0.1, sus=1, pan=0, slide=0|
	var line = Line.kr(freq, freq * slide.midiratio, sus);
	var env = EnvGen.kr(Env.perc(0.005, sus, curve: -6), doneAction: 2);
	var mod = SinOsc.ar(line * 1.4) * line * 3 * env;
	Out.ar(out, Pan2.ar(SinOsc.ar(line + mod) * env, pan, amp));
}).add;

SynthDef(\breath, { |out=0, freq=440, amp=0.2, sus=0.5, pan=0, slide=0|
	var line = Line.kr(freq, freq * slide.midiratio, sus);
	var env = EnvGen.kr(Env.sine(sus), doneAction: 2);
	var sig = BPF.ar(WhiteNoise.ar, line, 30 / line) * 8;   // a band 30 Hz wide
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;

SynthDef(\blip, { |out=0, freq=440, amp=0.1, sus=0.2, pan=0, slide=0|
	var line = Line.kr(freq, freq * slide.midiratio, sus);
	var env = EnvGen.kr(Env.perc(0.002, sus), doneAction: 2);
	var cutoff = XLine.kr((freq * 12).min(16000), freq, sus);
	var sig = RLPF.ar(Pulse.ar(line, 0.3), cutoff, 0.2);
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;

SynthDef(\drone, { |out=0, freq=440, amp=0.1, sus=2, pan=0, slide=0|
	var line = Line.kr(freq, freq * slide.midiratio, sus);
	var env = EnvGen.kr(Env.linen(sus * 0.3, sus * 0.4, sus * 0.3, 1, \sine), doneAction: 2);
	var sig = SinOsc.ar(line * [1, 1.003]).sum * 0.5;
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;


// for Pmono: one synth that keeps sounding, a Blip and a band of noise
SynthDef(\mono, { |out=0, freq=200, amp=0.1, pan=0, glide=0.1, harm=10, noise=0.2, gate=1|
	var env = EnvGen.kr(Env.asr(0.05, 1, 0.5), gate, doneAction: 2);
	var f = Lag.kr(freq, glide);
	var mix = Lag.kr(noise, glide);
	var tone = Blip.ar(f, harm);                        // harm harmonics, all equally loud
	var band = BPF.ar(WhiteNoise.ar, f, 100 / f) * 6;   // a band 100 Hz wide
	var sig = (tone * (1 - mix)) + (band * mix);
	Out.ar(out, Pan2.ar(sig * env, pan, amp));
}).add;
)


////////////////////////// Patterns ///////////////////////////

// 1. one event in hertz, then one as a MIDI note with a fraction
(instrument: \bell, freq: 1234.5, sus: 2).play

(instrument: \bell, midinote: 60.5, sus: 2).play


// 2. never the same frequency twice in a row
Pbind(\instrument, \blip, \freq, Pxrand([131, 457, 1203, 2711], inf), \dur, 0.15).play


// 3. a slow walk, then a fast one
Pbind(\instrument, \sine, \freq, Pbrown(200, 2000, 50), \dur, 0.1).play

Pbind(\instrument, \sine, \freq, Pbrown(200, 2000, 500), \dur, 0.1).play


// 4. faster and faster over ten seconds
Pbind(\instrument, \pluck, \freq, Pexprand(200, 2000), \dur, Pseg([0.5, 0.01], [10], \exp)).play


// 5. high sounds are short
Pbind(\instrument, \bell, \freq, Pexprand(100, 4000), \sus, 200 / Pkey(\freq), \dur, 0.15).play


// 6. groups of one to six
Pbind(\instrument, \pluck, \freq, Pdup(Pwhite(1, 6), Pexprand(100, 3000)), \dur, 0.08).play


// 7. a low and a high layer
(
Ppar([
	Pbind(\instrument, \drone, \freq, 48, \sus, 4, \dur, 3),
	Pbind(\instrument, \blip, \freq, Pexprand(3000, 7000), \dur, 0.15, \amp, 0.05)
]).play
)


// 8. a texture that is changed while it plays
Pdef(\band, Pbind(\instrument, \breath, \freq, Pexprand(100, 400), \dur, 0.1)).play

Pdef(\band, Pbind(\instrument, \breath, \freq, Pexprand(2000, 5000), \dur, 0.05))

Pdef(\band).stop


////////////////////////// Pmono ///////////////////////////

// 9. one synth gliding
Pmono(\mono, \freq, Pexprand(80, 1500), \glide, 0.3, \dur, 0.4).play


// 10. the same frequency, more and fewer harmonics
Pmono(\mono, \freq, 60, \harm, Pbrown(1, 50, 4), \noise, 0, \dur, 0.2).play


// 11. tone into noise
Pmono(\mono, \freq, 500, \noise, Pseg([0, 1], [20]), \dur, 0.1).play


// 12. tone on the left, noise on the right
(
Ppar([
	Pmono(\mono, \freq, Pexprand(60, 200), \noise, 0, \glide, 0.5, \dur, 1, \pan, -0.8),
	Pmono(\mono, \freq, Pexprand(1000, 6000), \noise, 1, \glide, 0.5, \dur, 0.7, \pan, 0.8)
]).play
)


////////////////////////// Koenig, class 07 ///////////////////////////

~list = [97, 211, 389, 1543, 2903];

// 13. Sequence, then Alea
Pbind(\instrument, \pluck, \freq, Pseq(~list, inf), \dur, 0.15).play

Pbind(\instrument, \pluck, \freq, Prand(~list, inf), \dur, 0.15).play


// 14. Series: all five before any comes back
Pbind(\instrument, \pluck, \freq, Pn(Plazy { Pseq(~list.scramble) }), \dur, 0.15).play


// 15. a Tendency mask that opens over twenty seconds
(
Pbind(\instrument, \blip,
	\freq, Pexprand(Pseg([400, 50], [20], \exp), Pseg([500, 5000], [20], \exp)),
	\dur, 0.08).play
)


////////////////////////// Xenakis, class 06 ///////////////////////////

// 16. a narrow, a wider and a very wide Gaussian
Pbind(\instrument, \pluck, \midinote, Pgauss(70, 1), \dur, 0.1).play

Pbind(\instrument, \pluck, \midinote, Pgauss(70, 6), \dur, 0.1).play

Pbind(\instrument, \pluck, \midinote, Pgauss(70, 24).clip(20, 120), \dur, 0.1).play


// 17. many short gaps and a few long ones
Pbind(\instrument, \bell, \freq, 1621, \dur, Pexprand(0.01, 1.0)).play


// 18. a low state that stays and a high state that leaves
(
Pbind(\instrument, \blip,
	\freq, Pfsm([
		[0],
		Pexprand(60, 200, 2), [0, 0, 0, 1],
		Pexprand(2000, 6000, 2), [0, 1]
	], inf),
	\dur, 0.12).play
)


////////////////////////// History, class 05 ///////////////////////////

// 19. two dice give 2 to 12; minus 2 gives a place in the list, 0 to 10
(
~eleven = [53, 97, 141, 211, 307, 389, 563, 811, 1201, 1543, 2903];
Pbind(\instrument, \bell,
	\freq, Pindex(~eleven, Prand((1..6), inf) + Prand((1..6), inf) - 2, inf),
	\dur, 0.2).play
)


// 20. generate many, keep only the extremes
Pbind(\instrument, \pluck, \freq, Pexprand(50, 8000).select { |f| (f < 200) || (f > 4000) },
	\dur, 0.1).play


// 21. one event in three is a rest
Pbind(\instrument, \breath, \freq, Pexprand(300, 3000), \dur, 0.15,
	\type, Prand([\note, \note, \rest], inf)).play


////////////////////////// Patterns, class 03 ///////////////////////////

// 22. the same pattern on another instrument
(
~a = Pbind(\instrument, \pluck, \freq, Pexprand(200, 2000, 16), \dur, 0.1);
Pseq([~a, Pbindf(~a, \instrument, \bell)]).play
)


// 23. three phrases in a row
(
Pseq([
	Pbind(\instrument, \sine, \freq, Pexprand(1000, 4000, 8), \dur, 0.1),
	Pbind(\instrument, \pluck, \freq, Pexprand(100, 400, 8), \dur, 0.2),
	Pbind(\instrument, \breath, \freq, Pexprand(400, 4000, 8), \dur, 0.15)
]).play
)


// 24. a function that makes a gesture from one frequency
(
~gesture = { |freq| Pbind(\instrument, \blip, \freq, Pgeom(freq, 0.8, 6), \dur, 0.08) };
Pseq([~gesture.(3000), ~gesture.(800), ~gesture.(5000)]).play
)


////////////////////////// Longer exercises ///////////////////////////

// 25. A B A: sparse plucks, a dense cloud, and A again on another instrument
(
~a = { |instrument| Pfindur(6, Pbind(\instrument, instrument, \freq, Pexprand(100, 1000),
	\dur, Pexprand(0.1, 0.8))) };
~b = Pfindur(6, Pbind(\instrument, \sine, \midinote, Pgauss(84, 4), \sus, 0.03, \dur, 0.02));
Pspawner({ |sp|
	sp.seq(~a.(\pluck));
	sp.seq(~b);
	sp.seq(~a.(\bell));
}).play
)


// 26. three voices: Series, a Gaussian and Group
(
Ppar([
	Pbind(\instrument, \pluck, \freq, Pn(Plazy { Pseq([97, 211, 389, 1543].scramble) }), \dur, 0.15),
	Pbind(\instrument, \blip, \midinote, Pgauss(90, 3), \dur, 0.2, \amp, 0.05),
	Pbind(\instrument, \bell, \freq, Pdup(Pwhite(2, 5), Pexprand(200, 800)), \dur, 0.3, \amp, 0.05)
]).play
)


// 27. a drone in three layers, each a Pmono whose harmonics and noise move slowly
(
~layer = { |freq, length|
	Pmono(\mono, \freq, freq, \glide, 1, \dur, 0.25, \amp, 0.05,
		\harm, Pseg([1, 40, 1], length / 2),
		\noise, Pseg([0, 0.8, 0], length / 2))
};
Pspawner({ |sp|
	sp.par(Pfindur(36, ~layer.(55, 36)));
	sp.wait(6);
	sp.par(Pfindur(30, ~layer.(231, 30)));
	sp.wait(6);
	sp.par(Pfindur(24, ~layer.(1847, 24)));
}).play
)


// 28. History (dice), Xenakis (Gaussian), Koenig (tendency) and Pmono, one after another
(
Pspawner({ |sp|
	sp.seq(Pfindur(15, Pbind(\instrument, \bell,
		\freq, Pindex([53, 97, 141, 211, 307, 389, 563, 811, 1201, 1543, 2903],
			Prand((1..6), inf) + Prand((1..6), inf) - 2, inf), \dur, 0.2)));
	sp.seq(Pfindur(15, Pbind(\instrument, \pluck, \midinote, Pgauss(Pseg([40, 90], [15]), 3), \dur, 0.08)));
	sp.seq(Pfindur(15, Pbind(\instrument, \blip,
		\freq, Pexprand(Pseg([1000, 60], [15], \exp), Pseg([1100, 8000], [15], \exp)), \dur, 0.06)));
	sp.seq(Pfindur(15, Pmono(\mono, \freq, Pexprand(40, 400), \glide, 2, \noise, Pseg([0, 1], [15]),
		\dur, 3)));
}).play
)
