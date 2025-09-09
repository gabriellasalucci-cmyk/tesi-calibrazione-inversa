classdef DatiProvino 
    properties
        b0  double % [mm]
        t0  double % [mm]
        L0  double % [mm]
        A0  double % [mm^2]
        E   double % [MPa]
    end
    methods
        function obj = DatiProvino(b0, t0, L0, E)
            obj.b0 = b0;  % larghezza
            obj.t0 = t0;  % spessore
            obj.L0 = L0;  % lunghezza
            obj.A0 = b0*t0;  % area iniziale
            obj.E = E;  % modulo di Young
        end
    end
end