% Funzione per calcolare l'errore (da passare a fmincon)
function errore = calcolaErroreTrazione(params, pl_sigma, eps_pl)
    sy0 = params(1);
    A = params(2);
    b = params(3);
    A0 = params(4);
    sigma = zeros(size(pl_sigma));
    err_d = zeros(size(pl_sigma));
    for i = 1:length(pl_sigma)
        sigma(i) = sy0 + A * (1 - exp(-b * eps_pl(i))) + A0 * eps_pl(i);
        err_d(i) = ( pl_sigma(i)-sigma(i))^2;
    end
    errore=sqrt(sum(err_d)/numel(err_d));
    
end