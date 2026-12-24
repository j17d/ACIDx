# acidstn

acidstn is a simple program for converting x, y, z coordinates into a SPECFEM3D compliant format.

Note that it presumes USE_SOURCES_RECEIVERS_Z is true (burial is the absolute Z coordinate)

This might be the subject of future development

## Usage

Usage: acidstn expects a list of x, y, z coordinates to be piped into it from STDIN.

The expected format of the input are real triplets separated by newlines.

Just simply: x y z

It will then emit the format: M1 ACID y x 0.0 z

Note that y and x are swapped in accordance with SPECFEM convention

There are optional arguments, however:

acidstn <prefix> <name>

<prefix> string preceding the integer count, default: "M"
<name> network name, default: "ACID"

Note that while optional the arguments are positional!

This means if you want to set <name> you also have to set <prefix> but not vice versa!

### Example

Putting it all together, invocation normally looks something like:

acidstn E EXAMPLE < example_coords.txt > STATIONS

acidarr 1 10 1 5 5 5 | acidstn E EXAMPLE
