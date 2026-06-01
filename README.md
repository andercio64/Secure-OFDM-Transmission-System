# End-to-End Secure Wireless Communication System using OFDM
[![MATLAB](https://img.shields.io/badge/MATLAB-R2020b%2B-blue.svg)](https://www.mathworks.com/products/matlab.html)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Signal Processing](https://img.shields.io/badge/Signal%20Processing-OFDM-orange.svg)]()

## Project Overview
This project presents the implementation of a complete, secure, and reliable wireless communication system in MATLAB [1]. It integrates multiple layers of security and advanced signal processing to ensure the confidential transmission of text messages through simulated noisy channels, including AWGN and multipath fading [1]. 

## Key Features
The system combines four major technological pillars [1, 2]:
* **Data Compression (LZ77):** Reduces message size dynamically using a sliding window dictionary encoding (255-byte window) [2, 3].
* **Cryptography (DES):** Secures the data using the 64-bit Data Encryption Standard (DES) operating in ECB mode [2, 3]. Custom wrappers (`DES_variable.m`) were developed to handle arbitrary message lengths and automatic padding [4].
* **Steganography (LSB):** Hides the encrypted message inside a cover RGB image using Least Significant Bit replacement, achieving high imperceptibility (PSNR > 66 dB) [2, 3, 5].
* **OFDM Modulation:** Implements Orthogonal Frequency-Division Multiplexing with channel coding (convolutional encoding + Viterbi decoding), matrix interleaving, and adaptive modulation schemes (such as BPSK and 64-QAM) [6, 7].

## System Architecture
The architecture is divided into three main segments [2, 6]:
1. **Security & Hiding Segment:** Takes a text input, compresses it, encrypts it with a 64-bit key, and embeds it into a BMP image [2].
2. **OFDM Transmission Segment:** Applies rate 1/2 convolutional encoding, 8x8 matrix interleaving, QAM/BPSK modulation, and IFFT processing with cyclic prefix addition [2, 6, 7]. The signal is then transmitted through a configurable channel model [6].
3. **Reception & Recovery Segment:** Reverses the process using OFDM demodulation, Viterbi decoding, steganography extraction, decryption, and decompression to accurately recover the original text [6].

## Performance & Results
* **Reliability:** Achieved 100% bit accuracy and successfully recovered the message without errors under ideal channel conditions (SNR = 30dB) [5].
* **Efficiency:** Demonstrated a 69.3% reduction in file size (3.26:1 compression ratio) via LZ77 [5].
* **Robustness:** Conducted extensive Bit Error Rate (BER) analysis comparing a 64-QAM configuration (512-point FFT, Rate 3/4) against a BPSK configuration (128-point FFT, Rate 1/2) under both ideal AWGN and multipath fading conditions [8-10].
* **Signal Analysis:** Analyzed OFDM spectral characteristics with a 15 kHz carrier spacing and successfully visualized 64-QAM constellations at the receiver [10].
<img width="325" height="283" alt="image" src="https://github.com/user-attachments/assets/9d7de5dd-767c-49c0-ba59-5d4de07cfa8f" />
<img width="616" height="288" alt="image" src="https://github.com/user-attachments/assets/c3f272b8-6030-43a0-b841-d0083577f3e9" />

## Implementation Details
* **Environment:** MATLAB [1].
* **Test Data:** A 508-character text file (`letra.txt`) containing the lyrics of "La Vaca Lola" [7, 11].
* **Cover Medium:** A 128x128 pixel BMP image (`LAND.bmp`) [7, 12].

## Credits & Acknowledgements
* **Author:** Ander Lopez Tierra [1].
* **Third-Party Modules:** The core LZ77 and DES algorithms were based on implementations by Samira Ebrahimi and Yue Wu (sourced from MATLAB Central File Exchange), respectively, and subsequently adapted for this architecture [4, 13].
* **AI Assistance:** Artificial Intelligence tools (Gemini and DeepSeek) were utilized to assist with architectural scaffolding, complex matrix debugging in subcarrier mapping, and code optimization [14].
