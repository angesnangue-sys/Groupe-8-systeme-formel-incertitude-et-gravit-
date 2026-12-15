%============================================================================

% GROUPE 8 : INCERTITUDE ET GRAVITE
% Prototype de developpement
% Donnees fictives pour les tests
%============================================================================

%----------------------------------------------------------------------------
% 1. DONNEES DE TEST 
%----------------------------------------------------------------------------

hypothese(a, o.85).
hypothese(b, o.60).
hypothese(c, o.25).


%----------------------------------------------------------------------------
% 2. VALIDATION DES HYPOTHESES
%----------------------------------------------------------------------------

hypothese_valide(hypothese(Id, Score)) :- atom(Id), number(Score), Score >= 0, Score =< 1.

valider_hypotheses(Hypotheses) :- is_list(Hypotheses), maplist(hypothese_valide, Hypotheses).

%-------------------------------------------------------------------------------
% 3. COMPARAISON DES HYPOTHESES
%--------------------------------------------------------------------------------

comparer_hypotheses(Ordre, hypothese(IdA, ScoreA), hypothese(IdB, ScoreB)) :- ( ScoreA > ScoreB -> Ordre = (<); ScoreA < ScoreB -> Ordre = (>); compare(Ordre, IdA, IdB)).


%----------------------------------------------------------------------------------------
% 4. CLASSEMENT DECROISSANT
%-----------------------------------------------------------------------------------------

classer_hypotheses(Hypotheses, Classees) :- valider_hypotheses(Hypotheses), predsort(comparer_hypotheses, Hypotheses, Classees).

%-------------------------------------------------------------------------------------------
% 5. MEILLEURE HYPOTHESE
%-------------------------------------------------------------------------------------------

meilleure_hypothese(Hypotheses, Meilleure) :- classer_hypotheses(Hypotheses, Classees), Classees = [Meilleure | _].

%------------------------------------------------------------------------------------
% 6. DETECTION D AMBIGUITE
%------------------------------------------------------------------------------------

evaluer_ambiguite(Hypotheses, Seuil, Resultat) :- 
    number(Seuil), 
    Seuil >= 0, 
    Seuil =< 1,

    classer_hypotheses(Hypotheses, Classees),

    (Classees = [hypothese(_, Score1), hypothese(_, Score2) | _] -> Ecart is Score1 - Score2, ( Ecart =< Seuil -> Resultat = ambigu; Resultat = non_ambigu); Resultat = hypotheses_insuffisantes).


%------------------------------------------------------------------------------------------
% 7. EVALUATION DE LA GRAVITE
%------------------------------------------------------------------------------------------

% Hierarchie provisoire des niveaux

niveau_priorite(faible, 1).
niveau_priorite(moderee, 2).
niveau_priorite(elevee, 3).
niveau_priorite(critique, 4).

% validation des indicateurs

indicateur_valide(indicateur_gravite(Niveau)) :- niveau_priorite(Niveau, _).

% Evaluation generale

evaluer_gravite(Faits, Hypotheses, Niveau, Alerte) :- 
    is_list(Faits),
    is_list(Hypotheses),

    maplist(indicateur_valide, Faits),

    findall(Priorite, (member(indicateur_gravite(N), Faits), niveau_priorite(N, Priorite)), Priorites),

    determiner_niveau(Priorites, Niveau),

    generer_alerte(Niveau, Alerte). 

% Determination du niveau le plus eleve

determiner_niveau([], indetermine).

determiner_niveau(Priorites, Niveau) :- 
    Priorites \= [],
    max_list(Priorites, Maximum),
    niveau_priorite(Niveau, Maximum).

% Generation de l Alerte

generer_alerte(faible, alerte_simple).
generer_alerte(moderee, alerte_a_verifier).
generer_alerte(elevee, alerte_prioritaire).
generer_alerte(critique, alerte_urgente).
generer_alerte(indetermine, evaluation_incomplete).

%------------------------------------------------------------------------
% 8. SELECTION DES INFORMATIONS COMPLEMENTAIRES
%------------------------------------------------------------------------

% Donnees fictives pour les tests

information_candidate(verification_a, 0.90).
information_candidate(verification_b, 0.75).
information_candidate(verification_c, 0.40).

% validation des informations candidates

information_valide(information(Id, Utilite)) :- 
    atom(Id),
    number(Utilite),
    Utilite >= 0,
    Utilite =< 1.

% Comparaison des informations 

comparer_informations(Ordre, information(IdA, UtiliteA), information(IdB, UtiliteB)) :- 
    ( UtiliteA > UtiliteB -> Ordre = (<);
      UtiliteA < UtiliteB -> Ordre = (>);
      compare(Ordre, IdA, IdB)
    ).

% Classement des informations par Utilite

classer_informations(Informations, Classees) :-
    is_list(Informations),
    maplist(information_valide, Informations),

    predsort(
        comparer_informations,
        Informations,
        Classees
    ).

% Selection de la meilleure information

selectionner_information(Informations, Resultat) :-

classer_informations(Informations, Classees),
    (Classees = [Meilleure | _] -> Resultat = Meilleure; Resultat = aucune_information_disponible).

% Conversion des donnees fictives en liste

charger_informations(Informations) :- 
    findall(
        information(Id, Utilite),
        information_candidate(Id, Utilite),
        Informations
    ).

%================================================================
% 9. MOTEUR CENTRAL DU GROUPE 8
%================================================================

executer_module_g8(
    Hypotheses,
    Faits,
    Informations,
    Seuil,
    Resultat
) :-
    classer_hypotheses(Hypotheses, Classees),
    meilleure_hypothese(Hypotheses, Meilleure),
    evaluer_ambiguite(Hypotheses, Seuil, Ambiguite),
    evaluer_gravite(Faits, Hypotheses, Niveau, Alerte),

    selectionner_information(Informations, Information),

        Resultat = resultat_g8(
            Classees,
            Meilleure,
            Ambiguite,
            Niveau,
            Alerte,
            Information
        ).

        
