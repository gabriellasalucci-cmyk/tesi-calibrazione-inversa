import os
import sys
import json

# Importa il core di Ansys DPF
from ansys.dpf import core as dpf

file_log = None

def stampa_log(messaggio):
    """Stampa a console e scrive su file di log"""
    print(messaggio)
    sys.stdout.flush()
    if file_log:
        with open(file_log, 'a', encoding='utf-8') as f:
            f.write(messaggio + '\n')

def estrai_forza_reazione_totale(file_rst, file_output_json):
    """
    Estrae la somma assoluta della forza di reazione lungo Y per ogni passo temporale
    da un file .rst e salva i dati in un file JSON.
    """
    try:
        # Avvia un server DPF locale
        dpf.start_local_server()
        stampa_log("Server DPF avviato.")

        # Carica il modello Ansys
        modello = dpf.Model(file_rst)
        stampa_log(f"Modello '{file_rst}' caricato.")

        # Ottieni i passi temporali
        supporto_frequenze = modello.metadata.time_freq_support
        passi_temporali = supporto_frequenze.time_frequencies.data
        stampa_log(f"Trovati {len(passi_temporali)} passi temporali.")

        if len(passi_temporali) == 0:
            stampa_log("Attenzione: Nessun passo temporale trovato nel file dei risultati.")
            return

        # Lista per memorizzare i risultati
        dati_forza_reazione = []

        # Crea l'operatore di forza di reazione
        operatore_forza = modello.results.reaction_force()

        # Itera su ogni passo temporale
        for i, valore_tempo in enumerate(passi_temporali):
            indice_tempo = i + 1

            # Definisci lo scoping temporale per il passo corrente
            scoping_tempo = dpf.Scoping(ids=[indice_tempo], location=dpf.locations.time_freq)
            operatore_forza.inputs.time_scoping.connect(scoping_tempo)

            # Esegui l'operatore per ottenere il FieldsContainer
            contenitore_forze = operatore_forza.eval()

            # Estrai il Field dal FieldsContainer (dovrebbe essercene solo uno)
            campo_forza_totale = contenitore_forze[0]

            somma_assoluta_fy = abs(campo_forza_totale.data[:, 1]).sum()
            dati_forza_reazione.append(float(somma_assoluta_fy))

        # Scrivi i risultati nel file JSON di output
        with open(file_output_json, 'w') as f:
            json.dump(dati_forza_reazione, f, indent=4)

        stampa_log(f"Estrazione completata. Dati salvati in '{file_output_json}'.")

    except Exception as e:
        messaggio_errore = f"Errore durante l'estrazione: {e}"
        stampa_log(messaggio_errore)
        stampa_log(f"Tipo di errore: {type(e).__name__}")
        import traceback
        traccia = traceback.format_exc()
        stampa_log(f"Traceback:\n{traccia}")
        sys.exit(1)
    finally:
        # Assicura che il server DPF venga spento
        dpf.server.shutdown_all_session_servers()
        stampa_log("Server DPF arrestato.")

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Uso: python extract_reaction_forces.py <input.rst> <output.json> <log_file>")
        print("Esempio: python extract_reaction_forces.py analisi.rst forze_reazione.json dpf.log")
        sys.stdout.flush()
        sys.exit(1)

    file_rst = sys.argv[1]
    file_output_json = sys.argv[2]
    file_log = sys.argv[3]

    if os.path.exists(file_log):
        os.remove(file_log)

    if not os.path.exists(file_rst):
        print(f"Errore: Il file di input '{file_rst}' non esiste.")
        sys.stdout.flush()
        sys.exit(1)

    stampa_log(f"Inizio estrazione ANSYS DPF...")
    stampa_log(f"Input: {file_rst}")
    stampa_log(f"Output: {file_output_json}")
    stampa_log(f"File di log: {file_log}")

    estrai_forza_reazione_totale(file_rst, file_output_json)