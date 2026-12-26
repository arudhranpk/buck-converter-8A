%% TPS54821 buck converter: component and compensation calculations
clear;

%% OUTPUT INDUCTOR
Vinmax = 17;                % V
Vout   = 6;                 % V
Iout   = 8;                 % A
kind   = 0.1;               % Iripple/Iout ratio
Lout   = 4.7*1e-6;          % H

fsw = ((Vinmax - Vout)*Vout)/(Iout*kind*Vinmax*Lout);        % Hz
Ton_min = (1/fsw)*(Vout/Vinmax);                             % s

Iripple = ((Vinmax - Vout)*Vout)/(Lout*Vinmax*fsw);          % A
Ilrms   = (Iout^2 + 0.08333*(Iripple)^2)^0.5;                % A, (1/12 = 0.0833)
Ilpeak  = Iout + Iripple*0.5;                                % A

Iout_critical = Iripple*0.5;                                 % A

fprintf('\n--- OUTPUT INDUCTOR ---\n');
show('fsw',           fsw,           'Hz', '1,032,540.6758');
show('Ton_min',       Ton_min,       's',  '3.4182e-7');
show('Iripple',       Iripple,       'A',  '0.8');
show('Ilrms',         Ilrms,         'A',  '8.0033');
show('Ilpeak',        Ilpeak,        'A',  '8.4');
show('Iout_critical', Iout_critical, 'A',  '0.4');

%% OUTPUT CAPACITOR
DelIout = Iout/2;                                            % A
change  = 2/100;                                             % 2 %
DelVout = Vout*change;                                       % V

Cout = 2*DelIout/(fsw*DelVout);                              % F

Voutrip = 12/1000;                                           % V
Resr    = Voutrip/Iripple;                                   % ohm
% Resr < Vout_ripple/Iout_ripple

Cout2 = Iripple*(8*fsw*Voutrip)^-1;                          % F

% Capacitor ripple current, (12^-0.5 = 0.2887)
Ico_ripple = Iripple*0.2887;                                 % A

fprintf('\n--- OUTPUT CAPACITOR ---\n');
show('DelIout',    DelIout,    'A',   '4');
show('DelVout',    DelVout,    'V',   '0.12');
show('Cout',       Cout,       'F',   '6.4566e-5');
show('Resr',       Resr,       'ohm', '0.015');
show('Cout2',      Cout2,      'F',   '8.0707e-6');
show('Ico_ripple', Ico_ripple, 'A',   '0.231');

%% INPUT CAPACITOR
Vin_min = 4.7;                                               % V

Icin_ripple = (Iout/Vin_min)*(Vout*(Vin_min - Vout))^0.5;    % A

Cin     = 100e-6;                                            % F
Del_Vin = (Iout*0.25)/(Cin*fsw);                             % V

C_bootstrap = 0.1e-6;                                        % F

fprintf('\n--- INPUT CAPACITOR ---\n');
show('Icin_ripple', Icin_ripple, 'A', '1.3047');
show('Del_Vin',     Del_Vin,     'V', '0.0194');
show('C_bootstrap', C_bootstrap, 'F', '0.1 microfarad');

%% FEEDBACK RESISTOR (R1 & R2 or R7 & R8)
Vref = 0.6;                                                  % V
k    = (Vout - Vref)/Vref;                                   

R1_over_R2 = k;             % Calca: R1/R2 = k
R7_over_R8 = k;             % Calca: R7/R8 = k

fprintf('\n--- FEEDBACK RESISTOR ---\n');
show('R1/R2', R1_over_R2, '', '9');
show('R7/R8', R7_over_R8, '', '9');

%% SLOW START CAPACITOR
Css = 100;                                                   % nF
Iss = 2.3;                                                   % uA
tss = (Css*Vref)/Iss;                                        % ms

fprintf('\n--- SLOW START CAPACITOR ---\n');
show('tss', tss, 'ms', '26.087');

%% ADJUSTABLE SWITCHING FREQUENCY AND SYNCHRONISATION
% Rrt is adjustable from a maximum of 240k to a minimum of 29k ohms,
% giving fsw of 200 kHz to 1600 kHz
Rrt = 48000*(fsw/1000)^(-0.997) - 2;                         % kohm

fprintf('\n--- SWITCHING FREQUENCY RESISTOR ---\n');
show('Rrt', Rrt, 'kohm', '45.4653');

