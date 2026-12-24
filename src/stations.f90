module stations

use precision, only: wp

implicit none (type, external)

private

public :: station_fmt

contains

function station_fmt(prefix, i, name, x, y, z) result(line)
character(*), intent(in) :: prefix, name
integer, intent(in) :: i
real(wp), intent(in) :: x, y, z
character(len=:), allocatable :: line
character(len=256) :: buf

! note y x swap order due to SPECFEM convention
write(buf, "(A,I0,1X,A,1X,F0.1,1X,F0.1,1X,F0.1,1X,F0.1)") trim(prefix), &
                                                          i, trim(name), y, x, 0.0_wp, z
line = trim(buf)
end function station_fmt

end module stations
