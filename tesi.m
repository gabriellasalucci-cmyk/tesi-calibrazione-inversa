addpath("functions");
clear;
close all;
clc;

%% --- CONFIGURAZIONE ---
ansysProjectName = 'tesi';
ansysPath = 'C:\Program Files\ANSYS Inc\v232\Framework\bin\Win64\runwb2.bat';

%% --- COSTANTI E PERCORSI ---
projectRoot = pwd;
logDir = fullfile(projectRoot, 'logs');
if ~exist(logDir, 'dir')
    mkdir(logDir);
end
logFiles = struct( ...
    'journal', fullfile(logDir, 'journal.log'), ...
    'dpf',     fullfile(logDir, 'dpf.log'), ...
    'matlab',  fullfile(logDir, 'matlab.log') ...
);

ansysProjectDir = fullfile(projectRoot, 'ansys-project');
inputOutputDir = fullfile(projectRoot, 'input-output');
journalDir = fullfile(projectRoot, 'journal');
pythonCodeDir = fullfile(projectRoot, 'python-code');

ansysProjectPath = fullfile(ansysProjectDir, [ansysProjectName, '.wbpj']);
journalScript = fullfile(journalDir, 'setAnsysParams.wbjn');
paramsFile = fullfile(inputOutputDir, 'params_in.json');
resultsFile = fullfile(inputOutputDir, 'results_out.json');
pythonScript = fullfile(pythonCodeDir, 'extract_reaction_force.py');
rstFile = fullfile(ansysProjectDir, [ansysProjectName, '_files'], 'dp0', 'SYS-1', 'MECH', 'file.rst');
xlsxFile = fullfile(inputOutputDir, 'Dati_sperimentali.xlsx');
venvPath = fullfile(pythonCodeDir, 'venv');

%% --- LOG DEI PERCORSI ---
fid = fopen(logFiles.matlab, 'w');
if fid ~= -1
    fprintf(fid, 'ansysPath: %s\n', ansysPath);
    fprintf(fid, 'ansysProjectPath: %s\n', ansysProjectPath);
    fprintf(fid, 'journalScript: %s\n', journalScript);
    fprintf(fid, 'paramsFile: %s\n', paramsFile);
    fprintf(fid, 'resultsFile: %s\n', resultsFile);
    fprintf(fid, 'pythonScript: %s\n', pythonScript);
    fprintf(fid, 'rstFile: %s\n', rstFile);
    fprintf(fid, 'xlsxFile: %s\n', xlsxFile);
    fprintf(fid, 'venvPath: %s\n', venvPath);
    fprintf(fid, 'logFiles.journal: %s\n', logFiles.journal);
    fprintf(fid, 'logFiles.dpf: %s\n', logFiles.dpf);
    fprintf(fid, 'logFiles.matlab: %s\n', logFiles.matlab);
    fclose(fid);
end

%% --- CONTROLLO CONFIGURAZIONE ---
if ~isfile(ansysPath), error('Eseguibile di Ansys non trovato.'); end
if ~isfile(ansysProjectPath), error('Progetto Ansys non trovato.'); end
if ~isfile(journalScript), error('Script Journal Ansys non trovato.'); end
if ~isfile(pythonScript), error('Script Python non trovato.'); end
if ~isfile(xlsxFile), error('File di dati sperimentali non trovato.'); end

%% --- MISURE ---
fprintf('Carico dati sperimentali...\n');
misure = Misure.fromConstants([12, 1.1, 80, 68672], xlsxFile, 'Es3 (Voce Traz)', 'A7:B919');

fprintf('Grafico i valori sperimentali della forza in relazione allo spostamento\n');
grafica( ...
    misure.sperimentali.deltaL, ...
    misure.sperimentali.F, ...
    'Prova Trazione F-{\DeltaL} Sperimentale', ...
    '{\DeltaL} [mm]', ...
    'F [N]', ...
    {'Forza sperimentale'} ...
);
fprintf('Grafico i valori ingegneristici rispetto ai veri\n');
grafica( ...
    misure.valoriIngegneristici.epsilon, ...
    misure.valoriIngegneristici.sigma, ...
    misure.valoriVeri.epsilon, ...
    misure.valoriVeri.sigma, ...
    'Valori ingegneristici vs veri', ...
    'epsilon', ...
    'sigma', ...
    {'Valori ingegneristici', 'Valori veri'} ...
);

%% --- OTIMMIZZAZIONE SIGMA ---

% Parametri di tentativo
parametri = [
    struct('name', 'Sy0','value', 130, 'ansysParam', 'P1','unit', '[MPa]'),...
    struct('name', 'A','value', 250, 'ansysParam', 'P3','unit', '[MPa]'),...
    struct('name', 'b','value', 16, 'ansysParam', 'P4','unit', ''),...
    struct('name', 'A0','value', 130, 'ansysParam', 'P2','unit', '[MPa]')
];

