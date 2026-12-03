-- AV2 / BRMW: testes negativos independentes dentro de transacao com ROLLBACK.
-- Cada caso confere o NOME da constraint; erro por outro motivo nao aprova o teste.
BEGIN;
DO $$
DECLARE
    v_constraint TEXT;
BEGIN
    -- Status INTEGER 99 nao faz parte do dominio 0..5.
    BEGIN
        INSERT INTO public.pedidos(
            id_artesao,id_comprador,status,valor_total,numero,rua,bairro,cep,cidade
        ) VALUES (201,101,99,1.00,10,'Rua Teste','Bairro Teste','50000000','Recife');
        RAISE EXCEPTION 'FALHA: status 99 foi aceito';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'ck_pedidos_status' THEN
            RAISE EXCEPTION 'FALHA: erro inesperado em status: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: ck_pedidos_status impediu status 99.';
    END;

    -- Pedido 1301 e produto 1003 existem; so quantidade=0 deve falhar.
    BEGIN
        INSERT INTO public.itens_vendidos(id_pedido,id_produto,quantidade,valor_unitario)
        VALUES (1301,1003,0,12.00);
        RAISE EXCEPTION 'FALHA: quantidade 0 foi aceita';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'ck_itens_vendidos_quantidade' THEN
            RAISE EXCEPTION 'FALHA: erro inesperado em quantidade: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: ck_itens_vendidos_quantidade impediu quantidade 0.';
    END;

    -- Email existente de fato no seed atual.
    BEGIN
        INSERT INTO public.compradores(nome,email,senha)
        VALUES ('Duplicado','comprador01@example.test','HASH_FICTICIO_DEMO');
        RAISE EXCEPTION 'FALHA: email duplicado foi aceito';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'uq_compradores_email' THEN
            RAISE EXCEPTION 'FALHA: erro inesperado em email: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: uq_compradores_email impediu duplicacao.';
    END;

    -- PK composta permite numerador=1 para compradores distintos,
    -- mas proibe repetir (id_comprador,numerador)=(101,1).
    BEGIN
        INSERT INTO public.enderecos(numerador,id_comprador,rua,numero,bairro,cidade,cep)
        VALUES (1,101,'Rua Duplicada',40,'Bairro','Recife','50000000');
        RAISE EXCEPTION 'FALHA: endereco com PK duplicada foi aceito';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS v_constraint=CONSTRAINT_NAME;
        IF v_constraint <> 'pk_enderecos' THEN
            RAISE EXCEPTION 'FALHA: erro inesperado na PK de Endereco: %',v_constraint;
        END IF;
        RAISE NOTICE 'OK: pk_enderecos impediu o par duplicado.';
    END;
END $$;
ROLLBACK;
