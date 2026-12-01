# Есеп 1: Ең көп оқылатын кітаптар мен авторлар

## Мақсаты
Кітапхана желісінде сұранысы жоғары кітаптар мен авторларды анықтау және қорды толықтыруға бағытталған аналитикалық көрсеткіштерді шығару.

## SQL сұранысы
SELECT
    bk.book_id,
    bk.title,
    STRING_AGG(DISTINCT a.full_name, ', ') AS authors,
    COUNT(br.borrowing_id) AS borrow_count
FROM books bk
LEFT JOIN book_authors ba ON bk.book_id = ba.book_id
LEFT JOIN authors a ON ba.author_id = a.author_id
LEFT JOIN book_copies bc ON bk.book_id = bc.book_id
LEFT JOIN borrowings br ON bc.copy_id = br.copy_id
GROUP BY bk.book_id, bk.title
ORDER BY borrow_count DESC, bk.title ASC
LIMIT 10;

## Қорытынды
- Ең көп берілген кітаптар мен авторлардың тізімі анықталады.
- Қордағы сұранысы жоғары басылымдардың қосымша даналарын алуға негіз береді.
