# acidslurm

acidslurm is a run-control program that oversees the dispatch and execution of SLURM scripts that control a SPECFEM3D simulation.

## Usage
acidslurm [-v] [-n] [-m] [-a ACCOUNT] [-t HH:MM:SS]"
          [-s meshfem|database|specfem|vtu]"
          [-p TASKS_PER_NODE] [-j NJOBS] [-b SPECFEM_BIN] [-M MODULE]"
          [-c JOB_NAME]"

  -v  Submit VTU conversion after the solver"
  -n  Dry run"
  -m  Send mail on solver completion or failure"
  -a  Slurm account"
  -t  Solver wall time"
  -s  Submit only the specified step"
  -p  Calculate node count using this many tasks per node"
      Otherwise let Slurm choose nodes; does not enforce placement"
  -j  Number of concurrent VTU conversions (in Slurm CPUs/threads);"
      required whenever VTU conversion is submitted (-v or -s vtu)"
  -b  SPECFEM binary directory to symlink as bin/"
  -M  Module to load inside jobs; repeat for multiple modules"
  -c  Cancel your jobs matching JOB_NAME"
  -h  Print this help information"

### Portability
By default, acidslurm assumes that you have a properly configured slurm/openmpi for using srun, however there are cases (such as running acidslurm on a local machine) where openmpi and slurm might not be able to work together and you need to explicitly run with mpirun with hwthreads enabled.

In such an event, just set $ACIDx_USE_MPIRUN_HWTHREADS and the submitted slurmfile will use mpirun instead of srun
