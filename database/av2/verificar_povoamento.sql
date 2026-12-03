-- AV2 / BRMW: checagens de povoamento sem alterar dados.
-- Testa minimo por tabela, pedidos com itens, valor total e artesao correto.
SELECT 'compradores' AS tabela, COUNT(*) AS quantidade FROM public.compradores
UNION ALL SELECT 'enderecos', COUNT(*) FROM public.enderecos
UNION ALL SELECT 'artesaos', COUNT(*) FROM public.artesaos
UNION ALL SELECT 'administradores', COUNT(*) FROM public.administradores
UNION ALL SELECT 'produtos', COUNT(*) FROM public.produtos
UNION ALL SELECT 'pedidos', COUNT(*) FROM public.pedidos
UNION ALL SELECT 'itens_vendidos', COUNT(*) FROM public.itens_vendidos
UNION ALL SELECT 'avaliacoes', COUNT(*) FROM public.avaliacoes
ORDER BY tabela;

DO $$
DECLARE
    v_tabela TEXT;
    v_qtd BIGINT;
    v_sem_itens BIGINT;
    v_total_incorreto BIGINT;
    v_artesao_incorreto BIGINT;
    v_duplicados BIGINT;
    v_total BIGINT;
BEGIN
    FOREACH v_tabela IN ARRAY ARRAY[
        'compradores', 'enderecos', 'artesaos', 'administradores',
        'produtos', 'pedidos', 'itens_vendidos', 'avaliacoes'
    ] LOOP
        EXECUTE format('SELECT COUNT(*) FROM public.%I', v_tabela) INTO v_qtd;
        IF v_qtd < 3 THEN
            RAISE EXCEPTION 'Tabela % contem % registros (minimo: 3).', v_tabela, v_qtd;
        END IF;
        RAISE NOTICE 'OK: % tem % registros.', v_tabela, v_qtd;
    END LOOP;

    -- LEFT JOIN detecta tambem pedidos sem qualquer item; INNER JOIN nao detectaria.
    SELECT COUNT(*) INTO v_sem_itens
    FROM public.pedidos p
    WHERE NOT EXISTS (
        SELECT 1 FROM public.itens_vendidos i WHERE i.id_pedido=p.id
    );
    IF v_sem_itens <> 0 THEN
        RAISE EXCEPTION 'Ha % pedidos sem itens_vendidos.', v_sem_itens;
    END IF;

    SELECT COUNT(*) INTO v_total_incorreto
    FROM (
        SELECT p.id, p.valor_total,
               COALESCE(SUM(i.quantidade*i.valor_unitario),0)::NUMERIC(12,2) AS soma
        FROM public.pedidos p
        LEFT JOIN public.itens_vendidos i ON i.id_pedido=p.id
        GROUP BY p.id,p.valor_total
        HAVING p.valor_total <> COALESCE(SUM(i.quantidade*i.valor_unitario),0)
    ) s;
    IF v_total_incorreto <> 0 THEN
        RAISE EXCEPTION 'Ha % pedidos com valor_total divergente dos itens.', v_total_incorreto;
    END IF;

    SELECT COUNT(*) INTO v_artesao_incorreto
    FROM public.itens_vendidos i
    JOIN public.pedidos p ON p.id=i.id_pedido
    JOIN public.produtos pr ON pr.id=i.id_produto
    WHERE p.id_artesao <> pr.id_artesao;
    IF v_artesao_incorreto <> 0 THEN
        RAISE EXCEPTION 'Ha % itens cujo produto pertence a outro artesao.', v_artesao_incorreto;
    END IF;

    SELECT COUNT(*) INTO v_duplicados
    FROM (SELECT id_pedido FROM public.avaliacoes GROUP BY id_pedido HAVING COUNT(*) > 1) x;
    IF v_duplicados <> 0 THEN
        RAISE EXCEPTION 'Ha pedidos com mais de uma avaliacao: %',v_duplicados;
    END IF;

    SELECT (
      (SELECT COUNT(*) FROM public.compradores) +
      (SELECT COUNT(*) FROM public.enderecos) +
      (SELECT COUNT(*) FROM public.artesaos) +
      (SELECT COUNT(*) FROM public.administradores) +
      (SELECT COUNT(*) FROM public.produtos) +
      (SELECT COUNT(*) FROM public.pedidos) +
      (SELECT COUNT(*) FROM public.itens_vendidos) +
      (SELECT COUNT(*) FROM public.avaliacoes)
    ) INTO v_total;
    RAISE NOTICE 'OK: % registros; todos os pedidos tem itens, totais conferem, artesao correto e avaliacoes unicas.', v_total;
END $$;

-- JOIN de demonstracao para o video e conferencia visual.
SELECT p.id AS pedido,
       c.nome AS comprador,
       a.nome AS artesao,
       pr.nome AS produto,
       i.quantidade,
       i.valor_unitario,
       i.quantidade*i.valor_unitario AS subtotal,
       p.status AS status_codigo
FROM public.pedidos p
JOIN public.compradores c ON c.id=p.id_comprador
JOIN public.artesaos a ON a.id=p.id_artesao
JOIN public.itens_vendidos i ON i.id_pedido=p.id
JOIN public.produtos pr ON pr.id=i.id_produto
ORDER BY p.id,pr.id;
