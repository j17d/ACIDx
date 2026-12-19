program acidwav

! program for converting SPECFEM .semp files to 16-bit .wav

use, intrinsic :: iso_fortran_env, only: int32, int16, iostat_end, error_unit
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: argue, only: argue_value, argue_count_min, argue_help
use, non_intrinsic :: wav_io, only: emit_wav, to_wav_samples, sample_rate

implicit none (type, external)

real(wp), allocatable, dimension(:) :: time, pressure
integer(int16), allocatable, dimension(:) :: wav
integer(int32) :: samp
character(len=:), allocatable :: fname, outname
logical :: exists
integer :: i, io, ios, nstep
logical :: stream

call argue_help("acidwav .false. acid.semp nstep out.wav")
call argue_count_min(3)
call argue_value(1, stream, "Stream")
call argue_value(2, fname, "Filename")
call argue_value(3, nstep, "NSTEP")

if (.not. stream) then
  call argue_value(4, outname, "Outfile")
else
  outname = "/dev/null"
end if

allocate(time(nstep), pressure(nstep), wav(nstep))

inquire(file=fname, exist=exists)
if (.not. exists) then
  write(error_unit, *) "Specified File Does Not Exist"
  stop 1
end if

open(newunit=io, file=fname, status="old", action="read", iostat=ios)
if (ios /= 0) stop "open error"

do i=1,nstep
  read(io, *, iostat=ios) time(i), pressure(i)
  if (ios == iostat_end) stop "early EOF"
  if (ios /= 0) stop "read error"
end do

close(io)

samp = sample_rate(time)
call to_wav_samples(pressure, wav)
call emit_wav(outname, samp, wav, stream)

end program acidwav
