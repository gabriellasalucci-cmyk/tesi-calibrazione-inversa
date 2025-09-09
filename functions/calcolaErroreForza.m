function errore = calcolaErroreForza(params, Ai, R_F, eps_pl, eng_eps)
    sy0 = params(1);
    A = params(2);
    b = params(3);
    A0 = params(4);
    F_i = zeros(size(eps_pl));
    err_d = zeros(size(eps_pl));
            % Stampa le dimensioni di tutti gli array
    % disp(['Dimensioni params: ', mat2str(size(params))]);
    % disp(['Dimensioni R_F: ', mat2str(size(R_F))]);
    % disp(['Dimensioni eps_pl: ', mat2str(size(eps_pl))]);
    % disp(['Dimensioni eng_eps: ', mat2str(size(eng_eps))]);
    for i = 1:length(eps_pl)
        F_i(i) = (sy0 + A * (1 - exp(-b * eps_pl(i))) + A0 * eps_pl(i))*Ai/(1+eng_eps(i));
        err_d(i) = (R_F(i) - F_i(i))^2;
    end
    errore = sqrt(sum(err_d) / length(eps_pl));
end