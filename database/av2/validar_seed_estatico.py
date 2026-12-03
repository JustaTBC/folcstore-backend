"""Validacao estatica independente do Docker; NAO substitui os testes PostgreSQL.
Executar: python database/av2/validar_seed_estatico.py
"""
from pathlib import Path
from collections import Counter, defaultdict
from decimal import Decimal
import re

BASE = Path(__file__).resolve().parent
DDL = (BASE / 'ddl.sql').read_text(encoding='utf-8')
SEED = (BASE / 'seed_dml.sql').read_text(encoding='utf-8')
EXPECTED = {
    'compradores', 'artesaos', 'administradores', 'enderecos',
    'produtos', 'pedidos', 'itens_vendidos', 'avaliacoes'
}


def split_sql_csv(text):
    parts, cur, quoted, i = [], [], False, 0
    while i < len(text):
        ch = text[i]
        if ch == "'":
            cur.append(ch)
            if quoted and i + 1 < len(text) and text[i + 1] == "'":
                cur.append("'")
                i += 2
                continue
            quoted = not quoted
        elif ch == ',' and not quoted:
            parts.append(''.join(cur).strip())
            cur = []
        else:
            cur.append(ch)
        i += 1
    assert not quoted, 'String SQL nao fechada'
    parts.append(''.join(cur).strip())
    return parts


def split_values(text):
    rows, quoted, depth, start, i = [], False, 0, None, 0
    while i < len(text):
        ch = text[i]
        if ch == "'":
            if quoted and i + 1 < len(text) and text[i + 1] == "'":
                i += 2
                continue
            quoted = not quoted
        elif not quoted and ch == '(':
            if depth == 0:
                start = i + 1
            depth += 1
        elif not quoted and ch == ')':
            depth -= 1
            assert depth >= 0
            if depth == 0:
                rows.append(split_sql_csv(text[start:i]))
        i += 1
    assert depth == 0 and not quoted
    return rows


def decode(v):
    if v.upper() == 'NULL':
        return None
    if v.startswith("'") and v.endswith("'"):
        return v[1:-1].replace("''", "'")
    if re.fullmatch(r'-?\d+', v):
        return int(v)
    if re.fullmatch(r'-?\d+\.\d+', v):
        return Decimal(v)
    raise AssertionError(f'Valor nao suportado: {v}')


def parse_inserts(sql):
    result = {}
    pattern = r'INSERT INTO\s+(\w+)\s*\(([^()]*)\)\s*VALUES\s*(.*?);'
    for match in re.finditer(pattern, sql, flags=re.I | re.S):
        table, cols, values = match.groups()
        cols = [c.strip() for c in cols.split(',')]
        records = [dict(zip(cols, map(decode, fields))) for fields in split_values(values)]
        assert all(len(cols) == len(row) for row in split_values(values))
        assert table not in result, f'INSERT repetido em {table}'
        result[table] = records
    return result


