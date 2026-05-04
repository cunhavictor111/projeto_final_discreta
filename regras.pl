% =========================
% REGRAS BÁSICAS
% =========================

% strike
strike(Game, Player, Pitch, Type, ReleaseSpeed) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, ReleaseSpeed, 's', _).

% bola
bola(Game, Player, Pitch, Type, ReleaseSpeed) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, ReleaseSpeed, 'b', _).

% bola em jogo
em_jogo(Game, Player, Pitch, Type, ReleaseSpeed) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, ReleaseSpeed, 'x', _).

% rebatida válida
rebatida(Game, Player, Pitch, Type, ReleaseSpeed, Evento) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, ReleaseSpeed, 'x', Evento),
    Evento \= null.

% strikeout
strikeout(Game, Player, Pitch, Type, ReleaseSpeed) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, ReleaseSpeed, _, strikeout).


% =========================
% REGRAS COM CONDIÇÕES
% =========================

% contagem específica
contagem(Game, B, S) :-
    arremesso(Game, _, _, _, B, S, _, _, _, _, _, _).

% contagem crítica (0-2)
contagem_critica(Game) :-
    contagem(Game, 0, 2).

% arremesso rápido
arremesso_rapido(Game, Player, Pitch, Type, ReleaseSpeed) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, Vel, _, _),
    number(Vel),
    Vel > 95.

% strike rápido
strike_rapido(Game, Player, Pitch, Type, ReleaseSpeed) :-
    strike(Game, Player, Pitch, Type, ReleaseSpeed),
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, Vel, _, _),
    number(Vel),
    Vel > 95.

% rebatida com ponto
rebatida_com_ponto(Game, Player, Pitch, Type, ReleaseSpeed) :-
    rebatida(Game, Player, Pitch, Type, ReleaseSpeed, Evento),
    placar(Game, _, _, HomeAtual, AwayAtual, HomeApos, AwayApos),
    (HomeApos > HomeAtual ; AwayApos > AwayAtual).

% =========================
% AGREGAÇÕES
% =========================

total_strikes(N) :-
    findall(Game, strike(Game, _, _, _, _), L),
    length(L, N).

total_rebatidas(N) :-
    findall(Game, rebatida(Game, _, _, _, _, _), L),
    length(L, N).

taxa_strike(Taxa) :-
    findall(Game, arremesso(Game, _, _, _, _, _, _, _, _, _, _, _), Todos),
    findall(Game, strike(Game, _, _, _, _), Strikes),
    length(Todos, T),
    length(Strikes, S),
    T > 0,
    Taxa is S / T.

strikes_por_jogador(Player, Count) :-
    findall(Game,
        strike(Game, Player, Pitch, _, _),
        L),
    length(L, Count).

ranking_strikes(Ranking) :-
    setof(Count-Player,
        strikes_por_jogador(Player, Count),
        Ranking),
    reverse(Ranking, RankingDesc).

rebatidas_por_tipo(Type, Count) :-
    findall((Game,Pitch),
        rebatida(Game, _, Pitch, Type, _, _),
        L),
    length(L, Count).

ranking_rebatidas_tipo(RankingDesc) :-
    setof(Count-Type,
        rebatidas_por_tipo(Type, Count),
        Ranking),
    reverse(Ranking, RankingDesc).