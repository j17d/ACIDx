# acidstn

acidstn is a simple program for converting x, y, z coordinates into a SPECFEM3D compliant format.

It is highly opinionated in that:
- Network name is fixed ("ACID")
- Station names are just an integer count prefixed by 'M'
- Presumes USE_SOURCES_RECEIVERS_Z is true (burial is the absolute Z coordinate)

## Usage

Usage is simple: acidstn expects a list of x, y, z coordinates to be piped into it from STDIN.

The expected format of the input are float triplets separated by newlines.

Just simply: x y z

It will then emit the format: M1 ACID y x 0.0 z
