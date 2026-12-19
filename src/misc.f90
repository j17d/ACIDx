module misc

use, intrinsic :: iso_fortran_env, only: int32
use precision, only: wp, pi

implicit none (type, external)

private

public :: resolution, factor_pair, deg2rad, period, compute_nstep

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

pure function deg2rad(deg) result(rad)
real(wp), intent(in) :: deg
real(wp) :: rad
rad = deg * (pi / 180.0_wp)
end function deg2rad

elemental function period(f) result(p)
real(wp), intent(in) :: f
real(wp) :: p
p = 1.0_wp / f
end function period

elemental function compute_nstep(dt, tmax) result(nstep)
real(wp), intent(in) :: dt, tmax
integer :: nstep
nstep = int(tmax / dt) + 1
end function compute_nstep

end module misc
