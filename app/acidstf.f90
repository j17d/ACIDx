program acidstf

! acidstf generates custom source-time functions for use in SPECFEM3D

use, intrinsic :: iso_fortran_env, only: error_unit, output_unit
use, non_intrinsic :: argue, only: argue_value, argue_help, argue_nonneg, argue_count_min
use, non_intrinsic :: precision, only: wp, pi

implicit none (type, external)

integer :: i

real(wp), allocatable :: stf(:)

! shared
real(wp) :: dt, dur, ramp, tot
integer :: stfid
integer :: len

! chirp
real(wp) :: flo, fhi

! sines
real(wp) :: fund
integer :: harm

call argue_help("CLI is complex. Please see docs.")

call argue_count_min(1)

call argue_value(1, stfid, "STF ID")

select case (stfid)
case (1)
  ! chirp
  call argue_value(2, dt, "DT")
  call argue_value(3, tot, "Sim duration")
  call argue_value(4, dur, "STF duration")
  call argue_value(5, ramp, "Envelope")
  call argue_value(6, flo, "Freq lbound")
  call argue_value(7, fhi, "Freq ubound")

  call validate_shared_args(dt, tot, dur, ramp)

  ! high to low sweeps not supported at this time
  if (fhi <= flo) then
    write(error_unit, *) "Cannot have freq ubound <= freq lbound"
    stop 1
  end if

  len = nint(tot / dt)

  allocate(stf(len), source=0.0_wp)

  call chirp(stf, dt, dur, ramp, flo, fhi)

case (2)
  ! sines
  call argue_value(2, dt, "DT")
  call argue_value(3, tot, "Sim duration")
  call argue_value(4, dur, "STF duration")
  call argue_value(5, ramp, "Envelope")
  call argue_value(6, fund, "Fundamental")
  call argue_value(7, harm, "Harmonics")

  call validate_shared_args(dt, tot, dur, ramp)

  call argue_nonneg(fund, "Cannot have fundamental <= 0")

  if (harm < 1) then
    write(error_unit, *) "Cannot have harmonic < 1"
    stop 1
  end if

  len = nint(tot / dt)

  allocate(stf(len), source=0.0_wp)

  call sines(stf, dt, dur, ramp, fund, harm)

case default
  write(error_unit, *) "Invalid stf id"
  stop 1

end select

! trace normalize
stf = stf / maxval(abs(stf))

! write to stdout for piping
do i=1,len
  write(output_unit, "(F30.15)") stf(i)
end do

contains


subroutine chirp(stf, dt, dur, ramp, flo, fhi)
implicit none (type, external)
real(wp), intent(in) :: dt, dur, ramp, flo, fhi
real(wp), intent(inout) :: stf(:)

real(wp) :: env, time, rate, f, phase
integer :: i, nstf

nstf = nint(dur/dt)
rate = (fhi - flo) / (nstf - 1)
f = flo
phase = 0.0_wp

do i=1,nstf
  ! so we get to 0 before dt
  time = (i - 1) * dt
  env = envelope(time, dur, ramp)
  stf(i) = sin(phase) * env
  ! bump frequency and phase every step
  phase = phase + (2.0_wp * pi * f * dt)
  f = f + rate
end do

end subroutine chirp


subroutine sines(stf, dt, dur, ramp, fund, harm)
implicit none (type, external)
real(wp), intent(in) :: dt, dur, ramp, fund
integer, intent(in) :: harm
real(wp), intent(inout) :: stf(:)

integer :: i, j, nstf
real(wp) :: time, env, f

nstf = nint(dur/dt)

do i=1,nstf
  ! so we get to 0 before dt
  time = (i - 1) * dt
  env = envelope(time, dur, ramp)
  do j=1,harm
    f = j * fund
    stf(i) = stf(i) + sin(2.0_wp * pi * f * time) * env
  end do
end do

end subroutine sines


pure function envelope(time, dur, ramp) result(env)
implicit none (type, external)
real(wp), intent(in) :: time, dur, ramp
real(wp) :: env, cut

cut = dur * ramp

! kind of trapezoidal + cosine tapering
if (time < cut) then
  ! left side
  env = 0.5_wp * (1.0_wp - cos(pi * time / cut))
else if (time > dur - cut) then
  ! right side
  env = 0.5_wp * (1.0_wp - cos(pi * (dur - time) / cut))
else
  ! everything in the middle
  env = 1.0_wp
end if

end function envelope


subroutine validate_shared_args(dt, tot, dur, ramp)
implicit none (type, external)
real(wp), intent(in) :: dt, tot, dur, ramp

call argue_nonneg(dt, "Cannot have dt <= 0")
call argue_nonneg(dur, "Cannot have stf duration <= 0")
call argue_nonneg(tot, "Cannot have sim duration <= 0")
call argue_nonneg(ramp, "Cannot have zero or negative envelope")

if (nint(dur/dt) < 2) then
  write(error_unit, *) "Duration / dt must be > 1"
  stop 1
end if

if (ramp > 0.5_wp) then
  write(error_unit, *) "Cannot have envelope > 50% of signal duration"
  stop 1
end if

if (dur > tot) then
  write(error_unit, *) "Stf duration exceeds sim length"
  stop 1
end if

end subroutine validate_shared_args

end program acidstf

