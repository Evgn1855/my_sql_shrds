CREATE TABLE shops (
    id SERIAL PRIMARY KEY,
    region_id integer NOT NULL,
    addr character varying NOT NULL,
    CONSTRAINT region_check CHECK (region_id = 3)
);

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    region_id integer NOT NULL,
    first_name character varying NOT NULL,
    last_name character varying NOT NULL,
    CONSTRAINT region_check CHECK (region_id = 3)
);

CREATE TABLE books (
    id SERIAL PRIMARY KEY,
    title character varying NOT NULL,
    author character varying NOT NULL,
    price numeric(10, 2) NOT NULL,
    CONSTRAINT book_shard_check CHECK (id % 3 = 0)
);