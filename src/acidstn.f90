program acidstn

use iso_fortran_env, only: input_unit, iostat_end
implicit none
integer :: i = 1
integer :: ios
real :: x, y, z

do
  read(input_unit, *, iostat=ios) x, y, z
  if (ios == iostat_end) exit
  if (ios .ne. 0) then
    write(*,*) 'Err: ', ios
    exit
  end if
  write(*, '(A, I0, X, A, X, F0.1, X, F0.1, X, F0.1, X, F0.1)') &
    'M', i, 'ACID', y, x, z, 0.0
  i = i + 1
end do

end program acidstn
