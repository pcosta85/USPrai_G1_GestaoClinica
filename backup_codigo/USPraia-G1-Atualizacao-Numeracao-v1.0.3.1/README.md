# Atualização v1.0.3.1 — Numeração automática de faturas

Requer atualização Financeiro v1.0.3 instalada. Remove a introdução manual
do número; na confirmação, consulta a série FT-AAAA-NNNNNN na view
financeira e atribui o próximo número (ano do servidor MySQL).
As faturas TESTE-FT-* continuam intactas, pertencendo a outra série.
Com os dados apresentados, a primeira fatura da nova série em 2026 será
FT-2026-000001 (se ainda não existir nenhum número nessa série).
Não reutiliza números de faturas anuladas presentes na view.
A unicidade é protegida pelo índice uk_fatura_numero existente; a aplicação
tenta novamente apenas numa colisão explícita desse índice (até 5 tentativas).
Mantém a procedure original, que calcula o total e protege a consulta única.
Não garante sequência fiscal sem lacunas em caso de eliminação externa,
nem altera dados, privilégios, instâncias ou configurações durante instalação.
O número definitivo aparece na confirmação após gravação.
O pagamento permanece inalterado.

## Instalação
Fechar a aplicação. Extrair o ZIP numa pasta própria e usar o Python da .venv
do projeto. Exemplo (ajustar a pasta de extração conforme necessário):

```powershell
$Projeto = "C:\Users\EDEC\Projectos\Universidade\ASBD\USPraia-G1-GestaoClinica-Final-v1.0.0"
$Atualizacao = "$env:USERPROFILE\Downloads\USPraia-G1-Atualizacao-Numeracao-v1.0.3.1"
Set-Location $Projeto
& ".\.venv\Scripts\python.exe" "$Atualizacao\aplicar_numeracao.py" "$Projeto"
if ($LASTEXITCODE -ne 0) { throw "Atualização não instalada." }
& ".\.venv\Scripts\python.exe" main.py
```

O instalador guarda financeiro_form.py anterior em backup_codigo_numeracao_*,
recusa versões divergentes e aceita reaplicação sem alterar ficheiros.
Não é necessário executar SQL de instalação. Para reverter, fechar a aplicação,
restaurar financeiro_form.py a partir do backup e retirar apenas
financeiro_numeracao.py de app/forms; não alterar a base de dados.

## Validar
Entrar como financeiro_teste e clinica_financeiro01. Faturas > Emitir, escolher
uma consulta fictícia por faturar, confirmar que o número é automático e
guardar. Anotar o número mostrado. Em Pagamentos, verificar a nova fatura.
Consultar no MySQL, porta 3307:
SELECT * FROM gestao_clinica.vw_financeiro_seguro ORDER BY fatura_id DESC;
SELECT * FROM gestao_clinica.vw_consultas_faturacao ORDER BY consulta_id;

Os testes unitários simulam respostas da base e colisões; não substituem
a validação real na instância Windows. Executar na pasta extraída:
python -m unittest discover -s . -p test_numeracao.py -v
