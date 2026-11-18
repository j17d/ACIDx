# acidfsoln

acidfsoln formats acidsrc output into a SPECFEM3D compliant FORCESOLUTION format.

## Usage

Pretty simple. Pipe the output of acidsrc into acidfsoln. There are several optional arguments:

1. [Integer] STF Type (See SPECFEM Manual for Options), Default = 0
2. [Real] Easting Magnitude, Default 1.0E+00
3. [Real] Northing Magnitude, Default 1.0E+00
4. [Real] Z_UP Magnitude, Default 1.0E+00

NOTE: The vector (Easting, Northing, Z_UP) doesn't matter for when sources are located in purely acoustic domains, but is made available for override if the setup requires it.

This program will emit the basic, standard, 11-line FORCESOLUTION block for every source record in STDIN.

WARNING: There is a bug with STF = 1.

In SPECFEM, using a STF type of 1 signifies a Ricker wavelet. Unlike all other STFs in SPECFEM, this Ricker wavelet type expects frequency in Hz, not half-duration in seconds.

This means that this code will produce technically-correct but actually invalid FORCESOLUTION files.

For a high frequency source with a very short half duration, that would get translated as an ultra-low frequency wavelet.

The current code does not account for this case because I don't often use Ricker wavelets.

I'll probably put something in there to either convert from hdur -> frequency (a bit silly but doable), or just error on STF = 1.

WARNING: The current code does not handle external STFs or reuse

