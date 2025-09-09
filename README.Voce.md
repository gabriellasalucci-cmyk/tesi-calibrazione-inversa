# Analisi della Funzione `calcolaErroreTrazione.m`

## Descrizione Generale

Lo scopo principale della funzione `calcolaErroreTrazione.m` è **quantificare la differenza (l'errore)** tra una curva di trazione sperimentale (cioè, misurata in laboratorio) e una curva di trazione teorica, calcolata utilizzando un modello matematico di incrudimento.

Il commento nel codice, `% Funzione per calcolare l'errore (da passare a fmincon)`, è fondamentale: ci dice che questa funzione non è pensata per essere usata da sola, ma per essere l'**"obiettivo" di un algoritmo di ottimizzazione** come `fmincon` di MATLAB. L'ottimizzatore cercherà di minimizzare il valore restituito da questa funzione per trovare i parametri del modello che meglio descrivono i dati sperimentali.

## Riferimento alla "Voce Hardening Law"

La funzione implementa una versione modificata della legge di incrudimento di Voce. La formula matematica al centro della funzione è:

```matlab
sigma(i) = sy0 + A * (1 - exp(-b * eps_pl(i))) + A0 * eps_pl(i);
```

Analizziamola:

*   **`sy0`**: Rappresenta la **tensione di snervamento iniziale** del materiale. È il punto di partenza della deformazione plastica.
*   **`A * (1 - exp(-b * eps_pl(i)))`**: Questo è il termine non lineare che rappresenta la **legge di Voce classica**. Descrive un incrudimento che satura: all'aumentare della deformazione plastica (`eps_pl`), la tensione cresce sempre più lentamente, tendendo a un valore massimo (il "plateau" di saturazione).
    *   `A` e `b` sono i parametri che definiscono la forma di questa curva di saturazione.
*   **`A0 * eps_pl(i)`**: Questo è un **termine di incrudimento lineare**. Aggiunge un aumento di tensione direttamente proporzionale alla deformazione plastica. Questo termine è spesso aggiunto al modello di Voce per descrivere meglio il comportamento di materiali che non mostrano una saturazione perfetta.

In sintesi, la funzione utilizza un modello combinato **Voce + Lineare** per prevedere la tensione (`sigma`) a un dato livello di deformazione plastica (`eps_pl`).

---

## Schema di Funzionamento

```
+---------------------------------+
|   Dati Sperimentali (Input 1)   |
|   - Vettore pl_sigma (σ)        |
|   - Vettore eps_pl (ε)          |
+---------------------------------+
                |
                v
+---------------------------------+      +-----------------------------------------+
|   Algoritmo di Ottimizzazione   |----->|      Parametri del Modello (Input 2)    |
|   (es. fmincon in MATLAB)       |      |      - Vettore params = [sy0, A, b, A0]   |
+---------------------------------+      +-----------------------------------------+
     |
     | Chiama ripetutamente la funzione con
     | diversi 'params' per minimizzare l'errore
     |
     v
+-----------------------------------------------------------------------------------+
|                                                                                   |
|                          Funzione: calcolaErroreTrazione.m                          |
|                                                                                   |
|   1. Inizializzazione:                                                            |
|      - Estrae i parametri: sy0, A, b, A0 dal vettore 'params'.                     |
|                                                                                   |
|   2. Calcolo Iterativo (per ogni punto dei dati sperimentali):                    |
|      - Prende un valore di deformazione plastica 'eps_pl(i)'.                     |
|      - Calcola la tensione teorica 'sigma(i)' usando la legge di Voce + Lineare:  |
|        sigma(i) = sy0 + A*(1-exp(-b*eps_pl(i))) + A0*eps_pl(i)                      |
|      - Calcola l'errore quadratico per quel punto:                                |
|        err_d(i) = (pl_sigma(i) - sigma(i))^2                                      |
|                                                                                   |
|   3. Calcolo dell'Errore Finale:                                                  |
|      - Somma tutti gli errori quadratici: sum(err_d).                             |
|      - Calcola la media: sum(err_d) / numero_di_punti.                            |
|      - Calcola la radice quadrata della media (RMSE - Root Mean Square Error):    |
|        errore = sqrt(...)                                                         |
|                                                                                   |
+-----------------------------------------------------------------------------------+
     |
     | Restituisce un singolo valore numerico
     |
     v
+---------------------------------+
|      Output: 'errore' (scalare) |
+---------------------------------+
     |
     | L'ottimizzatore usa questo valore per
     | generare un nuovo set di 'params'
     | e il ciclo ricomincia.
     |
```

## Come Riceve i Parametri e Come Viene Utilizzata

1.  **`params`**: Questo è il vettore più importante nel contesto dell'ottimizzazione. **Non viene definito manualmente dall'utente**, ma viene **generato e modificato dall'algoritmo `fmincon`**. L'algoritmo parte da una stima iniziale e, a ogni iterazione, propone un nuovo vettore `params` nel tentativo di trovare la combinazione che produce l' `errore` più basso.
2.  **`pl_sigma` e `eps_pl`**: Questi sono i **dati fissi**, ovvero le colonne di dati di stress e deformazione plastica ottenute da una prova di trazione reale. Vengono passati alla funzione come argomenti costanti durante tutto il processo di ottimizzazione.

In pratica, l'utilizzo tipico in uno script MATLAB sarebbe simile a questo:

```matlab
% 1. Caricare i dati sperimentali
dati = ValoriSperimentali(); % Supponiamo che questa funzione carichi i dati
pl_sigma = dati.sigma;
eps_pl = dati.eps;

% 2. Definire una stima iniziale per i parametri
params_iniziali = [200, 500, 10, 50]; % [sy0, A, b, A0]

% 3. Creare un "function handle" per la funzione di errore
funzione_errore = @(p) calcolaErroreTrazione(p, pl_sigma, eps_pl);

% 4. Chiamare l'ottimizzatore
% fmincon cercherà i 'params_ottimali' che minimizzano il risultato
% di funzione_errore(params)
params_ottimali = fmincon(funzione_errore, params_iniziali, ...);

% Il risultato 'params_ottimali' conterrà i valori di sy0, A, b, A0
% che meglio approssimano la curva sperimentale.
```