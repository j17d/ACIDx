program acidstn

! acidstn converts x,y,z coords for stations into SPECFEM format

use, intrinsic :: iso_fortran_env, only: input_unit, iostat_end, error_unit
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: argue, only: argue_fallback

implicit none (type, external)

integer :: ios
integer :: i = 1
real(wp) :: x, y, z
character(len=:), allocatable :: prefix, name

! prefix
call argue_fallback(1, prefix, "M")

! name
call argue_fallback(2, name, "ACID")

do
  read(input_unit, *, iostat=ios) x, y, z
  if (ios == iostat_end) exit
  if (ios /= 0) then
    write(error_unit,*) "ERROR: ", ios
    exit
  end if
  write(*, "(A,I0,1X,A,1X,F0.1,1X,F0.1,1X,F0.1,1X,F0.1)") trim(prefix), &
                                                          i, &
                                                          trim(name), &
                                                          y, &
                                                          x, &
                                                          0.0_wp, &
                                                          z
  i = i + 1
end do

end program acidstn
