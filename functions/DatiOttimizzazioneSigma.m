classdef DatiOttimizzazioneSigma
    properties
        parametri
        sigma
        errore
    end
    methods
        function obj = DatiOttimizzazioneSigma(parametri, sigma, errore)
            % Costruttore: inizializza i dati di ottimizzazione
            obj.parametri = parametri;  % Parametri ottimizzati
            obj.sigma = sigma;          % Valori di sigma calcolati
            obj.errore = errore;        % Errore associato all'ottimizzazione
        end
    end
    methods (Static)
        function obj = fromConstants(parametri, misure)
            errore = calcolaErroreTrazione(parametri, misure.valoriVeri.sigma, misure.epsilonPlastico);
            sigma = calcolaSigma(parametri, misure.epsilonPlastico);
            obj = DatiOttimizzazioneSigma(parametri, sigma, errore);
        end
    end
end