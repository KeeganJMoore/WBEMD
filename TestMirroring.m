clc,clear,close all

t = (0:1e-3:20)';

w1 = 2*pi*11;
w2 = 2*pi*21;

y11 = 0.75*sin(w1*t);
y12 = 1.5*sin(w2*t);

y21 = 0.8*sin(w1*t);
y22 = -0.8*sin(w2*t);

y31 = 0.6*sin(w1*t);
y32 = 0.4*sin(w2*t);

y(:,1) = y11+y12;
y(:,2) = y21+y22;
y(:,3) = y31+y32;

% y = y + 1e-8 * randn(size(y));

charFreq{1} = [21;11];
charFreq{2} = [21;11];
charFreq{3} = [21;11];

Mirror.On = 0;
Mirror.FMirror{1} = [21;11];
Mirror.FMirror{2} = [21;11];
Mirror.FMirror{3} = [21;11];
Mirror.Chop1{1} = [0.2;0.2];
Mirror.Chop1{2} = [0.2;0.2];
Mirror.Chop1{3} = [0.2;0.2];
Mirror.Chop2{1} = [0.2;0.2];
Mirror.Chop2{2} = [0.2;0.2];
Mirror.Chop2{3} = [0.2;0.2];
Mirror.Ini{1} = [0;1];
Mirror.Ini{2} = [0;1];
Mirror.Ini{3} = [0;1];
Mirror.Fin{1} = [0;0];
Mirror.Fin{2} = [1;0];
Mirror.Fin{3} = [0;1];
IMFs = WBEMD(t,y,5,30,charFreq,"Mirror",Mirror);
%%
figure
subplot(3,2,1)
plot(t,y12,'k',t,IMFs{1}(:,1),'r')

subplot(3,2,2)
plot(t,y11,'k',t,IMFs{1}(:,2),'r')

subplot(3,2,3)
plot(t,y22,'k',t,IMFs{2}(:,1),'r')

subplot(3,2,4)
plot(t,y21,'k',t,IMFs{2}(:,2),'r')

subplot(3,2,5)
plot(t,y32,'k',t,IMFs{3}(:,1),'r')

subplot(3,2,6)
plot(t,y31,'k',t,IMFs{3}(:,2),'r')