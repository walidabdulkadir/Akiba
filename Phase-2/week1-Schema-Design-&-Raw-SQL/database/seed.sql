-- Enable pgcrypto for demo password hashes
CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO users
(username, email, password_hash, full_name, role, is_active)
VALUES
(
    'admin01',
    'admin@example.com',
    crypt('DemoPass123!', gen_salt('bf')),
    'John Administrator',
    'admin',
    TRUE
),
(
    'walid01',
    'walid@example.com',
    crypt('DemoPass123!', gen_salt('bf')),
    'Walid Abdulkadir',
    'editor',
    TRUE
),
(
    'sarah01',
    'sarah@example.com',
    crypt('DemoPass123!', gen_salt('bf')),
    'Sarah Johnson',
    'editor',
    TRUE
),
(
    'david01',
    'david@example.com',
    crypt('DemoPass123!', gen_salt('bf')),
    'David Smith',
    'user',
    TRUE
),
(
    'maryam01',
    'maryam@example.com',
    crypt('DemoPass123!', gen_salt('bf')),
    'Maryam Ali',
    'user',
    TRUE
)
ON CONFLICT DO NOTHING;

INSERT INTO categories (name, slug, description)
VALUES
(
    'Python Programming',
    'python-programming',
    'Python programming tutorials and concepts.'
),
(
    'Django Development',
    'django-development',
    'Django framework tutorials and backend development.'
),
(
    'Database Management',
    'database-management',
    'Database design, SQL and PostgreSQL documentation.'
),
(
    'API Development',
    'api-development',
    'REST API development and backend integration.'
),
(
    'Software Engineering',
    'software-engineering',
    'Software engineering practices, testing and security.'
)
ON CONFLICT DO NOTHING;

INSERT INTO tags (name)
VALUES
('Python'),
('Django'),
('PostgreSQL'),
('SQL'),
('REST API'),
('Authentication'),
('JWT'),
('Testing'),
('Database Design'),
('Backend'),
('Security'),
('Git')
ON CONFLICT DO NOTHING;

INSERT INTO documents
(user_id, category_id, title, slug, content, status)
SELECT
    u.id,
    c.id,
    d.title,
    d.slug,
    d.content,
    d.status

FROM (
    VALUES

    (
        'walid01',
        'python-programming',
        'Introduction to Python Programming',
        'introduction-to-python-programming',
        'Python is a high-level programming language used for web development, automation, data science and artificial intelligence.',
        'published'
    ),

    (
        'sarah01',
        'python-programming',
        'Python Variables and Data Types',
        'python-variables-and-data-types',
        'Learn about Python variables, strings, integers, floats, booleans and type conversion.',
        'published'
    ),

    (
        'david01',
        'python-programming',
        'Python Functions and Modules',
        'python-functions-and-modules',
        'Understand how to create reusable functions, pass arguments, return values and organize code into modules.',
        'published'
    ),

    (
        'maryam01',
        'python-programming',
        'Python Exception Handling',
        'python-exception-handling',
        'Learn how to handle runtime errors using try, except, else and finally blocks.',
        'published'
    ),

    (
        'walid01',
        'django-development',
        'Getting Started with Django',
        'getting-started-with-django',
        'Django is a Python web framework used to build secure and maintainable web applications.',
        'published'
    ),

    (
        'sarah01',
        'django-development',
        'Django Models and Migrations',
        'django-models-and-migrations',
        'Learn how Django models represent database tables and how migrations manage database schema changes.',
        'published'
    ),

    (
        'david01',
        'django-development',
        'Django Views and URL Routing',
        'django-views-and-url-routing',
        'Understand Django views, URL patterns and how HTTP requests are handled.',
        'published'
    ),

    (
        'maryam01',
        'django-development',
        'Django Authentication System',
        'django-authentication-system',
        'Learn user registration, login, logout, password management and permissions in Django.',
        'published'
    ),

    (
        'walid01',
        'database-management',
        'Introduction to PostgreSQL',
        'introduction-to-postgresql',
        'PostgreSQL is an open-source relational database management system that supports SQL and advanced database features.',
        'published'
    ),

    (
        'sarah01',
        'database-management',
        'SQL Queries and Joins',
        'sql-queries-and-joins',
        'Learn SELECT, INSERT, UPDATE, DELETE and different types of SQL joins.',
        'published'
    ),

    (
        'david01',
        'database-management',
        'Database Normalization and 3NF',
        'database-normalization-and-3nf',
        'Understand 1NF, 2NF and 3NF and how normalization reduces unnecessary data duplication.',
        'published'
    ),

    (
        'maryam01',
        'database-management',
        'Primary Keys and Foreign Keys',
        'primary-keys-and-foreign-keys',
        'Learn how primary keys and foreign keys establish relationships and maintain referential integrity.',
        'published'
    ),

    (
        'walid01',
        'api-development',
        'Introduction to REST APIs',
        'introduction-to-rest-apis',
        'REST APIs allow applications to communicate through HTTP methods and structured responses.',
        'published'
    ),

    (
        'sarah01',
        'api-development',
        'HTTP Methods and Status Codes',
        'http-methods-and-status-codes',
        'Understand GET, POST, PUT, PATCH, DELETE and common HTTP response status codes.',
        'published'
    ),

    (
        'david01',
        'api-development',
        'Building APIs with Express.js',
        'building-apis-with-express-js',
        'Learn how to create backend APIs using Express.js, routes, controllers and middleware.',
        'published'
    ),

    (
        'maryam01',
        'api-development',
        'API Authentication with JWT',
        'api-authentication-with-jwt',
        'Learn how JSON Web Tokens are used to authenticate users and protect API endpoints.',
        'published'
    ),

    (
        'walid01',
        'software-engineering',
        'Introduction to Software Engineering',
        'introduction-to-software-engineering',
        'Explore software development life cycles, requirements analysis, design and maintenance.',
        'published'
    ),

    (
        'sarah01',
        'software-engineering',
        'Software Testing Fundamentals',
        'software-testing-fundamentals',
        'Learn unit testing, integration testing and the importance of software quality assurance.',
        'published'
    ),

    (
        'david01',
        'software-engineering',
        'Git and Version Control',
        'git-and-version-control',
        'Understand Git repositories, commits, branches, merging and collaboration workflows.',
        'published'
    ),

    (
        'maryam01',
        'software-engineering',
        'Secure Software Development',
        'secure-software-development',
        'Learn secure coding practices, input validation, password hashing and common web application security risks.',
        'draft'
    )

) AS d(username, category_slug, title, slug, content, status)

