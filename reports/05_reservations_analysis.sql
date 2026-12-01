# Есеп 5: Кітаптарды брондау (reservations) есебі

## Мақсаты
Алдын ала брондалған кітаптардың мәртебесін және орындалу/мерзімі өту көрсеткіштерін талдау.

## SQL сұранысы
SELECT
    rs.status AS reservation_status,
    COUNT(rs.reservation_id) AS total_reservations,
    COUNT(DISTINCT rs.reader_id) AS unique_readers
FROM reservations rs
GROUP BY rs.status
HAVING COUNT(rs.reservation_id) >= 1
ORDER BY total_reservations DESC;

## Қорытынды
- Брондаулардың қандай бөлігі орындалғанын (Fulfilled), күтуде тұрғанын (Pending) немесе күші жойылғанын көрсетеді.
- Брондау мерзімі (expiry_date) бақылауын жақсартуға мүмкіндік береді.
