-- TESTE NEGATIVO PARA O VIDEO: deve exibir ERROR nativo do PostgreSQL.
-- O pedido 1301 existe no seed; o produto 999999 nao existe.
-- Execute APOS o seed: a insercao falha e nao altera o banco.
INSERT INTO public.itens_vendidos(id_pedido,id_produto,quantidade,valor_unitario)
VALUES (1301,999999,1,25.00);
-- ERRO esperado: violates foreign key constraint "fk_itens_vendidos_produtos"
