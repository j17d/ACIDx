program acidarr

! acidarr generates coordinates of a synthetic receiver network of some geometry
! input is parameters of each geometry (TODO: Docs)
! output is x, y, z coordinates to be piped into acidstn
! spatial precision is low because models are never that fine-grained

use, intrinsic :: iso_fortran_env, only: real64, output_unit, error_unit
implicit none (type, external)

integer, parameter :: wp = real64
real(wp), parameter :: pi = acos(-1.0_wp)

! shared
real(wp) :: ox, oy, oz
integer :: arrid

! *line
integer :: n
real(wp) :: d

! grid
integer :: nx, ny
real(wp) :: dx, dy

! ring
! n already initialized earlier
real(wp) ::  r

if (command_argument_count() < 1) then
  write(error_unit, *) "Usage: acidarr <arrid> ..."
  stop 1
end if

call get_arg_int(1, arrid, "ARRAY ID")

select case (arrid)
case (1)
  ! xline
  call get_line_args(n, d, ox, oy, oz)

  call xline(n, d, ox, oy, oz)

case (2)
  ! yline
  call get_line_args(n, d, ox, oy, oz)

  call yline(n, d, ox, oy, oz)

case (3)
  ! xmidline
  call get_line_args(n, d, ox, oy, oz)

  if (n < 3) then
    write(error_unit, *) "xmidline needs at least 3 stations!"
    stop 1
  end if

  call xmidline(n, d, ox, oy, oz)

case (4)
  ! ymidline
  call get_line_args(n, d, ox, oy, oz)

  if (n < 3) then
    write(error_unit, *) "ymidline needs at least 3 stations!"
    stop 1
  end if

  call ymidline(n, d, ox, oy, oz)

case (5)
  ! grid

  if (command_argument_count() /= 8) then
    write(error_unit, *) "Incorrect Argument Count!"
    stop 1
  end if

  call get_arg_int(2, nx, "Number of Stations in X")
  call get_arg_int(3, ny, "Number of Stations in Y")
  call get_arg_real(4, dx, "X Spacing")
  call get_arg_real(5, dy, "Y Spacing")
  call get_arg_real(6, ox, "Offset in X")
  call get_arg_real(7, oy, "Offset in Y")
  call get_arg_real(8, oz, "Offset in Z")

  if (nx < 1 .or. ny < 1) then
    write(error_unit, *) "Cannot have less than one station!"
    stop 1
  end if

  if (dx <= 0.0_wp .or. dy <= 0.0_wp) then
    write(error_unit, *) "Must have positive non-zero spacing"
    stop 1
  end if

  call grid(nx, ny, dx, dy, ox, oy, oz)

case (6)
  ! ring

  if (command_argument_count() /= 6) then
    write(error_unit, *) "Incorrect Argument Count!"
    stop 1
  end if

  call get_arg_int(2, n, "Number of Stations")
  call get_arg_real(3, r, "Radius")
  call get_arg_real(4, ox, "Offset in X")
  call get_arg_real(5, oy, "Offset in Y")
  call get_arg_real(6, oz, "Offset in Z")

  if (n < 1) then
    write(error_unit, *) "Cannot have less than one station!"
    stop 1
  end if

  if (r <= 0.0_wp) then
    write(error_unit, *) "Must have positive non-zero radius"
    stop 1
  end if

  call ring(r, n, ox, oy, oz)

case default
  write(error_unit, *) "Unknown Array ID!"
  stop 1

end select

contains

subroutine xline(n, d, ox, oy, oz)
implicit none (type, external)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: x
integer :: i

do i=1,n
  x = (i - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + ox
  write(output_unit, "(F0.2,1X,F0.2,1X,F0.2)") x, oy, oz
end do

end subroutine xline

subroutine yline(n, d, ox, oy, oz)
implicit none (type, external)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: y
integer :: i

do i=1,n
  y = (i - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + oy
  write(output_unit, "(F0.2,1X,F0.2,1X,F0.2)") ox, y, oz
end do

end subroutine yline

subroutine xmidline(n, d, ox, oy, oz)
implicit none (type, external)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: x
integer :: i

do i=1,n
  if (2*i /= n+1) then
    x = (i - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + ox
    write(output_unit, "(F0.2,1X,F0.2,1X,F0.2)") x, oy, oz
  end if
end do

end subroutine xmidline

subroutine ymidline(n, d, ox, oy, oz)
implicit none (type, external)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp) :: y
integer :: i

do i=1,n
  if (2*i /= n+1) then
    y = (i - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + oy
    write(output_unit, "(F0.2,1X,F0.2,1X,F0.2)") ox, y, oz
  end if
end do

end subroutine ymidline

subroutine grid(nx, ny, dx, dy, ox, oy, oz)
implicit none (type, external)
integer, intent(in) :: nx, ny
real(wp), intent(in):: dx, dy, ox, oy, oz
real(wp) :: x, y
integer :: i, j

do i=1,nx
  do j=1,ny
    x = (i - (real(nx, wp) + 1.0_wp) / 2.0_wp) * dx + ox
    y = (j - (real(ny, wp) + 1.0_wp) / 2.0_wp) * dy + oy
    write(output_unit, "(F0.2,1X,F0.2,1X,F0.2)") x, y, oz
  end do
end do

end subroutine grid

subroutine ring(r, n, ox, oy, oz)
implicit none (type, external)

integer, intent(in) :: n
real(wp), intent(in) :: r, ox, oy, oz
real(wp) :: x, y
integer :: i
real(wp) :: theta

do i=1,n
  theta = 2.0_wp * pi * real(i - 1, wp) / real(n, wp)
  x = r * cos(theta) + ox
  y = r * sin(theta) + oy
  write(output_unit, "(F0.2,1X,F0.2,1X,F0.2)") x, y, oz
end do

end subroutine ring

! helper routines for handling command line args
subroutine get_arg_int(pos, store, argname)
implicit none (type, external)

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

end subroutine get_arg_int

subroutine get_arg_real(pos, store, argname)
implicit none (type, external)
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

end subroutine get_arg_real

subroutine get_line_args(n, d, ox, oy, oz)
implicit none (type, external)

integer, intent(out) :: n
real(wp), intent(out) :: d, ox, oy, oz

if (command_argument_count() /= 6) then
  write(error_unit, *) "Incorrect Argument Count!"
  stop 1
end if

call get_arg_int(2, n, "Number of Stations")
call get_arg_real(3, d, "Spacing")
call get_arg_real(4, ox, "Offset in X")
call get_arg_real(5, oy, "Offset in Y")
call get_arg_real(6, oz, "Offset in Z")

call validate_line_args(n, d)

end subroutine get_line_args

subroutine validate_line_args(n, d)
implicit none (type, external)

integer, intent(in) :: n
real(wp), intent(in) :: d

if (n < 1) then
  write(error_unit, *) "Cannot have less than one station!"
  stop 1
end if

if (d <= 0.0_wp) then
  write(error_unit, *) "Spacing cannot be <= 0!"
  stop 1
end if

end subroutine validate_line_args

end program acidarr
