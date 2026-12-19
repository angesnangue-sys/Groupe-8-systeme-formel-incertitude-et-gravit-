% =====================================================================
% GROUPE 8 : PROTOTYPE AUTONOME (données fictives)
% OUTIL PEDAGOGIQUE UNIQUEMENT : ne remplace pas un médecin.
% Les maladies et scores ci-dessous sont inventés pour la démonstration.
% =====================================================================

:- encoding(utf8).

% ---------------------------------------------------------------------
% Règles fictives au format commun du G1 :
% proto_regle(IdRegle, Hypothese, Antecedents, Score, Source)
% ---------------------------------------------------------------------
proto_regle(g8_proto_001, hypothese_a, [fievre, frissons],       0.70, fictif).
proto_regle(g8_proto_002, hypothese_b, [toux, fievre],           0.60, fictif).
proto_regle(g8_proto_003, hypothese_c, [raideur_nuque, fievre],  0.80, fictif).

% ---------------------------------------------------------------------
% Signes de gravité (fictifs, sources à compléter)
% ---------------------------------------------------------------------
proto_signe_gravite(difficulte_respiratoire).
proto_signe_gravite(raideur_nuque).
proto_signe_gravite(confusion).

% ---------------------------------------------------------------------
% proto_declenchee(+Faits, -IdRegle, -Hypothese, -Score)
% Une règle est déclenchée si tous ses antécédents sont dans Faits.
% ---------------------------------------------------------------------
proto_declenchee(Faits, Id, H, S) :-
    proto_regle(Id, H, Antecedents, S, _),
    subset(Antecedents, Faits).

% ---------------------------------------------------------------------
% proto_diagnostic(+Faits, -Hypotheses)
% Hypotheses : liste de hypothese(Maladie, Score, IdRegle),
% triée par score décroissant.
% Exemple : proto_diagnostic([fievre, toux], H).
%           H = [hypothese(hypothese_b, 0.6, g8_proto_002)]
% ---------------------------------------------------------------------
proto_diagnostic(Faits, Hypotheses) :-
    findall(hypothese(H, S, Id),
            proto_declenchee(Faits, Id, H, S),
            Brut),
    sort(2, @>=, Brut, Hypotheses).

% ---------------------------------------------------------------------
% proto_gravite(+Faits, -Niveau)
% urgence si un signe de gravité est présent, sinon non_urgent.
% ---------------------------------------------------------------------
proto_gravite(Faits, urgence) :-
    member(F, Faits),
    proto_signe_gravite(F), !.
proto_gravite(_, non_urgent).

% ---------------------------------------------------------------------
% proto_demo(+Faits) : affiche un résultat complet.
% Exemple : ?- proto_demo([fievre, raideur_nuque]).
% ---------------------------------------------------------------------
proto_demo(Faits) :-
    format("Outil pédagogique uniquement. Ne remplace pas un médecin.~n"),
    proto_diagnostic(Faits, Hypotheses),
    proto_gravite(Faits, Niveau),
    format("Faits : ~w~n", [Faits]),
    format("Hypothèses : ~w~n", [Hypotheses]),
    format("Gravité : ~w~n", [Niveau]),
    (   Niveau == urgence
    ->  format("ALERTE : consultez un service d'urgence.~n")
    ;   format("Consultez un professionnel de santé en cas de doute.~n")
    ).
