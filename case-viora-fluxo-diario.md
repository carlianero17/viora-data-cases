# Case — Viora Fluxo Diário: KPIs e alertas de fluxo de caixa para MEI

## Problema
MEI e pequeno negócio misturam dinheiro pessoal e da empresa, lançam entradas e saídas sem categoria consistente e só percebem o aperto quando a conta vence. Falta um indicador simples que responda: estou saudável este mês?

## O que eu desenhei
Desenhei o modelo de dados, os indicadores e os alertas de um app de fluxo de caixa diário para MEI, prototipado na Viora para validar com rotina real de dono e caixa. Meu papel foi concepção de modelo, KPIs e regras — não apresento o protótipo como produto em produção.

## Modelo de dados
Três entidades principais, além do usuário com papéis admin/caixa: Transaction (tipo, valor, categoria, método de pagamento, pago), Company (perfil do negócio e parâmetros de alerta) e Notification (vencimento, saldo baixo, leitura).

```mermaid
erDiagram
    COMPANY ||--o{ TRANSACTION : registra
    COMPANY ||--o{ NOTIFICATION : recebe
    TRANSACTION ||--o{ NOTIFICATION : origina
```

## Indicadores e regras
- Entradas, saídas e saldo do mês, com variação percentual contra o mês anterior.
- Série diária de 30 dias com saldo acumulado, para enxergar tendência e não só foto do dia.
- Score de saúde financeira de 0 a 100 a partir da relação saídas/entradas, com faixas Saudável, Atenção e Crítico.
- Alertas de conta a vencer e saldo abaixo do mínimo, com deduplicação para não repetir o mesmo aviso.
- Validações de valor, arredondamento em centavos e categoria padrão por tipo de lançamento.

## Decisões e limitações honestas
- O score é uma regra explicável, ainda sem calibração com dados reais de muitos negócios.
- Saídas do mês precisam separar competência e caixa, respeitando pago e vencimento.
- O vínculo transação–empresa deve ser chave explícita para multi-tenant robusto.
- Alerta de vencimento deve olhar janela de dias, não só a data exata.

## SQL que reproduz os indicadores
Ver `schema-e-consultas.sql`: schema relacional e consultas de saldo mensal, variação mês a mês, saldo acumulado diário e score de saúde.

## Texto curto para LinkedIn/currículo
Viora Fluxo Diário — desenhei modelo de dados, KPIs e alertas de fluxo de caixa para MEI: saldo mensal com variação, série diária com saldo acumulado, score de saúde financeira explicável e alertas deduplicados de vencimento e saldo baixo. Protótipo de validação da Viora.
