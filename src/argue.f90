module argue

use, intrinsic :: iso_fortran_env, only: error_unit, real64
use precision, only: wp
implicit none (type, external)

private

public :: argue_real64, argue_int

contains

subroutine argue_real64(pos, store, argname)

integer, intent(in) :: pos
character(len=*), intent(in) :: argname
real(wp), intent(out) :: store
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(error_unit,"(A,A,A,1X,A)") "Bad Argument ", trim(argname), ":", trim(arg)
  stop 1
end if

end subroutine argue_real64

subroutine argue_int(pos, store, argname)

integer, intent(in) :: pos
character(len=*), intent(in) :: argname
integer, intent(out) :: store
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(error_unit,"(A,A,A,1X,A)") "Bad Argument ", trim(argname), ":", trim(arg)
  stop 1
end if

end subroutine argue_int

end module argue
