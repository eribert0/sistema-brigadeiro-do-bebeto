-- =====================================================================
-- Sistema de Gestão de Vendas Brigadeiro do Bebeto
-- Arquivo: script-ddl.sql (Definição e Evolução de Estrutura)
-- =====================================================================

DROP DATABASE IF EXISTS brigadeiro_bebeto;
CREATE DATABASE brigadeiro_bebeto CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE brigadeiro_bebeto;

-- ---------------------------------------------------------------------
-- ESTRUTURA INICIAL (LANÇAMENTO EM PRODUÇÃO)
-- ---------------------------------------------------------------------

CREATE TABLE Cliente (
    id_cliente       INT AUTO_INCREMENT PRIMARY KEY,
    nome             VARCHAR(100) NOT NULL,
    telefone         VARCHAR(20)  NULL,
    referencia_local VARCHAR(50)  NOT NULL -- Turma, departamento ou ponto do trajeto
);

CREATE TABLE Produto (
    id_produto     INT AUTO_INCREMENT PRIMARY KEY,
    nome_sabor     VARCHAR(100)  NOT NULL,
    categoria      VARCHAR(20)   NOT NULL, -- Tradicional ou Gourmet
    preco_venda    DECIMAL(10,2) NOT NULL,
    custo_unitario DECIMAL(10,2) NOT NULL,
    estoque_atual  INT           NOT NULL DEFAULT 0
);

CREATE TABLE Lote_Diario (
    id_lote               INT AUTO_INCREMENT PRIMARY KEY,
    data_lote             DATE          NOT NULL,
    qtd_pedida_producao   INT           NOT NULL,
    qtd_sobra_anterior    INT           NOT NULL DEFAULT 0,
    valor_acerto_producao DECIMAL(10,2) NOT NULL,
    status_acerto         VARCHAR(20)   NOT NULL DEFAULT 'Pendente' -- Pendente ou Pago
);

CREATE TABLE Despesa_Embalagem (
    id_despesa      INT AUTO_INCREMENT PRIMARY KEY,
    data_compra     DATE          NOT NULL,
    descricao       VARCHAR(100)  NOT NULL,
    qtd_pacotes     INT           NOT NULL,
    total_caixinhas INT           NOT NULL,
    valor_total     DECIMAL(10,2) NOT NULL
);

CREATE TABLE Venda (
    id_venda         INT AUTO_INCREMENT PRIMARY KEY,
    data_hora        DATETIME      NOT NULL,
    tipo_venda       VARCHAR(20)   NOT NULL DEFAULT 'Pronta Entrega', -- Pronta Entrega ou Encomenda
    forma_pagamento  VARCHAR(20)   NOT NULL, -- Pix, Dinheiro, Cartao, Fiado
    status_pagamento VARCHAR(20)   NOT NULL DEFAULT 'Pago', -- Pago, Pendente, Cancelado
    valor_total      DECIMAL(10,2) NOT NULL,
    id_cliente       INT           NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES Cliente (id_cliente)
);

CREATE TABLE Item_Venda (
    id_venda                INT           NOT NULL,
    id_produto              INT           NOT NULL,
    quantidade              INT           NOT NULL,
    preco_unitario_aplicado DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_venda, id_produto),
    FOREIGN KEY (id_venda)   REFERENCES Venda (id_venda),
    FOREIGN KEY (id_produto) REFERENCES Produto (id_produto)
);

-- =====================================================================
-- ETAPA 1: EVOLUÇÃO DA ESTRUTURA DO BANCO (ALTER TABLE)
-- =====================================================================

-- 1.1. Evolução da tabela Cliente:
-- Regra de Negócio 1: Alunos que concluem o curso ou deixam o campus não devem ser
-- apagados para manter o histórico financeiro. Adicionamos a coluna 'ativo' (DEFAULT TRUE).
-- Regra de Negócio 2: Referências detalhadas de departamentos e pontos no trajeto
-- ultrapassavam 50 caracteres. Ampliamos 'referencia_local' para VARCHAR(150).
ALTER TABLE Cliente
    ADD COLUMN ativo BOOLEAN NOT NULL DEFAULT TRUE,
    MODIFY COLUMN referencia_local VARCHAR(150) NOT NULL;

-- 1.2. Evolução da tabela Venda:
-- Regra de Negócio 3: Em compras grandes (a partir de 3 caixinhas), é concedido desconto
-- promocional nos sabores gourmet (ex: Ferrero de R$ 3,00 por R$ 2,50). Adicionamos
-- 'desconto_aplicado' com DEFAULT 0.00 e CHECK para impedir valores negativos.
ALTER TABLE Venda
    ADD COLUMN desconto_aplicado DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    ADD CONSTRAINT chk_desconto_nao_negativo CHECK (desconto_aplicado >= 0.00);