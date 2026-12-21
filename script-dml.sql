-- =====================================================================
-- Sistema de Gestão de Vendas Brigadeiro do Bebeto
-- Arquivo: script-dml.sql (Povoamento, Saneamento e Expurgo)
-- =====================================================================

USE brigadeiro_bebeto;

-- ---------------------------------------------------------------------
-- POVOAMENTO INICIAL DA BASE
-- ---------------------------------------------------------------------

-- Clientes (inclui perfil Avulso, professores, trajeto, clientes sem compra e registros inválidos)
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Cliente Avulso', NULL, 'Venda Direta no Campus');                       -- id 1
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Prof. Carlos Eduardo', '(84) 99111-1001', 'Docente - Computacao');      -- id 2
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Lucas Ferreira', '(84) 99222-2002', '4o Periodo - SI');                 -- id 3
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Joao (Barbearia Central)', NULL, 'Trajeto - Barbearia');                -- id 4 (telefone nulo)
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Marcos (Posto BR)', '(84) 99444-4004', 'Trajeto - Posto');              -- id 5
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Beatriz Mendes', '(84) 99555-5005', 'Concluinte - Administracao');      -- id 6 (sem compras / inativar)
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Profa. Ana Paula', '(84) 99666-6006', 'Docente - Engenharia');          -- id 7 (sem compras -> LEFT JOIN)
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Cliente Teste Sistema', '(00) 00000-0000', 'Teste');                    -- id 8 (expurgo)
INSERT INTO Cliente (nome, telefone, referencia_local) VALUES ('Marcos (Posto BR) Duplicado', '(84) 99444-4004', 'Trajeto - Posto');    -- id 9 (expurgo)

-- Produtos (8 sabores reais: Tradicionais R$ 2,50 | Gourmet R$ 3,00 | Custo R$ 1,50)
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Brigadeiro Tradicional (Chocolate)', 'Tradicional', 2.50, 1.50, 20); -- id 1
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Coco (Beijinho)', 'Tradicional', 2.50, 1.50, 10);                    -- id 2
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Ninho com Chocoball', 'Tradicional', 2.50, 1.50, 15);                -- id 3
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Bem-casado', 'Tradicional', 2.50, 1.50, 5);                          -- id 4
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Moranguinho', 'Tradicional', 2.50, 1.50, 5);                         -- id 5
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Napolitano', 'Tradicional', 2.50, 1.50, 5);                          -- id 6
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Ferrero Rocher', 'Gourmet', 3.00, 1.50, 10);                         -- id 7
INSERT INTO Produto (nome_sabor, categoria, preco_venda, custo_unitario, estoque_atual) VALUES ('Surpresa de Uva', 'Gourmet', 3.00, 1.50, 10);                        -- id 8

-- Lotes Diários (Seg/Ter/Qui: 50 trad + 12 gourm = 62 un | Qua/Sex: 70 trad + 20 gourm = 90 un)
-- Custo fixo da produção: R$ 1,50 por unidade
INSERT INTO Lote_Diario (data_lote, qtd_pedida_producao, qtd_sobra_anterior, valor_acerto_producao, status_acerto) VALUES ('2026-10-12', 62, 0, 93.00, 'Pago');      -- id 1 (Segunda)
INSERT INTO Lote_Diario (data_lote, qtd_pedida_producao, qtd_sobra_anterior, valor_acerto_producao, status_acerto) VALUES ('2026-10-13', 62, 6, 93.00, 'Pago');      -- id 2 (Terça)
INSERT INTO Lote_Diario (data_lote, qtd_pedida_producao, qtd_sobra_anterior, valor_acerto_producao, status_acerto) VALUES ('2026-10-14', 90, 4, 135.00, 'Pago');     -- id 3 (Quarta)
INSERT INTO Lote_Diario (data_lote, qtd_pedida_producao, qtd_sobra_anterior, valor_acerto_producao, status_acerto) VALUES ('2026-10-15', 62, 5, 93.00, 'Pendente');  -- id 4 (Quinta)
INSERT INTO Lote_Diario (data_lote, qtd_pedida_producao, qtd_sobra_anterior, valor_acerto_producao, status_acerto) VALUES ('2026-10-16', 90, 2, 135.00, 'Pendente'); -- id 5 (Sexta)

-- Despesas com Embalagens (Pacote com 10 caixinhas de 4 unidades = R$ 3,50)
INSERT INTO Despesa_Embalagem (data_compra, descricao, qtd_pacotes, total_caixinhas, valor_total) VALUES ('2026-10-12', 'Caixinha Plastica 4 un (Pct c/ 10)', 5, 50, 17.50);
INSERT INTO Despesa_Embalagem (data_compra, descricao, qtd_pacotes, total_caixinhas, valor_total) VALUES ('2026-10-15', 'Caixinha Plastica 4 un (Pct c/ 10)', 3, 30, 10.50);

