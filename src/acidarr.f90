program acidarr
use iso_fortran_env, only: real64
implicit none
integer, parameter :: wp = real64
real(wp), parameter :: pi = acos(-1.0)

contains

subroutine xline(n, d, ox, oy, oz)
implicit none
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: x
integer :: i

do i=1,n
  x = (i - (n+1)/2) * d + ox
  write(*, '(F0.2),X,(F0.2),X,(F0.2)') x, oy, oz
end do

end subroutine xline

subroutine yline()
implicit none
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: y
integer :: i

do i=1,n
  y = (i - (n+1)/2) * d + oy
  write(*, '(F0.2),X,(F0.2),X,(F0.2)') ox, y, oz
end do

end subroutine yline

subroutine xmidline()
implicit none
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: x
integer :: i

do i=1,n
  if (i /= (n+1)/2) then
    x = (i - (n+1)/2) * d + ox
    write(*, '(F0.2),X,(F0.2),X,(F0.2)') x, oy, oz
  end if
end do

end subroutine xmidline()

subroutine ymidline()
implicit none
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: y
integer :: i

do i=1,n
  if (i /= (n+1)/2) then
    y = (i - (n+1)/2) * d + ox
    write(*, '(F0.2),X,(F0.2),X,(F0.2)') ox, y, oz
  end if
end do

end subroutine ymidline()

subroutine grid(nx, ny, dx, dy, ox, oy, oz)
implicit none
integer, intent(in) :: nx, ny
real(wp), intent(in):: dx, dy, ox, oy, oz
real(wp) :: x, y
integer :: i, j

do i=1,nx
  do j=1,ny
    x = i*dx + ox
    y = j*dy + oy
    write(*, '(F0.2),X,(F0.2),X,(F0.2)') x, y, oz
  end do
end do

end subroutine grid

subroutine ring(r, n, ox, oy, oz)
implicit none
integer, intent(in) :: r, n
real(wp), intent(in) :: ox, oy, oz
real(wp) :: x, y
integer :: i
real(wp) :: theta

do i=1,n
  theta = 2*pi*(i/n)
  x = r * cos(theta) + ox
  y = r * sin(theta) + oy
  write(*, '(F0.2),X,(F0.2),X,(F0.2)') x, y, oz
end do

end subroutine ring

subroutine cli_arg_int(pos, arg, store, argname)
implicit none
integer, intent(in) :: pos
integer :: ios
character(len=256), intent(inout) :: arg
character(len=16), intent(in) :: argname
integer, intent(inout) :: store

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(*,'(A,A,A,X,A)') "Bad Argument ", trim(argname) ":", trim(arg)
  stop 1
end if

end subroutine cli_arg_int


subroutine cli_arg_real(pos, arg, store, argname)
implicit none
integer, intent(in) :: pos
integer :: ios
character(len=256), intent(inout) :: arg
character(len=16), intent(in) :: argname
real(wp), intent(inout) :: store

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(*,'(A,A,A,X,A)') "Bad Argument ", trim(argname) ":", trim(arg)
  stop 1
end if

end subroutine cli_arg_real

end program acidarr
