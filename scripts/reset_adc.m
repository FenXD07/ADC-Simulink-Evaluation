function hws = reset_adc(mdl)
    if ~bdIsLoaded(mdl), load_system(mdl); end
    hws = get_param(mdl, 'ModelWorkspace');
    hws.assignin('Amp1', 1.2);      hws.assignin('f1', 1000);       hws.assignin('phi1', 0);
    hws.assignin('Amp2', 0);        hws.assignin('f2', 800);        hws.assignin('Vbias', 1.65);
    hws.assignin('noisePower', 0);  hws.assignin('noiseTs', 1e-5);
    hws.assignin('filterOn', 0);    hws.assignin('fc', 200);        hws.assignin('filterOrder', 2);
    hws.assignin('N', 8);           hws.assignin('Vmin', 0);        hws.assignin('Vmax', 3.3);
    hws.assignin('fs', 10000);      hws.assignin('K_samples', 1000); hws.assignin('n_fft', 1024);
end