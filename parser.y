%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yylineno;
extern FILE *yyin;
void yyerror(const char *s);

/* Estrutura para a Árvore Sintática (AST) */
typedef struct ASTNode {
    char *label;
    struct ASTNode **children;
    int num_children;
} ASTNode;

ASTNode* create_node(const char* label) {
    ASTNode* node = (ASTNode*)malloc(sizeof(ASTNode));
    node->label = strdup(label);
    node->children = NULL;
    node->num_children = 0;
    return node;
}

void add_child(ASTNode* parent, ASTNode* child) {
    if (!parent || !child) return;
    parent->num_children++;
    parent->children = (ASTNode**)realloc(parent->children, parent->num_children * sizeof(ASTNode*));
    parent->children[parent->num_children - 1] = child;
}

void print_tree(ASTNode* node, int level) {
    if (!node) return;
    for (int i = 0; i < level; i++) printf("  ");
    printf("%s\n", node->label);
    for (int i = 0; i < node->num_children; i++) {
        print_tree(node->children[i], level + 1);
    }
}

ASTNode* root;
%}

%union {
    char* str;
    struct ASTNode* node;
}

/* Tokens baseados na linguagem de receitas */
%token <str> T_ID T_INTEGER T_FLOAT T_STRING T_LITERAL_CHAR
%token T_IF T_ELSE T_WHILE T_INT_KEYWORD T_FLOAT_KEYWORD T_CHAR_KEYWORD T_VOID_KEYWORD T_RETURN T_FUNCTION_KEYWORD
%token T_OP_IGUALDADE T_OP_DIFERENTE T_OP_MENOR T_OP_MAIOR T_OP_MENOR_IGUAL T_OP_MAIOR_IGUAL 
%token T_OP_SOMA T_OP_SUB T_OP_MULT T_OP_DIV T_OP_ATRIBUICAO
%token T_PONTO_VIRGULA T_VIRGULA T_PARENTESES_ESQ T_PARENTESES_DIR T_CHAVES_ESQ T_CHAVES_DIR T_COLCHETE_ESQ T_COLCHETE_DIR

%type <node> program statement_list statement block
%type <node> declaration attribution if_statement while_statement function_definition function_call
%type <node> condition relop expression term factor return_statement type
%type <node> param_list param arg_list

%%

program:
    statement_list {
        root = create_node("program");
        add_child(root, $1);
    }
    ;

statement_list:
    statement_list statement {
        if ($1) {
            ASTNode* new_list = create_node("statement_list");
            add_child(new_list, $1);
            add_child(new_list, $2);
            $$ = new_list;
        } else {
            $$ = create_node("statement_list");
            add_child($$, $2);
        }
    }
    | statement {
        $$ = create_node("statement_list");
        add_child($$, $1);
    }
    ;

statement:
    declaration T_PONTO_VIRGULA {
        $$ = create_node("statement");
        add_child($$, $1);
    }
    | attribution T_PONTO_VIRGULA {
        $$ = create_node("statement");
        add_child($$, $1);
    }
    | if_statement {
        $$ = create_node("statement");
        add_child($$, $1);
    }
    | while_statement {
        $$ = create_node("statement");
        add_child($$, $1);
    }
    | function_definition {
        $$ = create_node("statement");
        add_child($$, $1);
    }
    | function_call T_PONTO_VIRGULA {
        $$ = create_node("statement");
        add_child($$, $1);
    }
    | return_statement T_PONTO_VIRGULA {
        $$ = create_node("statement");
        add_child($$, $1);
    }
    ;

type:
    T_INT_KEYWORD { $$ = create_node("medida (int)"); }
    | T_FLOAT_KEYWORD { $$ = create_node("liquido (float)"); }
    | T_CHAR_KEYWORD { $$ = create_node("tempero (char)"); }
    | T_VOID_KEYWORD { $$ = create_node("vazio (void)"); }
    ;

declaration:
    type T_ID {
        $$ = create_node("declaration");
        add_child($$, $1);
        add_child($$, create_node($2)); 
    }
    | type T_ID T_OP_ATRIBUICAO expression {
        $$ = create_node("declaration");
        add_child($$, $1);
        add_child($$, create_node($2));
        add_child($$, $4);
    }
    | type T_ID T_COLCHETE_ESQ expression T_COLCHETE_DIR {
        $$ = create_node("array_declaration");
        add_child($$, $1);
        add_child($$, create_node($2));
        add_child($$, $4);
    }
    ;

attribution:
    T_ID T_OP_ATRIBUICAO expression {
        $$ = create_node("attribution");
        add_child($$, create_node($1));
        add_child($$, $3);
    }
    | T_ID T_COLCHETE_ESQ expression T_COLCHETE_DIR T_OP_ATRIBUICAO expression {
        $$ = create_node("array_attribution");
        add_child($$, create_node($1));
        add_child($$, $3);
        add_child($$, $6);
    }
    ;

if_statement:
    T_IF T_PARENTESES_ESQ condition T_PARENTESES_DIR block {
        $$ = create_node("if_statement");
        add_child($$, $3);
        add_child($$, $5);
    }
    | T_IF T_PARENTESES_ESQ condition T_PARENTESES_DIR block T_ELSE block {
        $$ = create_node("if_statement");
        add_child($$, $3);
        add_child($$, $5);
        add_child($$, $7);
    }
    ;

