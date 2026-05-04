# Projeto Final de Matemática Discreta

## Nome: Victor de Almeida Cunha

# ⚾ Análise de Arremessos da World Series 2025 com Prolog + Python

## 📌 Visão Geral

Este projeto tem como objetivo analisar dados de arremessos da World Series 2025 da MLB utilizando uma abordagem híbrida:

* **Python (Pandas)** → pré-processamento e geração dos dados
* **Prolog** → modelagem lógica, regras e inferência

A ideia central é transformar dados tabulares (CSV) em **fatos Prolog** e, a partir deles, construir **regras** capazes de responder perguntas complexas sobre o jogo.

---

## 📁 Estrutura do Projeto

```
projeto/
│
├── data/
│   └── Data_MLB_2025_StatcastPostseason.csv
│
├── base.pl          # fatos Prolog (gerados via Python)
├── regras.pl        # regras e inferências
├── knowledge_engine.py # script que transforma CSV → Prolog e faz as consultas
└── README.md
```

---

## ⚙️ 1. Construção da Base de Conhecimento

### 📊 Origem dos dados

Os dados foram extraídos de um arquivo CSV contendo informações detalhadas de cada arremesso, incluindo:

* jogo (`game_pk`)
* jogador (`player_name`)
* contagem (`balls`, `strikes`)
* tipo de arremesso (`pitch_type`)
* velocidade (`release_speed`)
* resultado (`type`, `events`)

---

### 🔄 Transformação em fatos Prolog

Cada linha do CSV foi convertida em um fato:

```prolog
arremesso(Game, Player, AB, Pitch, Balls, Strikes, Inning, TopBot, PitchType, Vel, Tipo, Evento).
```

Exemplo:

```prolog
arremesso(12345, 'pitcher_a', 1, 2, 0, 1, 3, top, ff, 96.5, 's', null).
```

---

### 🐍 Script Python (simplificado)

```python
def make_arremesso(row):
    return f"""arremesso(
        {row['game_pk']},
        {make_name(row)},
        {row['at_bat_number']},
        {row['pitch_number']},
        {row['balls']},
        {row['strikes']},
        {row['inning']},
        {atom(row['inning_topbot'])},
        {atom(row['pitch_type'])},
        {row['release_speed'] if not pd.isna(row['release_speed']) else 0},
        {atom(row['type'])},
        {atom(row['events'])}
    )."""
```

---

## 🧠 2. Regras em Prolog

As regras foram organizadas em três grupos:

---

### 🔹 Regras básicas

```prolog
strike(Game, Player, Pitch, Type, Vel) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, Vel, 's', _).

rebatida(Game, Player, Pitch, Type, Vel, Evento) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, Vel, 'x', Evento),
    Evento \= null.
```

---

### 🔹 Regras com condições

```prolog
arremesso_rapido(Game, Player, Pitch, Type, Vel) :-
    arremesso(Game, Player, _, Pitch, _, _, _, _, Type, Vel, _, _),
    number(Vel),
    Vel > 95.
```

---

### 🔹 Regras de agregação

```prolog
strikes_por_jogador(Player, Count) :-
    findall((Game,Pitch),
        strike(Game, Player, Pitch, _, _),
        L),
    length(L, Count).

ranking_strikes(RankingDesc) :-
    setof(Count-Player,
        strikes_por_jogador(Player, Count),
        Ranking),
    reverse(Ranking, RankingDesc).
```

---

## ❓ 3. Perguntas respondidas

O sistema permite responder perguntas como:

### ✔ Quais tipos de arremesso mais geram rebatidas?

```prolog
ranking_rebatidas_tipo(R).
```

---

### ✔ Quais jogadores mais conseguem strikes?

```prolog
ranking_strikes(R).
```

---

### ✔ Quais arremessos são rápidos?

```prolog
arremesso_rapido(Game, Player, Pitch, Type, Vel).
```

---

## 🐍 4. Integração com Python

Utilizando `pyswip`:

```python
from pyswip import Prolog

prolog = Prolog()
prolog.consult("base.pl")
prolog.consult("regras.pl")

res = list(prolog.query("ranking_strikes(R)"))
ranking = res[0]['R']
```

---

## 🌐 5. Executando em um compilador online de Prolog

Você pode testar o projeto sem instalar nada usando um ambiente online.

---

### ✔ Passo a passo

1. Acesse um compilador online de Prolog (ex: SWI-Prolog online)

2. Copie o conteúdo de:

   * `base.pl`
   * `regras.pl`

3. Cole tudo no editor

---

### ✔ Exemplo de consulta

```prolog
?- strike(Game, Player, Pitch, Type, Vel).
```

---

### ✔ Consultar rankings

```prolog
?- ranking_strikes(R).
```

Resultado esperado:

```prolog
R = [120-'pitcher_a', 110-'pitcher_b', ...]
```

---

### ✔ Iterar resultados

Pressione `;` para ver mais respostas.

---

## ⚠️ 6. Limitações do modelo

* Não há **ID único por arremesso** (usa Game + Pitch)
* Algumas inferências (ex: pontuação após jogada) dependem de dados adicionais
* Performance pode ser impactada com grandes volumes de fatos

---

## 🚀 7. Possíveis melhorias

* Adicionar ID único para cada arremesso
* Incluir placar antes/depois (delta de runs)
* Criar métricas avançadas (sabermetrics)
* Integrar visualizações com Pandas/Matplotlib

---

## 🧩 8. Conclusão

Este projeto demonstra como:

* Dados estruturados podem ser convertidos em lógica declarativa
* Prolog permite inferência poderosa sobre eventos
* Python complementa com manipulação e análise

A combinação dos dois permite construir um sistema flexível para análise esportiva baseada em regras.

---
