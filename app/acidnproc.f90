program acidmpipair

! returns pairs for splitting up MPI processes for some NPROC
! intended for use with meshfem3D, triads for xdecompose_mesh_mpi are not supported

use, intrinsic :: iso_fortran_env, only: output_unit, int32
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: argue, only: argue_value, argue_count_exact, argue_help, argue_nonneg

integer :: n, d, i, root
integer, allocatable :: i_s(:)

call argue_help("acidmpipair <NPROC>")
call argue_count_exact(1)
call argue_value(1, n, "NPROC")
call argue_nonneg(n, "NPROC must be > 0")

! this holds for 32-bit ints and smaller because real64 is big enough
root = int(sqrt(real(n, kind=wp)), kind=int32)

allocate(i_s(root), source=0)

do i=1,root
  if (mod(n, i) == 0) then
    i_s(i) = i
  end if
end do

write(output_unit, "(a,1x,i0)") "NPROC_XI :: ", maxval(i_s)
write(output_unit, "(a,1x,i0)") "NPROC_ETA :: ", n / maxval(i_s)

end program acidmpipair
