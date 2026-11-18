# quikspec

quikspec quickly produces a spectrum plot of a given signal.

It's useful for identifying peak frequencies in SPECFEM outputs

Note: this Bash script requires SoX, AWK, and Gnuplot

## Usage

quikspec --input <file> --maxfreq <number>

--input requires a path to a SoX compatible audio file
--maxfreq requires a integer cutoff for frequency