%% COMPENSATION COMPONENTS 
fc = fsw*10/100;                                             % Hz
R4 = (6.2918*Vout*Cout*fc)/(1300e-6*21*Vref);                % ohm

Rload = 0.75;               % ohm

C4 = (Rload*Cout)/R4;                                        % F
C6 = (Resr*Cout)/R4;                                         % F
% R4 is in series with C4, and C6 is parallel to R4 and C4

R8  = 9.09*1000;                                             % ohm
C11 = (2*pi*R8*fc)^-1;                                       % F
% R8 and C11 are in parallel

fprintf('\n--- COMPENSATION COMPONENTS ---\n');
show('fc',  fc,  'Hz',  '103,254.0676');
show('R4',  R4,  'ohm', '15,364.591');
show('C4',  C4,  'F',   '3.1517e-9');
show('C6',  C6,  'F',   '6.3034e-11');
show('C11', C11, 'F',   '1.6957e-10');

%% LOOP GAIN: L(s) = M(s)*F(s)*C(s)
% General equation as written in Calca:
%   T(s) = R(s)/C(s) = G(s)*H(s)/(1 + G(s)*H(s))

% Modulator transfer function
Vin   = 17;
Vramp = 1;
M     = @(s) Vin/Vramp;

% Output filter transfer function
R  = Rload;
C  = Cout;
Rc = 5e-3;                                                   % ohm
L  = Lout;
Rl = 15e-3;                                                  % ohm

a1 = (1 + (Rc/R))*L*C;
a2 = (L/R) + C*(Rc + Rl) + (C*Rc*Rl)/R;
a3 = Rl/R;

F = @(s) (1 + (Rc*C)*s)./(a1*s.^2 + a2*s + a3 + 1);

fprintf('\n--- LOOP GAIN ---\n');
fprintf('F(s) = (%.4e s + 1)/(%.4e s^2 + %.4e s + %.4g)\n', Rc*C, a1, a2, a3 + 1);
fprintf('Calca: (3.2283e-7 s + 1)/(3.0548e-10 s^2 + 7.5644e-6 s + 1.02)\n');

%% COMPENSATOR TRANSFER FUNCTION, TYPE 3
PM    = 55;                                                  % deg
L_ANG = PM - 180;                                            % deg

M_ANG = 0;                                                   % deg
F_ANG = -120.26;                                             % deg
C_ANG = L_ANG - M_ANG - F_ANG;       % solves M_ANG + F_ANG + C_ANG = -125

PHIcomp = 180 + C_ANG;                                       % deg

s = 2*pi*fc;                         % kept as in Calca

Fs       = F(s);
C_expect = (F(s)*M(s))^-1;

Theta = PHIcomp + 90;                                        % deg
k     = (tan(Theta*0.25))^2;         %(tan() reads Theta as radians)

% From here R1, R2 and R4 are reused for the Type 3 network,
R1 = 90.9*1000;                                              % ohm
R2 = C_expect*R1*sqrt(k);                                    % ohm
C1 = (s*R2*sqrt(k))^-1;                                      % F
C2 = sqrt(k)*(s*R2)^-1;                                      % F
C3 = sqrt(k)*(s*R1)^-1;                                      % F
R3 = (sqrt(k)*C3*s)^-1;                                      % ohm
R4 = Vref/(Vout - Vref)*R1;                                  % ohm

fprintf('\n--- TYPE 3 COMPENSATOR ---\n');
show('L_ANG',       L_ANG,    'deg',   '-125');
show('C_ANG',       C_ANG,    'deg',   '-4.74');
show('PHIcomp',     PHIcomp,  'deg',   '175.26');
show('s',           s,        'rad/s', '648,764.4404');
show('F(s)',        Fs,       '',      '0.009');
show('C_expect(s)', C_expect, '',      '6.5418');
show('k',           k,        '',      '0.1264');
show('R2',          R2,       'ohm',   '211,391.2793');
show('C1',          C1,       'F',     '2.0512e-11');
show('C2',          C2,       'F',     '2.5921e-12');
show('C3',          C3,       'F',     '6.028e-12');
show('R3',          R3,       'ohm',   '719,312.1708');
show('R4',          R4,       'ohm',   '10,100');

function show(name, value, unit, calcaValue)
    if isreal(value)
        valueText = sprintf('%.6g', value);
    else
        valueText = sprintf('%.4g%+.4gi', real(value), imag(value));
    end
    fprintf('%-14s = %-14s %-6s (Calca: %s)\n', name, valueText, unit, calcaValue);
end
