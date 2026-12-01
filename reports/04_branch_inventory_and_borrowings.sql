# Есеп 4: Филиалдар бойынша қор және берілімдер есебі

## Мақсаты
Әр филиалдағы кітап даналарының (book_copies) саны мен қолжетімділік мәртебесін және берілім көлемін салыстыру.

## SQL сұранысы
SELECT
    brn.branch_id,
    brn.branch_name,
    bc.availability_status,
    COUNT(bc.copy_id) AS copies_count
FROM branches brn
LEFT JOIN book_copies bc ON brn.branch_id = bc.branch_id
GROUP BY brn.branch_id, brn.branch_name, bc.availability_status
ORDER BY brn.branch_name, bc.availability_status;

## Қорытынды
- Қай филиалда қанша кітап данасы бос (Available), берілген (Borrowed) немесе брондалған (Reserved) екені көрінеді.
- Филиалдар арасында кітап қорын теңестіруге көмектеседі.
