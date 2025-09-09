classdef GestoreAnsys
    properties
        ansysPath      % Percorso eseguibile Ansys
        journalScript  % Percorso script journal .wbjn
        projectPath    % Percorso progetto Ansys
        paramFile      % Percorso file parametri JSON
        logFile        % Percorso file di log per lo script journal
    end

    methods
        function obj = GestoreAnsys(ansysPath, journalScript, projectPath, paramFile, logFile)
            obj.ansysPath = ansysPath;
            obj.journalScript = journalScript;
            obj.projectPath = projectPath;
            obj.paramFile = paramFile;
            obj.logFile = logFile;
            % Se il file dei parametri non esiste, crealo vuoto
            if ~isfile(obj.paramFile)
                fid = fopen(obj.paramFile, 'w');
                if fid ~= -1
                    fwrite(fid, '{}', 'char');
                    fclose(fid);
                end
            end
        end

        function scriviParametri(obj, parametri)
            % Scrive i parametri nel file JSON che sarà letto dallo script journal
            fid = fopen(obj.paramFile, 'w');
            if fid == -1
                error('Impossibile aprire il file parametri per la scrittura: %s', obj.paramFile);
            end
            jsonStr = jsonencode(parametri);
            fwrite(fid, jsonStr, 'char');
            fclose(fid);
        end

        function [status, cmdout] = esegui(obj)
            % Esegue Ansys Workbench impostando le variabili d'ambiente per lo script journal
            envVars = sprintf('set TESI_PARAM_PATH=%s && set TESI_LOG_PATH=%s && ', obj.paramFile, obj.logFile);
            cmd = sprintf('%s"%s" -B -R "%s" -F "%s"', envVars, obj.ansysPath, obj.journalScript, obj.projectPath);
            [status, cmdout] = system(cmd);
        end
    end
end