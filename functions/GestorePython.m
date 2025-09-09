classdef GestorePython
    properties
        percorsoVenv        % Percorso dell'ambiente virtuale
        eseguibilePython    % Percorso dell'eseguibile python nella venv
    end

    methods
        function obj = GestorePython(percorsoVenv)
            % Costruttore: controlla Python, crea la venv se necessario
            if ~GestorePython.pythonInstallato()
                error('Python non è installato o non è nel PATH.');
            end
            obj.percorsoVenv = percorsoVenv;
            obj.eseguibilePython = fullfile(percorsoVenv, 'Scripts', 'python.exe');
            if ~isfolder(percorsoVenv) || ~isfile(obj.eseguibilePython)
                fprintf('Creo ambiente virtuale in %s...\n', percorsoVenv);
                [status, ~] = system(sprintf('python -m venv "%s"', percorsoVenv));
                if status ~= 0
                    error('Creazione ambiente virtuale fallita.');
                end
            end
        end

        function installaDipendenze(obj, dipendenze)
            % dipendenze: cell array di nomi pacchetti (es: {'numpy', 'matplotlib'})
            for i = 1:numel(dipendenze)
                pkg = dipendenze{i};
                if ~obj.dipendenzaInstallata(pkg)
                    fprintf('Installo pacchetto Python: %s\n', pkg);
                    cmd = sprintf('"%s" -m pip install %s', obj.eseguibilePython, pkg);
                    [status, out] = system(cmd);
                    if status ~= 0
                        error('Installazione di %s fallita:\n%s', pkg, out);
                    end
                end
            end
        end

        function eseguiScript(obj, percorsoScript, varargin)
            % Esegue uno script Python con argomenti opzionali
            % Ogni argomento viene racchiuso tra virgolette doppie
            args = [{percorsoScript}, varargin];
            args_str = strjoin(cellfun(@(s) ['"' char(string(s)) '"'], args, 'UniformOutput', false), ' ');
            cmd = sprintf('"%s" %s', obj.eseguibilePython, args_str);
            % fprintf('Comando: %s\n', cmd);
            [status, out] = system(cmd);
            if status ~= 0
                error('Esecuzione script Python fallita:\n%s', out);
            else
                disp(out);
            end
        end

        function tf = dipendenzaInstallata(obj, pkg)
            % Controlla se un pacchetto è installato nella venv
            cmd = sprintf('"%s" -m pip show %s', obj.eseguibilePython, pkg);
            [status, ~] = system(cmd);
            tf = (status == 0);
        end
    end

    methods (Static)
        function tf = pythonInstallato()
            % Controlla se python è disponibile nel PATH
            if ispc
                [status, ~] = system('python --version');
            else
                [status, ~] = system('python3 --version');
            end
            tf = (status == 0);
        end
    end
end