# acidfsoln

acidfsoln formats acidsrc output into a SPECFEM3D compliant FORCESOLUTION format.

This program will emit the basic, standard, 11-line FORCESOLUTION block for every source record in STDIN.

If external STF is selected, it will be a 12-line block.

## Usage

The intended workflow is to receive acidsrc-formatted input over STDIN

There are several optional arguments:

1. [Integer] STF Type (See SPECFEM Manual for Options), Default = 0
2. [Bool] External STF, Default = .false.
3. [Bool] Reuse STF, Default = .false.
4. [String] External STF Path, Default = "/dev/null"
5. [Real] Force Factor, Default = 1.0E+05
6. [Real] Easting Magnitude, Default = 1.0E+00
7. [Real] Northing Magnitude, Default = 1.0E+00
8. [Real] Z_UP Magnitude, Default = 1.0E+00

NOTE: The vector (Easting, Northing, Z_UP) doesn't matter for when sources are located in purely acoustic domains, but is made available for override if the setup requires it.

As of this version its up to the user to make sure things get overridden properly. There's nothing that stops you from turning on external but not specifying an STF file. It will silently use the default of /dev/null if its not specified.

Further, the user is expected to specify args up to the furthest positioned arg of interest

This means that setting (say) an external STF path also requires setting the prior args (STF type, external STF flag, and reuse flag) too!
