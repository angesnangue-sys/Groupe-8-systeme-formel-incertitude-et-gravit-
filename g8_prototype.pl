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


