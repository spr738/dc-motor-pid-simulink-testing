function tests=test_motor
tests=functiontests(localfunctions);
end
function setupOnce(tc)
root=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'matlab'));
[~,suffix]=fileparts(tempname);
name=['motor_' suffix];
tc.TestData.model=build_model(name);
end
function teardownOnce(tc)
close_system(tc.TestData.model,0);
end
function testNominalAndLoad(tc)
out=runCase(tc.TestData.model,80,80,2,0.02);
w=out.get('omega'); u=out.get('voltage');
verifyLessThan(tc,abs(w.Data(end)-80),2);
verifyLessThanOrEqual(tc,max(abs(u.Data)),12+1e-9);
before=interp1(w.Time,w.Data,0.49,'linear');
dip=min(w.Data(w.Time>=0.5 & w.Time<=0.8));
verifyLessThan(tc,before-dip,15);
end
function testSaturationAndRecovery(tc)
out=runCase(tc.TestData.model,300,40,0.45,0);
w=out.get('omega'); u=out.get('voltage'); i=out.get('integral');
verifyTrue(tc,any(abs(u.Data)>=12-1e-9));
verifyLessThan(tc,abs(w.Data(end)-40),2);
verifyLessThan(tc,max(abs(i.Data)),100);
end
function out=runCase(model,target,final,release,load)
in=Simulink.SimulationInput(model);
in=in.setBlockParameter([model '/ReferenceRise'],'After',num2str(target));
in=in.setBlockParameter([model '/ReferenceFall'],'Time',num2str(release));
in=in.setBlockParameter([model '/ReferenceFall'],'After',num2str(final-target));
in=in.setBlockParameter([model '/LoadTorque'],'After',num2str(load));
out=sim(in);
end
