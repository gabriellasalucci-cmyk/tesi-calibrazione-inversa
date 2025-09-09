classdef DatiOttimizzazioneForza
    properties
        parametri
        forza
        errore
    end
    methods
        function obj = DatiOttimizzazioneForza(parametri, forza, errore)
            % Costruttore: inizializza i dati di ottimizzazione
            obj.parametri = parametri;  % Parametri ottimizzati
            obj.forza = forza;          % Valori di forza calcolati
            obj.errore = errore;        % Errore associato all'ottimizzazione
        end
    end
    methods (Static)
        function obj = fromConstants(parametri, misure)
            errore = calcolaErroreForza(parametri, misure.provino.A0, misure.sperimentali.F, misure.epsilonPlastico, misure.valoriIngegneristici.epsilon);
            forza = calcolaForza(parametri, misure.provino.A0,misure.epsilonPlastico, misure.valoriIngegneristici.epsilon);
            obj = DatiOttimizzazioneForza(parametri, forza, errore);
        end
    end
end