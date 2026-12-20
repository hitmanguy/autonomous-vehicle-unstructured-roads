% STARTUP Automatically adds modular project directories to MATLAB path
% Autonomous Vehicle Navigation on Unstructured Roads
projectDir = fileparts(mfilename('fullpath'));
if isempty(projectDir), projectDir = pwd; end

% Core Architecture Paths (case-matched for cross-platform compatibility)
addpath(fullfile(projectDir, 'main'));
addpath(fullfile(projectDir, 'Vehicle_dynamics'));
addpath(fullfile(projectDir, 'scenarios'));
addpath(fullfile(projectDir, 'scenarios', 'matlab'));
addpath(fullfile(projectDir, 'scenarios', 'maps_xodr'));
addpath(fullfile(projectDir, 'scenarios', 'verification'));
addpath(fullfile(projectDir, 'Perception'));
addpath(fullfile(projectDir, 'Perception', 'sahi'));
addpath(fullfile(projectDir, 'Perception', 'sahi', 'simulink'));
addpath(fullfile(projectDir, 'Perception', 'C3_detector_v1'));
addpath(fullfile(projectDir, 'Sensor_fusion'));
addpath(fullfile(projectDir, 'Trajectory'));
addpath(fullfile(projectDir, 'Path_planning_decision'));

fprintf('\n========================================================================\n');
fprintf('  Autonomous Vehicle Navigation on Unstructured Roads\n');
fprintf('  MATLAB Path configured across perception, planning & control modules.\n');
fprintf('========================================================================\n');
fprintf('  [1] Run All 15 Trajectory Verification Tests (Headless):\n');
fprintf('      >> report = verify_closed_loop_trajectories(''pp'');\n\n');
fprintf('  [2] Run Interactive 2D Animated Scenario (BEV HUD + Sensor Cones):\n');
fprintf('      >> run_instruction(''GAUNTLET'', ''pp'', ''animate'');\n\n');
fprintf('  [3] Run 3D Unreal Engine Co-Simulation (Record Full HD Video):\n');
fprintf('      >> run_instruction(''CPNCO'', ''pp'', ''3d'');\n\n');
fprintf('  [4] Run Full Perception Stack (YOLOv8s + IMM Fusion + GMM):\n');
fprintf('      >> run_instruction(''CPNCO'', ''pp'', ''stack'');\n');
fprintf('========================================================================\n\n');
