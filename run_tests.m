root=fileparts(mfilename('fullpath'));
addpath(fullfile(root,'matlab'));
results=runtests(fullfile(root,'tests'));
disp(table(results));
assertSuccess(results);
