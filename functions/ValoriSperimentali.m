classdef ValoriSperimentali
    properties
        deltaL double % [mm] Allungamento (vettore)
        F      double % [N]  Forza applicata (vettore)
    end

    methods
        function obj = ValoriSperimentali(filename, sheet, range)
            % Costruttore: legge i dati da file Excel
            data = readmatrix(filename, 'Sheet', sheet, 'Range', range);
            obj.deltaL = data(:,1);
            obj.F = data(:,2);
        end
    end
end