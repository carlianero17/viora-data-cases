# Viora Data Cases — modelagem de dados, regras de negócio e KPIs

Cases de modelagem de dados, regras de negócio e KPIs — Viora Stay e Viora Fluxo Diário, com schema e consultas SQL.

Estes são **protótipos de validação da Viora**, desenhados para testar problema, modelo de dados, regras e indicadores. Eles **não são apresentados como produtos em produção, nem afirmam usuários, clientes ou receita**.

## Arquivos deste repositório

| Arquivo | Conteúdo |
|---|---|
| [`case-viora-stay.md`](case-viora-stay.md) | Case Viora Stay: ocupação, receita e governança de reservas em hotelaria |
| [`case-viora-fluxo-diario.md`](case-viora-fluxo-diario.md) | Case Viora Fluxo Diário: KPIs e alertas de fluxo de caixa para MEI |
| [`schema-e-consultas.sql`](schema-e-consultas.sql) | Schema relacional e consultas SQL que reproduzem os indicadores dos dois cases |

## Case 1 — Viora Stay

**Problema.** Hotéis pequenos e pousadas controlam reservas, quartos e pagamentos em planilhas e cadernos: a ocupação é estimada, o cancelamento não vira indicador e a receita por quarto é difícil de auditar. Falta uma base única que ligue reserva, quarto, hóspede e pagamento.

**Modelo.** Oito entidades: `RoomType`, `Room`, `Guest`, `Reservation`, `Payment`, `Service`, `ReservationService` e `User` (papéis admin/recepção/limpeza). As decisões de modelagem separam tipo de quarto de quarto físico, tratam a reserva como fato central, ligam pagamentos e serviços à reserva e controlam status de reserva e de limpeza do quarto.

**Regras e KPIs.**

- Ocupação do mês = noites vendidas ÷ (quartos ativos × dias do mês).
- ADR (diária média) e RevPAR (receita por quarto disponível) a partir das reservas concluídas.
- Receita do mês separando diárias de serviços extras.
- Taxa de cancelamento e ranking de quartos por receita.
- Check-in/check-out com datas, status e trilha de quem operou.

**Limitações honestas.** Overbooking e conflito de datas precisam de constraint de exclusão no banco (hoje são regra de aplicação); a ocupação usa quartos ativos como denominador, sem descontar manutenção; receita por competência e por caixa são visões diferentes que o relatório precisa declarar; e ainda falta governança de exclusão/anonimização de dados de hóspede (LGPD). Protótipo de validação, sem produção ou usuários afirmados.

## Case 2 — Viora Fluxo Diário

**Problema.** MEI e pequeno negócio misturam dinheiro pessoal e da empresa, lançam entradas e saídas sem categoria consistente e só percebem o aperto quando a conta vence. Falta um indicador simples que responda: estou saudável este mês?

**Modelo.** Três entidades principais, além do usuário com papéis admin/caixa: `Transaction` (tipo, valor, categoria, método de pagamento, pago), `Company` (perfil do negócio e parâmetros de alerta) e `Notification` (vencimento, saldo baixo, leitura).

**Regras e KPIs.**

- Entradas, saídas e saldo do mês, com variação percentual contra o mês anterior.
- Série diária de 30 dias com saldo acumulado, para enxergar tendência e não só a foto do dia.
- Score de saúde financeira de 0 a 100 a partir da relação saídas/entradas, com faixas Saudável, Atenção e Crítico.
- Alertas de conta a vencer e de saldo abaixo do mínimo, com deduplicação para não repetir o mesmo aviso.
- Validações de valor, arredondamento em centavos e categoria padrão por tipo de lançamento.

**Limitações honestas.** O score é uma regra explicável, ainda sem calibração com dados reais de muitos negócios; as saídas do mês precisam separar competência e caixa, respeitando pago e vencimento; o vínculo transação–empresa deve ser chave explícita para multi-tenant robusto; e o alerta de vencimento deve olhar uma janela de dias, não só a data exata. Protótipo de validação, sem produção ou usuários afirmados.

## Schema e consultas SQL

[`schema-e-consultas.sql`](schema-e-consultas.sql) traz o schema relacional e as consultas que reproduzem os indicadores: no Stay, ocupação, ADR/RevPAR, receita do mês, cancelamento e ranking de quartos; no Fluxo Diário, saldo mensal, variação mês a mês, saldo acumulado diário e score de saúde financeira.

## Enquadramento

- Protótipos de validação da Viora: concepção de modelo, KPIs e regras — não produtos em produção.
- Sem usuários, clientes, receita ou métricas de operação afirmados.
- O foco do repositório é a qualidade da modelagem, das regras de negócio e dos indicadores, com limitações declaradas.