-- Vendas
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-12 10:15:00', 'Pronta Entrega', 'Pix', 'Pago', 10.00, 1);        -- id 1 (1 cx trad)
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-12 14:30:00', 'Encomenda', 'Pix', 'Pago', 11.00, 2);             -- id 2 (1 cx mista)
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-13 16:00:00', 'Pronta Entrega', 'Fiado', 'Pendente', 8.00, 3);   -- id 3 (fiado)
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-14 11:20:00', 'Encomenda', 'Dinheiro', 'Pago', 10.00, 4);        -- id 4 (barbearia)
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-15 15:45:00', 'Encomenda', 'Cartao', 'Pendente', 5.50, 5);       -- id 5 (posto)
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-16 17:10:00', 'Encomenda', 'Pix', 'Pago', 32.00, 2);             -- id 6 (3 caixinhas -> aplicar desconto)
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-16 18:00:00', 'Pronta Entrega', 'Dinheiro', 'Pago', 10.50, 1);   -- id 7 (avulso)
INSERT INTO Venda (data_hora, tipo_venda, forma_pagamento, status_pagamento, valor_total, id_cliente) VALUES ('2026-10-16 19:00:00', 'Pronta Entrega', 'Pix', 'Cancelado', 2.50, 8);    -- id 8 (venda teste -> expurgo)

-- Itens da Venda
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (1, 1, 2, 2.50); -- 2 Chocolate
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (1, 3, 2, 2.50); -- 2 Ninho
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (2, 1, 2, 2.50); -- 2 Chocolate
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (2, 7, 2, 3.00); -- 2 Ferrero (cx mista = 11.00)
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (3, 2, 2, 2.50); -- 2 Coco
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (3, 8, 1, 3.00); -- 1 Surpresa de Uva
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (4, 4, 2, 2.50); -- 2 Bem-casado
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (4, 5, 2, 2.50); -- 2 Moranguinho
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (5, 6, 1, 2.50); -- 1 Napolitano
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (5, 7, 1, 3.00); -- 1 Ferrero
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (6, 1, 8, 2.50); -- 8 Chocolate (2 cx)
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (6, 7, 4, 3.00); -- 4 Ferrero (1 cx)
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (7, 3, 3, 2.50); -- 3 Ninho
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (7, 8, 1, 3.00); -- 1 Surpresa de Uva
INSERT INTO Item_Venda (id_venda, id_produto, quantidade, preco_unitario_aplicado) VALUES (8, 1, 1, 2.50); -- Item da venda teste 8

-- =====================================================================
-- ETAPA 2 - PARTE A: Cenário 1 — Auditoria e Atualização Cadastral/Operacional
-- (8 UPDATEs distribuídos em 3 tabelas: Cliente, Venda e Lote_Diario)
-- =====================================================================

-- 1. Cadastrar telefone ausente do cliente Joao da Barbearia (id_cliente = 4)
UPDATE Cliente
SET telefone = '(84) 99333-3003'
WHERE id_cliente = 4;

-- 2. Ampliar descrição do departamento usando o novo VARCHAR(150) da Etapa 1 (id_cliente = 2)
UPDATE Cliente
SET referencia_local = 'Departamento de Ciencia da Computacao e Sistemas de Informacao - Bloco B'
WHERE id_cliente = 2;

-- 3. Inativar aluna concluinte usando a nova coluna 'ativo' (id_cliente = 6)
UPDATE Cliente
SET ativo = FALSE
WHERE id_cliente = 6;

-- 4. Baixa de pagamento fiado quitado via Pix (id_venda = 3)
UPDATE Venda
SET status_pagamento = 'Pago', forma_pagamento = 'Pix'
WHERE id_venda = 3;

-- 5. Confirmar recebimento da encomenda do Posto BR no cartão (id_venda = 5)
UPDATE Venda
SET status_pagamento = 'Pago'
WHERE id_venda = 5;

-- 6. Aplicar desconto de compra grande (3 caixinhas: 4 Ferrero a R$ 2,50 -> R$ 2,00 de desconto) (id_venda = 6)
UPDATE Venda
SET desconto_aplicado = 2.00, valor_total = 30.00
WHERE id_venda = 6;

-- 7. Registrar acerto diário pago à produção referente à quinta-feira (id_lote = 4)
UPDATE Lote_Diario
SET status_acerto = 'Pago'
WHERE id_lote = 4;

-- 8. Registrar acerto diário pago à produção referente à sexta-feira (id_lote = 5)
UPDATE Lote_Diario
SET status_acerto = 'Pago'
WHERE id_lote = 5;

-- =====================================================================
-- ETAPA 2 - PARTE B: Cenário 2 — Expurgo de Registros Inválidos
-- (3 DELETEs seguros respeitando integridade referencial)
-- =====================================================================

-- Registro 1: Remover venda de teste cancelada (id_venda = 8)
-- Ordem obrigatória: primeiro a tabela filha (Item_Venda), depois a pai (Venda)
DELETE FROM Item_Venda WHERE id_venda = 8;
DELETE FROM Venda WHERE id_venda = 8;

-- Registro 2: Remover cliente de teste (id_cliente = 8, agora sem dependências em Venda)
DELETE FROM Cliente WHERE id_cliente = 8;

-- Registro 3: Remover cadastro duplicado (id_cliente = 9, sem dependências)
DELETE FROM Cliente WHERE id_cliente = 9;