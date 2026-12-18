-- 1. USERS TABLE
CREATE TABLE users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    username VARCHAR(50) NOT NULL UNIQUE,

    email VARCHAR(255) NOT NULL UNIQUE,

    password_hash VARCHAR(255) NOT NULL,

    full_name VARCHAR(100) NOT NULL,

    role VARCHAR(20) NOT NULL DEFAULT 'user',

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_username_length
        CHECK (CHAR_LENGTH(username) >= 3),

    CONSTRAINT chk_email_lowercase
        CHECK (email = LOWER(email)),

    CONSTRAINT chk_role
        CHECK (role IN ('admin', 'editor', 'user'))
);

-- 2. CATEGORIES TABLE
CREATE TABLE categories (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    name VARCHAR(100) NOT NULL UNIQUE,

    slug VARCHAR(150) NOT NULL UNIQUE,

    description TEXT,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_category_name
        CHECK (CHAR_LENGTH(TRIM(name)) > 0),

    CONSTRAINT chk_category_slug
        CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$')
);


-- 3. DOCUMENTS TABLE
CREATE TABLE documents (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    user_id INTEGER NOT NULL,

    category_id INTEGER NOT NULL,

    title VARCHAR(200) NOT NULL,

    slug VARCHAR(200) NOT NULL UNIQUE,

    content TEXT NOT NULL,

    status VARCHAR(20) NOT NULL DEFAULT 'draft',

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    deleted_at TIMESTAMP,

    CONSTRAINT fk_document_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_document_category
        FOREIGN KEY (category_id)
        REFERENCES categories(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_document_title
        CHECK (CHAR_LENGTH(TRIM(title)) > 0),

    CONSTRAINT chk_document_slug
        CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),

    CONSTRAINT chk_document_status
        CHECK (status IN ('draft', 'published', 'archived')),

    CONSTRAINT chk_document_deleted_at
        CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

-- 4. TAGS TABLE
CREATE TABLE tags (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    name VARCHAR(100) NOT NULL UNIQUE,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_tag_name
        CHECK (CHAR_LENGTH(TRIM(name)) > 0)
);


-- 5. DOCUMENT_TAGS TABLE
-- Junction table for the many-to-many relationship
CREATE TABLE document_tags (
    document_id INTEGER NOT NULL,

    tag_id INTEGER NOT NULL,

    PRIMARY KEY (document_id, tag_id),

    CONSTRAINT fk_document_tags_document
        FOREIGN KEY (document_id)
        REFERENCES documents(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_document_tags_tag
        FOREIGN KEY (tag_id)
        REFERENCES tags(id)
        ON DELETE CASCADE
);


-- INDEXES FOR FOREIGN KEY COLUMNS
CREATE INDEX idx_documents_user_id
    ON documents(user_id);

CREATE INDEX idx_documents_category_id
    ON documents(category_id);

CREATE INDEX idx_document_tags_tag_id
    ON document_tags(tag_id);

-- the deleted_at column
ALTER TABLE documents
ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMP;

-- Soft-delete a document
UPDATE documents
SET deleted_at = CURRENT_TIMESTAMP
WHERE id = 1;