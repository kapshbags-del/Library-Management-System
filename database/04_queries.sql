-- 1. Әр оқырманның алған кітабы, авторы, филиалы және кешіктірілген күндер саны (5 кестелі JOIN + CASE)
SELECT 
    r.full_name AS reader_name,
    b.title AS book_title,
    a.full_name AS author_name,
    br.name AS branch_name,
    bw.due_date,
    CASE 
        WHEN bw.status = 'overdue' THEN (CURRENT_DATE - bw.due_date)
        ELSE 0
    END AS overdue_days
FROM borrowings bw
JOIN readers r ON bw.reader_id = r.reader_id
JOIN book_copies bc ON bw.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
JOIN book_authors ba ON b.book_id = ba.book_id
JOIN authors a ON ba.author_id = a.author_id
JOIN branches br ON bc.branch_id = br.branch_id
ORDER BY overdue_days DESC;

-- 2. Айыппұлы бар оқырмандардың жалпы есептелген және нақты төленген сомасы (LEFT JOIN + COALESCE + GROUP BY)
SELECT 
    r.full_name AS reader_name,
    COUNT(DISTINCT f.fine_id) AS total_fines,
    SUM(f.amount) AS total_fined_amount,
    COALESCE(SUM(p.amount), 0) AS total_paid_amount,
    SUM(f.amount) - COALESCE(SUM(p.amount), 0) AS remaining_debt
FROM readers r
JOIN fines f ON r.reader_id = f.reader_id
LEFT JOIN payments p ON f.fine_id = p.fine_id
GROUP BY r.reader_id, r.full_name
HAVING SUM(f.amount) >= 1000
ORDER BY remaining_debt DESC;

-- 3. Орташа айыппұл сомасынан жоғары айыппұл алған оқырмандар (Subquery — ішкі сұраныс)
SELECT 
    r.full_name AS reader_name,
    f.amount,
    f.reason,
    f.status
FROM fines f
JOIN readers r ON f.reader_id = r.reader_id
WHERE f.amount > (SELECT AVG(amount) FROM fines)
ORDER BY f.amount DESC;

-- 4. Ешқашан кітап алмаған оқырмандар тізімі (LEFT JOIN + IS NULL)
SELECT 
    r.reader_id,
    r.full_name,
    r.email,
    r.registered_at
FROM readers r
LEFT JOIN borrowings bw ON r.reader_id = bw.reader_id
WHERE bw.borrowing_id IS NULL
ORDER BY r.registered_at;

-- 5. Әр категория бойынша кітаптар саны, даналар саны және қолда бар (available) даналар саны (Conditional Aggregation)
SELECT 
    c.name AS category_name,
    COUNT(DISTINCT b.book_id) AS unique_books,
    COUNT(bc.copy_id) AS total_copies,
    COUNT(CASE WHEN bc.status = 'available' THEN 1 END) AS available_copies
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
LEFT JOIN book_copies bc ON b.book_id = bc.book_id
GROUP BY c.category_id, c.name
ORDER BY total_copies DESC;

-- 6. Әр филиалдың жүктемесі: берілген кітаптар мен белсенді брондаулар саны
SELECT 
    br.name AS branch_name,
    COUNT(DISTINCT bw.borrowing_id) AS borrowings_count,
    COUNT(DISTINCT res.reservation_id) AS active_reservations
FROM branches br
LEFT JOIN book_copies bc ON br.branch_id = bc.branch_id
LEFT JOIN borrowings bw ON bc.copy_id = bw.copy_id
LEFT JOIN reservations res ON br.branch_id = res.branch_id AND res.status = 'active'
GROUP BY br.branch_id, br.name
ORDER BY borrowings_count DESC;

-- 7. Қазақстандық авторлардың кітаптарын алған оқырмандар (Көп кестелі JOIN + сүзгілеу)
SELECT DISTINCT
    r.full_name AS reader_name,
    b.title AS book_title,
    a.full_name AS author_name,
    a.country
