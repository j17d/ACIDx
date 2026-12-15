# acidslurm

acidslurm is a run-control program that oversees the dispatch and execution of SLURM scripts that control a SPECFEM3D simulation.

## Usage

acidslurm [-v] [-n] [-m] [-a ACCOUNT] [-t HH:MM:SS]
          [-s meshfem|database|specfem|vtu]
          [-p TASKS_PER_NODE] [-b SPECFEM_BIN] [-M MODULE]
          [-c JOB_NAME]

  -v  Submit VTU conversion after the solver
  -n  Dry run
  -m  Send mail on solver completion or failure
  -a  Slurm account
  -t  Solver wall time
  -s  Submit only the specified step
  -p  Calculate node count using this many tasks per node
      Otherwise let Slurm choose nodes; does not enforce placement
  -b  SPECFEM binary directory to symlink as bin/
  -M  Module to load inside jobs; repeat for multiple modules
  -c  Cancel your jobs matching JOB_NAME
