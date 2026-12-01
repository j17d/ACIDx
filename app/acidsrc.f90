program acidsrc

! multifrequency point-force calculator for SPECFEM3D-Cartesian

use, non_intrinsic :: precision, only: wp, pi
use, non_intrinsic :: argue, only: argue_value, argue_count_min, argue_value, argue_help

implicit none (type, external)

character(len=256) :: arg
integer :: nfreq, ntotal, arg_off
integer :: i, ios, j, k
character(len=32) :: idx

real(wp), allocatable :: freq(:), per(:)
integer, allocatable :: nsteps(:)
real(wp), allocatable :: t(:), hdur(:), x(:), y(:), z(:)
real(wp) :: x0, y0, z0
real(wp) :: speed, az, el, t_max
real(wp) :: d_az, d_el, d_speed
real(wp) :: x_tmp, y_tmp, z_tmp, az_tmp, el_tmp, speed_tmp
real(wp) :: vx, vy, vz

call argue_help("CLI is complex. Please see docs.")

call argue_count_min(1)

call argue_value(1, nfreq, "NFREQ")

arg_off = nfreq + 2

allocate(freq(nfreq), per(nfreq), nsteps(nfreq))

do i=1,nfreq
  write(idx, "(i0)") i+1
  call argue_value(i+1, freq(i), "FREQ " // trim(idx))
end do

! period for each frequency
per = period(freq)

call argue_value(arg_off, speed, "SPEED")

call argue_value(arg_off + 1, d_speed, "D_SPEED")

call argue_value(arg_off + 2, az, "AZ")
az = deg2rad(az)

call argue_value(arg_off + 3, d_az, "D_AZ")
d_az = deg2rad(d_az)

call argue_value(arg_off + 4, el, "EL")
el = deg2rad(el)

call argue_value(arg_off + 5, d_el, "D_EL")
d_el = deg2rad(d_el)

call argue_value(arg_off + 6, t_max, "T_MAX")

call argue_value(arg_off + 7, x0, "X0")
call argue_value(arg_off + 8, y0, "Y0")
call argue_value(arg_off + 9, z0, "Z0")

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
    t(k) = real(j-1, wp) * per(i)
    hdur(k) = 0.5_wp * per(i)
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

end program acidsrc
