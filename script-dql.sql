-- =====================================================================
-- Sistema de Gestão de Vendas Brigadeiro do Bebeto
-- Arquivo: script-dql.sql (Investigação, Saneamento e Relatórios)
-- =====================================================================

USE brigadeiro_bebeto;

-- =====================================================================
-- ETAPA 2 - PARTE A: INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
-- =====================================================================

-- 1. Investigar clientes com telefone nulo, referência curta ou concluintes para inativação
SELECT id_cliente, nome, telefone, referencia_local, ativo
FROM Cliente
WHERE id_cliente IN (2, 4, 6);
-- Resultado encontrado:
-- | id_cliente | nome                     | telefone        | referencia_local            | ativo |
-- | 2          | Prof. Carlos Eduardo     | (84) 99111-1001 | Docente - Computacao        | 1     |
-- | 4          | Joao (Barbearia Central) | NULL            | Trajeto - Barbearia         | 1     |
-- | 6          | Beatriz Mendes           | (84) 99555-5005 | Concluinte - Administracao  | 1     |

-- 2. Investigar vendas pendentes (fiado/encomenda) e compra grande elegível para desconto
SELECT id_venda, data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, desconto_aplicado
FROM Venda
WHERE status_pagamento = 'Pendente' OR id_venda = 6;
-- Resultado encontrado:
-- | id_venda | data_hora           | tipo_venda     | forma_pagamento | status_pagamento | valor_total | desconto_aplicado |
-- | 3        | 2026-10-13 16:00:00 | Pronta Entrega | Fiado           | Pendente         | 8.00        | 0.00              |
-- | 5        | 2026-10-15 15:45:00 | Encomenda      | Cartao          | Pendente         | 5.50        | 0.00              |
-- | 6        | 2026-10-16 17:10:00 | Encomenda      | Pix             | Pago             | 32.00       | 0.00              |

-- 3. Investigar lotes diários com acerto financeiro pendente junto à produção
SELECT id_lote, data_lote, qtd_pedida_producao, valor_acerto_producao, status_acerto
FROM Lote_Diario
WHERE status_acerto = 'Pendente';
-- Resultado encontrado:
-- | id_lote | data_lote  | qtd_pedida_producao | valor_acerto_producao | status_acerto |
-- | 4       | 2026-10-15 | 62                  | 93.00                 | Pendente      |
-- | 5       | 2026-10-16 | 90                  | 135.00                | Pendente      |

-- =====================================================================
-- ETAPA 2 - PARTE B: INVESTIGAÇÃO PARA EXPURGO (DELETES)
-- =====================================================================

-- 1. Localizar cadastros de teste ou duplicados em Cliente
SELECT id_cliente, nome, referencia_local
FROM Cliente
WHERE nome LIKE '%Teste%' OR nome LIKE '%Duplicado%';
-- Resultado encontrado:
-- | id_cliente | nome                        | referencia_local |
-- | 8          | Cliente Teste Sistema       | Teste            |
-- | 9          | Marcos (Posto BR) Duplicado | Trajeto - Posto  |

-- 2. Verificar dependências na tabela filha Venda para os clientes 8 e 9
SELECT id_venda, id_cliente, status_pagamento, valor_total
FROM Venda
WHERE id_cliente IN (8, 9) OR status_pagamento = 'Cancelado';
-- Resultado encontrado:
-- | id_venda | id_cliente | status_pagamento | valor_total |
-- | 8        | 8          | Cancelado        | 2.50        |

-- 3. Verificar dependências na tabela filha Item_Venda para a venda 8
SELECT id_venda, id_produto, quantidade
FROM Item_Venda
WHERE id_venda = 8;
-- Resultado encontrado:
-- | id_venda | id_produto | quantidade |
-- | 8        | 1          | 1          |
-- Ordem segura de exclusão: 1º Item_Venda (id_venda=8) -> 2º Venda (id_venda=8) -> 3º Cliente (id_cliente=8 e 9).

