classdef StatoTensioneDeformazione
    properties
        epsilon double % Deformazione
        sigma   double % Tensione
    end
    methods
        function obj = StatoTensioneDeformazione(epsilon, sigma)
            obj.epsilon = epsilon;
            obj.sigma = sigma;
        end
    end
    methods (Static)
        function obj = fromSperimentali(sperimentali, datiProvino)
            % Calcola la deformazione e la tensione a partire dalle misure sperimentali
            epsilon = sperimentali.deltaL / datiProvino.L0;
            sigma = sperimentali.F / datiProvino.A0;
            obj = StatoTensioneDeformazione(epsilon, sigma);
        end
        
        function obj = fromEngineering(statoTensioneDeformazione)
            % Calcola la deformazione e la tensione a partire da valori in ingegneria
            epsilon = log(1 + statoTensioneDeformazione.epsilon);
            sigma = statoTensioneDeformazione.sigma .* (1 + statoTensioneDeformazione.epsilon);
            obj = StatoTensioneDeformazione(epsilon, sigma);
        end
    end
end