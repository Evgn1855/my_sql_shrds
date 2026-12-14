CREATE EXTENSION postgres_fdw;

/* SHARDS */
CREATE SERVER shop1
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'shop1', port '5432', dbname 'shops');
CREATE SERVER shop2
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'shop2', port '5432', dbname 'shops');
CREATE SERVER shop3
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'shop3', port '5432', dbname 'shops');
/*MAPING*/
CREATE USER MAPPING FOR "postgres"
    SERVER shop1
    OPTIONS (user 'postgres', password 'postgres');
CREATE USER MAPPING FOR "postgres"
    SERVER shop2
    OPTIONS (user 'postgres', password 'postgres');
CREATE USER MAPPING FOR "postgres"
    SERVER shop3
    OPTIONS (user 'postgres', password 'postgres');

/* SHARD 1*/
CREATE FOREIGN TABLE shop1
(
    id integer NOT NULL,
    region_id integer NOT NULL,
    addr varchar not null
) SERVER shop1
  OPTIONS (schema_name 'public', table_name 'shops');

CREATE FOREIGN TABLE book1
(
    id integer NOT NULL,
    title varchar NOT NULL,
    author varchar NOT NULL,
    price numeric(10, 2) NOT NULL
) SERVER shop1
  OPTIONS (schema_name 'public', table_name 'books');

CREATE FOREIGN TABLE user1
(
    id integer NOT NULL,
    region_id integer NOT NULL,
    first_name character varying not null,
    last_name character varying not null
) SERVER shop1
  OPTIONS (schema_name 'public', table_name 'users');



/* SHARD 2 */
CREATE FOREIGN TABLE shop2
(
    id integer NOT NULL,
    region_id integer NOT NULL,
    addr varchar NOT NULL
) SERVER shop2
  OPTIONS (schema_name 'public', table_name 'shops');


CREATE FOREIGN TABLE book2
(
    id integer NOT NULL,
    title varchar NOT NULL,
    author varchar NOT NULL,
    price numeric(10, 2) NOT NULL
) SERVER shop2
  OPTIONS (schema_name 'public', table_name 'books');

CREATE FOREIGN TABLE user2
(
    id integer NOT NULL,
    region_id integer NOT NULL,
    first_name character varying not null,
    last_name character varying not null
) SERVER shop2
  OPTIONS (schema_name 'public', table_name 'users');



/* SHARD 3 */
CREATE FOREIGN TABLE shop3
(
    id integer NOT NULL,
    region_id integer NOT NULL,
    addr varchar NOT NULL
) SERVER shop3
  OPTIONS (schema_name 'public', table_name 'shops');

CREATE FOREIGN TABLE book3
(
    id integer NOT NULL,
    title varchar NOT NULL,
    author varchar NOT NULL,
    price numeric(10, 2) NOT NULL
) SERVER shop3
  OPTIONS (schema_name 'public', table_name 'books');

CREATE FOREIGN TABLE user3
(
    id integer NOT NULL,
    region_id integer NOT NULL,
    first_name character varying not null,
    last_name character varying not null
) SERVER shop3
  OPTIONS (schema_name 'public', table_name 'users');


/*VIEW*/
CREATE VIEW shops AS
SELECT *
FROM shop1
UNION ALL
SELECT *
FROM shop2
UNION ALL
SELECT *
FROM shop3;

CREATE VIEW books AS
SELECT *
FROM book1
UNION ALL
SELECT *
FROM book2
UNION ALL
SELECT *
FROM book3;

CREATE VIEW users AS
SELECT *
FROM user1
UNION ALL
SELECT *
FROM user2
UNION ALL
SELECT *
FROM user3;


/*RULES*/
    /*1. shops*/
        /*insert*/

CREATE RULE shops_insert AS ON INSERT TO shops
    DO INSTEAD NOTHING;
CREATE RULE shop_insert_to_1 AS ON INSERT TO shops
    WHERE (NEW.region_id = 1)
    DO INSTEAD INSERT INTO shop1
               VALUES (NEW.*);
CREATE RULE shop_insert_to_2 AS ON INSERT TO shops WHERE (NEW.region_id = 2)
    DO INSTEAD INSERT INTO shop2 
                VALUES (NEW.*);
CREATE RULE shop_insert_to_3 AS ON INSERT TO shops WHERE (NEW.region_id = 3)
    DO INSTEAD INSERT INTO shop3 
                VALUES (NEW.*);
        /*update*/
CREATE RULE shops_update AS ON UPDATE TO shops
    DO INSTEAD NOTHING;
CREATE RULE shops_update_1 AS ON UPDATE TO shops WHERE (OLD.region_id = 1)
    DO INSTEAD UPDATE shop1 SET id = NEW.id, region_id = NEW.region_id, addr = NEW.addr WHERE id = OLD.id;
CREATE RULE shops_update_2 AS ON UPDATE TO shops WHERE (OLD.region_id = 2)
    DO INSTEAD UPDATE shop2 SET id = NEW.id, region_id = NEW.region_id, addr = NEW.addr WHERE id = OLD.id;
CREATE RULE shops_update_3 AS ON UPDATE TO shops WHERE (OLD.region_id = 3)
    DO INSTEAD UPDATE shop3 SET id = NEW.id, region_id = NEW.region_id, addr = NEW.addr WHERE id = OLD.id;
       
        /*delete*/
CREATE RULE shops_delete AS ON DELETE TO shops
    DO INSTEAD NOTHING;
