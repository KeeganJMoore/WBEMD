function IMF = WBEMD(time,signal,minFreq,maxFreq,charFreq,options)
% WBEMD: Extract monochromatic IMFs from provided time-series.
%
% Required Inputs
% ---------------------------------------------
% time - Time vector
% signal - Column vector or matrix where each column represents
%          one signal.
% minFreq - Minimum frequency computed in the wavelet transform.
% maxFreq - Maximum frequency computed in the wavelet transform.
% charFreq – A cell that represents the characteristic frequencies
%            of each signal that is being analyzed. Thus, if x is
%            a p by 2 matrix (two signals are being analyzed)
%            then Freq.FChar would be defined as
%
%            charFreq{1} = [Fn;Fn-1;...;F2;F1];
%            charFreq{2} = [Gm;Gm-1;...;G2;G1];
%
%            where Fn,...,F1 and Gm,...,G1 are the characteristic
%            time scales of the first and second time signals,
%            respectively, and m and n are integers and can have
%            different values.
%
% Optional Inputs (Uses Name-value format)
% ---------------------------------------------
% numFreq - The number of sample points contained in the interval
%           [minFreq maxFreq]. The default value is 100, but
%           better resolution in the frequency domain can be
%           obtained by increasing this number.
%
% motherWaveletFreq - The frequency of the mother wavelet.
%                     The default value is 2.
%
% MaskSig - Indicates whether the masking signal is constructed
%           using a sine function or a cosine function. If the value
%           is 1, then a sine is used. If the value is 2, then
%           a cosine is used. The default value is 1.
%
% Advanced Inputs
% ---------------------------------------------
% Mirroring is an advanced technique for minimizing end effects in the extracted IMFs.
% The inputs are dense and you should reach out to Prof. Moore (kmoore@gatech.edu) if
% you are not familiar with mirroring. The default setting is for mirroring to be turned
% off and not applied to the signal.
%
%   Mirror – A structure with the entries:
%
%       Mirror.On - Takes a value of 0 or 1, which indicate whether or not
%                   mirroring should be used in the decomposition.
%
%       Mirror.Freq - A cell that indicates which characteristic frequencies
%                     mirroring will be applied to. For example,
%
%                    Mirror.Freq{1} = [Fn;F2;F1];
%                    Mirror.Freq{2} = [Gm;Gm-1;G3;G1];
%
%                    would result in mirroring being applied to the characteristic time
%                    scales Fn, F2, and F1 for the first signal and Gm, Gm-1, G3, and G1 for
%                    the second signal.
%
%       Mirror.Chop1 - A cell that indicates what percentage of the signal
%                      should be mirrored at the beginning of the signal for a particular
%                      characteristic frequency. The number of entries must equal the number
%                      of entries in Mirror.FMirror and the recommended value is 0.2. For
%                      example,
%
%                      Mirror.Chop1{1} = [0.2;0.2;0.2];
%                      Mirror.Chop1{2} = [0.2;0.2;0.2;0.2];
%
%                      where the first and second lines correspond to the first and second
%                      signals, respectively.
%
%       Mirror.Chop2 - The same as Mirror.Chop1, except that it applies to the
%                  end of the signal instead of the beginning.
%
%       Mirror.Ini - A cell that contains whether the even or odd mirroring should be
%                    applied to the beginning of the signal. Each entry in the cell must
%                    be a vector of 0s and 1s, where a value of 0 corresponds to odd
%                    mirroring a value of 1 corresponds to even mirroring. The length of
%                    the vector should match the number of characteristic frequencies
%                    where mirrorring will be applied for each signal. For example,
%
%                    Mirror.Ini{1} = [0;1;0];
%                    Mirror.Ini{2} = [0;0;1;0];
%
%                    where the first and second lines correspond to the first and second
%                    signals, respectively.
%
% Outputs
% ---------------------------------------------
% IMF - A cell with the format: IMF{n}(:,m) which
%       represents the mth IMF extracted from the nth signal
%       decomposed by WBEMD. For example,
%
%       IMF{1}(:,1) is the 1st IMF extracted from the first
%       signal decomposed by WBEMD.
%
%       IMF{4}(:,3) is the 3rd IMF extracted from for the
%       4th signal decomposed by WBEMD.
%
% Example
% ---------------------------------------------
% clc,close all
% Fs = 8192;
% dt = 1/Fs;
% time = 0:dt:10;
% time = time';
% signal = sin(10*2*pi*time)+sin(15*2*pi*time);
% minFreq = 5;
% maxFreq = 20;
% charFreq{1} = [15;10];
% Mirror.On = 0; % Turn off mirroring
% IMF = WBEMD(time,signal,minFreq,maxFreq,charFreq,"Mirror",Mirror);
%
%
% Dependencies
% ---------------------------------------------
% This code relies on the following MATLAB toolboxes:
%      1. Signal Processing
%      2. Global Optimization
% 
% The code uses the EMD in the Signal Processing toolbox, but is fastest using 
% the emdc_fix function developed by Flandrin and Rilling
% that can be downloaded from http://perso.ens-lyon.fr/patrick.flandrin/emd.html.
% The emdc_fix function needs to be compiled into a .mex file, which requires
% an appropriate compiler on your computer prior to the installation of the EMD 
% package. A list of suitable compilers is provided by Mathworks at 
% https://www.mathworks.com/support/compilers.html.
%
% Copyright
% ---------------------------------------------
% Copyright (c) Keegan J. Moore, 2026
% kmoore@gatech.edu
%
% Citations
% ---------------------------------------------
% When using this code, please cite the following articles
%
% K.J. Moore, M. Kurt, M. Eriten, D.M. McFarland, L.A. Bergman, A.F.
% Vakakis, "Wavelet-Bounded Empirical Mode Decomposition for Measured Time
% Series Analysis," Mechanical Systems and Signal Processing, 99:14-29,
% 2018. https://doi.org/10.1016/j.ymssp.2017.06.005
%
% K.J. Moore, M. Kurt, M. Eriten, D.M. McFarland, L.A. Bergman, A.F.
% Vakakis, "Wavelet-Bounded Empirical Mode Decomposition for Vibro-Impact
% Analysis," Nonlinear Dynamics, 93(3):1559-1577, 2018.
% https://doi.org/10.1007/s11071-018-4276-0

