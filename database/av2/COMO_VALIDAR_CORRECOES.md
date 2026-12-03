# FolcStore AV2 — conferência das três correções (modelos BRMW entregues)

**Escopo:** arquivos `database/av2/`. Este pacote foi corrigido tomando como referência os PDFs *Conceptual model - BRMW.pdf* e *Logic model - BRMW.pdf* entregues pelo grupo. Não migra o Prisma/Express.

## O que foi modificado

1. **`ddl.sql`**: `enderecos` usa PK composta `(id_comprador, numerador)`; `pedidos` não contém `id_endereco`; `pedidos.status` é `INTEGER` (`0=PENDENTE`, `1=CONFIRMADO`, `2=EM_PREPARACAO`, `3=ENVIADO`, `4=ENTREGUE`, `5=CANCELADO`); `avaliacoes` tem `id_pedido` simultaneamente PK e FK, sem `id` nem `data` adicionais. A escolha de PK da avaliação concretiza a cardinalidade do modelo conceitual, pois o lógico só identifica `idPedido` como FK.
2. **`seed_dml.sql` e `testes_povoamento.sql`**: seed preserva 42 registros e troca os valores conforme as chaves/tipos novos. O teste de e-mail duplicado usa o e-mail realmente existente `comprador01@example.test`; o pedido existente para os testes é `1301`, não `501`. As exceções só contam como sucesso se a **constraint correta** tiver disparado.
3. **`verificar_modelo.sql`, `verificar_povoamento.sql`, `testes_integridade.sql` e `erro_fk_visivel.sql`**: verificam três PKs relevantes, `status INTEGER`, 7 FKs, nenhuma coluna extra indevida, pedido sem itens, totais e relação produto–artesão. Testes negativos com `ROLLBACK`; o erro FK visível agora usa o produto inexistente `999999` com pedido existente `1301`.

**Dados sintéticos:** oito tabelas, 42 registros (compradores 4, enderecos 4, artesaos 4, administradores 3, produtos 9, pedidos 6, itens_vendidos 9, avaliacoes 3). O fato de cada pedido ter um único artesão segue o modelo lógico entregue; as verificações de concordância entre itens/artesão não são triggers — não impedem, sozinhas, uma aplicação de cadastrar associações indevidas.

## Validação sem Docker — já executada neste pacote

No diretório raiz do repositório, rode:

```powershell
python .\database\av2\validar_seed_estatico.py
```

O script confere estruturas por inspeção e valida, em memória, todas as referências e somas do seed. **Não executa SQL no PostgreSQL.** O relatório de saída acompanha o pacote em `validacao_estatica_resultado.txt`.

## Validação real no PostgreSQL 17 — fazer quando o Docker voltar

> Execute na raiz do repositório; escolha um banco de teste **novo e vazio**. Não execute contra `folcstore`, contra a base de 13 tabelas ou contra bancos de produção. O script de preparação se recusa a apagar bancos existentes.

1. Inicie o Docker Desktop e o serviço:

```powershell
docker compose --env-file .env.postgres -f compose.postgres.yaml up -d postgres
```

2. Prepare um banco isolado com nome ainda não utilizado:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\database\av2\preparar_demo.ps1 -Database folcstore_av2_entregue_validacao
```

Se esse banco já existir, use outro nome permitido, por exemplo `folcstore_av2_entregue_validacao2`; **não exclua nem reutilize banco existente**.

3. Execute, em ordem, com interrupção em erro real (`ON_ERROR_STOP=1`). Exemplo para `folcstore_av2_entregue_validacao`:

```powershell
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_ddl.sql
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_verificar_modelo.sql
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_seed_dml.sql
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_verificar_povoamento.sql
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_testes_integridade.sql
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_testes_povoamento.sql
```

**Resultados esperados:** `COMMIT` após DDL/seed, aviso das 8 tabelas, 7 FKs, pelo menos três registros por tabela, 42 registros no seed e mensagens `NOTICE: OK` para verificações e tentativas inválidas. O nome exato das constraints é checado pelos testes. Pare e revise se um comando retornar erro inesperado.

4. Para gravar erros nativos no vídeo (estes **devem falhar** e exibir `ERROR:`; não há inserção permanente):

```powershell
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_erro_check_visivel.sql
docker compose --env-file .env.postgres -f compose.postgres.yaml exec -T postgres psql -U folcstore -d folcstore_av2_entregue_validacao -v ON_ERROR_STOP=1 -f /tmp/pi4244_erro_fk_visivel.sql
```

O primeiro deve citar `ck_produtos_preco`, e o segundo `fk_itens_vendidos_produtos`.

## Importante para a entrega

- **Os antigos logs em `database/av2/logs/` não foram regenerados por esta revisão** e podem documentar versões diferentes do SQL. Substitua-os por novos resultados do PostgreSQL **após** executar o roteiro acima. Não apresente logs antigos como evidência desta versão.
- READMEs/roteiros antigos podem mencionar outras contagens ou chaves; essa atualização deles ficou fora dos três itens solicitados.
- O arquivo `.env.postgres` é local: não inclua senha ou credenciais no commit/ZIP público.
