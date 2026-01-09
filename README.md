# FMCW Radar Simulation

A MATLAB implementation of Frequency Modulated Continuous Wave (FMCW) radar simulation with range and Doppler processing, including CFAR (Constant False Alarm Rate) detection.

## Features

- **FMCW Signal Generation**: Generate realistic transmitted and received radar signals
- **Range Processing**: 1D FFT for range estimation
- **Doppler Processing**: 2D FFT for velocity estimation (Range-Doppler Map)
- **CFAR Detection**: 2D Cell Averaging CFAR for target detection
- **Visualization**: Range profiles, Range-Doppler maps, and detection overlays

## Quick Start

1. Open MATLAB and navigate to the project directory
2. Run the main script:
   ```matlab
   main
   ```

## Project Structure

```
fmcw_radar_sim/
├── main.m                          # Main simulation script
├── config/
│   ├── radar_params.m              # Radar system parameters
│   └── target_params.m             # Target scenario definition
├── signal_generation/
│   ├── generate_fmcw_signal.m      # Generate TX signal
│   ├── generate_received_signal.m  # Simulate RX with targets
│   └── add_noise.m                 # Add AWGN to signal
├── processing/
│   ├── range_processing.m          # 1D FFT range processing
│   ├── doppler_processing.m        # 2D FFT Doppler processing
│   └── apply_window.m              # Window functions
├── detection/
│   ├── cfar_2d.m                   # 2D CA-CFAR implementation
│   ├── calculate_threshold.m       # CFAR threshold calculation
│   └── extract_detections.m        # Extract target parameters
├── visualization/
│   ├── plot_range_profile.m        # Plot range FFT result
│   ├── plot_range_doppler_map.m    # Plot RDM heatmap
│   └── plot_detections.m           # Overlay detections on RDM
└── utils/
    ├── range_from_fft.m            # Convert FFT bin to range
    ├── velocity_from_fft.m         # Convert FFT bin to velocity
    └── db_conversion.m             # Power to dB conversion
```

## Default Parameters

- **Carrier Frequency**: 77 GHz
- **Bandwidth**: 150 MHz
- **Chirp Duration**: 7.33 μs
- **Range Resolution**: ~1 m
- **Number of Chirps**: 128
- **Samples per Chirp**: 512

## Default Targets

- Target 1: Range = 50 m, Velocity = 20 m/s
- Target 2: Range = 100 m, Velocity = -15 m/s
- Target 3: Range = 150 m, Velocity = 5 m/s

## Customization

### Modify Radar Parameters

Edit `config/radar_params.m` to change:
- Carrier frequency
- Bandwidth
- Chirp duration
- Number of chirps/samples

### Modify Target Scenario

Edit `config/target_params.m` to add/remove targets or change their parameters.

### Adjust CFAR Parameters

In `main.m`, modify the `cfar_params` structure:
- `train_range`, `train_doppler`: Number of training cells
- `guard_range`, `guard_doppler`: Number of guard cells
- `Pfa`: Probability of false alarm

## Output

The simulation generates:
1. **Range Profile Plot**: FFT magnitude vs range for a single chirp
2. **Range-Doppler Map**: 2D heatmap showing range vs velocity
3. **Detection Overlay**: Markers on RDM showing detected targets
4. **Console Output**: Detection results with range, velocity, and SNR

## Success Criteria

- Detects all 3 targets within ±5% range accuracy
- Estimates velocity within ±2 m/s
- Minimal false alarms with proper CFAR tuning

