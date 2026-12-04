# PI4-244 — Guia de gravação e entrega da AV2 (modelo revisado de 9 tabelas)

**Entrega:** 07/12/2026. **Vídeo:** 10 a 15 minutos, 7 integrantes, cada um com pelo menos 1min30s de fala identificada. Roteiro-alvo: 14 minutos.

## O que já foi testado

PostgreSQL 17/Docker; o banco `folcstore_av2_entregue_revisado9` recebeu 9 tabelas e 54 linhas. No terminal do grupo, foram aprovados seis scripts: DDL, estrutura, seed, povoamento e dois testes negativos reversíveis. **Não repetir DDL/seed nessa base.** Ela permanece útil para DBeaver e consultas.

## Gravar evidências definitivas antes do vídeo

1. Na raiz do repositório, com Docker Desktop ativo, execute:

```powershell
docker compose --env-file .env.postgres -f compose.postgres.yaml ps
powershell -NoProfile -ExecutionPolicy Bypass -File .\database\av2\salvar_evidencias_revisado9.ps1
```

2. O script prepara um banco **novo**, `folcstore_av2_entregue_evidencias9`, copia para ele as versões atuais dos SQL e executa os seis scripts uma única vez.
3. Verifique o `00_RESUMO.txt` na pasta `database/av2/evidencias_revisado9/<data_hora>/`. Devem constar 6/6 comandos OK; anexar os arquivos de saída combinada ao GitHub, sem credenciais.
4. Se esse nome já existir, execute o script com `-Database folcstore_av2_entregue_evidencias9b`. **Nunca excluir, sobrescrever ou reutilizar** um banco povoado para repetir a criação.

## Conexão DBeaver

- Host: `127.0.0.1`; porta: `5433` (ou valor de `POSTGRES_PORT`); banco: `folcstore_av2_entregue_revisado9`; usuário: `folcstore`; senha: `.env.postgres` local.
- Abra `Schemas → public → Tables → ER Diagram`. Exporte as **9 tabelas** para `database/av2/diagrama_folcstore_dbeaver.png`.
- Mostre as PKs próprias de `avaliacoes` e `itens_vendidos`, a PK composta em `enderecos`, a superclasse e três FKs de especialização, e a ausência de `pedidos.id_artesao`.

## Preparar uma demonstração de criação ao vivo

O banco das evidências estará povoado. Para gravar a execução desde o início, prepare **outro banco ainda não existente**:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\database\av2\preparar_demo.ps1 -Database folcstore_av2_entregue_demo9
```

Na gravação, na raiz do repositório:

```powershell
$base = 'folcstore_av2_entregue_demo9'
$etapas = @('ddl.sql','verificar_modelo.sql','seed_dml.sql','verificar_povoamento.sql','testes_integridade.sql','testes_povoamento.sql')
foreach ($f in $etapas) {
  docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d $base -v ON_ERROR_STOP=1 -f "/tmp/pi4244_$f"
  if ($LASTEXITCODE -ne 0) { throw "Erro inesperado em $f" }
}
```

Se `demo9` já existir, use outro nome permitido (por exemplo, `folcstore_av2_entregue_demo9b`) e altere `$base`. Não reexecute DDL/seed na mesma base.

## Falhas nativas para o integrante 7

O **preço negativo** deve provocar `ERROR: ... ck_produtos_preco`; o **artesão inexistente** deve provocar `ERROR: ... fk_produtos_artesaos`. Esses dois comandos devem terminar em falha; não são parte do laço acima:

```powershell
$base = 'folcstore_av2_entregue_demo9'
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d $base -v ON_ERROR_STOP=1 -f /tmp/pi4244_erro_check_visivel.sql
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d $base -v ON_ERROR_STOP=1 -f /tmp/pi4244_erro_fk_visivel.sql
```

O comando de falha proposital pode produzir `exit code` diferente de zero; explique isso no vídeo. Como o INSERT é rejeitado, nenhum registro inválido persiste.

## Divisão de falas (14 minutos)

| Integrante | Intervalo | Demonstração |
|---|---|---|
| 1 | 00:00–02:00 | Contexto FolcStore e breve tela da aplicação (sem afirmar integração ao SQL acadêmico) |
| 2 | 02:00–04:00 | Feedback docente, modelos e especialização sobreposta |
| 3 | 04:00–06:00 | ER Diagram real, nove tabelas e nove FKs |
| 4 | 06:00–08:00 | DDL, constraints, tipos, alterações-chave |
| 5 | 08:00–10:00 | Seed, 54 linhas, JOIN de produtos/artesãos e sobreposição |
| 6 | 10:00–12:00 | Execução real de DDL + seed em banco novo e validações |
| 7 | 12:00–14:00 | Dois erros nativos de integridade e conclusão |

Roteiros completos com falas e instruções em `database/av2/roteiros/`. Substitua modelos e evidências antigas por versões revisadas; não apresente logs das 8 ou 13 tabelas como prova da versão atual.

## Arquivos de entrega e cuidados

Enviar scripts SQL exigidos, documentação/diagramas e o link do vídeo acessível ao docente conforme instruções da disciplina. Não divulgar `.env.postgres`, hashes/credenciais reais ou arquivos de configuração pessoais. Não alterar o Prisma nem afirmar integração sem comprovação.
