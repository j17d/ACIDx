module wav

use, intrinsic :: iso_fortran_env, only: real64, int32, int16
use precision, only: wp

implicit none (type, external)

private

public :: emit_wav, to_wav_samples, sample_rate

contains

pure function sample_rate(time) result(samp)
real(wp), intent(in) :: time(:)

integer(int32) :: samp
real(wp) :: tstep

tstep = time(2) - time(1)
samp = nint(1.0_real64 / tstep, kind=int32)

end function sample_rate

subroutine to_wav_samples(pressure, wav)
real(wp), intent(inout) :: pressure(:)
integer(int16), intent(out) :: wav(:)

real(wp) :: mean
mean = sum(pressure) / real(size(pressure), kind=wp)
pressure = pressure - mean

! assumes a nonzero peak: constant input gives a zero peak here and is
! unhandled (division by zero). No caller produces constant pressure yet.
pressure = pressure / maxval(abs(pressure))
wav = int(32767.0_real64 * pressure, kind=int16)

end subroutine to_wav_samples

subroutine emit_wav(outname, samp, wav, stream)
character(*), intent(in) :: outname
integer(int32), intent(in) :: samp
integer(int16), intent(in) :: wav(:)
logical, intent(in) :: stream

integer :: u, ios
integer(int16) :: audio_format, num_channels, block_align, bits_per_sample
integer(int32) :: subchunk1_size, byte_rate, subchunk2_size, chunk_size
character(len=4) :: riff, wave, fmt, data

riff = "RIFF"
wave = "WAVE"
fmt = "fmt "
data = "data"

audio_format = 1_int16
num_channels = 1_int16
bits_per_sample = 16_int16
block_align = 2_int16
subchunk1_size = 16_int32
byte_rate = samp * int(block_align, int32)
subchunk2_size = int(size(wav), int32) * int(block_align, int32)
chunk_size = 36_int32 + subchunk2_size

if (stream) then
  open(newunit=u, file="/dev/stdout", form="unformatted", access="stream", &
       status="old", action="write", iostat=ios)
else
  open(newunit=u, file=outname, form="unformatted", access="stream", &
       status="replace", action="write", iostat=ios)
end if

if (ios /= 0) stop "could not open wav file"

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
write(u) wav
close(u)

end subroutine emit_wav

end module wav
