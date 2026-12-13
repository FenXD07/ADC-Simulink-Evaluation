function [t, x, q, code] = sampling_adc(mdl, hws, t_bo)
    fs = hws.getVariable('fs');
    K  = hws.getVariable('K_samples');
    out = sim(mdl, 'StopTime', num2str((K - 1)/fs, 15), 'MaxStep', '1e-5');

    [t, ia] = unique(out.outadc_x.Time(:), 'stable');
    x    = double(out.outadc_x.Data(ia));
    q    = double(out.outadc_q.Data(ia));
    code = double(out.outadc_code.Data(ia));

    if nargin >= 3 && t_bo > 0
        giu = t >= (t_bo - 1e-12);
        t = t(giu); x = x(giu); q = q(giu); code = code(giu);
    end
end