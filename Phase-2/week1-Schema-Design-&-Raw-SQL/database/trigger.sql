-- Create a trigger function
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create the trigger for documents
DROP TRIGGER IF EXISTS documents_updated_at
ON documents;

CREATE TRIGGER documents_updated_at
BEFORE UPDATE ON documents
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();

-- Create the trigger for users
DROP TRIGGER IF EXISTS users_updated_at
ON users;

CREATE TRIGGER users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();

-- Test the trigger
SELECT id, title, updated_at
FROM documents
WHERE id = 1;

UPDATE documents
SET title = 'Updated Knowledge Base Document'
WHERE id = 1;

SELECT id, title, updated_at
FROM documents
WHERE id = 1;