# Есеп 2: Уақытында қайтарылмаған кітаптар және айыппұлдар

## Мақсаты
Қайтару мерзімі (due_date) өткен берілімдерді, кешігу күндерін және айыппұл/төлем күйін бақылау.

## SQL сұраныстары
SELECT
    br.borrowing_id,
    r.full_name AS reader_name,
    bk.title AS book_title,
    br.due_date,
    (CURRENT_DATE - br.due_date) AS overdue_days,
    CASE
        WHEN (CURRENT_DATE - br.due_date) > 30 THEN 'Критикалық кешігу'
        WHEN (CURRENT_DATE - br.due_date) > 7 THEN 'Орташа кешігу'
        ELSE 'Жаңа мерзімі өткен'
    END AS delay_level
FROM borrowings br
JOIN readers r ON br.reader_id = r.reader_id
JOIN book_copies bc ON br.copy_id = bc.copy_id
JOIN books bk ON bc.book_id = bk.book_id
WHERE br.status = 'Overdue'
  AND br.due_date < CURRENT_DATE
ORDER BY overdue_days DESC;

SELECT
    f.status AS fine_status,
    COUNT(f.fine_id) AS fines_count,
    COALESCE(SUM(f.amount), 0) AS total_fines,
    COALESCE(SUM(p.amount), 0) AS total_paid
FROM fines f
LEFT JOIN payments p ON f.fine_id = p.fine_id
GROUP BY f.status
ORDER BY f.status;

## Қорытынды
- Кешігу ұзақтығы бойынша оқырмандар жіктеледі.
- Төленген және берешек айыппұлдардың нақты сомасы есептеледі.