arguments
    time double
    signal double
    minFreq double
    maxFreq double
    charFreq cell
    options.motherWaveletFreq double = 2;
    options.numFreq double = 100;
    options.maskSig double = 1;
    options.mirrorOn double = 0;
    options.mirrorFreq cell = {};
    options.mirrorChop1 cell = {};
    options.mirrorChop2 cell = {};
    options.Mirror struct = [];
    options.closelySpacedThreshold double = 20;
    options.iterDisplay = 'none';
end

if isempty(ver('globaloptim'))
    error('WBEMD requires the Global Optimization Toolbox to run patternsearch.');
end

if isempty(ver('signal'))
    error('WBEMD:DependencyError', ...
        'WBEMD requires the Signal Processing Toolbox for the built-in EMD.');
end

if ~isfield(options.Mirror,'On'); options.Mirror(1).On = 0; end


% Wavelet Parameters
numFreq = options.numFreq;
motherWaveletFreq = options.motherWaveletFreq;

% Other Parameters
breakers = 0;
M = size(signal,2);

% Set max number of IMFs to 1 to prevent EMD from extracting spurious IMFs
EMD_OPTs.MAXMODES = 1;

NumIMFs = 0;
NumMaskSig = 0;
for b = 1:M
    if b > 1
        clear('X_emd','masksig')
    end

    iterMaxFreq = maxFreq;

    if options.Mirror.On == 1
        fmirr = options.Mirror.Freq{b};
        chops1 = options.Mirror.Chop1{b};
        chops2 = options.Mirror.Chop2{b};
        mirrorIni = options.Mirror.Ini{b};
        mirrorFin = options.Mirror.Ini{b};
    end

    fg = charFreq{b};
    if size(time,2) == size(signal,2)
        ti = time(:,b);
    else
        ti = time;
    end
    X_emd = signal(:,b);
    L_FInt = length(fg);

    o = 1;
    m = 1;
    tic
    while(1)
        % Adaptive Frequency Scaling: Shift the wavelet window to maintain resolution for lower
        % -frequency modes. This ensures that we compute the CWT only for a window that captures 
        % the relevant dynamics.
        if fg(o) < iterMaxFreq/2.5
            iterMaxFreq = iterMaxFreq/2;
        end
        
        % Mirror the signal as specified by the user.
        if options.Mirror.On == 1
            if fg(o) == fmirr(m)

                chp1 = chops1(m);
                chp2 = chops2(m);

                L = length(ti); L_chp1 = chop(L*chp1,2); L_chp2 = chop(L*chp2,2);

                [x_o_ini,ti_o_ini] = MirrorImgSigOIni(ti(1:L_chp1),X_emd(1:L_chp1));
                [x_e_ini,ti_e_ini] = MirrorImgSigEIni(ti(1:L_chp1),X_emd(1:L_chp1));
                [x_o_fin,ti_o_fin] = MirrorImgSigOFin(ti(end-L_chp2+1:end),X_emd(end-L_chp2+1:end));
                [x_e_fin,ti_e_fin] = MirrorImgSigEFin(ti(end-L_chp2+1:end),X_emd(end-L_chp2+1:end));
                if mirrorIni(m) == 0
                    if mirrorFin(m) == 0
                        X_emd_mirror = [x_o_ini; X_emd; x_o_fin];
                        ti_mirror = [ti_o_ini; ti ; ti_o_fin];
                    else
                        X_emd_mirror = [x_o_ini; X_emd; x_e_fin];
                        ti_mirror = [ti_o_ini; ti ; ti_e_fin];
                    end
                else
                    if mirrorFin(m) == 0
                        X_emd_mirror = [x_e_ini; X_emd; x_o_fin];
                        ti_mirror = [ti_e_ini; ti ; ti_o_fin];
                    else
                        X_emd_mirror = [x_e_ini; X_emd; x_e_fin];
                        ti_mirror = [ti_e_ini; ti ; ti_e_fin];
                    end
                end
                X_emd = X_emd_mirror;
                ti = ti_mirror;

            end
        end

        % If the characteristic frequencies are not closely spaced, we apply the standard 
        % EMD with a standard masking signal to prevent mixing due to intermittency. In 
        % practice we found that WBEMD produces better IMFs than standard EMD+masking signals
        % even when the frequency ratio is >2. Thus, the default value for the closely
        % spaced threshold is 20. 
        if fg(o)/fg(o+1) > options.closelySpacedThreshold % Default is 20
            fprintf('\nComputing IMF %g of of Time Series %g.\n',o,b)
            F1 = fg(o);

            if options.maskSig == 1
                masksig = max(X_emd)*(sin(F1*ti));
            elseif options.maskSig == 2
                masksig = max(X_emd)*(cos(F1*ti));
            end

            % We've found that applying 100 iterations of the sifting algorithm results in
            % better IMFs, generally, than stopping at some tolerance. Thus, all EMD calls
            % perform 100 iterations to extract the IMF.
            if exist('emdc_fix', 'file') == 3 % 3 = MEX-file
                [imf1, ~] = emdc_fix(time, X_emd + masksig, 100, 1);
                [imf2, ~] = emdc_fix(time, X_emd - masksig, 100, 1);
            else
                [imf11,rem1] = emd(X_emd+masksig,"SiftMaxIterations",100,"MaxNumIMF",1,"SiftRelativeTolerance",0);
                [imf21,rem2] = emd(X_emd-masksig,"SiftMaxIterations",100,"MaxNumIMF",1,"SiftRelativeTolerance",0);
                imf1 = [imf11';rem1'];
                imf2 = [imf21';rem2'];
            end

            % Occasionally, the two IMFs have different sizes. This code fixes that issue. 
            % This is exceedingly rare. 
            if size(imf1,1) ~= size(imf2,1)
                warning('emd:warning',['the two sets of IMFs have different sizes: ',int2str(size(imf1,1)),' and ',int2str(size(imf2,1)),' IMFs.'])
            end
            S1 = size(imf1,1);
            S2 = size(imf2,1);
            if S1 ~= S2
                if S1 < S2
                    tmp = imf1;
                    imf1 = imf2;
                    imf2 = tmp;
                end
                imf2(max(S1,S2),1) = 0;
            end
            IMF_Proc(1,1,:,:) = (imf1+imf2)/2;
            NumIMFs = NumIMFs+1;

        % Apply WBEMD
        else

            NumMaskSig = NumMaskSig+1;
            Opts = optimoptions('patternsearch','TolMesh',1e-8,'disp',options.iterDisplay);

            % Calculate the local frequency bandwidht that the optimizer is allowed to play in.
            if size(fg,2) == 1
                if o == 1
                    fr_std = abs(fg(o)-fg(o+1));
                elseif abs(fg(o,1)-fg(o+1,1)) < abs(fg(o)-fg(o-1))
                    fr_std = abs(fg(o,1)-fg(o+1,1));
                else
                    fr_std = abs(fg(o,1)-fg(o-1,1));
                end
            else
                if (fg(o,1)-fg(o,2)) < (fg(o,2) - fg(o+1,1))
                    fr_std = fg(o,1)-fg(o,2);
                else
                    fr_std = fg(o,2)-fg(o+1,1);
                end
            end

            fprintf('Optimizing IMF %g of Time Series %g.\n ',o,b)

            [freq,modx] = WaveletTransform(time,signal(:,b),minFreq,iterMaxFreq, ...
                'numFreq',numFreq,'motherWaveletFreq',motherWaveletFreq,'Mirror',0);
            
            modx(isnan(modx))=0;
            if options.Mirror.On == 1
                if fg(o,1) == fmirr(m)
                    modx = modx(L_chp1:end-L_chp2+1,:);
                end
            end
            maxmodx = max(modx);

            freqx = sum(freq <= (fg(o,1) - (fg(o,1)-fg(o+1,1))/4));
            modx_normer = max(maxmodx(freqx:end));
            x0 = [1.1 1.1];
            lb = [0 1];
            ub = [1.3 3];
            if length(freq(maxmodx == modx_normer)) > 1
                freq_normer = mean(freq(maxmodx == modx_normer));
            else
                freq_normer = freq(maxmodx == modx_normer);
            end
            check_hbound = 1.1;

            % We build a library of Gaussian functions
            ilen = 200;
            jlen = 200;
            mod_criteria1 = zeros(numFreq+1,ilen,jlen);
            mod_criteria2 =zeros(numFreq+1,ilen,jlen);
            checksval = zeros(ilen*jlen,1);
            check_errtol = 0.01;
            u = 1;
            for j = 1:jlen
                checkstd2 = 0.001;
                checkstd1 = 3;
                for i = 1:ilen
                    mod_criteria1(:,i,j) = normpdf(freq,freq_normer,fr_std/checkstd1)';
                    mod_criteria1(:,i,j) = mod_criteria1(:,i,j)/max(mod_criteria1(:,i,j))*check_hbound;
                    mod_criteria1(mod_criteria1(:,i,j) < check_errtol,i,j) = check_errtol;
                    checksval(u) = trapz(freq,mod_criteria1(:,i,j));
                    mod_criteria2(:,i,j) =  lognpdf(freq,log(freq_normer*1.0),checkstd2)';
                    mod_criteria2(:,i,j) = mod_criteria2(:,i,j)/max(mod_criteria2(:,i,j))*check_hbound;
                    mod_criteria2(mod_criteria2(:,i,j) < check_errtol,i,j) = check_errtol;
                    checkstd2 = checkstd2+0.001;
                    checkstd1 = checkstd1-0.01;
                    u = u+1;
                end
                check_errtol = check_errtol+0.001;
            end

            Omega = fg(o+1)+0.25*(fg(o)-fg(o+1));
            gamma = 0.85;
            delta = 0.25;


            [xopt,~,~,~] = patternsearch(@(x) WBEMDObjFun(x,ti,X_emd,modx_normer,minFreq, ...
                iterMaxFreq,numFreq,motherWaveletFreq,mod_criteria1,mod_criteria2,checksval, ...
                fg,gamma,delta,Omega),x0,[],[],[],[],lb,ub,[],Opts);

            disp ' '
            z = xopt;
            if options.maskSig == 1
                masksig = max(abs(X_emd))*(z(1)*sin(2*pi*fg(o)*z(2)*ti));
            else
                masksig = max(abs(X_emd))*(z(1)*cos(2*pi*fg(o)*z(2)*ti));
            end


            % We've found that applying 100 iterations of the sifting algorithm results in
            % better IMFs, generally, than stopping at some tolerance. Thus, all EMD calls
            % perform 100 iterations to extract the IMF.
            if exist('emdc_fix', 'file') == 3 % 3 = MEX-file
                [imf1, ~] = emdc_fix(time, X_emd + masksig, 100, 1);
                [imf2, ~] = emdc_fix(time, X_emd - masksig, 100, 1);
            else
                [imf11,rem1] = emd(X_emd+masksig,"SiftMaxIterations",100,"MaxNumIMF",1,"SiftRelativeTolerance",0);
                [imf21,rem2] = emd(X_emd-masksig,"SiftMaxIterations",100,"MaxNumIMF",1,"SiftRelativeTolerance",0);
                imf1 = [imf11';rem1'];
                imf2 = [imf21';rem2'];
            end

            S1 = size(imf1,1);
            S2 = size(imf2,1);
            if S1 ~= S2
                if S1 < S2
                    tmp = imf1;
                    imf1 = imf2;
                    imf2 = tmp;
                end
                imf2(max(S1,S2),1) = 0;
            end
            IMF_Proc = (imf1+imf2)/2;

        end
        toc
        % This portion of code catches if an IMF cannot be extracted at
        % a particular frequency and sets that IMF to zero and sets the
        % remainder to the original time series. If the time signal is
        % measured near a node of vibration the response at a
        % particular frequency will be near zero and this algorithm
        % will not be able to extract an IMF at that frequency. This
        % code catches those occurances.
        if breakers == 1
            disp 'xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'
            fprintf('\nCheck failed on IMF %g with a frequency of %g of time series %g.\n',o,fg(o),b)
            fprintf('Setting IMF to zero and proceeding.\n')
            IMF_Proc(1,:) = zeros(size(squeeze(IMF_Proc(1,:))));
            IMF_Proc(2,:) = X_emd';
        end

        if options.Mirror.On == 1
            if fg(o,1) == fmirr(m)
                IMF_Proc = IMF_Proc(:,L_chp1:end-L_chp2+1);
            end
        end
        IMF_Keep(o,:) = IMF_Proc(1,:);
        Rem_Keep(o,:) = IMF_Proc(2,:);
        X_emd = IMF_Proc(2,:)';
        breakers = 0;
        if options.Mirror.On == 1
            if m == length(fmirr)
                m = 1;
            else
                m = m+1;
            end
        end

        if o >= L_FInt-1
            break
        end

        o = o+1;
        NumIMFs = NumIMFs+1;
    end
    EMD_OPTs.MASK = [];

    IMF{b} = [IMF_Keep;Rem_Keep(end,:)]';

    IMF_Keep = [];
    Rem_Keep = [];
