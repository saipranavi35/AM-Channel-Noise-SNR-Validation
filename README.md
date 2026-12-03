# Channel Noise & SINAD Validation of AM Systems

Hardware-to-software validation of Amplitude Modulation (AM) and envelope detection under additive channel noise, comparing physical measurements on the **Emona Telecoms-Trainer 101 (ETT-101)** with a discrete-time **MATLAB** simulation.

## Overview
- **Transmitter:** $2\text{ kHz}$ sinusoidal message modulating a $100\text{ kHz}$ carrier across under- ($m = 0.65$), critical ($m = 1.00$), and over-modulation ($m = 1.50$) regimes.
- **Channel:** Additive White Gaussian Noise (AWGN) evaluated at three relative noise levels ($-20\text{ dB}$, $-6\text{ dB}$, and $0\text{ dB}$).
- **Receiver:** Half-wave rectifier followed by an RC low-pass filter (envelope detector).

## Key Findings & Validation Results

| Modulation Regime | Modulation Index ($m$) | Power Efficiency ($\eta$) | $-20\text{ dB}$ Noise SINAD | $-6\text{ dB}$ Noise SINAD | $0\text{ dB}$ Noise SINAD | Demodulation Behavior |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Under-Modulation** | $0.65$ | $17.4\%$ | $9.5\text{ dB}$ | $6.7\text{ dB}$ | $1.8\text{ dB}$ | Distortion-free, lower message power |
| **Critical Modulation** | $1.00$ | $33.3\%$ | **$12.2\text{ dB}$** | **$9.0\text{ dB}$** | $4.1\text{ dB}$ | **Optimal SINAD & max undistorted efficiency** |
| **Over-Modulation** | $1.50$ | N/A ($m > 1$) | $8.8\text{ dB}$ | $7.7\text{ dB}$ | $4.6\text{ dB}$ | Phase-reversal & double-hump harmonic distortion |

## Simulation Outputs
### Recovered Message Fidelity (SINAD)
![Output SINAD Validation](AM-Channel-Noise-SNR-Validation/Output%20SINAD%20Validation.png)

## Repository Files
- `comm.m` — Discrete-time MATLAB simulation of the AM modulator, AWGN channel, RC envelope detector, and SINAD analyzer.
- `Communication Final.pdf` — Hardware lab report with Digital Storage Oscilloscope (DSO) captures from the Emona ETT-101.
