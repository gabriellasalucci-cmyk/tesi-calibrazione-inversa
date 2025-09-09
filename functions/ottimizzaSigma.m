function ottimizzati = ottimizzaSigma(parametri, misure)
    fun = @(params) calcolaErroreTrazione(params, misure.valoriVeri.sigma, misure.epsilonPlastico);
    [parametriOttimizzati, errore] = fmincon(fun, parametri, [], [], [], [], [0, 0, 0, 0], [Inf, Inf, Inf, Inf], [], optimoptions('fmincon','Display','off'));
    ottimizzati = DatiOttimizzazioneSigma(parametriOttimizzati, calcolaSigma(parametriOttimizzati, misure.epsilonPlastico), errore);
end