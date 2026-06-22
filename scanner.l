%option noyywrap
%option yylineno

%{
#include "parser.tab.h"
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
%}

DIGITO         [0-9]
LETRA          [a-zA-Z_]
ID             {LETRA}({LETRA}|{DIGITO})*
INTEIRO        {DIGITO}+
FLOAT          {DIGITO}+\.{DIGITO}*
COMENTARIO_LINHA \/\/[^\n]*
COMENTARIO_BLOCO \/\*([^*]|\*+[^*/])*\*+\/
STRING_LITERAL \"[^"]*\"
CHAR_LITERAL   '[^']'

%%
[ \t]+         { /* Ignorar espaços em branco e tabulações */ }
\n             { /* Ignora nova linha, yylineno incrementa sozinho */ }

{COMENTARIO_LINHA} { /* Ignora comentário de linha */ }
{COMENTARIO_BLOCO} { /* Ignora comentário de bloco */ }

"prove"        { return T_IF; }
"se_ruim"      { return T_ELSE; }
"cozinhando"   { return T_WHILE; }
"medida"       { return T_INT_KEYWORD; }
"liquido"      { return T_FLOAT_KEYWORD; }
"tempero"      { return T_CHAR_KEYWORD; }
"sirva"        { return T_RETURN; }
"vazio"        { return T_VOID_KEYWORD; }
"receita"      { return T_FUNCTION_KEYWORD; }

{INTEIRO}      { yylval.str = strdup(yytext); return T_INTEGER; }
{FLOAT}        { yylval.str = strdup(yytext); return T_FLOAT; }
{STRING_LITERAL} { yylval.str = strdup(yytext); return T_STRING; }
{CHAR_LITERAL} { yylval.str = strdup(yytext); return T_LITERAL_CHAR; }

"se_for"       { return T_OP_IGUALDADE; }
"se_nao_for"   { return T_OP_DIFERENTE; }
"no_maximo"    { return T_OP_MENOR_IGUAL; }
"no_minimo"    { return T_OP_MAIOR_IGUAL; }
"menos_que"    { return T_OP_MENOR; }
"mais_que"     { return T_OP_MAIOR; }
"adiciona"     { return T_OP_SOMA; }
"tira"         { return T_OP_SUB; }
"vezes"        { return T_OP_MULT; }
"fatiado_por"  { return T_OP_DIV; }
"vira"         { return T_OP_ATRIBUICAO; }

";"            { return T_PONTO_VIRGULA; }
","            { return T_VIRGULA; }
"("            { return T_PARENTESES_ESQ; }
")"            { return T_PARENTESES_DIR; }
"{"            { return T_CHAVES_ESQ; }
"}"            { return T_CHAVES_DIR; }
"["            { return T_COLCHETE_ESQ; }
"]"            { return T_COLCHETE_DIR; }

{ID}           { yylval.str = strdup(yytext); return T_ID; }

.              {
                   fprintf(stderr, "\nErro Léxico na linha %d: Caractere inesperado '%s'\n", yylineno, yytext);
               }
%%
