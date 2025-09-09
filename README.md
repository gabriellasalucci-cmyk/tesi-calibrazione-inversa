# Guida all'utilizzo dello script di analisi e ottimizzazione in MATLAB
Questa guida spiega come configurare ed eseguire uno script MATLAB per analizzare dati sperimentali, ottimizzare i parametri di un modello di materiale e avviare una simulazione in ANSYS.

## Prerequisiti
Prima di iniziare, assicurati di aver installato e configurato i seguenti software:

MATLAB: lo script è scritto in MATLAB.

ANSYS Mechanical: è richiesto il percorso del file eseguibile di ANSYS per avviare la simulazione.

[Python 3.10](https://www.python.org/downloads/release/python-31018/): è necessario un ambiente Python per estrarre i risultati da ANSYS.

## Struttura del progetto
Lo script richiede una specifica organizzazione dei file in cartelle. Crea le seguenti cartelle nella directory principale del tuo progetto:

`ansys_project`: contiene il progetto ANSYS con estensione `.wbpj`.

`functions`: contiene le funzioni MATLAB personalizzate (.m).

`input-output`: contiene i file di input e output dello script (`.json`, `.xlsx`).

`journal`: contiene lo script di journal di ANSYS (`.wbjn`).

`python-code`: contiene lo script Python per estrarre i risultati (`.py`) e il suo ambiente virtuale (`venv`).

## Esecuzione

1. Copiare il progetto ansys `mio_progetto.wbpj` e la cartella contenente i file: `mio_progetto_files` nella cartella: `ansys-project`.

2. nel file `tesi.m` sezione `CONFIGURAZIONE` impostare: `ansysProjectName` con il nome del progetto anzs copiato in precedenza (es: `mio_progetto`)

3. impostare il percorso dell'eseguibile `runwb2.bat` di ansys mechanical. Percorso di default: `C:\Program Files\ANSYS Inc\v[tua-versione-ansys]\Framework\bin\Win64\runwb2.bat`

4. impostare i nomi dei parametri (`P1`,`P2`,`P3`,`P4`) come definiti da ansys nella sezione:
    ``` matlab
        struct('name', 'Sy0','value', 130, 'ansysParam', 'P1','unit', '[MPa]'),...
        struct('name', 'A','value', 250, 'ansysParam', 'P3','unit', '[MPa]'),...
        struct('name', 'b','value', 16, 'ansysParam', 'P4','unit', ''),...
        struct('name', 'A0','value', 130, 'ansysParam', 'P2','unit', '[MPa]')
    ```

5. Esegui lo script.