# Audio Equalizer

A MATLAB project for interactive multiband audio equalization. The program splits audio into frequency bands, applies user-selected gains in dB and combines the filtered bands into an output signal.

## Features

- Eight-band preset or custom configuration with 4–12 bands.
- FIR filters with Hamming, Hanning or Blackman windows.
- IIR filters with Butterworth, Chebyshev Type I or Chebyshev Type II designs.
- Adjustable filter order and output sampling rate.
- Audio playback, WAV export and time/frequency-domain plots.
- Filter response plots, Welch power spectral density and spectrograms.

## Requirements

- MATLAB
- Signal Processing Toolbox for functions such as `resample`, `freqz`, `pwelch` and `spectrogram`.

## Run

1. Open the Equalizer folder in MATLAB and set it as the Current Folder.
2. Run `main` in the Command Window.
3. Enter an audio filename including its extension. The input sampling rate must exceed 40 kHz.
4. Choose preset or custom mode, enter each band’s gain in dB, then choose the output sampling rate, filter order and design method.
5. The script plays the processed audio and saves `equalized_output.wav` in the current folder. Running it again overwrites that file.

For example, use `sample-48000hz.wav` as the input. A gain of 0 dB leaves a band at unity gain, while positive and negative values boost and reduce it respectively. Check the output level when boosting bands to avoid clipping.

## Preset bands

The preset uses boundaries at 0, 200, 500, 1000, 2000, 4000, 6000, 10000 and 20000 Hz. Custom mode accepts increasing boundaries up to 20000 Hz.

## Project files

| File | Purpose |
| --- | --- |
| `main.m` | Interactive equalizer, analysis and audio export |
| `design_band_filter.m` | Unified FIR/IIR design interface |
| `fir_filter_bank.m` | Window-based FIR filter design |
| `iir_filter_bank.m` | Analog prototype and bilinear-transform IIR design |
| `plot_filter.m` | Magnitude, phase, impulse, step and pole-zero plots |
| `compareSamplingRates.m` | Standalone helper for comparing sampling rates |
| `*.wav` | Audio inputs and saved output |
| `*.mat` | Included coefficient data files |

## Notes

The main script also creates half-rate and 4×-rate signals for comparison. Its current plots compare the original and selected output rates, while `compareSamplingRates` can be called separately. High-order IIR filters can be numerically sensitive. Start with a modest order and inspect the response plots.
