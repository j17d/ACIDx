module wave_calc

use, intrinsic :: iso_fortran_env, only: int32
use precision, only: wp

implicit none (type, external)

private

public :: resolution, factor_pair

contains

pure function resolution(c, f) result(l)
real(wp), intent(in) :: c, f
real(wp) :: l
l = c / f
end function resolution

pure subroutine factor_pair(n, xi, eta)
integer, intent(in) :: n
integer, intent(out) :: xi, eta
integer :: i, root
integer, allocatable :: i_s(:)
root = int(sqrt(real(n, kind=wp)), kind=int32)
allocate(i_s(root), source=0)
do i=1,root
  if (mod(n, i) == 0) i_s(i) = i
end do
xi = maxval(i_s)
eta = n / xi
end subroutine factor_pair

end module wave_calc
