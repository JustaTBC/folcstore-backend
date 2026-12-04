# Como validar a versão revisada (9 tabelas)

O título deste arquivo é legado do pacote anterior. **A versão corrente tem 9 tabelas, 54 registros e 9 FKs.** Para comandos atualizados, consulte `README_PI4-244.md` e `LEIA_PRIMEIRO_AV2.md`.

Para novo lote de evidências, executar na raiz do projeto:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\database\av2\salvar_evidencias_revisado9.ps1
```

O gerador prepara `folcstore_av2_entregue_evidencias9`, exige nome ainda não usado e salva os seis scripts. Não rodar DDL/seed nos bancos `folcstore`, `folcstore_av2_entregue_revisado9` ou outras bases já criadas. Arquivos de 8 ou 13 tabelas são históricos.
