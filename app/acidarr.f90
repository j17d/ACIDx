program acidarr

! acidarr generates coordinates of a synthetic receiver network of some geometry
! input is parameters of each geometry (TODO: Docs)
! output is x, y, z coordinates to be piped into acidstn
! spatial precision is low because models are never that fine-grained

use, intrinsic :: iso_fortran_env, only: output_unit, error_unit
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: argue, only: argue_value, argue_nonneg, argue_count_exact, &
                      argue_count_min, argue_help
use, non_intrinsic :: array_geometry, only: xline, yline, xmidline, ymidline, &
                      grid, ring, line_valid

implicit none (type, external)

real(wp) :: ox, oy, oz
integer :: arrid
integer :: n
real(wp) :: d
integer :: nx, ny
real(wp) :: dx, dy
real(wp) :: r
real(wp), allocatable :: coords(:,:)
integer :: i

call argue_help("CLI is complex. See docs.")
call argue_count_min(1)
call argue_value(1, arrid, "ARRAY ID")

select case (arrid)
case (1)
  call parse_line_args(n, d, ox, oy, oz)
  call xline(n, d, ox, oy, oz, coords)
case (2)
  call parse_line_args(n, d, ox, oy, oz)
  call yline(n, d, ox, oy, oz, coords)
case (3)
  call parse_line_args(n, d, ox, oy, oz)
  if (n < 3) then
    write(error_unit, *) "xmidline needs at least 3 stations!"
    stop 1
  end if
  call xmidline(n, d, ox, oy, oz, coords)
case (4)
  call parse_line_args(n, d, ox, oy, oz)
  if (n < 3) then
    write(error_unit, *) "ymidline needs at least 3 stations!"
    stop 1
  end if
  call ymidline(n, d, ox, oy, oz, coords)
case (5)
  call argue_count_exact(8)
  call argue_value(2, nx, "Number of Stations in X")
  call argue_value(3, ny, "Number of Stations in Y")
  call argue_value(4, dx, "X Spacing")
  call argue_value(5, dy, "Y Spacing")
  call argue_value(6, ox, "Offset in X")
  call argue_value(7, oy, "Offset in Y")
  call argue_value(8, oz, "Offset in Z")
  if (nx < 1 .or. ny < 1) then
    write(error_unit, *) "Cannot have less than one station!"
    stop 1
  end if
  call argue_nonneg(dx, "Must have positive non-zero spacing")
  call argue_nonneg(dy, "Must have positive non-zero spacing")
  call grid(nx, ny, dx, dy, ox, oy, oz, coords)
case (6)
  call argue_count_exact(6)
  call argue_value(2, n, "Number of Stations")
  call argue_value(3, r, "Radius")
  call argue_value(4, ox, "Offset in X")
  call argue_value(5, oy, "Offset in Y")
  call argue_value(6, oz, "Offset in Z")
  if (n < 1) then
    write(error_unit, *) "Cannot have less than one station!"
    stop 1
  end if
  call argue_nonneg(r, "Must have positive non-zero radius")
  call ring(r, n, ox, oy, oz, coords)
case default
  write(error_unit, *) "Unknown Array ID!"
  stop 1
end select

do i=1,size(coords, 2)
  write(output_unit, "(F0.2,1X,F0.2,1X,F0.2)") coords(1,i), coords(2,i), coords(3,i)
end do

contains

subroutine parse_line_args(n, d, ox, oy, oz)
implicit none (type, external)
integer, intent(out) :: n
real(wp), intent(out) :: d, ox, oy, oz
call argue_count_exact(6)
call argue_value(2, n, "Number of Stations")
call argue_value(3, d, "Spacing")
call argue_value(4, ox, "Offset in X")
call argue_value(5, oy, "Offset in Y")
call argue_value(6, oz, "Offset in Z")
if (.not. line_valid(n, d)) then
  if (n < 1) write(error_unit, *) "Cannot have less than one station!"
  if (d <= 0.0_wp) write(error_unit, *) "Spacing cannot be <= 0!"
  stop 1
end if
end subroutine parse_line_args

end program acidarr
