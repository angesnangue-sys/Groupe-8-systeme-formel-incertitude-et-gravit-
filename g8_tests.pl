:- consult('g8_prototype.pl').

:- begin_tests(groupe_8).

% Test 1 : hypotheses proches 
test(hypotheses_ambigues) :- evaluer_ambiguite(
    [hypothese(a, 0.85), hypothese(b, 0.80)],
    0.10,
    ambigu
).

% Test 2 : hypotheses eloignees
test(hypotheses_non_ambigues) :- evaluer_ambiguite([hypothese(a, 0.95), hypothese(b, 0.30)], 0.10, non_ambigu).

% Test 3 : hypotheses insuffisantes
test(hypotheses_vides) :- evaluer_ambiguite([], 0.10, hypotheses_insuffisantes).

% Test 4 : aucune information disponible
test(informations_vides) :- selectionner_information([], aucune_information_disponible).

% Test 5 : meilleure information selectionnee
test(meilleure_information) :- selectionner_information([information(alpha, 0.40), information(beta, 0.90), information(gamma, 0.60)], information(beta, 0.90)).

% Test 6 : priorite critique
test(gravite_critique) :- evaluer_gravite([indicateur_gravite(faible), indicateur_gravite(critique)], [], critique, alerte_urgente).

% Test 7 : absence d indicateur
test(gravite_indeterminee) :- evaluer_gravite([], [], indetermine, evaluation_incomplete).

% Test 8 : classement des hypotheses 
test(classement_hypotheses) :- classer_hypotheses([hypothese(b, 0.60), hypothese(a, 0.85)], [hypothese(a, 0.85), hypothese(b, 0.60)]).


:- end_tests(groupe_8).