-- =====================================================================
-- ETAPA 3: RELATÓRIOS GERENCIAIS E ANÁLISES CRUZADAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- 3.1. Relatório de Cruzamento Completo (INNER JOIN + ORDER BY)
-- Pergunta de negócio: Qual o detalhamento completo de cada item vendido
-- (data, cliente, tipo de venda, sabor, categoria, quantidade e subtotal),
-- ordenado pela data mais recente e maior subtotal?
-- ---------------------------------------------------------------------
SELECT
    v.id_venda,
    v.data_hora,
    c.nome AS cliente,
    v.tipo_venda,
    p.nome_sabor AS sabor,
    p.categoria,
    iv.quantidade,
    (iv.quantidade * iv.preco_unitario_aplicado) AS subtotal_item
FROM Venda v
INNER JOIN Cliente c ON c.id_cliente = v.id_cliente
INNER JOIN Item_Venda iv ON iv.id_venda = v.id_venda
INNER JOIN Produto p ON p.id_produto = iv.id_produto
ORDER BY v.data_hora DESC, subtotal_item DESC;
-- Resultado encontrado (após saneamento):
-- | id_venda | data_hora           | cliente                  | tipo_venda     | sabor                              | categoria   | quantidade | subtotal_item |
-- | 7        | 2026-10-16 18:00:00 | Cliente Avulso           | Pronta Entrega | Ninho com Chocoball                | Tradicional | 3          | 7.50          |
-- | 7        | 2026-10-16 18:00:00 | Cliente Avulso           | Pronta Entrega | Surpresa de Uva                    | Gourmet     | 1          | 3.00          |
-- | 6        | 2026-10-16 17:10:00 | Prof. Carlos Eduardo     | Encomenda      | Brigadeiro Tradicional (Chocolate) | Tradicional | 8          | 20.00         |
-- | 6        | 2026-10-16 17:10:00 | Prof. Carlos Eduardo     | Encomenda      | Ferrero Rocher                     | Gourmet     | 4          | 12.00         |
-- | 5        | 2026-10-15 15:45:00 | Marcos (Posto BR)        | Encomenda      | Ferrero Rocher                     | Gourmet     | 1          | 3.00          |
-- | 5        | 2026-10-15 15:45:00 | Marcos (Posto BR)        | Encomenda      | Napolitano                         | Tradicional | 1          | 2.50          |
-- | 4        | 2026-10-14 11:20:00 | Joao (Barbearia Central) | Encomenda      | Bem-casado                         | Tradicional | 2          | 5.00          |
-- | 4        | 2026-10-14 11:20:00 | Joao (Barbearia Central) | Encomenda      | Moranguinho                        | Tradicional | 2          | 5.00          |
-- | 3        | 2026-10-13 16:00:00 | Lucas Ferreira           | Pronta Entrega | Coco (Beijinho)                    | Tradicional | 2          | 5.00          |
-- | 3        | 2026-10-13 16:00:00 | Lucas Ferreira           | Pronta Entrega | Surpresa de Uva                    | Gourmet     | 1          | 3.00          |
-- | 2        | 2026-10-12 14:30:00 | Prof. Carlos Eduardo     | Encomenda      | Ferrero Rocher                     | Gourmet     | 2          | 6.00          |
-- | 2        | 2026-10-12 14:30:00 | Prof. Carlos Eduardo     | Encomenda      | Brigadeiro Tradicional (Chocolate) | Tradicional | 2          | 5.00          |
-- | 1        | 2026-10-12 10:15:00 | Cliente Avulso           | Pronta Entrega | Brigadeiro Tradicional (Chocolate) | Tradicional | 2          | 5.00          |
-- | 1        | 2026-10-12 10:15:00 | Cliente Avulso           | Pronta Entrega | Ninho com Chocoball                | Tradicional | 2          | 5.00          |

-- ---------------------------------------------------------------------
-- 3.2. Relatório de Ociosidade ou Pendências (LEFT JOIN + WHERE IS NULL)
-- Pergunta de negócio: Quais clientes cadastrados no sistema ainda não
-- realizaram nenhuma compra até o momento?
-- ---------------------------------------------------------------------
SELECT
    c.id_cliente,
    c.nome,
    c.referencia_local,
    c.ativo
