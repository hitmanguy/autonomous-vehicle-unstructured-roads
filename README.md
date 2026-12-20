# Autonomous Vehicle Navigation on Unstructured Roads

![MATLAB / Simulink](https://img.shields.io/badge/MATLAB%20%2F%20Simulink-R2024b%2B-0076A8.svg)
![Perception](https://img.shields.io/badge/Perception-YOLOv8s%20%2B%20SAHI%20%2B%20DeepLab%20v3%2B-FF6B00.svg)
![Verification](https://img.shields.io/badge/Closed--Loop-15%2F15%20Scenarios%20Verified-2EA44F.svg)
![Standards](https://img.shields.io/badge/Benchmarks-Euro%20NCAP%202023-6F42C1.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

A closed-loop MATLAB and Simulink autonomous driving stack built for roads without reliable lane markings, signage, or formal traffic discipline. It combines fine-tuned Indian-road perception, camera-radar IMM sensor fusion, non-lane-conditioned multi-modal trajectory forecasting, Stateflow/Frenet motion planning, and Pure Pursuit / MPC vehicle control across 15 simulated scenarios.

*(Developed for Smart India Hackathon 2026, Problem Statement 26037, MathWorks Smart Vehicles track.)*

<p align="center">
  <a href="https://youtu.be/HHmXW3UUN4w">
    <img src="https://img.youtube.com/vi/HHmXW3UUN4w/hqdefault.jpg" alt="Watch the Autonomous Vehicle Simulation Demo on YouTube" width="460">
  </a>
  <br>
  <sub><b>Watch the demo video:</b> <a href="https://youtu.be/HHmXW3UUN4w">youtu.be/HHmXW3UUN4w</a></sub>
</p>

---

## Key Benchmarks

| Subsystem / Metric | Result | Notes |
| :--- | :--- | :--- |
| **Object Detection (`YOLOv8s`)** | **`0.78 mAP50`** (DriveIndia val.) | Fine-tuned on IDD, DriveIndia, and RDD2022 (approx. 60k images, 18 classes); approx. `45 ms/frame` in MATLAB via ONNX |
| **Small-Object Sliced Inference (`SAHI`)** | **`17% -> 47%`** recall (`16-32 px`) | Evaluated on 1,127 IDD frames; runs as a `5 Hz` Simulink loop at approx. `84 ms/pass` |
| **Drivable Surface (`DeepLab v3+`)** | **`88.6% IoU`** (IDD Lite) | Segments unmarked and unpaved road boundaries without relying on lane lines |
| **Closed-Loop Collision Rate** | **`0 / 15` (`0.0%`)** | Verified in MATLAB R2025b across 11 Indian road edge cases + 4 Euro NCAP 2023 protocols |
| **Lane & Road Legality** | **`0.0%`** oncoming / curb violation | Strict oriented-bounding-box and corridor checks across all 15 scenarios |
| **Ride Comfort & Stability** | **`< 0.80 m/s^2`** lat. accel, **`< 0.25 rad/s`** yaw | Well below `4.0 m/s^2` / `0.60 rad/s` limits; `0.0 s` unjustified standstill |

---

## Visual Results

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Perception/C3_detector_v1/c3_matlab_2x2.png" alt="Fine-tuned YOLOv8s detections on Indian roads in MATLAB" width="100%">
      <br><sub><b>Perception (MATLAB + ONNX):</b> Fine-tuned YOLOv8s detecting autorickshaws, motorcycles, animals, trucks, and tractors.</sub>
    </td>
    <td align="center" width="50%">
      <img src="Perception/sahi/results/B3_example_ff_vs_sahi.jpg" alt="SAHI sliced inference vs full-frame detection" width="100%">
      <br><sub><b>SAHI Small-Object Pass:</b> Cyan boxes caught only by sliced inference (<code>+16</code> distant road users in one frame).</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="Sensor_fusion/c3_vision_radar_bev_fusion.png" alt="Camera 2D-to-3D projection and radar BEV fusion" width="100%">
      <br><sub><b>Vision-Radar BEV Fusion:</b> Pinhole 3D grounding paired with Hungarian-associated radar Doppler tracks.</sub>
    </td>
    <td align="center" width="50%">
      <img src="Trajectory/trajectory_prediction_benchmark_results.png" alt="MotionFormer and IMM-GMM trajectory forecasting dashboard" width="100%">
      <br><sub><b>Multi-Modal Trajectory Prediction:</b> Non-lane GMM ellipses, causal pothole evasion, dynamic costmap, and 3.0 s ADE comparison.</sub>
    </td>
  </tr>
</table>

---

## Closed-Loop Architecture

```mermaid
flowchart TD
    S["Sensors<br/>Camera · 77 GHz Radar · LiDAR · GNSS/IMU"] --> P["Perception<br/>YOLOv8s (ONNX) · SAHI (5 Hz) · DeepLab v3+"]
    P --> F["Sensor Fusion & Tracking<br/>Information Matrix · Hungarian / Mahalanobis<br/>Semantic IMM (CV / CTRV / CA / Stop)"]
    F --> T["Trajectory Prediction<br/>MotionFormer + IMM-GMM<br/>(3.0 s multi-modal horizon)"]
    T --> D["Planning & Decision Logic<br/>Stateflow (CRUISE / SLOW_DOWN / STOP / REROUTE)<br/>Hybrid A* · Quintic Frenet Replanner (10 Hz)"]
    D --> C["Vehicle Dynamics & Control<br/>Pure Pursuit / MPC (50 Hz)"]
    C --> A["Steering · Throttle · Brake"]
    A -. "closed-loop replan trigger" .-> D
```

---

## Quick Start

Full toolbox requirements and step-by-step instructions are in [`how_to_run.md`](how_to_run.md).

```matlab
% 1. Add all modules to the MATLAB path (case-safe across Windows/Linux/macOS)
startup

% 2. Run the full 15-scenario headless closed-loop verification suite
report = verify_closed_loop_trajectories('pp');    % or 'mpc'

% 3. Interactive 2D animated simulation with BEV HUD and sensor cones
run_instruction('GAUNTLET', 'pp', 'animate')
run_instruction('WRONGWAY', 'pp', 'animate')
run_instruction('SCHOOLZONE', 'pp', 'animate')

% 4. Full perception + fusion + prediction closed-loop mode
run_instruction('CPNCO', 'pp', 'stack')

% 5. 3D Unreal Engine co-simulation (records unreal_simulation_video.mp4)
run_instruction('CPNCO', 'pp', '3d')
```

> Requires **MATLAB R2024b+** with Automated Driving, Navigation, Sensor Fusion & Tracking, Deep Learning, Computer Vision, Optimization, Statistics & ML, and MPC toolboxes (plus Vehicle Dynamics Blockset / Simulink 3D Animation for `'3d'` mode).

---

## 15-Scenario Verification Suite

<details>
<summary><b>View all 11 Indian mixed-traffic scenarios and 4 Euro NCAP 2023 protocols</b></summary>
<br>

### Indian Unstructured Traffic Scenarios

| Keyword | Scenario | Actors | Core Challenge |
| :--- | :--- | ---: | :--- |
| `'GAUNTLET'` | The Gauntlet (Multi-Threat) | 8 | Slow rickshaw following, construction detour, then jaywalker AEB yield |
| `'WRONGWAY'` | Wrong-Way Head-On | 5 | Head-on tempo in ego lane; lateral evasion and clean return |
| `'SCHOOLZONE'` | School Zone Crossing | 6 | Stopped bus occluding 3 darting children; sequential AEB |
| `'BUSSTOP'` | Bus Stop Multi-Threat | 5 | Stopping city bus, alighting passenger, overtaking motorcycle |
| `'VENDORCART'` | Vendor Handcart Swerve | 5 | Handcart swerving into lane against oncoming bus |
| `'POTHOLE'` | Pothole-Forced Detour | 5 | Road defect forcing smooth quintic detour with zero oncoming intrusion |
| `'CONGESTION'` | Dense Traffic Queue | 7 | Creeping queue with filtering bicycle; stable ACC following |
| `'CATTLE'` | Stray Cattle Cluster | 5 | Wandering and stationary cows in corridor; yield and avoidance |
| `'JAYWALK'` | Mid-Block Jaywalker | 5 | Sudden pedestrian crossing from behind parked vehicle |
| `'AUTOCUTIN'` | Auto-Rickshaw Cut-In | 3 | Aggressive three-wheeler cut-in; deceleration and gap recovery |
| `'TWOWHEELER'` | Two-Wheeler Lane Filter | 3 | High-speed motorcycle lane-splitting; lateral buffering |

### Euro NCAP 2023 Protocols

| Keyword | Protocol Description |
| :--- | :--- |
| `'CPNCO'` | Car-to-Pedestrian Nearside Child Obstructed by parked vehicles |
| `'CPTA'` | Car-to-Pedestrian Turning Adult at urban intersection |
| `'CCFTAP'` | Car-to-Car Front Turn Across Path intersection conflict |
| `'CCCSCP'` | Car-to-Car Straight Crossing Path perpendicular conflict |

</details>

---

## Repository Layout

```text
main/                      Closed-loop stack orchestrator (AutonomousAVStack.m, run_instruction.m)
Perception/                YOLOv8s ONNX/MAT detector, SAHI sliced inference, 3D projection, DeepLab docs
Sensor_fusion/             Camera-radar Information Matrix fusion and Semantic IMM tracking
Trajectory/                MotionFormer ONNX/PyTorch weights and multi-modal GMM prediction
Path_planning_decision/    Dynamic costmaps, Hybrid A*, Stateflow behavior logic, planning visuals
Vehicle_dynamics/          Quintic Frenet replanner (10 Hz) and Pure Pursuit / MPC controller (50 Hz)
Simulink_Simulation/       Simulink closed-loop models
scenarios/                 15 OpenSCENARIO (.xosc) / MATLAB scenarios + verify_closed_loop_trajectories.m
startup.m                  Cross-platform MATLAB path initializer
how_to_run.md              Detailed toolbox list, verification criteria, and run modes
```

---

## Known Limitations

- **Simulation only:** Validated in MATLAB/Simulink and Unreal Engine co-simulation, not on physical vehicle hardware.
- **Rare classes & taxonomy:** Pushcarts and emergency vehicles have limited training data, and animals are not yet split by species.
- **Camera calibration:** Uses placeholder intrinsics pending final simulation camera alignment.
- **Pothole confirmation:** Camera-based pothole detections are treated as candidates; LiDAR ground-curvature fusion for graded obstacle cost remains in progress.

## License

Released under the [MIT License](LICENSE). Copyright (c) 2026 Sahil Chauhan and contributors.
