program acidnproc

! returns pairs for splitting up MPI processes for some NPROC
! intended for use with meshfem3D, triads for xdecompose_mesh_mpi are not supported

use, intrinsic :: iso_fortran_env, only: output_unit
use, non_intrinsic :: argue, only: argue_value, argue_count_exact, argue_help, argue_nonneg
use, non_intrinsic :: wave_calc, only: factor_pair

implicit none (type, external)

integer :: n, xi, eta

call argue_help("acidnproc <NPROC>")
call argue_count_exact(1)
call argue_value(1, n, "NPROC")
call argue_nonneg(n, "NPROC must be > 0")

call factor_pair(n, xi, eta)

write(output_unit, "(a,1x,i0)") "NPROC_XI :: ", xi
write(output_unit, "(a,1x,i0)") "NPROC_ETA :: ", eta

end program acidnproc
