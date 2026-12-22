function model = build_model(model)
% Build a sampled PID with back-calculation and a continuous DC motor plant.
arguments
    model (1,:) char = 'dc_motor_pid'
end
if bdIsLoaded(model)
    error('Motor:Loaded','Model %s is already loaded.',model);
end
load_system('simulink');
new_system(model);
ts=0.001; step=num2str(ts,17);
set_param(model,'SolverType','Fixed-step','Solver','ode4', ...
    'FixedStep','0.0001','StopTime','1.5','ReturnWorkspaceOutputs','on');
add('simulink/Sources/Step','ReferenceRise','Time','0.05','Before','0','After','80','SampleTime',step);
add('simulink/Sources/Step','ReferenceFall','Time','2','Before','0','After','0','SampleTime',step);
sumBlock('Reference','++');
sumBlock('Error','+-');
add('simulink/Discrete/Zero-Order Hold','SampleSpeed','SampleTime',step);
add('simulink/Discrete/Unit Delay','PreviousSpeed','SampleTime',step,'InitialCondition','0');
add('simulink/Discrete/Unit Delay','Integral','SampleTime',step,'InitialCondition','0');
gain('Proportional','0.5'); gain('Derivative','1'); % Kd/Ts = 1
sumBlock('SpeedChange','+-');
sumBlock('RawVoltage','++-');
add('simulink/Discontinuities/Saturation','VoltageLimit','UpperLimit','12','LowerLimit','-12');
sumBlock('SaturationError','+-');
gain('AntiWindup','20'); gain('IntegralGain','8');
sumBlock('IntegralRate','++'); gain('IntegrateStep',step);
sumBlock('NextIntegral','++');
add('simulink/Sources/Step','LoadTorque','Time','0.5','Before','0','After','0.02','SampleTime',step);
gain('Resistance','2'); gain('BackEMF','0.1'); sumBlock('Electrical','+--');
gain('InvInductance','20'); add('simulink/Continuous/Integrator','Current','InitialCondition','0');
gain('TorqueConstant','0.1'); gain('Friction','0.001'); sumBlock('Mechanical','+--');
gain('InvInertia','1000'); add('simulink/Continuous/Integrator','Speed','InitialCondition','0');
for name={'omega','voltage','current','reference','integral'}
    add('simulink/Sinks/To Workspace',['Log_' name{1}], ...
        'VariableName',name{1},'SaveFormat','Timeseries');
end
wires={
'ReferenceRise','Reference/1'; 'ReferenceFall','Reference/2';
'Reference','Error/1'; 'SampleSpeed','Error/2';
'Speed','SampleSpeed'; 'SampleSpeed','PreviousSpeed';
'SampleSpeed','SpeedChange/1'; 'PreviousSpeed','SpeedChange/2';
'SpeedChange','Derivative'; 'Error','Proportional';
'Proportional','RawVoltage/1'; 'Integral','RawVoltage/2'; 'Derivative','RawVoltage/3';
'RawVoltage','VoltageLimit'; 'VoltageLimit','SaturationError/1'; 'RawVoltage','SaturationError/2';
'SaturationError','AntiWindup'; 'Error','IntegralGain';
'IntegralGain','IntegralRate/1'; 'AntiWindup','IntegralRate/2'; 'IntegralRate','IntegrateStep';
'Integral','NextIntegral/1'; 'IntegrateStep','NextIntegral/2'; 'NextIntegral','Integral';
'VoltageLimit','Electrical/1'; 'Current','Resistance'; 'Resistance','Electrical/2';
'Speed','BackEMF'; 'BackEMF','Electrical/3'; 'Electrical','InvInductance'; 'InvInductance','Current';
'Current','TorqueConstant'; 'Speed','Friction'; 'TorqueConstant','Mechanical/1';
'Friction','Mechanical/2'; 'LoadTorque','Mechanical/3'; 'Mechanical','InvInertia'; 'InvInertia','Speed';
'Speed','Log_omega'; 'VoltageLimit','Log_voltage'; 'Current','Log_current';
'Reference','Log_reference'; 'Integral','Log_integral'};
for k=1:size(wires,1)
    dst=wires{k,2};
    if ~contains(dst,'/'), dst=[dst '/1']; end
    add_line(model,[wires{k,1} '/1'],dst,'autorouting','on');
end
try
    Simulink.BlockDiagram.arrangeSystem(model);
catch
    % Layout is optional.
end
    function add(lib,name,varargin)
        add_block(lib,[model '/' name],varargin{:});
    end
    function sumBlock(name,signs)
        add('simulink/Math Operations/Sum',name,'Inputs',signs);
    end
    function gain(name,value)
        add('simulink/Math Operations/Gain',name,'Gain',value);
    end
end
