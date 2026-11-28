-- Datos base: categorías y lugares. Los planos quedan sin secciones ni mesas;
-- el coordinador las dibuja al organizar cada evento.
-- Ejecutar con la conexión "Feriaza feria_plaza" después de 01_esquema.sql.
-- Equivale a CategoriaSeeder y LugarSeeder.

SET NAMES utf8mb4;

INSERT INTO categorias (nombre, prioridad, recibe_mesa, color, created_at, updated_at) VALUES
    ('Artesanos', 1, 1, '#b4532a', NOW(), NOW()),
    ('Manualidades', 1, 1, '#7b4f9e', NOW(), NOW()),
    ('Masas', 2, 1, '#d0901c', NOW(), NOW()),
    ('Otro', 2, 1, '#2a7f8f', NOW(), NOW()),
    ('Revendedores', 3, 0, '#c2457a', NOW(), NOW());

INSERT INTO lugares (nombre, slug, ancho, alto, created_at, updated_at) VALUES
    ('Plaza Central', 'plaza-central', 1024, 1024, NOW(), NOW()),
    ('Pulmón Verde', 'pulmon-verde', 1024, 1024, NOW(), NOW()),
    ('Virgen del Valle', 'virgen-del-valle', 1024, 1024, NOW(), NOW());
