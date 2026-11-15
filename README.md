# ACIDx

*AC*oustic *I*maging of *D*ynamics

ACIDx is a group of programs useful for building & running acoustic models with SPECFEM3D-Cartesian. The 'x' in 'ACIDx' is to indicate that this is considered "experimental" software that is unstable and will change quickly as needs change.

The included programs are:

## acidstn

acidstn is a simple program for converting x, y, z coordinates into a SPECFEM3D compliant format.

It is highly opinionated in that:
- Network name is fixed ("ACID")
- Station names are just an integer count prefixed by 'M'
- Presumes USE_SOURCES_RECEIVERS_Z is true (burial is the absolute Z coordinate)

### Usage

Usage is simple: acidstn expects a list of x, y, z coordinates to be piped into it from STDIN.

The expected format of the input are float triplets separated by newlines.

Just simply: x y z

It will then emit the format: M1 ACID y x 0.0 z

## acidsrc

acidsrc (in this form) calculates the timing and positioning of sources along a trajectory for a set of frequencies.

It is also highly opinionated in that:
- It presumes the time-offset between impulses of some frequency is proportional to the frequency of the impulse

### Usage

The command line options are numerous and mandatory. They are to be passed in
the following order:

1. [Integer] Number of Frequencies
2. [Real(s)] List of Frequencies
3. [Real] Speed (in m/s)
4. [Real] Acceleration (in m/s^2)
5. [Real] Azimuth (in deg.)
6. [Real] Turn Rate (in deg./s)
7. [Real] Elevation (in deg.)
8. [Real] Climb Rate (in deg./s)
9. [Real] Maximum Time (in s)
10. [Real] Initial X Position (in m)
11. [Real] Initial Y Position (in m)
12. [Real] Initial Z Position (in m)

Example: A source setup of two frequencies [20Hz, 40Hz] along a straight line trajectory <45,45> a constant rate (30 m/s) over a 1s duration starting from <5, 5, 5>:

./acidsrc 2 20 40 30 0 45 0 45 0 1 5 5 5

It's not the prettiest CLI, but it's functional.

Note that rates are allowed for speed, azimuth, and elevation, which allows for generating more complex paths.

It emits (to STDOUT) an ascii format of the source information for ingestion by acidfsoln in the following format: timeshift hdur x y z

## acidfsoln

acidfsoln formats acidsrc output into a SPECFEM3D compliant FORCESOLUTION format.

### Usage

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

## acidwav

acidwav converts a SPECFEM-generated SEMP file to a 16-bit integer WAV file

This is useful for turning simulated pressuregrams into audio files that can be manipulated or analyzed using audio editing software

### Usage

acidwav $SEMP $NSTEP $WAV

Example: acidwav OUTPUT_FILES/AA.S1.semp 2000 WAV/AA.S1.wav

This will then emit a 16-bit PCM WAV file.

There are some limitations, namely that this is fixed to 16 bits, and the sampling rate is whatever the sampling rate of the underlying pressuregram is.

This matters because some audio software expects a "standard" sampling rate like 44100 Hz.

## demdat
- demdat converts GeoTIFF DEMs to .dat files
- This makes the DEM ingestible by xmeshfem3D when building interfaces
- It requires GDAL and awk

### Usage

bash demdat.bash --dem <path> --dat <path> --size <width> <height>

Example: bash demdat.bash --dem test.tif --dat test.dat --size 100 100

This will emit a .dat file that you can use with xmeshfem3D when building models

# Future Development

## acidarr

acidarr generates lists of station coordinates for varying network geometries

This is useful to quickly specify a line of stations, or a grid, or even more exotic geometries

### Usage

Example: acidarr $GEO $PARAMS

Where $GEO is an integer code for a geometry and the $PARAMS are the associated parameters for that given geometry option