while_statement:
    T_WHILE T_PARENTESES_ESQ condition T_PARENTESES_DIR block {
        $$ = create_node("while_statement");
        add_child($$, $3);
        add_child($$, $5);
    }
    ;

condition:
    expression relop expression {
        $$ = create_node("condition");
        add_child($$, $1);
        add_child($$, $2);
        add_child($2, $3); 
    }
    ;

relop:
    T_OP_MENOR { $$ = create_node("relop"); add_child($$, create_node("<")); }
    | T_OP_MAIOR { $$ = create_node("relop"); add_child($$, create_node(">")); }
    | T_OP_MENOR_IGUAL { $$ = create_node("relop"); add_child($$, create_node("<=")); }
    | T_OP_MAIOR_IGUAL { $$ = create_node("relop"); add_child($$, create_node(">=")); }
    | T_OP_IGUALDADE { $$ = create_node("relop"); add_child($$, create_node("==")); }
    | T_OP_DIFERENTE { $$ = create_node("relop"); add_child($$, create_node("!=")); }
    ;

block:
    T_CHAVES_ESQ statement_list T_CHAVES_DIR {
        $$ = create_node("block");
        add_child($$, $2);
    }
    | T_CHAVES_ESQ T_CHAVES_DIR {
        $$ = create_node("block");
    }
    ;

function_definition:
    T_FUNCTION_KEYWORD type T_ID T_PARENTESES_ESQ param_list T_PARENTESES_DIR block {
        $$ = create_node("function_definition");
        add_child($$, $2);
        add_child($$, create_node($3));
        if ($5) add_child($$, $5);
        add_child($$, $7);
    }
    | type T_ID T_PARENTESES_ESQ param_list T_PARENTESES_DIR block {
        $$ = create_node("function_definition");
        add_child($$, $1);
        add_child($$, create_node($2));
        if ($4) add_child($$, $4);
        add_child($$, $6);
    }
    ;

param_list:
    param_list T_VIRGULA param {
        if ($1) {
            add_child($1, $3);
            $$ = $1;
        } else {
            $$ = create_node("param_list");
            add_child($$, $3);
        }
    }
    | param {
        $$ = create_node("param_list");
        add_child($$, $1);
    }
    | /* empty */ { $$ = NULL; }
    ;

param:
    type T_ID {
        $$ = create_node("param");
        add_child($$, $1);
        add_child($$, create_node($2));
    }
    | type T_ID T_COLCHETE_ESQ T_COLCHETE_DIR {
        $$ = create_node("array_param");
        add_child($$, $1);
        add_child($$, create_node($2));
    }
    ;

function_call:
    T_ID T_PARENTESES_ESQ arg_list T_PARENTESES_DIR {
        $$ = create_node("function_call");
        add_child($$, create_node($1));
        if ($3) add_child($$, $3);
    }
    ;

arg_list:
    arg_list T_VIRGULA expression {
        if ($1) {
            add_child($1, $3);
            $$ = $1;
        } else {
            $$ = create_node("arg_list");
            add_child($$, $3);
        }
    }
    | expression {
        $$ = create_node("arg_list");
        add_child($$, $1);
    }
    | /* empty */ { $$ = NULL; }
    ;

return_statement:
    T_RETURN expression {
        $$ = create_node("return_statement");
        add_child($$, $2);
    }
    | T_RETURN {
        $$ = create_node("return_statement");
    }
    ;

expression:
    expression T_OP_SOMA term {
        $$ = create_node("expression");
        add_child($$, $1);
        ASTNode* op = create_node("+");
        add_child($$, op);
        add_child(op, $3);
    }
    | expression T_OP_SUB term {
        $$ = create_node("expression");
        add_child($$, $1);
        ASTNode* op = create_node("-");
        add_child($$, op);
        add_child(op, $3);
    }
    | term { $$ = $1; }
    ;

term:
    term T_OP_MULT factor {
        $$ = create_node("term");
        add_child($$, $1);
        ASTNode* op = create_node("*");
        add_child($$, op);
        add_child(op, $3);
    }
    | term T_OP_DIV factor {
        $$ = create_node("term");
        add_child($$, $1);
        ASTNode* op = create_node("/");
        add_child($$, op);
        add_child(op, $3);
    }
    | factor { $$ = $1; }
    ;

factor:
    T_PARENTESES_ESQ expression T_PARENTESES_DIR { $$ = $2; }
    | T_ID { $$ = create_node($1); }
    | T_ID T_COLCHETE_ESQ expression T_COLCHETE_DIR { 
        $$ = create_node("array_access");
        add_child($$, create_node($1));
        add_child($$, $3);
    }
    | function_call { $$ = $1; }
    | T_INTEGER { $$ = create_node($1); }
    | T_FLOAT { $$ = create_node($1); }
    | T_STRING { $$ = create_node($1); }
    | T_LITERAL_CHAR { $$ = create_node($1); }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Erro sintático na linha %d: %s\n", yylineno, s);
}

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror(argv[1]);
            return 1;
        }
    }
    
    if (yyparse() == 0) {
        printf("Análise sintática concluída com sucesso!\n\n");
        printf("Árvore Sintática:\n");
        print_tree(root, 0);
    }
    
    if (yyin && yyin != stdin) {
        fclose(yyin);
    }
    return 0;
}
