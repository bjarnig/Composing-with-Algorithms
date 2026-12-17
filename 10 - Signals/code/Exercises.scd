////////////////////////////////////////////////////////////////
//
//                      Signals: Exercises
//
////////////////////////////////////////////////////////////////

// Eleven short exercises, then three longer ones. Every answer is a function
// played with { }.play, except exercise 10.


////////////////////////// Oscillators and Envelopes ///////////////////////////

// 1. Plot one second of SinOsc, LFSaw, LFPulse and LFTri at 4 Hz and compare
//    them.




// 2. An LFO at 3 Hz on the frequency of a sine, between 300 and 700 Hz. Try it
//    with three different LFOs.




// 3. A tremolo whose rate goes from 1 to 20 Hz over ten seconds with XLine.




// 4. An envelope of your own with at least six levels, on the cutoff of a saw
//    through RLPF.




// 5. Make the levels of an envelope with Array.rand, then play it reversed,
//    sorted and scrambled.





////////////////////////// Noise and Triggers ///////////////////////////

// 6. The same sine controlled by LFNoise0, LFNoise1 and LFNoise2. Then smooth
//    the LFNoise0 version with lag.




// 7. Dust triggering a percussive envelope, with the frequency and the decay
//    from TExpRand on every trigger.




// 8. Duty with a list of durations of your own and frequencies from Dwhite.




// 9. A sine whose frequency is sampled from noise with Latch, where the clock
//    gets faster over twenty seconds.





////////////////////////// SynthDefs and Earlier Classes ///////////////////////////

// 10. Turn exercise 7 into a SynthDef with arguments for the density and the
//    frequency range. Play two synths with different arguments and change one of
//    them with set.




// 11. Xenakis: DemandEnvGen with levels from Dbrown and durations from Dwhite
//    on the frequency of a sine. Then play it at audio rate as the waveform
//    itself.





////////////////////////// Longer ///////////////////////////

// 12. Create a sound movement that starts with a sine wave and ends with a
//    noise.




// 13. Create a slow sound movement lasting 30 seconds or more using at least
//    20 sine waves.




// 14. Make one envelope of your own and use it at three rates: as a slow
//    change over a minute, as a repeating gesture, and as a waveform.
