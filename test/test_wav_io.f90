program test_wav_io

use, intrinsic :: iso_fortran_env, only: int16, int32
use precision, only: wp
use examine, only: exam, summary
use wav_io, only: to_wav_samples, sample_rate, emit_wav

implicit none (type, external)

real(wp) :: pressure(4), time(4)
integer(int16) :: wav(4)
integer(int16) :: in_wav(5), out_wav(5)
integer(int32) :: samp
character(len=4) :: r_riff, r_wave, r_fmt, r_data
integer(int32) :: r_chunk_size, r_subchunk1_size, r_samp
integer(int32) :: r_byte_rate, r_subchunk2_size
integer(int16) :: r_audio_format, r_num_channels
integer(int16) :: r_block_align, r_bits_per_sample
integer :: u, ios, i, fsize
character(len=64) :: msg
character(len=*), parameter :: scratch = "test_wav_io_scratch.wav"

time = [0.0_wp, 0.01_wp, 0.02_wp, 0.03_wp]

call exam(int(sample_rate(time)), 100, "sample_rate 100Hz")

pressure = [-1.0_wp, 0.0_wp, 1.0_wp, 0.0_wp]

call to_wav_samples(pressure, wav)

call exam(int(wav(3)), 32767, "to_wav_samples peak")
call exam(int(wav(1)), -32767, "to_wav_samples trough")
call exam(int(wav(2)), 0, "to_wav_samples mean")

samp = sample_rate(time)
in_wav = [-32767_int16, -12345_int16, 0_int16, 12345_int16, 32767_int16]
call emit_wav(scratch, samp, in_wav, .false.)

open(newunit=u, file=scratch, form="unformatted", access="stream", &
  status="old", action="read", iostat=ios)
call exam(ios == 0, "emit_wav scratch file opens")
inquire(unit=u, size=fsize)
call exam(fsize, 54, "emit_wav file size is 44-byte header + samples")
read(u) r_riff
read(u) r_chunk_size
read(u) r_wave
read(u) r_fmt
read(u) r_subchunk1_size
read(u) r_audio_format
read(u) r_num_channels
read(u) r_samp
read(u) r_byte_rate
read(u) r_block_align
read(u) r_bits_per_sample
read(u) r_data
read(u) r_subchunk2_size
read(u) out_wav
close(u, status="delete")

call exam(r_riff, "RIFF", "emit_wav RIFF tag")
call exam(int(r_chunk_size), 46, "emit_wav chunk size 36+data")
call exam(r_wave, "WAVE", "emit_wav WAVE tag")
call exam(r_fmt, "fmt ", "emit_wav fmt tag")
call exam(int(r_subchunk1_size), 16, "emit_wav subchunk1 size")
call exam(int(r_audio_format), 1, "emit_wav PCM audio format")
call exam(int(r_num_channels), 1, "emit_wav mono channels")
call exam(int(r_samp), 100, "emit_wav sample rate")
call exam(int(r_byte_rate), 200, "emit_wav byte rate rate*channels*bits/8")
call exam(int(r_block_align), 2, "emit_wav block align channels*bits/8")
call exam(int(r_bits_per_sample), 16, "emit_wav bits per sample")
call exam(r_data, "data", "emit_wav data tag")
call exam(int(r_subchunk2_size), 10, "emit_wav data size samples*2")
do i=1,size(in_wav)
  write(msg, "(a,1x,i0)") "emit_wav sample round-trip", i
  call exam(int(out_wav(i)), int(in_wav(i)), trim(msg))
end do

call summary()

end program test_wav_io
