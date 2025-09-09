classdef Misure
    properties
        provino
        sperimentali
        valoriIngegneristici
        valoriVeri
        epsilonPlastico
    end

    methods
        function obj = Misure(provino, sperimentali, valoriIngegneristici, valoriVeri, epsilonPlastico)
            % Costruttore standard: riceve tutti gli oggetti già calcolati
            obj.provino = provino;
            obj.sperimentali = sperimentali;
            obj.valoriIngegneristici = valoriIngegneristici;
            obj.valoriVeri = valoriVeri;
            obj.epsilonPlastico = epsilonPlastico;
        end
    end

    methods (Static)
        function obj = fromConstants(misureProvino, xlsxFile, sheet, range)
            % Costruttore statico: crea l'oggetto a partire dai dati di input
            provino = DatiProvino(misureProvino(1), misureProvino(2), misureProvino(3), misureProvino(4));
            sperimentali = ValoriSperimentali(xlsxFile, sheet, range);
            valoriIngegneristici = StatoTensioneDeformazione.fromSperimentali(sperimentali, provino);
            valoriVeri = StatoTensioneDeformazione.fromEngineering(valoriIngegneristici);
            epsilonPlastico = valoriVeri.epsilon - valoriVeri.sigma / provino.E;
            obj = Misure(provino, sperimentali, valoriIngegneristici, valoriVeri, epsilonPlastico);
        end

        function obj = realEpsilonBetween(minVal, maxVal, misure)
            % Costruttore statico: filtra un oggetto Misure esistente in base a epsilon reale
            mask = misure.valoriVeri.epsilon >= minVal & misure.valoriVeri.epsilon <= maxVal;
            % Filtra tutte le proprietà che sono vettori
            provino = misure.provino;
            sperimentali = misure.sperimentali;
            valoriIngegneristici = misure.valoriIngegneristici;
            valoriVeri = misure.valoriVeri;
            epsilonPlastico = misure.epsilonPlastico;

            % Applica la maschera alle proprietà vettoriali
            sperimentali.deltaL = sperimentali.deltaL(mask);
            sperimentali.F = sperimentali.F(mask);
            valoriIngegneristici.epsilon = valoriIngegneristici.epsilon(mask);
            valoriIngegneristici.sigma = valoriIngegneristici.sigma(mask);
            valoriVeri.epsilon = valoriVeri.epsilon(mask);
            valoriVeri.sigma = valoriVeri.sigma(mask);
            epsilonPlastico = epsilonPlastico(mask);

            obj = Misure(provino, sperimentali, valoriIngegneristici, valoriVeri, epsilonPlastico);
        end

        function [obj, mask] = fromSpostamentoBetween(minVal, maxVal, misure)
            % Costruttore statico: filtra un oggetto Misure esistente in base a deltaL (spostamento)
            mask = misure.sperimentali.deltaL > minVal & misure.sperimentali.deltaL < maxVal;
            provino = misure.provino;
            sperimentali = misure.sperimentali;
            valoriIngegneristici = misure.valoriIngegneristici;
            valoriVeri = misure.valoriVeri;
            epsilonPlastico = misure.epsilonPlastico;

            sperimentali.deltaL = sperimentali.deltaL(mask);
            sperimentali.F = sperimentali.F(mask);
            valoriIngegneristici.epsilon = valoriIngegneristici.epsilon(mask);
            valoriIngegneristici.sigma = valoriIngegneristici.sigma(mask);
            valoriVeri.epsilon = valoriVeri.epsilon(mask);
            valoriVeri.sigma = valoriVeri.sigma(mask);
            epsilonPlastico = epsilonPlastico(mask);

            obj = Misure(provino, sperimentali, valoriIngegneristici, valoriVeri, epsilonPlastico);
        end
    end
end