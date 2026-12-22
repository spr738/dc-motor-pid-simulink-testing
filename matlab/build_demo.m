root=fileparts(fileparts(mfilename('fullpath')));
model=build_model('dc_motor_pid_demo');
out=fullfile(root,'build');
if ~exist(out,'dir'), mkdir(out); end
save_system(model,fullfile(out,[model '.slx']));
open_system(model);
