module precision

! the place where project wide precision (usually for numbers) live
! constants that are precision-sensitive are included here for simplicity

use, intrinsic :: iso_fortran_env, only: real64
implicit none (type, external)

private

public :: wp, pi

integer, parameter :: wp = real64
real(wp), parameter :: pi = acos(-1.0_wp)

end module precision