def main():
    tables = set(re.findall(r'(?m)^CREATE TABLE (\w+)\s*\(', DDL))
    assert tables == EXPECTED, f'Tabelas divergentes: {tables ^ EXPECTED}'
    assert 'PRIMARY KEY (id_comprador, numerador)' in DDL
    assert 'PRIMARY KEY (id_pedido, id_produto)' in DDL
    assert 'PRIMARY KEY (id_pedido)' in DDL
    assert re.search(r'\bstatus\s+INTEGER\s+NOT NULL', DDL)
    assert not re.search(r'\bid_endereco\b', DDL)
    assert not re.search(r'\bCREATE TABLE avaliacoes\s*\(\s*id\b', DDL)
    assert len(re.findall(r'CONSTRAINT\s+fk_', DDL)) == 7
    assert len(re.findall(r'CONSTRAINT\s+pk_', DDL)) == 8
    assert len(re.findall(r'CONSTRAINT\s+uq_', DDL)) == 3

    data = parse_inserts(SEED)
    assert set(data) == EXPECTED, f'INSERTs nao correspondem as tabelas: {set(data) ^ EXPECTED}'
    counts = {name: len(data[name]) for name in sorted(EXPECTED)}
    assert min(counts.values()) >= 3, counts
    assert sum(counts.values()) == 42, f'Esperados 42 registros, encontrados {counts}'

    compras = {r['id']: r for r in data['compradores']}
    artesaos = {r['id']: r for r in data['artesaos']}
    produtos = {r['id']: r for r in data['produtos']}
    pedidos = {r['id']: r for r in data['pedidos']}
    enderecos = {(r['id_comprador'], r['numerador']) for r in data['enderecos']}
    assert len(enderecos) == len(data['enderecos']), 'PK de Endereco duplicada'
    assert len({r['numerador'] for r in data['enderecos']}) < len(data['enderecos']), 'Seed nao exercita PK composta de Endereco'
    assert all(r['id_comprador'] in compras for r in data['enderecos'])
    assert all(r['id_artesao'] in artesaos for r in produtos.values())
    assert all(r['id_comprador'] in compras and r['id_artesao'] in artesaos for r in pedidos.values())
    assert all(0 <= p['status'] <= 5 for p in pedidos.values())

    subtotals = defaultdict(Decimal)
    por_pedido = Counter()
    pares = set()
    for item in data['itens_vendidos']:
        pid, prd = item['id_pedido'], item['id_produto']
        assert pid in pedidos and prd in produtos
        assert (pid, prd) not in pares, 'Item duplicado'
        pares.add((pid, prd))
        assert item['quantidade'] > 0 and item['valor_unitario'] > 0
        assert pedidos[pid]['id_artesao'] == produtos[prd]['id_artesao'], f'Produto de outro artesao no pedido {pid}'
        por_pedido[pid] += 1
        subtotals[pid] += item['quantidade'] * item['valor_unitario']
    assert set(por_pedido) == set(pedidos), f'Pedidos sem itens: {set(pedidos)-set(por_pedido)}'
    assert all(p['valor_total'] == subtotals[pid] for pid,p in pedidos.items()), 'Valor total incorreto'

    avaliacoes = data['avaliacoes']
    assert len({a['id_pedido'] for a in avaliacoes}) == len(avaliacoes)
    assert all(a['id_pedido'] in pedidos and 1 <= a['nota'] <= 5 for a in avaliacoes)
    for table in ('compradores','artesaos','administradores'):
        emails = [r['email'] for r in data[table]]
        assert len(set(emails)) == len(emails), f'Emails duplicados em {table}'

    tp = (BASE / 'testes_povoamento.sql').read_text(encoding='utf-8')
    ti = (BASE / 'testes_integridade.sql').read_text(encoding='utf-8')
    vm = (BASE / 'verificar_modelo.sql').read_text(encoding='utf-8')
    vp = (BASE / 'verificar_povoamento.sql').read_text(encoding='utf-8')
    assert 'comprador01@example.test' in tp
    assert '1301,1003,0' in tp
    assert 'GET STACKED DIAGNOSTICS' in tp and 'GET STACKED DIAGNOSTICS' in ti
    assert 'NOT EXISTS' in vp and 'p.id_artesao <> pr.id_artesao' in vp
    assert 'PRIMARY KEY (id_comprador, numerador)' in vm

    print('VALIDACAO ESTATICA PASSOU')
    print('Tabelas:', len(tables), '/ Registros:', sum(counts.values()))
    print('PK:', len(re.findall(r'CONSTRAINT\s+pk_', DDL)),
          '/ FK:', len(re.findall(r'CONSTRAINT\s+fk_', DDL)),
          '/ CHECK:', len(re.findall(r'CONSTRAINT\s+ck_', DDL)),
          '/ UNIQUE:', len(re.findall(r'CONSTRAINT\s+uq_', DDL)))
    print('Contagem por tabela:', counts)
    print('FKs do seed, PKs, soma de pedidos, artesao por item e unicidade: OK')
    print('AVISO: NAO substitui executar ddl.sql e testes no PostgreSQL 17.')


if __name__ == '__main__':
    main()
