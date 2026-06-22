# Documentação do Analisador Sintático - Trabalho 2

## 1. Gramática e Regras de Produção
As regras de produção foram desenvolvidas utilizando a ferramenta Bison e escritas no arquivo `parser.y`. 

O objetivo principal foi modelar uma linguagem de programação imperativa baseada na temática "receitas culinárias" (conforme iniciado no Trabalho 1), suportando:
- **Estruturas de bloco** (`statement_list`, `statement`, `block`) que permitem que os programas sejam compostos por múltiplas instruções finalizadas ou blocadas.
- **Tipagem estática** (`type`) cobrindo `medida` (int), `liquido` (float), `tempero` (char) e `vazio` (void).
- **Declarações e Atribuições** que contemplam variáveis simples e vetores. 
- **Controle de Fluxo e Loops**, utilizando `prove` (if), `se_ruim` (else) e `cozinhando` (while), que abrigam avaliações lógicas baseadas em `relop` (operadores relacionais).
- **Funções** (`function_definition`, `function_call`, `param_list`), permitindo a declaração de sub-rotinas com a palavra `receita` (e suporte a retorno utilizando `sirva`).
- **Expressões Aritméticas** em cascata (`expression` -> `term` -> `factor`), o que assegura a correta precedência matemática clássica de multiplicação e divisão antes de soma e subtração.

O motivo do uso da estrutura tradicional `expression -> term -> factor` em vez de tudo sob uma mesma regra de expressão garante naturalmente a precedência sintática sem criar ambiguidades *shift/reduce* que quebrem a gramática LALR(1) gerada pelo Bison.

## 2. Padrões de Impressão da Árvore Sintática Abstrata (AST)
Para satisfazer a restrição de mostrar a árvore sintática gerada pela entrada (de forma similar ao documento) com seus identificadores e valores, adotamos a criação de uma estrutura em C (struct `ASTNode`) contida no preâmbulo do `parser.y`. 

Cada vez que o sintático resolve com êxito uma redução, a regra dispara um `create_node()` encapsulando os filhos da sua gramática (através de `add_child($$, ...)`). Casos base, como IDs ou números, transformam-se em nós terminais com seus devidos valores lidos, permitindo sua visualização na hierarquia final.

## 3. Mudanças na Linguagem em relação ao Trabalho 1
Como o código do analisador léxico da etapa anterior possuía seus "padrões culinários", os mantivemos. Entretanto, para viabilizar as especificações do Trabalho 2, foram feitas as seguintes melhorias:
1. **Remoção de Funções Locais Isoladas**: Retiramos a função `main()` e o controle manual de impressão da tabela de símbolos de dentro do `scanner_c.l`. O objetivo agora é usar o `yylex()` para simplesmente abastecer a engrenagem do Bison. A passagem de nomes e strings se dá estritamente via `yylval.str`.
2. **Nova Entrada de Teste**: O arquivo original de teste do grupo (`teste.lang`) usava linguagem C padrão em vez de Culinária. Criamos então um `teste.receita` usando 100% da sua ficção sintática (com `prove`, `cozinhando`, `vira`, etc).

## 4. Integração Lex e Bison
A integração seguiu o fluxo padrão de compiladores C-baseados. A injeção de `#include "parser.tab.h"` no scanner garante que as enumerações do analisador léxico correspondam precisamente aos tokens numerados pelo Parser Bison. Isso gerou um padrão simples e conciso que dispensa códigos extras manuais ou configurações complexas.
