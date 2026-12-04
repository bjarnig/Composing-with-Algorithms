////////////////////////////////////////////////////////////////
//
//                     Synthesis: Exercises
//
////////////////////////////////////////////////////////////////

// Twenty-two short exercises, one method at a time and then with the earlier
// classes, then six longer ones. The SynthDefs are at the top of Synthesis.scd:
// \partial, \band, \sub, \ring, \fm and \ks, all with freq, amp, sus and pan.

////////////////////////// Additive ///////////////////////////

// 1. Play one event on \partial with the frequencies [97, 211, 389, 1543].




// 2. A harmonic table of 16 partials on 55 Hz, each partial's amplitude 0.1 divided
//    by its number.




// 3. The same table stretched with an exponent of 1.1.




// 4. Ten partials from 200 Hz, each 1.3 times the one below.




// 5. Risset's bell on a fundamental of 150 Hz, fifteen seconds long.




// 6. A Pbind of bells whose fundamental walks with Pbrown between 100 and 1000 Hz.




////////////////////////// Noise, Filters and Subtractive ///////////////////////////

// 7. Pink noise through a band pass filter whose centre moves with LFNoise1.




// 8. \band with an \rq that goes from 1 to 0.005 over ten seconds, with Pseg.




// 9. Klank with five modes whose frequencies come from a formula of your own.




// 10. \sub on a fundamental of 41 Hz with a \cutoff from Pexprand(200, 10000).




// 11. \sub with an \rq that walks with Pbrown between 0.05 and 1.




////////////////////////// Modulation and Modelling ///////////////////////////

// 12. Ring modulation of 700 Hz by 130 Hz. Compute the two sidebands, then play them
//    as a \partial chord.




// 13. \ring with a fixed carrier and a modulator from Pexprand(20, 2000).




// 14. \fm with a \ratio from Pseq([1, 2, 3.5, 1.414]).




// 15. \fm with an \index that rises over twenty seconds, with Pseg.




// 16. Compute the first five sidebands above a carrier of 200 Hz with a ratio of
//    1.5.




// 17. \ks with six frequencies of your own in Prand and a \bright from Pwhite.




// 18. \ks in which higher strings are shorter: \sus is 200 divided by \freq, with
//    Pkey.




////////////////////////// With Earlier Classes ///////////////////////////

// 19. Koenig: the \ratio of \fm as a Series over [1.414, 2.76, 3.1, 1.618].




// 20. Xenakis: sixty partials from a Gaussian distribution whose mean follows a Pseg
//    from 300 to 3000 Hz.




// 21. Koenig: a tendency mask on the \cutoff of \sub.




// 22. Patterns: a Pfsm that moves between \ks, \fm and \band.




////////////////////////// Longer exercises ///////////////////////////

// 23. Create a sound movement that contains a sine wave and a noise.




// 24. Create a cluster of sine waves (10 or more) at random frequencies.




// 25. Create a subtractive synthesis with a saw wave and a lowpass filter.




// 26. Combine different moments of noise types where each is filtered in a different
//    way.




// 27. Create an FM sound using two carrier waves, each one being modulated by a
//    different modulator.




// 28. A piece of one minute with Pspawner in which each section uses another
//    synthesis method, and every parameter comes from a pattern.
