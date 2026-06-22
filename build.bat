@echo off
echo Gerando o analisador sintatico com o Bison...
bison -d parser.y
if %errorlevel% neq 0 (
    echo Erro ao rodar bison. Verifique se o comando 'bison' ou 'win_bison' esta instalado.
    echo Se voce usa 'win_bison', mude no build.bat!
    exit /b %errorlevel%
)

echo Gerando o analisador lexico com o Flex...
flex scanner.l
if %errorlevel% neq 0 (
    echo Erro ao rodar flex. Verifique se o comando 'flex' ou 'win_flex' esta instalado.
    echo Se voce usa 'win_flex', mude no build.bat!
    exit /b %errorlevel%
)

echo Compilando com GCC...
gcc parser.tab.c lex.yy.c -o analisador.exe
if %errorlevel% neq 0 (
    echo Erro ao compilar com gcc.
    exit /b %errorlevel%
)

echo Compilacao finalizada com sucesso! Execute 'analisador.exe teste.receita'
