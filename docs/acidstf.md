# acidstf

acidstf generates source-time functions for use as externally defined STFs in SPECFEM.

Currently, it implements two modes: chirp and sines.

Chirp linearly increases from F_LO to F_HI across the STF duration.

Sines implements a sum of sines given the fundamental and the number of harmonics.

Enveloping is required, and is expressed as the decimal percentage of how much of the signal on one side is enveloped.

Note that this enveloping is symmetric, both sides of the STF are reduced to zero.

Though aggressive, it prevents problems from coming up during runtime, especially when you're injecting multiple STFs at close intervals.

## Usage

acidstf <stfid> <stfparams> ...

The CLI is a bit complicated here as it varies depending on which STF code you use.

### Chirp

acidstf 1 DT SIM_DUR STF_DUR ENVELOPE F_LO F_HI

1 = Chirp
DT = Simulation DT
SIM_DUR = Simulation Duration (DT * NSTEP)
STF_DUR = STF Duration
ENVELOPE = %age of signal tapered at each edge
F_LO = Lower (starting) frequency
F_HI = Upper (ending) frequency

### Sines

acidstf 2 DT SIM_DUR STF_DUR ENVELOPE FUND HARM

2 = Sines
DT = Simulation DT
SIM_DUR = Simulation Duration (DT * NSTEP)
STF_DUR = STF Duration
ENVELOPE = %age of signal tapered at each edge
FUND = Fundamental frequency
HARM = Number of harmonics
