-- AV2 / BRMW: verifica estrutura e cardinalidades do modelo entregue.
-- Executar APOS ddl.sql em database dedicado e limpo.
DO $$
DECLARE
    v_count INTEGER;
    v_pk TEXT;
    v_type TEXT;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM information_schema.tables
    WHERE table_schema='public' AND table_type='BASE TABLE';
    IF v_count <> 8 THEN
        RAISE EXCEPTION 'Esperadas exatamente 8 tabelas no schema public; encontradas %.', v_count;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM information_schema.tables
    WHERE table_schema='public' AND table_type='BASE TABLE'
      AND table_name IN (
          'compradores', 'artesaos', 'administradores', 'enderecos',
          'produtos', 'pedidos', 'itens_vendidos', 'avaliacoes'
      );
    IF v_count <> 8 THEN
        RAISE EXCEPTION 'Os nomes das 8 tabelas divergem dos PDFs entregues.';
    END IF;

    SELECT pg_get_constraintdef(oid) INTO v_pk
    FROM pg_constraint
    WHERE conrelid='public.enderecos'::regclass AND contype='p';
    IF v_pk IS DISTINCT FROM 'PRIMARY KEY (id_comprador, numerador)' THEN
        RAISE EXCEPTION 'PK de Endereco divergente: %', v_pk;
    END IF;

    SELECT pg_get_constraintdef(oid) INTO v_pk
    FROM pg_constraint
    WHERE conrelid='public.itens_vendidos'::regclass AND contype='p';
    IF v_pk IS DISTINCT FROM 'PRIMARY KEY (id_pedido, id_produto)' THEN
        RAISE EXCEPTION 'PK de ItensVendidos divergente: %', v_pk;
    END IF;

    SELECT pg_get_constraintdef(oid) INTO v_pk
    FROM pg_constraint
    WHERE conrelid='public.avaliacoes'::regclass AND contype='p';
    IF v_pk IS DISTINCT FROM 'PRIMARY KEY (id_pedido)' THEN
        RAISE EXCEPTION 'PK da Avaliacao precisa ser id_pedido: %', v_pk;
    END IF;

    SELECT data_type INTO v_type
    FROM information_schema.columns
    WHERE table_schema='public' AND table_name='pedidos' AND column_name='status';
    IF v_type IS DISTINCT FROM 'integer' THEN
        RAISE EXCEPTION 'pedidos.status precisa ser INTEGER conforme modelo logico, atual: %', v_type;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM information_schema.columns
    WHERE table_schema='public'
      AND ((table_name='pedidos' AND column_name='id_endereco')
        OR (table_name='avaliacoes' AND column_name IN ('id','data')));
    IF v_count > 0 THEN
        RAISE EXCEPTION 'Coluna extra divergente nos modelos: pedidos.id_endereco ou avaliacoes.id/data';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM pg_constraint c
    JOIN pg_class t ON t.oid=c.conrelid
    JOIN pg_namespace n ON n.oid=t.relnamespace
    WHERE n.nspname='public' AND t.relname IN (
      'compradores','artesaos','administradores','enderecos',
      'produtos','pedidos','itens_vendidos','avaliacoes'
    ) AND c.contype='f';
    IF v_count <> 7 THEN
        RAISE EXCEPTION 'Esperadas 7 FKs do modelo BRMW; encontradas %', v_count;
    END IF;

    RAISE NOTICE 'OK: 8 tabelas, PK composta Endereco e ItensVendidos, PK/FK Avaliacao, 7 FKs e status INTEGER.';
END $$;

SELECT c.contype AS tipo, COUNT(*) AS quantidade
FROM pg_constraint c
JOIN pg_class t ON t.oid=c.conrelid
JOIN pg_namespace n ON n.oid=t.relnamespace
WHERE n.nspname='public' AND t.relname IN (
    'compradores','artesaos','administradores','enderecos',
    'produtos','pedidos','itens_vendidos','avaliacoes'
)
GROUP BY c.contype ORDER BY c.contype;
