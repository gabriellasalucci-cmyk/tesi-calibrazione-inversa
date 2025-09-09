function [sigma] = calcolaSigma(params, eps_pl)
    % Calcola la tensione sigma in base ai parametri e alla deformazione plastica
    sy0 = params(1);
    A = params(2);
    b = params(3);
    A0 = params(4);
    
    % Inizializza il vettore sigma
    sigma = zeros(size(eps_pl));
    
    % Calcola la tensione per ogni valore di deformazione plastica
    for i = 1:length(eps_pl)
        sigma(i) = sy0 + A * (1 - exp(-b * eps_pl(i))) + A0 * eps_pl(i);
    end
end