FROM borrowings bw
JOIN readers r ON bw.reader_id = r.reader_id
JOIN book_copies bc ON bw.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
JOIN book_authors ba ON b.book_id = ba.book_id
JOIN authors a ON ba.author_id = a.author_id
WHERE a.country = 'Kazakhstan'
ORDER BY r.full_name;

-- 8. Қызметкерлердің тиімділік рейтингі (кітап беру + қайтару қабылдау саны)
SELECT 
    e.full_name AS employee_name,
    e.position,
    br.name AS branch_name,
    COUNT(DISTINCT bw.borrowing_id) AS issued_books,
    COUNT(DISTINCT ret.return_id) AS accepted_returns
FROM employees e
LEFT JOIN branches br ON e.branch_id = br.branch_id
LEFT JOIN borrowings bw ON e.employee_id = bw.employee_id
LEFT JOIN returns ret ON e.employee_id = ret.employee_id
GROUP BY e.employee_id, e.full_name, e.position, br.name
HAVING COUNT(DISTINCT bw.borrowing_id) >= 1
ORDER BY issued_books DESC;

-- 9. Белгіленген мерзімнен кеш қайтарылған кітаптар (Күндерді салыстыру)
SELECT 
    r.full_name AS reader_name,
    b.title AS book_title,
    bw.due_date,
    ret.return_date,
    (ret.return_date - bw.due_date) AS days_late,
    ret.condition_on_return
FROM returns ret
JOIN borrowings bw ON ret.borrowing_id = bw.borrowing_id
JOIN readers r ON bw.reader_id = r.reader_id
JOIN book_copies bc ON bw.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
WHERE ret.return_date > bw.due_date;

-- 10. Ең танымал кітаптар рейтингі (беру саны + брондау саны бойынша)
SELECT 
    b.title AS book_title,
    p.name AS publisher_name,
    COUNT(DISTINCT bw.borrowing_id) AS times_borrowed,
    COUNT(DISTINCT res.reservation_id) AS times_reserved
FROM books b
LEFT JOIN publishers p ON b.publisher_id = p.publisher_id
LEFT JOIN book_copies bc ON b.book_id = bc.book_id
LEFT JOIN borrowings bw ON bc.copy_id = bw.copy_id
LEFT JOIN reservations res ON b.book_id = res.book_id
GROUP BY b.book_id, b.title, p.name
ORDER BY times_borrowed DESC, times_reserved DESC;

-- 11. Әр баспа бойынша кітаптардың ең ескі және ең жаңа басылым жылы (MIN / MAX)
SELECT 
    p.name AS publisher_name,
    p.city,
    COUNT(b.book_id) AS books_count,
    MIN(b.publication_year) AS oldest_year,
    MAX(b.publication_year) AS newest_year
FROM publishers p
JOIN books b ON p.publisher_id = b.publisher_id
GROUP BY p.publisher_id, p.name, p.city
ORDER BY books_count DESC;

-- 12. Оқырмандарды белсенділігі мен айыппұл тарихына қарай жіктеу (Күрделі CASE)
SELECT 
    r.full_name AS reader_name,
    r.status AS account_status,
    COUNT(DISTINCT bw.borrowing_id) AS total_borrowings,
    COUNT(DISTINCT f.fine_id) AS total_fines,
    CASE 
        WHEN r.status = 'blocked' THEN 'Бұғатталған оқырман'
        WHEN COUNT(DISTINCT f.fine_id) > 0 THEN 'Тәуекел тобы (айыппұлы бар)'
        WHEN COUNT(DISTINCT bw.borrowing_id) >= 1 THEN 'Сенімді оқырман'
        ELSE 'Жаңа оқырман'
    END AS reader_category
FROM readers r
LEFT JOIN borrowings bw ON r.reader_id = bw.reader_id
LEFT JOIN fines f ON r.reader_id = f.reader_id
GROUP BY r.reader_id, r.full_name, r.status
ORDER BY total_borrowings DESC;

-- 13. Бір уақытта әрі кітап брондаған, әрі төленбеген айыппұлы бар оқырмандар (EXISTS / IN Subquery)
SELECT 
    r.reader_id,
    r.full_name,
    r.phone
