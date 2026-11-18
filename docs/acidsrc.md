# acidsrc

acidsrc (in this form) calculates the timing and positioning of sources along a trajectory for a set of frequencies.

It is also highly opinionated in that:
- It presumes the time-offset between impulses of some frequency is proportional to the frequency of the impulse

## Usage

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