end
end


function P = WBEMDObjFun(z,time,X_emd,modx_normer,minFreq,maxFreq,numFreq,motherWaveletFreq,mod_criteria1,mod_criteria2,checksval,fg,gamma,delta,Omega)
% Construct the masking signal

masksig = max(abs(X_emd))*(z(1)*sin(2*pi*fg(1)*z(2)*time));

% Extract IMFs using either emdc_fix or emd
if exist('emdc_fix', 'file') == 3 % 3 = MEX-file
    [imf1, ~] = emdc_fix(time, X_emd + masksig, 100, 1);
    [imf2, ~] = emdc_fix(time, X_emd - masksig, 100, 1);
    
else

    [imf11,rem1] = emd(X_emd+masksig,"SiftMaxIterations",100,"MaxNumIMF",1,"SiftRelativeTolerance",0);
    [imf21,rem2] = emd(X_emd-masksig,"SiftMaxIterations",100,"MaxNumIMF",1,"SiftRelativeTolerance",0);

    imf1 = [imf11';rem1'];
    imf2 = [imf21';rem2'];
end


% Occasionally the two IMFs will have different sizes. This code corrects that issue. Note that
% this is exceedingly rare.
S1 = size(imf1,1);
S2 = size(imf2,1);
if S1 ~= S2
    if S1 < S2
        tmp = imf1;
        imf1 = imf2;
        imf2 = tmp;
    end
    imf2(max(S1,S2),1) = 0;
