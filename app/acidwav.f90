program acidwav

! program for converting SPECFEM .semp files to 16-bit .wav

use, intrinsic :: iso_fortran_env, only: real64, int32, int16, iostat_end
implicit none (type, external)

integer, parameter :: wp = real64
integer, parameter :: op = int16

real(wp), allocatable, dimension(:) :: time, pressure
integer(op), allocatable, dimension(:) :: wav

real(wp) :: tstep, mean

integer(int32) :: samp

character(len=256) :: arg, fname, line, outname
logical :: exists
integer :: i, io, ios, nstep

! cli
! acidwav acid.semp nstep out.wav

call get_command_argument(1, arg)
fname = trim(adjustl(arg))

call get_command_argument(2, arg)
read(arg, *, iostat=ios) nstep
if (ios /= 0) stop 1

call get_command_argument(3, arg)
outname = trim(adjustl(arg))

allocate(time(nstep), pressure(nstep), wav(nstep))

inquire(file=fname, exist=exists)
if (.not. exists) then
  print *, "Specified File Does Not Exist"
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

tstep = time(2) - time(1)
samp = nint(1.0_real64 / tstep, kind=int32)

mean = sum(pressure) / real(size(pressure), kind=wp)
pressure = pressure - mean
pressure = pressure / maxval(abs(pressure))
wav = int(32767.0_real64 * pressure, kind=op)

call emit_wav(outname, samp, wav)

contains

subroutine emit_wav(outname, samp, wav)

implicit none (type, external)

character(*), intent(in) :: outname
integer(int32), intent(in) :: samp
integer(int16), intent(in) :: wav(:)

integer :: u, ios

integer(int16) :: audio_format, num_channels, block_align, bits_per_sample
integer(int32) :: subchunk1_size, byte_rate, subchunk2_size, chunk_size
character(len=4):: riff, wave, fmt, data

riff = "RIFF"
wave = "WAVE"
fmt  = "fmt "
data = "data"

audio_format    = 1_int16
num_channels    = 1_int16
bits_per_sample = 16_int16
block_align     = 2_int16
subchunk1_size  = 16_int32

byte_rate      = samp * int(block_align, int32)
subchunk2_size = int(size(wav), int32) * int(block_align, int32)
chunk_size     = 36_int32 + subchunk2_size

open(newunit=u, file=outname, &
  form="unformatted", access="stream", &
  status="replace", action="write", iostat=ios)

if (ios /= 0) stop "could not open wav file"

! 44-byte PCM WAV header
write(u) riff
write(u) chunk_size
write(u) wave

write(u) fmt
write(u) subchunk1_size
write(u) audio_format
write(u) num_channels
write(u) samp
write(u) byte_rate
write(u) block_align
write(u) bits_per_sample

write(u) data
write(u) subchunk2_size

! sample payload
write(u) wav

close(u)

end subroutine emit_wav

end program acidwav
