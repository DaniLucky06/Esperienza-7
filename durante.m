clear
%progettazione (nominale)
V_EE = 15;
V_CC = 15;

V_ce_sorgente = 0.88;

i_0 = 0.75e-3; 
R_1_nom = 1e4;
G_cm = 0.5; 
R_c_nom = 1e4;
G_delta = 30;
R_E_nom = 120;
C_out = 78e-9;
R_3 = 4.673e3;
V_B = 2*i_0*R_3 + 0.65; 
R_2 = V_B/V_EE * 9.9;
R_serie = 46.7e3;

%misurati
R_1 = 9.83e3;
R_c_sup = 9.87e3;
R_c_inf = 9.86e3;
R_E_sup = 117.7;
R_E_inf = 118.4;

%estrazione parametri

f = [50,120,310,790,2000,5000,12500,31000,80000,2e5];
G_D = ones(1,10);
G_cm = ones(1,10);
H = ones(1,10);

%% diff no source
for i = 1:10
    file = sprintf('DLT_%d',i);

    [t, V1,V2] = get_rigol_csv(file);

    [fit_out1] = fit_sine_poly(t,V1,0,f(i),'nopl');
    [fit_out2] = fit_sine_poly(t,V2,0,f(i),'nopl');

    phase1 = atan2(fit_out1(2),fit_out1(3));
    phase2 = atan2(fit_out2(2),fit_out2(3));

    V_out = sqrt( fit_out1(2)^2 + fit_out1(3)^2 );
    V_in = sqrt( fit_out2(2)^2 + fit_out2(3)^2 );
    
    G_D(i) = V_out / V_in;

    H(i) = G_D(i)*exp(1j*(phase1-phase2)); %fasore
    
end
bode_plot(f',H')
hold off

%% comm no source
for i = 1:10
    file = sprintf('CLT_%d',i);

    [t, V1,V2] = get_rigol_csv(file);

    [fit_out1] = fit_sine_poly(t,V1,0,f(i),'nopl');
    [fit_out2] = fit_sine_poly(t,V2,0,f(i),'nopl');

    phase1 = atan2(fit_out1(2),fit_out1(3));
    phase2 = atan2(fit_out2(2),fit_out2(3));

    V_out = sqrt( fit_out1(2)^2 + fit_out1(3)^2 );
    V_in = sqrt( fit_out2(2)^2 + fit_out2(3)^2 );
    
    G_cm(i) = V_out / V_in;

    H(i) = G_cm(i)*exp(1j*(phase1-phase2)); %fasore
    
end

bode_plot(f',H')
hold off

%% diff con source
for i = 1:10
    file = sprintf('SDLT_%d',i);

    [t, V1,V2] = get_rigol_csv(file);

    [fit_out1] = fit_sine_poly(t,V1,0,f(i),'nopl');
    [fit_out2] = fit_sine_poly(t,V2,0,f(i),'nopl');

    phase1 = atan2(fit_out1(2),fit_out1(3));
    phase2 = atan2(fit_out2(2),fit_out2(3));

    V_out = sqrt( fit_out1(2)^2 + fit_out1(3)^2 );
    V_in = sqrt( fit_out2(2)^2 + fit_out2(3)^2 );
    
    G_cm(i) = V_out / V_in;

    H(i) = G_cm(i)*exp(1j*(phase1-phase2)); %fasore
    
end

bode_plot(f',H')
hold off

%% common con source
n = 1;

for i = 1:10
    C1 = ones(1,5);
    S1 = ones(1,5);
    C2 = ones(1,5);
    S2 = ones(1,5);

    for j = 1:5
        file = sprintf('SCLT_%d',n);
        [t, V1,V2] = get_rigol_csv(file);
    
        [fit_out1] = fit_sine_poly(t,V1,0,f(i),'nopl');
        [fit_out2] = fit_sine_poly(t,V2,0,f(i),'nopl');
        
        C1(j) = fit_out1(2);
        C2(j) = fit_out2(2);
        S1(j) = fit_out1(3);
        S2(j) = fit_out2(3);
        n = n+1;    
    end
     
    C1_mean = mean(C1);
    S1_mean = mean(S1);
    C2_mean = mean(C2);
    S2_mean = mean(S2);

    phase1 = atan2(C1_mean,S1_mean);
    phase2 = atan2(C2_mean,S2_mean);

    V_out = sqrt( C1_mean^2 + S1_mean^2 );
    V_in = sqrt( C2_mean^2 + S2_mean^2 );
    
    G_cm(i) = V_out / V_in;

    H(i) = G_cm(i)*exp(1j*(phase1-phase2)); %fasore
    n = n+1;
    disp(n)
end

bode_plot(f',H')
hold off
