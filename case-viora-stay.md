# Case — Viora Stay: modelagem de dados para gestão hoteleira

## Problema
Hotel ou pousada pequena controla reservas, quartos, hóspedes e caixa em planilhas e mensagens soltas. O resultado é overbooking, preço inconsistente por temporada e nenhuma visão confiável de ocupação e receita.

## O que eu desenhei
Modelei o domínio e as regras de um sistema de gestão hoteleira (PMS) para pequenos meios de hospedagem, prototipado na Viora para validar o desenho com operação real de recepção, gestão e camareira. Meu papel foi o modelo de dados, as regras de negócio e os indicadores — não apresento o protótipo como produto em produção.

## Modelo de dados
Oito entidades relacionadas: RoomType, Room, Guest, Reservation, RateBySeason, Payment, Consumption e HotelInfo.

```mermaid
erDiagram
    ROOM_TYPE ||--o{ ROOM : classifica
    ROOM_TYPE ||--o{ RATE_BY_SEASON : precifica
    GUEST ||--o{ RESERVATION : faz
    ROOM ||--o{ RESERVATION : recebe
    RESERVATION ||--o{ PAYMENT : gera
    RESERVATION ||--o{ CONSUMPTION : acumula
```

## Regras de negócio
- Anti-overbooking por sobreposição de intervalos de estadia [check-in, check-out).
- Preço por noite com tarifa sazonal sobrepondo o preço-base do tipo de quarto.
- Conta do check-out = diárias recalculadas + consumos, com total gravado e quarto marcado para limpeza.
- Máquinas de estado de reserva, quarto e pagamento, para a operação enxergar o mesmo status.

## Indicadores
Ocupação do dia, check-ins/check-outs, faturamento do dia e do mês, valores pendentes e status dos quartos, com mapa de ocupação de 14 dias.

## Decisões e limitações honestas
- Ocupação hoje vem do status manual do quarto; o desenho correto é derivar das reservas na data.
- Receita usa a data do pagamento; para análise, o correto é competência pela estadia.
- Faltam ADR, RevPAR, ocupação futura e análise por canal — o campo de origem da reserva já existe para isso.
- Permissões de dados de hóspede precisam de endurecimento antes de qualquer uso real.

## SQL que reproduz os indicadores
Ver `schema-e-consultas.sql`: schema relacional do modelo e consultas de ocupação por data, ADR, RevPAR, receita por canal e pendências por reserva.

## Texto curto para LinkedIn/currículo
Viora Stay — modelei o domínio de dados e as regras de um sistema de gestão hoteleira para pequenos meios de hospedagem: 8 entidades relacionadas, prevenção de overbooking por intervalo de estadia, precificação sazonal e indicadores de ocupação e receita. Protótipo de validação da Viora.
