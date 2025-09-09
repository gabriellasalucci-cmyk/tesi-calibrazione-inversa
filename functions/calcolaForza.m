function F_i = calcolaForza(params, Ai, eps_pl, eng_eps)
    sy0 = params(1);
    A = params(2);
    b = params(3);
    A0 = params(4);
    F_i = zeros(size(eps_pl));
        % Stampa le dimensioni di tutti gli array
    % disp(['Dimensioni params: ', mat2str(size(params))]);
    % disp(['Dimensioni Ai: ', mat2str(size(Ai))]);
    % disp(['Dimensioni eps_pl: ', mat2str(size(eps_pl))]);
    % disp(['Dimensioni eng_eps: ', mat2str(size(eng_eps))]);
    % disp(['Dimensioni F_i: ', mat2str(size(F_i))]);
    for i = 1:length(eps_pl)
        F_i(i) = (sy0 + A * (1 - exp(-b * eps_pl(i))) + A0 * eps_pl(i))*Ai/(1+eng_eps(i));
    end
end