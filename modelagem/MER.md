### 1. Entidades

* **Cliente:** Representa as pessoas que compram os brigadeiros no campus e no trajeto (alunos, professores, pontos comerciais como barbearia e posto de gasolina), além do perfil genérico *Cliente Avulso* para vendas diretas sem identificação.
* **Produto:** Entidade forte que representa os sabores de brigadeiro comercializados, categorizados em **Tradicional** (Chocolate, Coco/Beijinho, Ninho com Chocoball, Bem-casado, Moranguinho e Napolitano) e **Gourmet** (Ferrero Rocher e Surpresa de Uva).
* **Venda:** Entidade que registra cada transação comercial (pronta entrega ou encomenda), vinculada a um cliente, com data/hora, forma de pagamento, status de pagamento e eventual desconto promocional.
* **Item_Venda:** Entidade associativa criada para resolver o relacionamento muitos-para-muitos (N:M) entre `Venda` e `Produto`, armazenando a quantidade e o preço unitário praticado no momento da venda.
* **Lote_Diario:** Entidade de controle operacional que registra a quantidade diária retirada com a produção, as sobras refrigeradas reaproveitadas do dia anterior e o status do acerto financeiro diário.
* **Despesa_Embalagem:** Entidade de controle financeiro que registra as compras de pacotes de embalagens (caixinhas plásticas para 4 unidades) para composição das saídas do caixa.

### 2. Relacionamentos e Cardinalidades

* **[Cliente] (1) realiza (N) [Venda]**
  * **Explicação:** Um cliente pode realizar várias (N) vendas ao longo do tempo (participação parcial, pois clientes cadastrados podem ainda não ter comprado), mas cada venda é realizada por exatamente 1 cliente.
* **[Venda] (N:M) contém (N:M) [Produto]**
  * **Explicação:** Uma venda pode conter vários sabores de brigadeiro (como em caixinhas mistas ou pedidos avulsos variados), e um mesmo sabor pode estar presente em várias vendas. No modelo lógico, esse relacionamento gera a entidade associativa `Item_Venda`: `Venda (1:N) Item_Venda` e `Produto (1:N) Item_Venda`.

> **Observação:** As entidades `Lote_Diario` e `Despesa_Embalagem` não possuem chave estrangeira direta com `Venda`, pois representam controles agregados de saídas/custos diários e de reposição de embalagens, sendo cruzadas com as entradas de `Venda` por período nos relatórios financeiros.

### 3. Atributos

* **Cliente:** `id_cliente` (Chave Primária), `nome`, `telefone`, `referencia_local` *(ampliado para VARCHAR(150) na evolução)*, `ativo` *(adicionado na evolução)*.
* **Produto:** `id_produto` (Chave Primária), `nome_sabor`, `categoria`, `preco_venda`, `custo_unitario`, `estoque_atual`.
* **Venda:** `id_venda` (Chave Primária), `data_hora`, `tipo_venda`, `forma_pagamento`, `status_pagamento`, `valor_total` *(Atributo Derivado)*, `desconto_aplicado` *(adicionado na evolução)*.
* **Item_Venda (Entidade Associativa):** `id_venda` e `id_produto` (Chave Primária Composta, ambas também Chaves Estrangeiras), `quantidade`, `preco_unitario_aplicado`.
* **Lote_Diario:** `id_lote` (Chave Primária), `data_lote`, `qtd_pedida_producao`, `qtd_sobra_anterior`, `valor_acerto_producao` *(Atributo Derivado)*, `status_acerto`.
* **Despesa_Embalagem:** `id_despesa` (Chave Primária), `data_compra`, `descricao`, `qtd_pacotes`, `total_caixinhas` *(Atributo Derivado)*, `valor_total`.

### 4. Diagrama Entidade e Relacionamento (DER)
<br>

![Diagrama DER](diagrama_der.png)