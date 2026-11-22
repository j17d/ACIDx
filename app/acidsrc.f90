program acidsrc

! multifrequency point-force calculator for SPECFEM3D-Cartesian

use, intrinsic :: iso_fortran_env, only: real64
implicit none (type, external)

integer, parameter :: wp = real64

character(len=256) :: arg
integer :: nfreq, ntotal, arg_off
integer :: i, ios, j, k

real(wp), allocatable :: freq(:), per(:)
integer, allocatable :: nsteps(:)
real(wp), allocatable :: t(:), hdur(:), x(:), y(:), z(:)
real(wp) :: x0, y0, z0
real(wp) :: speed, az, el, t_max
real(wp) :: d_az, d_el, d_speed
real(wp) :: x_tmp, y_tmp, z_tmp, az_tmp, el_tmp, speed_tmp
real(wp) :: vx, vy, vz

call get_command_argument(1, arg)
read(arg, *, iostat=ios) nfreq
if (ios /= 0) then
  write(*,"(A,A,1X,A)") "Bad Argument NFREQ", ":", trim(arg)
  stop 1
end if

arg_off = nfreq + 2

allocate(freq(nfreq), per(nfreq), nsteps(nfreq))

do i=1,nfreq
  call get_command_argument(i+1, arg)
  read(arg, *, iostat=ios) freq(i)
  if (ios /= 0) then
    write(*, "(A,1X,I0,A,1X,A)") "Bad Argument FREQ", i, ":", trim(arg)
    stop 1
  end if
end do

! period for each frequency
per = period(freq)

call get_command_argument(arg_off, arg)
read (arg, *, iostat=ios) speed
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument SPEED:", trim(arg)
  stop 1
end if

call get_command_argument(arg_off + 1, arg)
read (arg, *, iostat=ios) d_speed
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument D_SPEED:", trim(arg)
  stop 1
end if

call get_command_argument(arg_off + 2, arg)
read (arg, *, iostat=ios) az
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument AZ:", trim(arg)
  stop 1
end if

az = deg2rad(az)

call get_command_argument(arg_off + 3, arg)
read (arg, *, iostat=ios) d_az
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument D_AZ:", trim(arg)
  stop 1
end if

d_az = deg2rad(d_az)

call get_command_argument(arg_off + 4, arg)
read (arg, *, iostat=ios) el
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument EL:", trim(arg)
  stop 1
end if

el = deg2rad(el)

call get_command_argument(arg_off + 5, arg)
read (arg, *, iostat=ios) d_el
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument D_EL:", trim(arg)
  stop 1
end if

d_el = deg2rad(d_el)

call get_command_argument(arg_off + 6, arg)
read (arg, *, iostat=ios) t_max
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument T_MAX:", trim(arg)
  stop 1
end if

call get_command_argument(arg_off + 7, arg)
read (arg, *, iostat=ios) x0
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument x0:", trim(arg)
  stop 1
end if

call get_command_argument(arg_off + 8, arg)
read (arg, *, iostat=ios) y0
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument y0:", trim(arg)
  stop 1
end if

call get_command_argument(arg_off + 9, arg)
read (arg, *, iostat=ios) z0
if (ios /= 0) then
  write(*, "(A,1X,A)") "Bad Argument z0:", trim(arg)
  stop 1
end if

! get nsteps, ntotal, allocate accordingly
nsteps = compute_nstep(per, t_max)
ntotal = sum(nsteps)
allocate(t(ntotal), hdur(ntotal), x(ntotal), y(ntotal), z(ntotal))

k = 1
do i=1,nfreq
  x_tmp = x0
  y_tmp = y0
  z_tmp = z0
  az_tmp = az
  el_tmp = el
  speed_tmp = speed

  do j=1,nsteps(i)
    t(k) = (j-1) * per(i)
    hdur(k) = 0.5d0 * per(i)
    x(k) = x_tmp
    y(k) = y_tmp
    z(k) = z_tmp

    write(*, "(F0.6,1X,F0.6,1X,F0.6,1X,F0.6,1X,F0.6)") t(k), hdur(k), x(k), y(k), z(k)

    call apply_rates(speed_tmp, az_tmp, el_tmp, d_speed, d_az, d_el, per(i))
    call update_velocity(speed_tmp, az_tmp, el_tmp, vx, vy, vz)
    call update_position(x_tmp, y_tmp, z_tmp, vx, vy, vz, per(i))

    k = k + 1
  end do
end do

contains

subroutine update_position(x_tmp, y_tmp, z_tmp, vx, vy, vz, dt)
implicit none (type, external)
real(wp), intent(in) :: vx, vy, vz, dt
real(wp), intent(inout) :: x_tmp, y_tmp, z_tmp
x_tmp = x_tmp + vx * dt
y_tmp = y_tmp + vy * dt
z_tmp = z_tmp + vz * dt
end subroutine update_position

subroutine apply_rates(speed_tmp, az_tmp, el_tmp, d_speed, d_az, d_el, dt)
implicit none (type, external)
real(wp), intent(in) :: d_speed, d_az, d_el, dt
real(wp), intent(inout) :: speed_tmp, az_tmp, el_tmp
speed_tmp = speed_tmp + d_speed * dt
az_tmp = az_tmp + d_az * dt
el_tmp = el_tmp + d_el * dt
end subroutine apply_rates

subroutine update_velocity(speed, az, el, vx, vy, vz)
implicit none (type, external)
real(wp), intent(in) :: speed, az, el
real(wp), intent(out) :: vx, vy, vz
vx = cos(el) * sin(az) * speed
vy = cos(el) * cos(az) * speed
vz = sin(el) * speed
end subroutine update_velocity

pure function deg2rad(deg) result(rad)
implicit none (type, external)
real(wp), intent(in) :: deg
real(wp), parameter :: pi = acos(-1.0)
real(wp) :: rad
rad = deg * (pi / 180.0)
end function deg2rad

elemental function period(f) result(p)
real(wp), intent(in) :: f
real(wp) :: p
p = 1.0 / f
end function period

elemental function compute_nstep(dt, tmax) result(nstep)
real(wp), intent(in) :: dt, tmax
integer :: nstep
nstep = int(tmax / dt) + 1
end function compute_nstep

end program acidsrc
