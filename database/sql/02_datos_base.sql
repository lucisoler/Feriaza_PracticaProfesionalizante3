-- Datos base del backend: categorías, lugares y secciones de los planos.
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
    ('Plaza Central', 'plaza-central', 1000, 700, NOW(), NOW()),
    ('Pulmón Verde', 'pulmon-verde', 1000, 700, NOW(), NOW());

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Vereda norte', c.id, 1, 290, 8, 420, 52, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'plaza-central' AND c.nombre = 'Artesanos';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Vereda sur', c.id, 1, 290, 644, 420, 52, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'plaza-central' AND c.nombre = 'Manualidades';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Costado oeste', c.id, 1, 176, 190, 52, 340, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'plaza-central' AND c.nombre = 'Masas';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Costado este', c.id, 1, 800, 360, 52, 340, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'plaza-central' AND c.nombre = 'Otro';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Rincón de revendedores', c.id, 1, 850, 70, 70, 52, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'plaza-central' AND c.nombre = 'Revendedores';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Patio sudeste', NULL, 1, 600, 520, 160, 90, NOW(), NOW()
FROM lugares l WHERE l.slug = 'plaza-central';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Monumento central', NULL, 0, 420, 280, 160, 130, NOW(), NOW()
FROM lugares l WHERE l.slug = 'plaza-central';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Escenario', NULL, 0, 320, 150, 160, 90, NOW(), NOW()
FROM lugares l WHERE l.slug = 'plaza-central';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Juegos infantiles', NULL, 0, 340, 470, 160, 100, NOW(), NOW()
FROM lugares l WHERE l.slug = 'plaza-central';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Paseo de artesanos', c.id, 1, 140, 110, 352, 46, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'pulmon-verde' AND c.nombre = 'Artesanos';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Patio de comidas', c.id, 1, 560, 180, 352, 46, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'pulmon-verde' AND c.nombre = 'Masas';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Sendero de manualidades', c.id, 1, 160, 200, 46, 280, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'pulmon-verde' AND c.nombre = 'Manualidades';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Feria libre', c.id, 1, 530, 640, 352, 46, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'pulmon-verde' AND c.nombre = 'Otro';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Revendedores', c.id, 1, 720, 250, 46, 200, NOW(), NOW()
FROM lugares l CROSS JOIN categorias c
WHERE l.slug = 'pulmon-verde' AND c.nombre = 'Revendedores';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Laguna', NULL, 0, 420, 300, 160, 110, NOW(), NOW()
FROM lugares l WHERE l.slug = 'pulmon-verde';

INSERT INTO secciones (lugar_id, nombre, categoria_id, disponible, x, y, ancho, alto, created_at, updated_at)
SELECT l.id, 'Playón deportivo', NULL, 0, 745, 60, 150, 100, NOW(), NOW()
FROM lugares l WHERE l.slug = 'pulmon-verde';
