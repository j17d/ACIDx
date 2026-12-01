# acidspec

acidspec quickly produces a spectrum plot of a given signal.

It's useful for identifying peak frequencies in SPECFEM outputs

Note: this Bash script requires SoX, AWK, and Gnuplot

## Usage

acidspec [--stream || --input <file>] (--maxfreq <number>) (--peak <number>)

--stream makes SoX read a WAV in from STDIN, for example in concert with acidwav

Note: This flag is mutually exclusive with --input, and will error if you provide both

--input requires a path to a SoX compatible audio file

--maxfreq optionally specifies a integer cutoff for frequency in gnuplot

Note: This is essentially a flag for plotting

--peak (optional) specifies n-bins of the power-freq data to dump and find centroid

Note: Using --peak will mean that plots are not generated (even if --maxfreq is set)
