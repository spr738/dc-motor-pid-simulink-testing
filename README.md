# DC motor PID and automated testing

A requirements-based model-in-the-loop study of a DC motor. The plant models armature current and angular speed. The sampled PID includes voltage saturation and back-calculation anti-windup.

## Run
With MATLAB and Simulink, run `run_tests` from the repository root. The tests construct the model in memory, apply scenarios and check tracking, voltage, disturbance recovery and integral bounds. Run `addpath('matlab'); build_demo` to save and inspect the generated SLX model in build/.

An independent Python RK4 reference is also available.

```sh
python -m unittest discover -s reference -v
```

## Model
The electrical equation is L di/dt = V - Ri - Ke omega. The mechanical equation is J d omega/dt = Kt i - b omega - load. The controller samples speed every 1 ms and uses derivative on measurement. Parameters and scenarios are recorded in the model builder and reference script.

See [requirements](requirements.md) for acceptance criteria. The GitHub workflow runs Python and MATLAB/Simulink tests. MATLAB licensing and the Simulink product must be available to the runner.

The Python reference can be run independently. Simulink execution requires a licensed installation and has not been verified in this environment.

## Validation status
Both Python reference tests passed after tuning the plant inertia to 0.001 kg m^2. Simulink tests and model generation remain unverified locally because MATLAB batch startup failed with a filesystem inconsistency.
