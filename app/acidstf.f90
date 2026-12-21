program acidstf

! acidstf generates custom source-time functions for use in SPECFEM3D

use, intrinsic :: iso_fortran_env, only: error_unit, output_unit
use, non_intrinsic :: argue, only: argue_value, argue_help, argue_nonneg, argue_count_min
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: stf, only: chirp, sines, validstf

implicit none (type, external)

integer :: i
real(wp), allocatable :: stf(:)
real(wp) :: dt, dur, ramp, tot
integer :: stfid
integer :: len
real(wp) :: flo, fhi
real(wp) :: fund
integer :: harm

call argue_help("CLI is complex. Please see docs.")
call argue_count_min(1)
call argue_value(1, stfid, "STF ID")

select case (stfid)
case (1)
  call argue_value(2, dt, "DT")
  call argue_value(3, tot, "Sim duration")
  call argue_value(4, dur, "STF duration")
  call argue_value(5, ramp, "Envelope")
  call argue_value(6, flo, "Freq lbound")
  call argue_value(7, fhi, "Freq ubound")
  call validate_shared_args(dt, tot, dur, ramp)
  if (fhi <= flo) then
    write(error_unit, *) "Cannot have freq ubound <= freq lbound"
    stop 1
  end if
  len = nint(tot / dt)
  allocate(stf(len), source=0.0_wp)
  call chirp(stf, dt, dur, ramp, flo, fhi)
case (2)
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

if (maxval(abs(stf)) == 0.0_wp) then
  write(error_unit, *) "STF is all zeros, check parameters!"
  stop 1
end if

stf = stf / maxval(abs(stf))

do i=1,len
  write(output_unit, "(F30.15)") stf(i)
end do

contains

subroutine validate_shared_args(dt, tot, dur, ramp)

real(wp), intent(in) :: dt, tot, dur, ramp

call argue_nonneg(dt, "Cannot have dt <= 0")
call argue_nonneg(dur, "Cannot have stf duration <= 0")
call argue_nonneg(tot, "Cannot have sim duration <= 0")
call argue_nonneg(ramp, "Cannot have zero or negative envelope")
if (.not. validstf(dt, tot, dur, ramp)) then
  if (dt /= 0.0_wp .and. nint(dur/dt) < 2) write(error_unit, *) "Duration / dt must be > 1"
  if (ramp > 0.5_wp) write(error_unit, *) "Cannot have envelope > 50% of signal duration"
  if (dur > tot) write(error_unit, *) "Stf duration exceeds sim length"
  stop 1
end if

end subroutine validate_shared_args

end program acidstf
