# Есеп 6: Төлем тәсілдері бойынша түсім есебі

## Мақсаты
Айыппұлдар бойынша төлемдердің қандай тәсілдермен (Online, Card, Mobile Transfer, Cash) жүргізілгенін анықтау.

## SQL сұранысы
SELECT
    payment_method,
    COUNT(payment_id) AS payments_count,
    SUM(amount) AS total_paid_amount,
    ROUND(AVG(amount), 2) AS avg_payment_amount
FROM payments
GROUP BY payment_method
ORDER BY total_paid_amount DESC;

## Қорытынды
- Ең жиі қолданылатын төлем тәсілдері мен олар бойынша түскен жалпы сома шығарылады.
- Қолма-қолсыз және онлайн төлемдердің үлесін бағалауға мүмкіндік береді.
