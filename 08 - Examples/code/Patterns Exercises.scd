////////////////////////////////////////////////////////////////
//
//                     Examples: Exercises
//
////////////////////////////////////////////////////////////////

// Twenty-four short exercises that go back through the classes, then four longer
// ones. The SynthDefs are at the top of Patterns.scd: \sine, \gliss, \pluck, \bell,
// \breath, \blip and \drone, all with the arguments freq, amp, sus, pan and slide,
// and \mono for Pmono, with glide, harm and noise.

////////////////////////// Patterns ///////////////////////////

// 1. Play one event on \bell with a frequency of 1234.5 Hz, then one with a \midinote
//    of 60.5.




// 2. Pxrand over four frequencies of your own that are not in a scale.




// 3. Pbrown on \freq between 200 and 2000, first with a step of 50, then 500.




// 4. A Pseg that takes \dur from 0.5 to 0.01 over ten seconds.




// 5. Higher frequencies are shorter: \sus is 200 divided by \freq, with Pkey.




// 6. Each random frequency repeated between one and six times with Pdup.




// 7. A low \drone layer and a high \blip layer together, with Ppar.




// 8. A noise texture in a Pdef, its frequency range changed while it plays.




////////////////////////// Pmono ///////////////////////////

// 9. Pmono on \mono, gliding between frequencies from Pexprand.




// 10. A fixed frequency of 60 Hz whose \harm walks between 1 and 50 with Pbrown.




// 11. From tone to noise over twenty seconds: a Pseg on \noise.




// 12. Two Pmonos in Ppar: one all tone on the left, one all noise on the right.




////////////////////////// Koenig, class 07 ///////////////////////////

// 13. The list [97, 211, 389, 1543, 2903] as Sequence, Pseq, and then as Alea, Prand.




// 14. The same list as Series: every value once in a random order, a new order each
//    time.




// 15. A Tendency: \freq between limits that start at 400 and 500 and widen to 50 and
//    5000 over twenty seconds.




////////////////////////// Xenakis, class 06 ///////////////////////////

// 16. Pgauss on \midinote with a mean of 70, and deviations of 1, 6 and 24.




// 17. Durations from Pexprand between 0.01 and 1, with the frequency fixed.




// 18. A Pfsm with two states, low and high. Low stays where it is more often than
//    it moves.




////////////////////////// History, class 05 ///////////////////////////

// 19. A dice game: the sum of two dice chooses one of eleven frequencies with Pindex.




// 20. Generate and test: frequencies from Pexprand(50, 8000), keeping only those below
//    200 or above 4000.




// 21. Chance: one event in three is a rest.




////////////////////////// Patterns, class 03 ///////////////////////////

// 22. A Pbind in ~a, and a second one made from it with Pbindf that changes only the
//    instrument.




// 23. A Pseq of three Pbinds of eight events each, one instrument each.




// 24. A function ~gesture = { |freq| ... } that returns a Pbind, played three times in
//    a Pseq with three frequencies.




////////////////////////// Longer exercises ///////////////////////////

// 25. Create a three-part form, A B A, with Pspawner. The returning A is varied.




// 26. Make a texture of several voices in which each voice uses a different selection
//    principle or distribution.




// 27. Make a slowly changing drone of at least thirty seconds from Pmono layers placed
//    with Pspawner, with \harm and \noise moving on Pseg.




// 28. A piece of one minute that uses one idea from each of the classes 05, 06, 07 and
//    08.
