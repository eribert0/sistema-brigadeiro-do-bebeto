# Sistema de Gestão de Vendas Brigadeiro do Bebeto

## 1. Contexto e Minimundo
Este projeto resolve os desafios reais da comercialização diária de brigadeiros artesanais (linhas Tradicional e Gourmet) no ambiente universitário e em pontos comerciais do trajeto até o campus. A operação funciona com produção terceirizada em parceria familiar, recebimento de lotes diários conforme a demanda da semana e vendas tanto à pronta entrega quanto sob encomenda.

O sistema centraliza o controle de estoque diário, o registro de vendas avulsas e em caixinhas (fechadas ou mistas), o acompanhamento de encomendas e pagamentos pendentes, o acerto diário com a produção e as despesas com embalagens, permitindo extrair relatórios gerenciais de desempenho por dia, semana e mês.

## 2. Regras de Negócio e Processos
1. **Catálogo de Sabores e Categorias:** Os brigadeiros são divididos em duas categorias: **Tradicional** (Chocolate, Coco/Beijinho, Ninho com Chocoball, Bem-casado, Moranguinho e Napolitano) e **Gourmet** (Ferrero Rocher e Surpresa de Uva).
2. **Lotes Diários:** A quantidade solicitada à produção varia conforme o dia da semana (com maior volume às quartas e sextas-feiras). Os brigadeiros que sobram ao final de um turno são refrigerados e somados ao lote do dia seguinte.
3. **Acerto Diário e Embalagens:** Os brigadeiros prontos são retirados pela manhã e o acerto financeiro com a produção é realizado ao final do dia, após as vendas. As compras de embalagens (caixinhas plásticas para 4 unidades) são registradas separadamente para compor o controle de saídas.
4. **Vendas, Caixinhas e Descontos:** O cliente pode comprar unidades avulsas ou montar caixinhas de 4 unidades (inclusive mistas, somando o valor de cada sabor). Em compras maiores (a partir de 3 caixinhas), pode ser aplicado desconto promocional nos sabores gourmet.
5. **Clientes, Encomendas e Pagamentos:** As formas de pagamento aceitas são Pix, Dinheiro e Cartão por aproximação; vendas a prazo são registradas como *Fiado*, com status *Pendente* até a quitação. Compradores pontuais no campus são registrados sob um perfil genérico (*Cliente Avulso*), enquanto clientes de encomendas (professores e pontos do trajeto como barbearia e posto de gasolina) ou vendas a prazo possuem cadastro nominal com turma ou referência de local.

## 3. Modelo Entidade-Relacionamento (MER)

### 3.1. Entidades

* **Cliente:** Representa as pessoas que compram os brigadeiros no campus e no trajeto (alunos, professores, pontos comerciais como barbearia e posto de gasolina), além do perfil genérico *Cliente Avulso* para vendas diretas sem identificação.
* **Produto:** Entidade forte que representa os sabores de brigadeiro comercializados, categorizados em **Tradicional** (Chocolate, Coco/Beijinho, Ninho com Chocoball, Bem-casado, Moranguinho e Napolitano) e **Gourmet** (Ferrero Rocher e Surpresa de Uva).
* **Venda:** Entidade que registra cada transação comercial (pronta entrega ou encomenda), vinculada a um cliente, com data/hora, forma de pagamento, status de pagamento e eventual desconto promocional.
* **Item_Venda:** Entidade associativa criada para resolver o relacionamento muitos-para-muitos (N:M) entre `Venda` e `Produto`, armazenando a quantidade e o preço unitário praticado no momento da venda.
* **Lote_Diario:** Entidade de controle operacional que registra a quantidade diária retirada com a produção, as sobras refrigeradas reaproveitadas do dia anterior e o status do acerto financeiro diário.
* **Despesa_Embalagem:** Entidade de controle financeiro que registra as compras de pacotes de embalagens (caixinhas plásticas para 4 unidades) para composição das saídas do caixa.

