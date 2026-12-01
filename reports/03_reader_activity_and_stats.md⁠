# Есеп 3: Оқырмандар белсенділігі және агрегаттық статистика

## Мақсаты
Белсенді оқырмандарды, ең көп кітап алған пайдаланушыларды және айыппұлдардың жалпы статистикасын анықтау.

## SQL сұраныстары
SELECT reader_id, card_number, full_name, status, registered_at
FROM readers
WHERE status = 'Active'
  AND registered_at >= CURRENT_DATE - INTERVAL '180 days'
ORDER BY registered_at DESC
LIMIT 15;

SELECT
    COUNT(*) AS total_fines,
    SUM(amount) AS total_fine_amount,
    ROUND(AVG(amount), 2) AS avg_fine_amount,
    MIN(amount) AS min_fine_amount,
    MAX(amount) AS max_fine_amount
FROM fines;

SELECT
    r.reader_id,
    r.full_name,
    COUNT(b.borrowing_id) AS borrowings_count
FROM readers r
JOIN borrowings b ON r.reader_id = b.reader_id
GROUP BY r.reader_id, r.full_name
HAVING COUNT(b.borrowing_id) > 3
ORDER BY borrowings_count DESC;

## Қорытынды
- Жаңа және белсенді оқырмандардың динамикасы көрінеді.
- Ең белсенді оқырмандар мен жалпы айыппұл көрсеткіштері шығарылады.
