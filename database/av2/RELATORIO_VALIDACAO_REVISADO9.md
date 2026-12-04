# Relatório técnico — Validação real do modelo revisado

**Data da execução observada:** 03/12/2026  
**Ambiente:** PostgreSQL 17 em contêiner `postgres:17-alpine`, via Docker Compose  
**Banco isolado:** `folcstore_av2_entregue_revisado9`

## Resultado registrado pelo grupo

| Etapa | Saída observada | Conclusão |
|---|---|---|
| `ddl.sql` | 9 `CREATE TABLE`, 4 `CREATE INDEX`, `COMMIT` | Criou esquema |
| `verificar_modelo.sql` | `NOTICE: OK: 9 tabelas, 9 PKs, 9 FKs, 3 UNIQUEs`; contagem `CHECK=22` | Estrutura esperada |
| `seed_dml.sql` | 9 lotes `INSERT`; `COMMIT` | Inseriu 54 linhas |
| `verificar_povoamento.sql` | 9 tabelas contadas; `NOTICE: OK: 54 registros` | Dados e somas validados |
| `testes_integridade.sql` | 5 mensagens `NOTICE: OK`; `ROLLBACK` | Constraints rejeitaram entradas inválidas |
| `testes_povoamento.sql` | 4 mensagens `NOTICE: OK`; `ROLLBACK` | Estado e restrições validados |

### Contagem de linhas

| usuarios | compradores | artesaos | administradores | enderecos | produtos | pedidos | itens_vendidos | avaliacoes | Total |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 11 | 5 | 4 | 3 | 4 | 9 | 6 | 9 | 3 | **54** |

### Feedback do professor aplicado

- Administrador não está isolado: participa da especialização da entidade `Usuario`.
- Relação redundante Artesão–Pedido eliminada. Artesão de cada item é conhecido pelo Produto.
- Generalização com papéis sobrepostos: `usuarios.id=201` está em `compradores` e `artesaos`.
- `avaliacoes` e `itens_vendidos` têm PKs explícitas próprias, com UNIQUEs que preservam as regras do negócio.

### Restrições comprovadas

`ck_produtos_preco`, `fk_itens_vendidos_produtos`, `uq_avaliacoes_pedido`, `pk_enderecos`, `uq_itens_vendidos_pedido_produto`, `ck_pedidos_status`, `ck_itens_vendidos_quantidade` e `uq_usuarios_email`. Os testes com dados inválidos executam rollback e não devem alterar as tabelas.

### Limites da evidência

Estes resultados foram fornecidos pelo grupo a partir de uma execução real no computador dele, não reproduzidos neste ambiente. Os arquivos da execução **DDL + seed + verificações** em lote único ainda precisam ser produzidos com `salvar_evidencias_revisado9.ps1` e versionados. O verificador avalia propriedades do conjunto de teste, mas não cria triggers ou controles universais para quantidade mínima de itens, total do pedido ou participação obrigatória em algum papel.

Para prova reprodutível, anexar: `00_RESUMO.txt`, seis logs combinados, saídas `.stdout.txt`/`.stderr.txt` quando úteis, SHA-256 e `diagrama_folcstore_dbeaver.png` da revisão de 9 tabelas.