### 3.2. Relacionamentos e Cardinalidades

* **[Cliente] (1) realiza (N) [Venda]**
  * **Explicação:** Um cliente pode realizar várias (N) vendas ao longo do tempo (participação parcial, pois clientes cadastrados podem ainda não ter comprado), mas cada venda é realizada por exatamente 1 cliente.
* **[Venda] (N:M) contém (N:M) [Produto]**
  * **Explicação:** Uma venda pode conter vários sabores de brigadeiro (como em caixinhas mistas ou pedidos avulsos variados), e um mesmo sabor pode estar presente em várias vendas. No modelo lógico, esse relacionamento gera a entidade associativa `Item_Venda`: `Venda (1:N) Item_Venda` e `Produto (1:N) Item_Venda`.

> **Observação:** As entidades `Lote_Diario` e `Despesa_Embalagem` não possuem chave estrangeira direta com `Venda`, pois representam controles agregados de saídas/custos diários e de reposição de embalagens, sendo cruzadas com as entradas de `Venda` por período nos relatórios financeiros.

### 3.3. Atributos

* **Cliente:** `id_cliente` (Chave Primária), `nome`, `telefone`, `referencia_local` *(ampliado para VARCHAR(150) na evolução)*, `ativo` *(adicionado na evolução)*.
* **Produto:** `id_produto` (Chave Primária), `nome_sabor`, `categoria`, `preco_venda`, `custo_unitario`, `estoque_atual`.
* **Venda:** `id_venda` (Chave Primária), `data_hora`, `tipo_venda`, `forma_pagamento`, `status_pagamento`, `valor_total` *(Atributo Derivado)*, `desconto_aplicado` *(adicionado na evolução)*.
* **Item_Venda (Entidade Associativa):** `id_venda` e `id_produto` (Chave Primária Composta, ambas também Chaves Estrangeiras), `quantidade`, `preco_unitario_aplicado`.
* **Lote_Diario:** `id_lote` (Chave Primária), `data_lote`, `qtd_pedida_producao`, `qtd_sobra_anterior`, `valor_acerto_producao` *(Atributo Derivado)*, `status_acerto`.
* **Despesa_Embalagem:** `id_despesa` (Chave Primária), `data_compra`, `descricao`, `qtd_pacotes`, `total_caixinhas` *(Atributo Derivado)*, `valor_total`.

**Regras dos atributos derivados** (armazenados nas tabelas para preservar o histórico):

* `valor_total` (Venda) = soma de `quantidade × preco_unitario_aplicado` dos itens − `desconto_aplicado`.
* `valor_acerto_producao` = `qtd_pedida_producao` × R$ 1,50 (custo por unidade).
* `total_caixinhas` = `qtd_pacotes` × 10 (cada pacote tem 10 caixinhas).

## 4. Diagrama Entidade-Relacionamento (DER) - Modelo Conceitual

<img width="2800" height="1650" alt="diagrama_der" src="https://github.com/user-attachments/assets/88b208db-b899-4b6f-8686-3be6a57b82cd" />

## 5. Diagrama Entidade-Relacionamento - Modelo Lógico

<img width="1600" height="900" alt="modelo_logico" src="https://github.com/user-attachments/assets/324d8bc3-36ee-4c03-a4d6-dd23ce6b7523" />

## 6. Scripts e Ordem de Execução (MySQL)

1. `script-ddl.sql`: cria o banco `brigadeiro_bebeto`, as tabelas e as alterações de estrutura (`ALTER TABLE`). Atenção: apaga o banco anterior, se existir.
2. `script-dml.sql`: povoa as tabelas, faz as atualizações e remove os registros inválidos.
3. `script-dql.sql`: consultas de investigação, relatórios gerenciais e balanço financeiro.

Os resultados comentados nas consultas de investigação mostram os dados **antes** dos `UPDATE` e `DELETE`. Para reproduzi-los, execute cada consulta antes da alteração correspondente.
