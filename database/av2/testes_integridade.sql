-- AV2 / BRMW: testes negativos de constraints, com confirmacao do nome da regra.
-- O comando ROLLBACK garante que nenhum dado seja alterado.
BEGIN;
DO $$
DECLARE
    v_constraint TEXT;
BEGIN
    BEGIN
        INSERT INTO public.produtos(nome,descricao,estoque,preco,id_artesao)
        VALUES ('Produto Invalido','Preco negativo',1,-10.00,201);
        RAISE EXCEPTION 'FALHA: preco negativo foi aceito';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'ck_produtos_preco' THEN
            RAISE EXCEPTION 'FALHA: CHECK inesperado: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: ck_produtos_preco rejeitou preco negativo.';
    END;

    BEGIN
        INSERT INTO public.itens_vendidos(id_pedido,id_produto,quantidade,valor_unitario)
        VALUES (1301,999999,1,20.00);
        RAISE EXCEPTION 'FALHA: produto sem FK foi aceito';
    EXCEPTION WHEN foreign_key_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'fk_itens_vendidos_produtos' THEN
            RAISE EXCEPTION 'FALHA: FK inesperada: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: fk_itens_vendidos_produtos rejeitou produto inexistente.';
    END;

    BEGIN
        INSERT INTO public.avaliacoes(id_pedido,nota,texto_avaliacao)
        VALUES (1301,4,'Avaliacao duplicada de demonstracao');
        RAISE EXCEPTION 'FALHA: segunda avaliacao do mesmo pedido foi aceita';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'pk_avaliacoes' THEN
            RAISE EXCEPTION 'FALHA: regra inesperada na avaliacao: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: pk_avaliacoes rejeitou segunda avaliacao.';
    END;

    BEGIN
        INSERT INTO public.enderecos(numerador,id_comprador,rua,numero,bairro,cidade,cep)
        VALUES (1,101,'Rua Duplicada',40,'Bairro','Recife','50000000');
        RAISE EXCEPTION 'FALHA: chave composta duplicada foi aceita';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'pk_enderecos' THEN
            RAISE EXCEPTION 'FALHA: regra inesperada na PK do endereco: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: pk_enderecos rejeitou duplicacao (101,1).';
    END;
END $$;
ROLLBACK;