FROM readers r
WHERE r.reader_id IN (SELECT reader_id FROM reservations WHERE status = 'active')
  AND r.reader_id IN (SELECT reader_id FROM fines WHERE status = 'unpaid');

-- 14. Төлемі толық жасалған айыппұлдардың мәртебесін автоматты түрде 'paid' етіп жаңарту (UPDATE + Subquery)
UPDATE fines
SET status = 'paid'
WHERE fine_id IN (
    SELECT fine_id 
    FROM payments 
    GROUP BY fine_id 
    HAVING SUM(amount) >= fines.amount
);

SELECT fine_id, reader_id, amount, status FROM fines ORDER BY fine_id;

-- 15. Орындалған (fulfilled) ескі брондауларды базадан тазарту (DELETE + WHERE)
DELETE FROM reservations
WHERE status = 'fulfilled'
  AND reservation_date < CURRENT_DATE;

SELECT reservation_id, book_id, reader_id, status FROM reservations ORDER BY reservation_id;
-- 16. Барлық кітапхана филиалдары мен олардың мекенжайлары (SELECT)
SELECT 
    branch_id,
    name AS branch_name,
    address,
    phone
FROM branches
ORDER BY branch_id;

-- 17. Аты «А» әрпінен басталатын оқырмандар (LIKE)
SELECT 
    reader_id,
    full_name,
    email,
    phone
FROM readers
WHERE full_name LIKE 'А%'
ORDER BY full_name;

-- 18. 2015 пен 2022 жылдар аралығында жарық көрген кітаптар (BETWEEN)
SELECT 
    book_id,
    title,
    publication_year
FROM books
WHERE publication_year BETWEEN 2015 AND 2022
ORDER BY publication_year DESC;

-- 19. Тек Алматы қаласында орналасқан баспалар (WHERE + IN)
SELECT 
    publisher_id,
    name AS publisher_name,
    city,
    website
FROM publishers
WHERE city IN ('Almaty')
ORDER BY name;

-- 20. Веб-сайты көрсетілмеген баспалар (IS NULL)
SELECT 
    publisher_id,
    name AS publisher_name,
    city
FROM publishers
WHERE website IS NULL;

-- 21. Төленбеген ('unpaid') айыппұлдар мен оқырмандардың телефон нөмірлері (JOIN + WHERE)
SELECT 
    f.fine_id,
    r.full_name AS reader_name,
    r.phone,
    f.amount,
    f.reason
FROM fines f
JOIN readers r ON f.reader_id = r.reader_id
WHERE f.status = 'unpaid'
ORDER BY f.amount DESC;

-- 22. Барлық айыппұлдардың жалпы саны, орташа сомасы және ең үлкен айыппұл (COUNT, AVG, MAX)
SELECT 
    COUNT(*) AS total_fines_count,
    ROUND(AVG(amount), 2) AS average_fine,
    MAX(amount) AS max_fine
FROM fines;

-- 23. Әр автордың елі бойынша авторлар саны (GROUP BY + COUNT)
SELECT 
    country,
    COUNT(author_id) AS authors_count
FROM authors
GROUP BY country
ORDER BY authors_count DESC;

-- 24. Қызметкерлердің тізімі мен олар жұмыс істейтін филиал атауы (JOIN)
SELECT 
    e.full_name AS employee_name,
    e.position,
    e.hired_at,
    br.name AS branch_name
FROM employees e
JOIN branches br ON e.branch_id = br.branch_id
ORDER BY e.hired_at ASC;

-- 25. Жағдайы 'fair' (орташа) болып тұрған кітап даналары (JOIN + WHERE)
SELECT 
    bc.inventory_number,
    b.title AS book_title,
    br.name AS branch_name,
    bc.condition,
    bc.status
FROM book_copies bc
JOIN books b ON bc.book_id = b.book_id
JOIN branches br ON bc.branch_id = br.branch_id
WHERE bc.condition = 'fair';