CREATE RULE shops_delete_1 AS ON DELETE TO shops WHERE (OLD.region_id = 1)
    DO INSTEAD DELETE FROM shop1 WHERE id = OLD.id;
CREATE RULE shops_delete_2 AS ON DELETE TO shops WHERE (OLD.region_id = 2)
    DO INSTEAD DELETE FROM shop2 WHERE id = OLD.id;
CREATE RULE shops_delete_3 AS ON DELETE TO shops WHERE (OLD.region_id = 3)
    DO INSTEAD DELETE FROM shop3 WHERE id = OLD.id;

    /*users*/
        /*insert*/
CREATE RULE users_insert AS ON INSERT TO users
    DO INSTEAD NOTHING;
CREATE RULE users_insert_1 AS ON INSERT TO users WHERE (NEW.region_id = 1)
    DO INSTEAD INSERT INTO user1 VALUES (NEW.*);
CREATE RULE users_insert_2 AS ON INSERT TO users WHERE (NEW.region_id = 2)
    DO INSTEAD INSERT INTO user2 VALUES (NEW.*);
CREATE RULE users_insert_3 AS ON INSERT TO users WHERE (NEW.region_id = 3)
    DO INSTEAD INSERT INTO user3 VALUES (NEW.*);
        /*update*/
CREATE RULE users_update_nothing AS ON UPDATE TO users 
    DO INSTEAD NOTHING;
CREATE RULE users_update_1 AS ON UPDATE TO users WHERE (OLD.region_id = 1)
    DO INSTEAD UPDATE user1 SET id = NEW.id, region_id = NEW.region_id, first_name = NEW.first_name, last_name = NEW.last_name WHERE id = OLD.id;
CREATE RULE users_update_2 AS ON UPDATE TO users WHERE (OLD.region_id = 2)
    DO INSTEAD UPDATE user2 SET id = NEW.id, region_id = NEW.region_id, first_name = NEW.first_name, last_name = NEW.last_name WHERE id = OLD.id;
CREATE RULE users_update_3 AS ON UPDATE TO users WHERE (OLD.region_id = 3)
    DO INSTEAD UPDATE user3 SET id = NEW.id, region_id = NEW.region_id, first_name = NEW.first_name, last_name = NEW.last_name WHERE id = OLD.id;
        /*delete*/
CREATE RULE users_delete_nothing AS ON DELETE TO users 
    DO INSTEAD NOTHING;
CREATE RULE users_delete_1 AS ON DELETE TO users WHERE (OLD.region_id = 1)
    DO INSTEAD DELETE FROM user1 WHERE id = OLD.id;
CREATE RULE users_delete_2 AS ON DELETE TO users WHERE (OLD.region_id = 2)
    DO INSTEAD DELETE FROM user2 WHERE id = OLD.id;
CREATE RULE users_delete_3 AS ON DELETE TO users WHERE (OLD.region_id = 3)
    DO INSTEAD DELETE FROM user3 WHERE id = OLD.id;
    /*BOOKS (шардирование по остатку от деления id % 3)*/ 
        /*insert*/
CREATE RULE books_insert_nothing AS ON INSERT TO books 
    DO INSTEAD NOTHING;
CREATE RULE books_insert_1 AS ON INSERT TO books WHERE (NEW.id % 3 = 1)
    DO INSTEAD INSERT INTO book1 VALUES (NEW.*);
CREATE RULE books_insert_2 AS ON INSERT TO books WHERE (NEW.id % 3 = 2)
    DO INSTEAD INSERT INTO book2 VALUES (NEW.*);
CREATE RULE books_insert_3 AS ON INSERT TO books WHERE (NEW.id % 3 = 0)
    DO INSTEAD INSERT INTO book3 VALUES (NEW.*);
        /*update*/
CREATE RULE books_update_nothing AS ON UPDATE TO books 
    DO INSTEAD NOTHING;
CREATE RULE books_update_1 AS ON UPDATE TO books WHERE (OLD.id % 3 = 1)
    DO INSTEAD UPDATE book1 SET id = NEW.id, title = NEW.title, author = NEW.author, price = NEW.price WHERE id = OLD.id;
CREATE RULE books_update_2 AS ON UPDATE TO books WHERE (OLD.id % 3 = 2)
    DO INSTEAD UPDATE book2 SET id = NEW.id, title = NEW.title, author = NEW.author, price = NEW.price WHERE id = OLD.id;
CREATE RULE books_update_3 AS ON UPDATE TO books WHERE (OLD.id % 3 = 0)
    DO INSTEAD UPDATE book3 SET id = NEW.id, title = NEW.title, author = NEW.author, price = NEW.price WHERE id = OLD.id;
        /*delete*/
CREATE RULE books_delete_nothing AS ON DELETE TO books 
    DO INSTEAD NOTHING;
CREATE RULE books_delete_1 AS ON DELETE TO books WHERE (OLD.id % 3 = 1)
    DO INSTEAD DELETE FROM book1 WHERE id = OLD.id;
CREATE RULE books_delete_2 AS ON DELETE TO books WHERE (OLD.id % 3 = 2)
    DO INSTEAD DELETE FROM book2 WHERE id = OLD.id;
CREATE RULE books_delete_3 AS ON DELETE TO books WHERE (OLD.id % 3 = 0)
    DO INSTEAD DELETE FROM book3 WHERE id = OLD.id;



