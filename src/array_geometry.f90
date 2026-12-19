module array_geometry

use precision, only: wp, pi

implicit none (type, external)

private

public :: xline, yline, xmidline, ymidline, grid, ring, line_valid

contains

subroutine xline(n, d, ox, oy, oz, coords)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp), allocatable, intent(out) :: coords(:,:)
integer :: i
allocate(coords(3, n))
do i=1,n
  coords(1,i) = (real(i, wp) - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + ox
  coords(2,i) = oy
  coords(3,i) = oz
end do
end subroutine xline

subroutine yline(n, d, ox, oy, oz, coords)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp), allocatable, intent(out) :: coords(:,:)
integer :: i
allocate(coords(3, n))
do i=1,n
  coords(1,i) = ox
  coords(2,i) = (real(i, wp) - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + oy
  coords(3,i) = oz
end do
end subroutine yline

subroutine xmidline(n, d, ox, oy, oz, coords)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp), allocatable, intent(out) :: coords(:,:)
integer :: i, k
allocate(coords(3, n))
k = 0
do i=1,n
  if (2*i /= n+1) then
    k = k + 1
    coords(1,k) = (real(i, wp) - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + ox
    coords(2,k) = oy
    coords(3,k) = oz
  end if
end do
coords = coords(:, 1:k)
end subroutine xmidline

subroutine ymidline(n, d, ox, oy, oz, coords)
integer, intent(in) :: n
real(wp), intent(in) :: d, ox, oy, oz
real(wp), allocatable, intent(out) :: coords(:,:)
integer :: i, k
allocate(coords(3, n))
k = 0
do i=1,n
  if (2*i /= n+1) then
    k = k + 1
    coords(1,k) = ox
    coords(2,k) = (real(i, wp) - (real(n, wp) + 1.0_wp) / 2.0_wp) * d + oy
    coords(3,k) = oz
  end if
end do
coords = coords(:, 1:k)
end subroutine ymidline

subroutine grid(nx, ny, dx, dy, ox, oy, oz, coords)
integer, intent(in) :: nx, ny
real(wp), intent(in) :: dx, dy, ox, oy, oz
real(wp), allocatable, intent(out) :: coords(:,:)
integer :: i, j, k
allocate(coords(3, nx*ny))
k = 0
do i=1,nx
  do j=1,ny
    k = k + 1
    coords(1,k) = (real(i, wp) - (real(nx, wp) + 1.0_wp) / 2.0_wp) * dx + ox
    coords(2,k) = (real(j, wp) - (real(ny, wp) + 1.0_wp) / 2.0_wp) * dy + oy
    coords(3,k) = oz
  end do
end do
end subroutine grid

subroutine ring(r, n, ox, oy, oz, coords)
integer, intent(in) :: n
real(wp), intent(in) :: r, ox, oy, oz
real(wp), allocatable, intent(out) :: coords(:,:)
integer :: i
real(wp) :: theta
allocate(coords(3, n))
do i=1,n
  theta = 2.0_wp * pi * real(i - 1, wp) / real(n, wp)
  coords(1,i) = r * cos(theta) + ox
  coords(2,i) = r * sin(theta) + oy
  coords(3,i) = oz
end do
end subroutine ring

pure function line_valid(n, d) result(ok)
integer, intent(in) :: n
real(wp), intent(in) :: d
logical :: ok
ok = (n >= 1) .and. (d > 0.0_wp)
end function line_valid

end module array_geometry
