clc,clear,close all
load('LONOData.mat')

charFreq{1} = [20;8];
charFreq{2} = [20;8.5];

IMFs = WBEMD(t,Disp,0,40,charFreq,'numFreq',200);
%%
figure
subplot(3,2,1)
plot(t,Disp(:,1),'k')

subplot(3,2,2)
plot(t,Disp(:,2),'k')

subplot(3,2,3)
plot(t,IMFs{1}(:,1),'k')

subplot(3,2,4)
plot(t,IMFs{1}(:,2),'k')

subplot(3,2,5)
plot(t,IMFs{2}(:,1),'k')

subplot(3,2,6)
plot(t,IMFs{2}(:,2),'k')

