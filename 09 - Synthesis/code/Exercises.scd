////////////////////////////////////////////////////////////////
//
//                     Synthesis: Exercises
//
////////////////////////////////////////////////////////////////

// Eleven short exercises, one method at a time and then with the earlier
// classes, then three longer ones. Every answer is a function played with { }.play.

////////////////////////// Additive ///////////////////////////

// 1. Create a cluster of 20 or more sine waves at random frequencies.




// 2. Eight partials of your own choice, every partial with a different amplitude.




// 3. Let the partials of the cluster move: each frequency drifts slowly around its
//    value, with LFNoise1.




////////////////////////// Noise, Filters and Subtractive ///////////////////////////

// 4. Pink noise through a band pass filter whose centre wanders with LFNoise1 and
//    whose rq narrows with XLine.




// 5. White noise through RHPF, its cutoff jumping to a new value twice a second with
//    LFNoise0.




// 6. A saw through RLPF with a new cutoff and resonance from TExpRand on every tick of
//    Dust.





////////////////////////// Modulation ///////////////////////////

// 7. Ring modulation of 700 Hz by 130 Hz. Compute the two sidebands, then play them as
//    two sines and compare.




// 8. PMOsc with a ratio that steps through a list of your own, mixing integer and
//    irrational ratios, while the index rises over twenty seconds.




////////////////////////// With Earlier Classes ///////////////////////////

// 9. Xenakis: sixty partials from a Gaussian distribution whose centre rises from 300
//    to 3000 Hz over fifteen seconds.




// 10. Koenig: a tendency mask on the cutoff of a saw through RLPF, with TExpRand and
//    two XLines.




// 11. Selection: Select.ar chooses between a string, an FM sound and a noise band,
//    with an index from TIRand on every tick.





////////////////////////// Longer exercises ///////////////////////////

// 12. Combine different moments of noise types where each is filtered in a different
//    way.




// 13. Create an FM sound using two carrier waves, each one being modulated by a
//    different modulator.




// 14. A piece of one minute in one function in which each section uses another
//    synthesis method, and every parameter comes from Line, LFNoise1, TRand or TExpRand.
