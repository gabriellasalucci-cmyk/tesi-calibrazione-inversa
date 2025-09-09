function ottimizzati = ottimizzaForza(parametri, misure)
    % Calcola i dati di ottimizzazione della forza
    % parametri: vettore dei parametri ottimizzati
    % misure: struttura contenente i dati sperimentali
    
    fun = @(params) calcolaErroreForza(params, misure.provino.A0, misure.sperimentali.F, misure.epsilonPlastico, misure.valoriIngegneristici.epsilon);
    [parametriOttimizzati, errore] = fmincon(fun, parametri, [], [], [], [], [0, 0, 0, 0], [Inf, Inf, Inf, Inf], [], optimoptions('fmincon','Display','off'));
    ottimizzati = DatiOttimizzazioneForza(parametriOttimizzati, calcolaForza(parametriOttimizzati, misure.provino.A0, misure.epsilonPlastico, misure.valoriIngegneristici.epsilon), errore);
end