FROM Cliente c
LEFT JOIN Venda v ON v.id_cliente = c.id_cliente
LEFT JOIN Item_Venda iv ON iv.id_venda = v.id_venda
WHERE v.id_venda IS NULL
ORDER BY c.nome ASC;
-- Resultado encontrado:
-- | id_cliente | nome             | referencia_local           | ativo |
-- | 6          | Beatriz Mendes   | Concluinte - Administracao | 0     |
-- | 7          | Profa. Ana Paula | Docente - Engenharia       | 1     |

-- ---------------------------------------------------------------------
-- 3.3. Relatório de Indicadores e Agrupamento (INNER JOIN + GROUP BY)
-- Pergunta de negócio: Qual o volume total de unidades vendidas, o faturamento
-- bruto, o lucro bruto estimado e a média de unidades por venda para cada sabor?
-- ---------------------------------------------------------------------
SELECT
    p.nome_sabor,
    p.categoria,
    COUNT(DISTINCT v.id_venda) AS qtd_vendas,
    SUM(iv.quantidade) AS total_unidades,
    SUM(iv.quantidade * iv.preco_unitario_aplicado) AS faturamento_bruto,
    SUM(iv.quantidade * (iv.preco_unitario_aplicado - p.custo_unitario)) AS lucro_bruto_estimado,
    ROUND(AVG(iv.quantidade), 2) AS media_un_por_venda
FROM Produto p
INNER JOIN Item_Venda iv ON iv.id_produto = p.id_produto
INNER JOIN Venda v ON v.id_venda = iv.id_venda
GROUP BY p.id_produto, p.nome_sabor, p.categoria
ORDER BY faturamento_bruto DESC;
-- Resultado encontrado:
-- | nome_sabor                         | categoria   | qtd_vendas | total_unidades | faturamento_bruto | lucro_bruto_estimado | media_un_por_venda |
-- | Brigadeiro Tradicional (Chocolate) | Tradicional | 3          | 12             | 30.00             | 12.00                | 4.00               |
-- | Ferrero Rocher                     | Gourmet     | 3          | 7              | 21.00             | 10.50                | 2.33               |
-- | Ninho com Chocoball                | Tradicional | 2          | 5              | 12.50             | 5.00                 | 2.50               |
-- | Surpresa de Uva                    | Gourmet     | 2          | 2              | 6.00              | 3.00                 | 1.00               |
-- | Coco (Beijinho)                    | Tradicional | 1          | 2              | 5.00              | 2.00                 | 2.00               |
-- | Bem-casado                         | Tradicional | 1          | 2              | 5.00              | 2.00                 | 2.00               |
-- | Moranguinho                        | Tradicional | 1          | 2              | 5.00              | 2.00                 | 2.00               |
-- | Napolitano                         | Tradicional | 1          | 1              | 2.50              | 1.00                 | 1.00               |

-- =====================================================================
-- CONSULTAS EXTRAS DE GESTÃO REAL (PERÍODOS E FLUXO DE CAIXA)
-- =====================================================================

-- 1. Quantidade de vendas e faturamento por DIA, SEMANA e MÊS
SELECT
    DATE(data_hora) AS dia,
    WEEK(data_hora, 1) AS semana_ano,
    DATE_FORMAT(data_hora, '%Y-%m') AS mes,
    COUNT(id_venda) AS qtd_vendas,
    SUM(valor_total) AS faturamento_liquido
FROM Venda
WHERE status_pagamento = 'Pago'
GROUP BY DATE(data_hora), WEEK(data_hora, 1), DATE_FORMAT(data_hora, '%Y-%m')
ORDER BY dia DESC;

-- 2. Balanço Financeiro: Entradas (Vendas) x Saídas (Produção + Embalagens)
SELECT
    (SELECT COALESCE(SUM(valor_total), 0) FROM Venda WHERE status_pagamento = 'Pago') AS total_entradas_vendas,
    (SELECT COALESCE(SUM(valor_acerto_producao), 0) FROM Lote_Diario WHERE status_acerto = 'Pago') AS total_saidas_producao,
    (SELECT COALESCE(SUM(valor_total), 0) FROM Despesa_Embalagem) AS total_saidas_embalagens;