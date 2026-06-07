# ============================================================
#  Planification et ordonnancement d'un bloc opératoire
#  Modèle de programmation linéaire - Minimisation du makespan
#  Projet IT45 - 2026
# ============================================================

# --------------- PARAMÈTRES SCALAIRES ---------------

param n > 0 integer;   # Nombre de patients
param m > 0 integer;   # Nombre de salles d'opération

# --------------- ENSEMBLES (dérivés de n et m) ---------------

set I := 1..n;    # Ensemble des patients
set K := 1..m;    # Ensemble des salles d'opération

# --------------- PARAMÈTRES ---------------

param p{I} >= 0;              # Durée opératoire du patient i (en minutes)
param M := sum{i in I} p[i]; # Grande constante M : borne sup. du makespan

# --------------- VARIABLES DE DÉCISION ---------------

# x[i,k] = 1 si le patient i est opéré dans la salle k, 0 sinon
var x{I, K} binary;

# y[i,j,k] = 1 si l'intervention i précède l'intervention j dans la salle k
# (définie uniquement pour i < j afin d'éviter la redondance)
var y{i in I, j in I, k in K : i < j} binary;

# s[i] >= 0 : heure de début de l'intervention i (en minutes depuis l'ouverture)
var s{I} >= 0;

# Cmax : makespan — durée totale du bloc opératoire
var Cmax >= 0;

# --------------- FONCTION OBJECTIF ---------------

minimize makespan:
    Cmax;

# --------------- CONTRAINTES ---------------

# (C1) Chaque patient est affecté à exactement une salle d'opération
subject to affectation_unique{i in I}:
    sum{k in K} x[i,k] = 1;

# (C2) Le makespan est au moins égal à la date de fin de chaque intervention
subject to borne_makespan{i in I}:
    Cmax >= s[i] + p[i];

# (C3a) Pas de chevauchement — si i précède j dans la salle k :
#        s[j] >= s[i] + p[i]
#        Cette contrainte est « désactivée » (via la grande constante M)
#        dès que i et j ne sont pas dans la même salle k, ou que i ne précède pas j.
subject to seq_ij{i in I, j in I, k in K : i < j}:
    s[j] >= s[i] + p[i]
             - M * (1 - y[i,j,k])
             - M * (1 - x[i,k])
             - M * (1 - x[j,k]);

# (C3b) Symétrique : si j précède i dans la salle k :
#        s[i] >= s[j] + p[j]
subject to seq_ji{i in I, j in I, k in K : i < j}:
    s[i] >= s[j] + p[j]
             - M * y[i,j,k]
             - M * (1 - x[i,k])
             - M * (1 - x[j,k]);