end

% Remove the masking signal
IMF = (imf1+imf2)/2;


% Compute the wavelet transform of the IMF and normalize it. 
[fr,modIMF] = WaveletTransform(time,IMF(1,:)',minFreq,maxFreq, ...
    'numFreq',numFreq,'motherWaveletFreq',motherWaveletFreq);

modIMF(isnan(modIMF)) = 0;
maxmodIMF = max(modIMF)/modx_normer;


% Penalty Phase 1: Ensure the extracted IMF satisfies the energy threshold (gamma).
if max(maxmodIMF) < gamma || max(maxmodIMF) > 1.25
    P = 1e15;
% Penalty Phase 2: Penalize leakage into adjacent frequency bins (delta).
elseif max(maxmodIMF(fr <= fg(2))) > delta
    P = 1e15;
% Penalty Phase 3: Enforce frequency ordering (Omega) to prevent mode-swapping
elseif fr(maxmodIMF == max(maxmodIMF)) < Omega
    P = 1e15;
else
    checkstest = mod_criteria1-maxmodIMF';
    checkstest2 = mod_criteria2-maxmodIMF';
    chs(:,:) = sum(checkstest < 0);
    chs2(:,:) = sum(checkstest2 < 0);
    [minval,minIndexes1] = min(chs(:));
    [minval2,~] = min(chs2(:));

    if minval ~= 0
        if minval2 ~= 0
            P = checksval(end)*2;
        else
            P = checksval(end);
        end
    elseif minval2 ~= 0
        P = checksval(end);
    else
        P = checksval(minIndexes1);
    end
