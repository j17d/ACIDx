# acidwav

acidwav converts a SPECFEM-generated SEMP file to a 16-bit integer WAV file

This is useful for turning simulated pressuregrams into audio files that can be manipulated or analyzed using audio editing software

## Usage

acidwav $SEMP $NSTEP $WAV

Example: acidwav OUTPUT_FILES/AA.S1.semp 2000 WAV/AA.S1.wav

This will then emit a 16-bit PCM WAV file.

There are some limitations, namely that this is fixed to 16 bits, and the sampling rate is whatever the sampling rate of the underlying pressuregram is.

This matters because some audio software expects a "standard" sampling rate like 44100 Hz.
