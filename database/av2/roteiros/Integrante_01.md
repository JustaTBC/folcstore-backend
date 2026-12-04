# Integrante 1 — Apresentação do FolcStore e escopo da AV2

**Tempo reservado:** 00:00–02:00 (~2 minutos; fala mínima de 1min30s)  
**Identificação no início:** falar o nome completo.  
**O que mostrar:** Tela inicial do FolcStore se disponível; em seguida árvore database/av2 no VS Code e título da apresentação.

## Preparação

Abrir interface apenas se estiver operacional. Não afirmar integração com o PostgreSQL acadêmico: o Prisma/Express é independente nesta entrega.

## Fala completa sugerida

Olá, meu nome é [NOME COMPLETO], e vou apresentar o contexto da entrega de Banco de Dados do FolcStore. Nosso projeto é um marketplace voltado à comercialização de peças artesanais. A ideia é permitir que compradores encontrem produtos, que artesãos publiquem seu catálogo e que a administração consiga atuar sobre o sistema. Para essas funções, não basta mostrar telas: precisamos de dados estruturados e relacionamentos consistentes.

Na avaliação anterior, apresentamos um modelo conceitual e um modelo lógico. O professor devolveu quatro observações importantes, especialmente a falta de uma superclasse comum para os perfis de usuário, um vínculo redundante entre pedido e artesão, e identificadores que precisavam ficar mais claros. Por isso revisamos a modelagem e reconstruímos a implementação acadêmica.

Hoje a nossa versão física utiliza PostgreSQL 17 e contém nove tabelas. Ela registra usuários e seus papéis, endereços, produtos, pedidos, itens vendidos e avaliações. Os scripts do projeto estão organizados em database barra av2. Também preparamos dados inteiramente fictícios e verificações de integridade para demonstrar que as chaves e regras impedem informações inválidas.

A aplicação que aparece brevemente na tela serve como contexto visual do FolcStore. É importante distinguir: a base PostgreSQL desta avaliação foi preparada e testada de forma independente, e não estamos afirmando uma integração completa com o Prisma e o frontend. Agora vou passar para o segundo integrante, que explicará como as correções do professor aparecem nos dois modelos revisados.

## Atenção na gravação

Tempo-alvo ~2min. Não se alongar na interface; reservar pelo menos 1min30s para a própria fala.

