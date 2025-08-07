# Android Mobile Application for ECG Beat Classification using SVM

This project implements a low-cost, real-time ECG beat classification system using Arduino Uno, HC-05 Bluetooth module, Android mobile app built using MIT App Inventor

---

##  Overview

The system classifies ECG heartbeats as **normal** or **abnormal** and displays results on a smartphone. It is ideal for educational use or basic monitoring systems.

### Components:
- **MATLAB**: Generates ECG signals, extracts morphological features, and classifies beats.
- **Arduino Uno**: Receives classification results from MATLAB and transmits them via Bluetooth.
- **Mobile App**: Plots ECG signals and displays beat-wise classification.

---

## System Architecture

1. **Signal Generation** in MATLAB from MIT-BIH Arrhythmia Database (downsampled to 250 Hz).
2. **QRS Detection & Feature Extraction** using Pan-Tompkins algorithm.
3. **Beat Classification** using pre-trained Support Vector Machine (SVM).
4. **Communication** via Serial from MATLAB → Arduino → HC-05 → Mobile App.
5. **Visualization** on Android app showing ECG plots and classification results.

---

## Output

### Circuit Setup  
<img src="https://github.com/user-attachments/assets/e7d4b30c-51a0-482d-8c06-c48cdbfa94db" alt="Circuit Setup" width="400"/>

### App Interface  
<img src="https://github.com/user-attachments/assets/3a5c8011-04cb-434f-8588-40139f8bea52" alt="App Interface" width="250"/>

### Classification Result  
<img src="https://github.com/user-attachments/assets/37e972b7-72ef-4e34-889d-c810843ec3a0" alt="Classification Result" width="250"/>


---

