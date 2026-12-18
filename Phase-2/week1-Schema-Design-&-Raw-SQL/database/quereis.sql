-- Query 1: How many documents were created by each user? :
-- - LEFT JOIN includes users even if they have not created documents.
-- - COUNT(d.id) counts documents created by each user.
-- - GROUP BY groups documents according to their user.
-- - ORDER BY displays the users with the most documents first.

SELECT
    u.id,
    u.full_name,
    u.username,
    COUNT(d.id) AS total_documents
FROM users u
LEFT JOIN documents d
    ON u.id = d.user_id
GROUP BY
    u.id,
    u.full_name,
    u.username
ORDER BY total_documents DESC;

-- Query 2: How many documents belong to each category?
--  - JOIN connects categories with documents.
-- - COUNT() calculates the number of documents in each category.
-- - GROUP BY groups documents by category.
-- - LEFT JOIN ensures empty categories are also displayed.

SELECT
    c.id,
    c.name AS category_name,
    COUNT(d.id) AS total_documents
FROM categories c
LEFT JOIN documents d
    ON c.id = d.category_id
GROUP BY
    c.id,
    c.name
ORDER BY total_documents DESC;

-- Query 3: Which tags are used most frequently?
--     - JOIN connects tags with the document_tags junction table.
--     - COUNT() calculates how many times each tag is used.
--     - GROUP BY groups records by tag.
--     - ORDER BY shows the most frequently used tags first.

SELECT
    t.id,
    t.name AS tag_name,
    COUNT(dt.document_id) AS usage_count
FROM tags t
LEFT JOIN document_tags dt
    ON t.id = dt.tag_id
GROUP BY
    t.id,
    t.name
ORDER BY usage_count DESC;

-- Query 4: Which users have created more than three documents?
--    - INNER JOIN connects users with their documents.
--     - COUNT() calculates each user's document total.
--     - GROUP BY groups documents by user.
--     - HAVING COUNT(d.id) > 3 filters groups to show only users with more than three documents.

SELECT
    u.id,
    u.full_name,
    u.username,
    COUNT(d.id) AS total_documents
FROM users u
INNER JOIN documents d
    ON u.id = d.user_id
GROUP BY
    u.id,
    u.full_name,
    u.username
HAVING COUNT(d.id) > 3
ORDER BY total_documents DESC;

-- Query 5: How many documents are associated with each tag?
--     - The first LEFT JOIN connects tags to document_tags.
--     - The second LEFT JOIN connects document_tags to documents.
--     - COUNT(DISTINCT d.id) counts unique documents associated with each tag.
--     - GROUP BY groups results by tag.

SELECT
    t.name AS tag_name,
    COUNT(DISTINCT d.id) AS total_documents
FROM tags t
LEFT JOIN document_tags dt
    ON t.id = dt.tag_id
LEFT JOIN documents d
    ON dt.document_id = d.id
GROUP BY
    t.id,
    t.name
ORDER BY total_documents DESC;