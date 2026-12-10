////////////////////////////////////////////////////////////////
//
//                     Synthesis: Exercises
//
////////////////////////////////////////////////////////////////

// Twelve short exercises, one method at a time and then with the earlier
// classes, then three longer ones. Every answer is a function played with { }.play.

////////////////////////// Additive ///////////////////////////

// 1. Write a partial table with a formula of your own: harmonic, stretched, a
//    geometric series or something invented. Play it as a sum of sines.




// 2. Give every partial of your table its own amplitude and its own decay, as in
//    Risset's bell, so the spectrum changes as the sound fades.




// 3. Let the partials move: each frequency drifts slowly around its value in the
//    table, with LFNoise1.





////////////////////////// Noise, Filters and Subtractive ///////////////////////////

// 4. Pink noise through a band pass filter whose centre wanders with LFNoise1 and
//    whose rq narrows with XLine.




// 5. Klank with five modes whose frequencies come from a formula of your own.




// 6. A saw through RLPF with a new cutoff and resonance from TExpRand on every tick of
//    Dust.





////////////////////////// Modulation and Modelling ///////////////////////////

// 7. Ring modulation of 700 Hz by 130 Hz. Compute the two sidebands, then play them as
//    two sines and compare.




// 8. PMOsc with a ratio that steps through a list of your own, mixing integer and
//    irrational ratios, while the index rises over twenty seconds.




// 9. Karplus-Strong strings at random frequencies in which higher strings are shorter:
//    the decay time is 200 divided by the frequency.





////////////////////////// With Earlier Classes ///////////////////////////

// 10. Xenakis: sixty partials from a Gaussian distribution whose centre rises from 300
//    to 3000 Hz over fifteen seconds.




// 11. Koenig: a tendency mask on the cutoff of a saw through RLPF, with TExpRand and
//    two XLines.




// 12. Selection: Select.ar chooses between a string, an FM sound and a noise band,
//    with an index from TIRand on every tick.





////////////////////////// Longer exercises ///////////////////////////

// 13. Combine different moments of noise types where each is filtered in a different
//    way.




// 14. Create an FM sound using two carrier waves, each one being modulated by a
//    different modulator.




// 15. A piece of one minute in one function in which each section uses another
//    synthesis method, and every parameter comes from Line, LFNoise1, TRand or TExpRand.
