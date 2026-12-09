////////////////////////////////////////////////////////////////
//
//                     Synthesis: Exercises
//
////////////////////////////////////////////////////////////////

// Twenty-two short exercises, one method at a time and then with the earlier
// classes, then six longer ones. Every answer is a function played with { }.play.

////////////////////////// Additive ///////////////////////////

// 1. Four sines with the frequencies [97, 211, 389, 1543], added with Mix.




// 2. A harmonic table of 16 partials on 55 Hz with Klang, each partial's amplitude
//    0.1 divided by its number.




// 3. The same table stretched with an exponent of 1.1.




// 4. Ten partials from 200 Hz, each 1.3 times the one below.




// 5. Risset's bell on a fundamental of 150 Hz, fifteen seconds long.




// 6. Risset's bell struck once a second by Impulse, its fundamental drifting with
//    LFNoise1 between 100 and 1000 Hz and held by Latch.




////////////////////////// Noise, Filters and Subtractive ///////////////////////////

// 7. Pink noise through a band pass filter whose centre moves with LFNoise1.




// 8. White noise through BPF with an rq that goes from 1 to 0.005 over ten seconds,
//    with XLine.




// 9. Klank with five modes whose frequencies come from a formula of your own.




// 10. A saw on 41 Hz through RLPF, with a new cutoff from TExpRand(200, 10000) four
//    times a second.




// 11. A saw on 82 Hz through RLPF, with an rq that drifts with LFNoise1 between 0.05
//    and 1.




////////////////////////// Modulation and Modelling ///////////////////////////

// 12. Ring modulation of 700 Hz by 130 Hz. Compute the two sidebands, then play them
//    as two sines.




// 13. A fixed carrier ring modulated by a modulator from TExpRand(20, 2000), a new
//    value on every tick of Dust.




// 14. PMOsc with a ratio that steps through [1, 2, 3.5, 1.414], with PulseCount and
//    Select.




// 15. PMOsc with an index that rises from 0 to 12 over twenty seconds, with Line.




// 16. Compute the first five sidebands above a carrier of 200 Hz with a ratio of
//    1.5.




// 17. Six Karplus-Strong strings with frequencies of your own, each plucked by its
//    own Dust.




// 18. A string plucked at random frequencies in which higher strings are shorter: the
//    decay time is 200 divided by the frequency.




////////////////////////// With Earlier Classes ///////////////////////////

// 19. Koenig: the ratio of PMOsc as a Series over [1.414, 2.76, 3.1, 1.618], scrambled
//    in the language and stepped through on the server.




// 20. Xenakis: sixty partials from a Gaussian distribution whose centre rises from
//    300 to 3000 Hz over fifteen seconds, with XLine.




// 21. Koenig: a tendency mask on the cutoff of a saw through RLPF, with TExpRand and
//    two XLines.




// 22. Selection: Select.ar chooses between a string, an FM sound and a noise band,
//    with an index from TIRand on every tick.




////////////////////////// Longer exercises ///////////////////////////

// 23. Create a sound movement that contains a sine wave and a noise.




// 24. Create a cluster of sine waves (10 or more) at random frequencies.




// 25. Create a subtractive synthesis with a saw wave and a lowpass filter.




// 26. Combine different moments of noise types where each is filtered in a different
//    way.




// 27. Create an FM sound using two carrier waves, each one being modulated by a
//    different modulator.




// 28. A piece of one minute in one function in which each section uses another
//    synthesis method, and every parameter comes from Line, LFNoise1, TRand or
//    TExpRand.