end

end

function [freq,modulus] = WaveletTransform(time,signal,minFreq,maxFreq,options)
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Wavelet Transform using Morlet Wavelet
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Inputs
% ------
% time - Time vector
% signal - Signal
% minFreq - Minimum frequency computed in the WT.
% maxFreq - Maximum frequency computed in the WT.
%
% Optional Inputs
% ---------------
% numFreq - The number of frequency points used in the WT
%           (default value = 100).
% motherWaveletFreq - Frequency of the mother wavelet used in
%           the WT (default value = 2).
% mirror - On/Off switch for mirroring where 0 = off and 1 = on.
% mirrorIni – The type of mirroring used at the beginning of the signal provided
%           as a string. 'e' for even mirroring and 'o' for odd mirroring.
%           Odd mirroring is the default value.
% mirrorFin – The type of mirroring used at the end of the signal provided
%           as a string. 'e' for even mirroring and 'o' for odd mirroring.
%           Odd mirroring is the default value.
% iniFraction – The fraction of the signal used for mirroring
%                     at the beginning of the signal. Default value is 0.2.
% finFraction – The fraction of the signal used for mirroring
%                     at the end of the signal. Default value is 0.2.
%
% Outputs
% -------
% freq = Frequency vector
% modulus = Absolute value of wavelet transform of signal
%
% Plotting
% --------
% This code outputs the modulus of the WT, which represents the energy
% content at each frequency. Since module is a matrix, there are a couple
% of ways to plot it. If you are plotting against time, then the best way
% is to use imagesc as follows:
%
% figure
% imagesc(time,freq,modulus')
% set(gca,'ydir','nor')
% colormap(flipud(gray))
% xlabel('Time [s]')
% ylabel('Freq. [Hz]')
%
% If you are swapping time for amplitude or energy and want to plot on a
% logarithmic x-scale, then it is best to use pcolor as follows:
%
% figure
% P = pcolor(energy,freq,modulus');
% P.EdgeColor = 'none';
% set(gca,'xscale','log')
% colormap(flipud(gray))
% xlabel('Energy [J]')
% ylabel('Freq. [Hz]')
%
% Citation
% --------
% K.J. Moore, M. Kurt, M. Eriten, D.M. McFarland, L.A. Bergman, A.F. Vakakis,
% "Wavelet-Bounded Empirical Mode Decomposition for Measured Time Series Analysis,"
% Mechanical Systems and Signal Processing, 99:14–29, 2018.
% https://dx.doi.org/10.1016/j.ymssp.2017.06.005

arguments
    time (:,1) double
    signal (:,1) double
    minFreq double
    maxFreq double
    options.numFreq double = 100;
    options.motherWaveletFreq double = 2;
    options.mirror double = 1;
    options.mirrorIni string = 'o';
    options.mirrorFin string = 'o';
    options.iniFraction double = 0.2;
    options.finFraction double = 0.2;
    options.complex double = 0;
end

% Mirror signal if requested
if options.mirror == 1
    [signal,L_chp1,L_chp2,NoMirrorIni,NoMirrorEnd] = MirrorSignal(time, ...
        signal,options.mirrorIni,options.mirrorFin,options.iniFraction,options.finFraction);
end

% Transform Parameters
dt = time(2)-time(1);
lengthSignal = length(signal);
df = (maxFreq-minFreq)/options.numFreq; % Frequency Resolution
freq = minFreq:df:maxFreq; % Prescribe the frequencies of interest
waveletScale = options.motherWaveletFreq./freq; % Compute the wavelet scales

% FFT Parameters
nfourier = 2^nextpow2(lengthSignal); % Zero-filling
npt = nfourier/2;
Fourierfreq = 1/dt*(0:npt-1)/nfourier; % Frequency vector

% Compute FFT of xnew
signalFFT = fft(signal,nfourier);
signalFFT(npt+1:end) = [];

% Vectorized Computation of Wavelet Transform of signal
core2 = bsxfun(@times,conj(bsxfun(@times,(2^0.5)*pi^(1/4)*exp(-0.5* ...
    (2*pi*(bsxfun(@times,Fourierfreq',waveletScale)- ...
    options.motherWaveletFreq)).^2),sqrt(waveletScale))), ...
    signalFFT);

% Assert Admissibility Condition
if minFreq == 0
    core2(:,1) = 0;
end
result = ifft(core2,nfourier);
result1 = result(1:lengthSignal,:);
if options.complex == 0
    modulus  = abs(result1);
else
    modulus = result1;
end

if options.mirror == 1
    if NoMirrorIni == 0 && NoMirrorEnd == 0
        modulus = modulus(L_chp1:end-L_chp2+1,:);
    elseif NoMirrorIni == 0 && NoMirrorEnd == 1
        modulus = modulus(L_chp1:end,:);
    elseif NoMirrorIni == 1 && NoMirrorEnd == 0
        modulus = modulus(1:end-L_chp2+1,:);
    end
end
end

function X = chop(Xin,n,unit)
%CHOP   CHOP(X,n) rounds elements of X to n significant figures.
%       CHOP(X,n,unit) rounds the elements of X to n significant
%   figures whose digits (mantissa) are exactly divisible
%   by unit.
%
%       e.g. chop(3.141592,5)   returns 3.141600000..
%       e.g. chop(3.141592,3,5) returns 3.150000000..
%            chop(3.141592,3,3) returns 3.150000000..
%            chop(3.141592,3,2) returns 3.140000000..
%

%   Copyright 1986-2002 The MathWorks, Inc.

% Set last sig. fig. rounding to 1 if only two input arguments.
if nargin<3
    unit=1;
end

% Cater for -ve numbers  and numbers = 0.
X = abs(Xin) +(Xin==0);
[nx,mx] = size(X);
exponent = unit.*((10*ones(nx,mx)).^(floor(log10(X))-n+1));
X = round(X./exponent).*exponent;

% Put back sign and zeros
X = sign(Xin).*X.*(Xin~=0);

end


function [x_mirror, t_mirror] = MirrorImgSigOIni(t, x)
% Generate the mirror image signal by an odd symmetry about t=t0
L = length(t); xtmp = x - x(1);
t_mirror = [-(t(L:-1:2)-t(1))+t(1)];
x_mirror = [-xtmp(L:-1:2)+x(1)];
end

function [x_mirror, t_mirror] = MirrorImgSigEIni(t, x)
% Generate the mirror image signal by an even symmetry about t=t0
L = length(t); xtmp = x - x(1);
t_mirror = [-(t(L:-1:2)-t(1))+t(1)];
x_mirror = [xtmp(L:-1:2)+x(1)];
end

function [x_mirror, t_mirror] = MirrorImgSigOFin(t, x)
% Generate the mirror image signal by an odd symmetry about t=tf
dt = t(2)-t(1); L = length(t); xtmp = x - x(end);
t_mirror = [t(end)+dt*[1:L-1]'];
x_mirror = [-xtmp(end-1:-1:end-L+1)+x(end)];
end

function [x_mirror, t_mirror] = MirrorImgSigEFin(t, x)
% Generate the mirror image signal by an even symmetry about t=tf
dt = t(2)-t(1); L = length(t); xtmp = x - x(end);
t_mirror = [t(end)+dt*[1:L-1]'];
x_mirror = [xtmp(end-1:-1:end-L+1)+x(end)];
end


function [x_mirror,L_chp1,L_chp2,NoMirrorIni,NoMirrorEnd] = ...
    MirrorSignal(time,signal,mirrori,mirrorf,chp1,chp2)
arguments
    time (:,1) double
    signal (:,1) double
    mirrori string = 'o';
    mirrorf string  = 'o';
    chp1 double = 0.2;
    chp2 double = 0.2;
end
L = length(time); L_chp1 = chop(L*chp1,2); L_chp2 = chop(L*chp2,2);
[x_o_ini,~] = MirrorImgSigOIni(time(1:L_chp1),signal(1:L_chp1));
[x_e_ini,~] = MirrorImgSigEIni(time(1:L_chp1),signal(1:L_chp1));
[x_o_fin,~] = MirrorImgSigOFin(time(end-L_chp2+1:end),signal(end-L_chp2+1:end));
[x_e_fin,~] = MirrorImgSigEFin(time(end-L_chp2+1:end),signal(end-L_chp2+1:end));

NoMirrorIni = 0;
NoMirrorEnd = 0;
if strcmp(mirrori,'e')
    if strcmp(mirrorf,'e')
        x_mirror = [x_e_ini; signal; x_e_fin];
    elseif strcmp(mirrorf,'o')
        x_mirror = [x_e_ini; signal; x_o_fin];
    else
        x_mirror = [x_e_ini; signal];
        NoMirrorEnd = 1;
    end
elseif strcmp(mirrori,'o')
    if strcmp(mirrorf,'e')
        x_mirror = [x_o_ini; signal; x_e_fin];
    elseif strcmp(mirrorf,'o')
        x_mirror = [x_o_ini; signal; x_o_fin];
    else
        x_mirror = [x_o_ini; signal];
        NoMirrorEnd = 1;
    end
else
    if strcmp(mirrorf,'e')
        x_mirror = [signal; x_e_fin];
    elseif strcmp(mirrorf,'o')
        x_mirror = [signal; x_o_fin];
    else
        x_mirror = signal;
        NoMirrorEnd = 1;
    end
    NoMirrorIni = 1;
end
end

function Signal = UnmirrorSignal(signal,L_chp1,L_chp2,NoMirrorIni,NoMirrorEnd)
if NoMirrorIni == 0 && NoMirrorEnd == 0
    Signal = signal(L_chp1:end-L_chp2+1);
elseif NoMirrorIni == 0 && NoMirrorEnd == 1
    Signal = signal(L_chp1:end);
elseif NoMirrorIni == 1 && NoMirrorEnd == 0
    Signal = signal(1:end-L_chp2+1);
else
    Signal = signal;
end
end

