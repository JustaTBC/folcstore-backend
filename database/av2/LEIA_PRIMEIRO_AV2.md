# FolcStore — AV2 Banco de Dados — versão revisada de 9 tabelas

**Referência:** modelos conceitual e lógico revisados após nota 8,0 e feedback do professor. **Entrega:** 07/12/2026.

## Estado comprovado em 03/12/2026

O grupo executou `ddl.sql`, `verificar_modelo.sql`, `seed_dml.sql`, `verificar_povoamento.sql`, `testes_integridade.sql` e `testes_povoamento.sql` no PostgreSQL 17 (Docker), banco isolado `folcstore_av2_entregue_revisado9`. Conforme saída apresentada pelo grupo, os seis scripts passaram: **9 tabelas, 54 linhas, 9 PKs, 9 FKs, 22 CHECKs e 3 UNIQUEs**. Foram confirmados `COMMIT` do DDL/seed e `ROLLBACK` dos testes negativos.

**Atenção:** ainda faltam os logs integrais de criação e seed gerados no mesmo lote de evidências, a atualização de arquivos do repositório, e a gravação do vídeo. Gerá-los com `salvar_evidencias_revisado9.ps1`, que cria **outro banco novo**; nunca executar DDL/seed novamente no banco acima.

## Arquivos principais

- `ddl.sql`, `seed_dml.sql`: a implementação validada, **não alterada por este pacote**.
- `verificar_modelo.sql`, `verificar_povoamento.sql`, `testes_integridade.sql`, `testes_povoamento.sql`: scripts validados, **não alterados**.
- `salvar_evidencias_revisado9.ps1`: captura DDL, seed, verificação e testes completos em um banco novo.
- `README_PI4-242.md`: justificativa de modelagem/DDL e feedback do professor.
- `README_PI4-243.md`: dados e testes.
- `README_PI4-244.md`: gravação, comandos e DBeaver.
- `CHECKLIST_PI4-244.md`: pendências.
- `ROTEIRO_VIDEO_PI4-244.md`, `roteiros/`: falas e cenas dos sete integrantes.
- `RELATORIO_VALIDACAO_REVISADO9.md`: sumário dos testes vistos no terminal.
- `modelo_fisico_9_tabelas.mmd`: diagrama textual atualizado (não substitui a captura real do DBeaver).

**Separação de ambientes:** os scripts acadêmicos PostgreSQL em `database/av2` não são uma migração do Prisma/Express. Não declarar que a aplicação utiliza este banco, a menos que o grupo comprove a integração.

**Segurança:** não versionar `.env.postgres`, senhas ou dados reais. O seed é fictício e as senhas são textos de demonstração, não credenciais válidas.