JOIN users u
    ON u.username = d.username

JOIN categories c
    ON c.slug = d.category_slug

ON CONFLICT (slug) DO NOTHING;

INSERT INTO document_tags (document_id, tag_id)
SELECT
    d.id,
    t.id

FROM (
    VALUES

    ('introduction-to-python-programming', 'Python'),
    ('introduction-to-python-programming', 'Backend'),
    ('introduction-to-python-programming', 'Git'),

    ('python-variables-and-data-types', 'Python'),
    ('python-variables-and-data-types', 'Backend'),

    ('python-functions-and-modules', 'Python'),
    ('python-functions-and-modules', 'Backend'),

    ('python-exception-handling', 'Python'),
    ('python-exception-handling', 'Testing'),

    ('getting-started-with-django', 'Django'),
    ('getting-started-with-django', 'Python'),
    ('getting-started-with-django', 'Backend'),

    ('django-models-and-migrations', 'Django'),
    ('django-models-and-migrations', 'PostgreSQL'),
    ('django-models-and-migrations', 'Database Design'),

    ('django-views-and-url-routing', 'Django'),
    ('django-views-and-url-routing', 'Backend'),
    ('django-views-and-url-routing', 'REST API'),

    ('django-authentication-system', 'Django'),
    ('django-authentication-system', 'Authentication'),
    ('django-authentication-system', 'Security'),

    ('introduction-to-postgresql', 'PostgreSQL'),
    ('introduction-to-postgresql', 'SQL'),
    ('introduction-to-postgresql', 'Database Design'),

    ('sql-queries-and-joins', 'SQL'),
    ('sql-queries-and-joins', 'PostgreSQL'),

    ('database-normalization-and-3nf', 'Database Design'),
    ('database-normalization-and-3nf', 'SQL'),

    ('primary-keys-and-foreign-keys', 'Database Design'),
    ('primary-keys-and-foreign-keys', 'SQL'),

    ('introduction-to-rest-apis', 'REST API'),
    ('introduction-to-rest-apis', 'Backend'),

    ('http-methods-and-status-codes', 'REST API'),
    ('http-methods-and-status-codes', 'Backend'),

    ('building-apis-with-express-js', 'REST API'),
    ('building-apis-with-express-js', 'Backend'),
    ('building-apis-with-express-js', 'JavaScript'),

    ('api-authentication-with-jwt', 'REST API'),
    ('api-authentication-with-jwt', 'Authentication'),
    ('api-authentication-with-jwt', 'JWT'),
    ('api-authentication-with-jwt', 'Security'),

    ('introduction-to-software-engineering', 'Git'),
    ('introduction-to-software-engineering', 'Testing'),

    ('software-testing-fundamentals', 'Testing'),
    ('software-testing-fundamentals', 'Python'),

    ('git-and-version-control', 'Git'),
    ('git-and-version-control', 'Backend'),

    ('secure-software-development', 'Security'),
    ('secure-software-development', 'Authentication'),
    ('secure-software-development', 'Testing')

) AS dt(document_slug, tag_name)

JOIN documents d
    ON d.slug = dt.document_slug

JOIN tags t
    ON t.name = dt.tag_name

ON CONFLICT (document_id, tag_id) DO NOTHING;