valoriParametri = [parametri.value];

% Finestratura delle misure
misureFinestrate = Misure.realEpsilonBetween(0.002, 0.19, misure);

% Ottimizzazione via sigma
ottimizzazioneSigma = struct('iniziale', DatiOttimizzazioneSigma.fromConstants(valoriParametri, misureFinestrate));
fprintf('Errore con paramettri di tentativo: %f\n', ottimizzazioneSigma.iniziale.errore);
ottimizzazioneSigma.finale = ottimizzaSigma(valoriParametri, misureFinestrate);
fprintf('Errore minimo: %f\n', ottimizzazioneSigma.finale.errore);
grafica(misureFinestrate.epsilonPlastico, misureFinestrate.valoriVeri.sigma, misureFinestrate.epsilonPlastico, ottimizzazioneSigma.finale.sigma, ...
    'Confronto tra tensione vera e modello di Voce', ...
    'Deformazione plastica [mm/mm]', 'Tensione [MPa]', ...
    {'Tensione vera', 'Voce (parametri ottimizzati)'});

for i = 1:numel(parametri)
    parametri(i).value = ottimizzazioneSigma.finale.parametri(i);
end
fprintf('Parametri ottimizzati per sigma:\n');
disp(struct2table(parametri));

%% --- CONFIGURAZIONE ED ESECUZIONE ANSYS ---
gestoreAnsys = GestoreAnsys(ansysPath, journalScript, ansysProjectPath, paramsFile, logFiles.journal);
fprintf('Scrittura parametri in %s...\n', paramsFile);
gestoreAnsys.scriviParametri(parametri);
fprintf('Eseguo Ansys...\n');
[status, cmdout] = gestoreAnsys.esegui();

% %% --- LETTURA RISULTATI Ansys ---
if status ~= 0
    disp(cmdout);
    error("Errore durante l'esecuzione di Ansys.");
end
fprintf('Ansys eseguito correttamente.\n');

%% --- GESTIONE PYTHON E SCRIPT DPF ---
% Crea e configura il gestore Python
gestorePy = GestorePython(venvPath);

% Installa le dipendenze necessarie
gestorePy.installaDipendenze({'ansys-dpf-core', 'ansys-dpf-post'});

% Esegui lo script Python con i parametri richiesti
fprintf('Eseguo script Python DPF...\n');
gestorePy.eseguiScript(pythonScript, rstFile, resultsFile, logFiles.dpf);

% Leggi i risultati dal file JSON
fprintf('Lettura risultati da %s...\n', resultsFile);
forzaSimulata = jsondecode(fileread(resultsFile));

% Visualizzazione dei risultati
grafica(misure.sperimentali.deltaL, forzaSimulata, misure.sperimentali.deltaL, misure.sperimentali.F, 'Forza simulata vs sperimentale', 'Spostamento', 'Forza', {'Forza simulata', 'Forza sperimentale'})

%% --- OTIMMIZZAZIONE FORZA ---
% finestratura dei risultati
[misureFinestrateSpostamento, mask] = Misure.fromSpostamentoBetween(0.2, 16.5, misure); 
forzaSimulataFinestrata = forzaSimulata(mask);
valoriParametri = [parametri.value];

% Ottimizzazione via forza
ottimizzazioneForza = struct('iniziale', DatiOttimizzazioneForza.fromConstants(valoriParametri, misureFinestrateSpostamento));
fprintf('Errore iniziale forza: %f\n', ottimizzazioneForza.iniziale.errore);
ottimizzazioneForza.finale = ottimizzaForza(valoriParametri, misureFinestrateSpostamento);
fprintf('Errore minimo forza: %f\n', ottimizzazioneForza.finale.errore);

for i = 1:numel(parametri)
    parametri(i).value = ottimizzazioneForza.finale.parametri(i);
end
fprintf('Parametri ottimizzati per la forza:\n');
disp(struct2table(parametri));

grafica( misureFinestrateSpostamento.sperimentali.deltaL,  misureFinestrateSpostamento.sperimentali.F,  misureFinestrateSpostamento.sperimentali.deltaL, ottimizzazioneForza.finale.forza, ...
    'Confronto tra forza sperimentale e forza simulata ottimizzata', ...
    'Spostamento [mm]', 'Forza [N]', ...
    {'Forza sperimentale', 'Forza ottimizzata'});

fprintf('Scrittura parametri in %s...\n', paramsFile);
gestoreAnsys.scriviParametri(parametri);
fprintf('Eseguo Ansys...\n');
[status, cmdout] = gestoreAnsys.esegui();

disp('Terminata esecuzione MATLAB.');
