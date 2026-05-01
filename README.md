# Wavelet-Bounded Empirical Mode Decomposition (WBEMD)
The official implementation of Wavelet-Bounded Empirical Mode Decomposition for robust signal processing in nonlinear structural dynamics. Developed by the Moore Dynamics and Analytics Laboratory (MoDAL) at the Georgia Institute of Technology.

WBEMD is a high-fidelity signal decomposition framework designed specifically for Nonlinear Structural Dynamics and System Identification. It solves the "Mode Mixing" problem inherent in standard EMD by using wavelet-bounded masking signals to isolate closely spaced modes with high spectral precision and phase accuracy.

If you use this code in your research, please cite the following articles:

[1] K.J. Moore, M. Kurt, M. Eriten, D.M. McFarland, L.A. Bergman, A.F. Vakakis, "Wavelet-Bounded Empirical Mode Decomposition for Measured Time Series Analysis," Mechanical Systems and Signal Processing, 99:14-29, 2018. https://doi.org/10.1016/j.ymssp.2017.06.005

[2] K.J. Moore, M. Kurt, M. Eriten, D.M. McFarland, L.A. Bergman, A.F. Vakakis, "Wavelet-Bounded Empirical Mode Decomposition for Vibro-Impact Analysis," Nonlinear Dynamics, 93(3):1559-1577, 2018. https://doi.org/10.1007/s11071-018-4276-0

# Installation
1. Clone the Repository:
```Bash
git clone https://github.com/MoDAL-Lab/WBEMD.git
```

2. Add to Path: Open MATLAB and add the WBEMD folder (and subfolders) to your path.

3. **Requirements:** MATLAB (R2024a or newer recommended).

* Signal Processing Toolbox.

* Global Optimization Toolbox.

# Contact
**Keegan J. Moore, PhD**  
Associate Professor  
Moore Dynamics and Analytics Laboratory (MoDAL)  
Georgia Institute of Technology  
[kmoore@gatech.edu](mailto:kmoore@gatech.edu)  
[MoDAL Website](https://modal.ae.gatech.edu/)
