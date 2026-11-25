-- Esquema final del backend (equivalente a las migraciones de Laravel).
-- Ejecutar con la conexión "Feriaza feria_plaza" después de 00_crear_base.sql.
-- Si corrés este archivo, no vuelvas a ejecutar php artisan migrate sobre la misma base
-- (las filas de `migrations` quedan cargadas al final).

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    email_verified_at TIMESTAMP NULL DEFAULT NULL,
    password VARCHAR(255) NOT NULL,
    remember_token VARCHAR(100) NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY users_email_unique (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    email VARCHAR(255) NOT NULL,
    token VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sessions (
    id VARCHAR(255) NOT NULL,
    user_id BIGINT UNSIGNED NULL DEFAULT NULL,
    ip_address VARCHAR(45) NULL DEFAULT NULL,
    user_agent TEXT NULL,
    payload LONGTEXT NOT NULL,
    last_activity INT NOT NULL,
    PRIMARY KEY (id),
    KEY sessions_user_id_index (user_id),
    KEY sessions_last_activity_index (last_activity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cache (
    `key` VARCHAR(255) NOT NULL,
    value MEDIUMTEXT NOT NULL,
    expiration BIGINT NOT NULL,
    PRIMARY KEY (`key`),
    KEY cache_expiration_index (expiration)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cache_locks (
    `key` VARCHAR(255) NOT NULL,
    owner VARCHAR(255) NOT NULL,
    expiration BIGINT NOT NULL,
    PRIMARY KEY (`key`),
    KEY cache_locks_expiration_index (expiration)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS jobs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    queue VARCHAR(255) NOT NULL,
    payload LONGTEXT NOT NULL,
    attempts SMALLINT UNSIGNED NOT NULL,
    reserved_at INT UNSIGNED NULL DEFAULT NULL,
    available_at INT UNSIGNED NOT NULL,
    created_at INT UNSIGNED NOT NULL,
    PRIMARY KEY (id),
    KEY jobs_queue_index (queue)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS job_batches (
    id VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    total_jobs INT NOT NULL,
    pending_jobs INT NOT NULL,
    failed_jobs INT NOT NULL,
    failed_job_ids LONGTEXT NOT NULL,
    options MEDIUMTEXT NULL,
    cancelled_at INT NULL DEFAULT NULL,
    created_at INT NOT NULL,
    finished_at INT NULL DEFAULT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS failed_jobs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    uuid VARCHAR(255) NOT NULL,
    connection VARCHAR(255) NOT NULL,
    queue VARCHAR(255) NOT NULL,
    payload LONGTEXT NOT NULL,
    exception LONGTEXT NOT NULL,
    failed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY failed_jobs_uuid_unique (uuid),
    KEY failed_jobs_connection_queue_failed_at_index (connection, queue, failed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS personal_access_tokens (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    tokenable_type VARCHAR(255) NOT NULL,
    tokenable_id BIGINT UNSIGNED NOT NULL,
    name TEXT NOT NULL,
    token VARCHAR(64) NOT NULL,
    abilities TEXT NULL,
    last_used_at TIMESTAMP NULL DEFAULT NULL,
    expires_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY personal_access_tokens_token_unique (token),
    KEY personal_access_tokens_tokenable_type_tokenable_id_index (tokenable_type, tokenable_id),
    KEY personal_access_tokens_expires_at_index (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS categorias (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL,
    prioridad TINYINT UNSIGNED NOT NULL,
    recibe_mesa TINYINT(1) NOT NULL DEFAULT 1,
    color VARCHAR(7) NOT NULL DEFAULT '#8a8a7a',
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY categorias_nombre_unique (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS lugares (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    slug VARCHAR(50) NOT NULL,
    ancho SMALLINT UNSIGNED NOT NULL DEFAULT 1000,
    alto SMALLINT UNSIGNED NOT NULL DEFAULT 700,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY lugares_slug_unique (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS secciones (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    lugar_id BIGINT UNSIGNED NOT NULL,
    nombre VARCHAR(60) NOT NULL,
    categoria_id BIGINT UNSIGNED NULL DEFAULT NULL,
    disponible TINYINT(1) NOT NULL DEFAULT 1,
    x SMALLINT UNSIGNED NOT NULL,
    y SMALLINT UNSIGNED NOT NULL,
    ancho SMALLINT UNSIGNED NOT NULL,
    alto SMALLINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    CONSTRAINT secciones_lugar_id_foreign FOREIGN KEY (lugar_id) REFERENCES lugares (id) ON DELETE CASCADE,
    CONSTRAINT secciones_categoria_id_foreign FOREIGN KEY (categoria_id) REFERENCES categorias (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS eventos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    lugar_id BIGINT UNSIGNED NULL DEFAULT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    estado ENUM('borrador', 'abierto', 'cerrado', 'cancelado') NOT NULL DEFAULT 'borrador',
    grande TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    CONSTRAINT eventos_lugar_id_foreign FOREIGN KEY (lugar_id) REFERENCES lugares (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS feriantes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    numero_registro INT UNSIGNED NULL DEFAULT NULL,
    nombre VARCHAR(255) NOT NULL,
    apellido VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password VARCHAR(255) NULL DEFAULT NULL,
    proveedor VARCHAR(20) NULL DEFAULT NULL,
    proveedor_id VARCHAR(255) NULL DEFAULT NULL,
    nombre_emprendimiento VARCHAR(255) NULL DEFAULT NULL,
    categoria_id BIGINT UNSIGNED NOT NULL,
    rubro_otro VARCHAR(255) NULL DEFAULT NULL,
    telefono VARCHAR(20) NOT NULL,
    instagram VARCHAR(255) NULL DEFAULT NULL,
    facebook VARCHAR(255) NULL DEFAULT NULL,
    tiktok VARCHAR(255) NULL DEFAULT NULL,
    consulta TEXT NULL,
    estado ENUM('pendiente', 'aprobado', 'rechazado', 'anulado') NOT NULL DEFAULT 'pendiente',
    motivo_anulacion VARCHAR(255) NULL DEFAULT NULL,
    anulado_at DATETIME NULL DEFAULT NULL,
    vetado_desde_evento_id BIGINT UNSIGNED NULL DEFAULT NULL,
    vetado_motivo VARCHAR(255) NULL DEFAULT NULL,
    vetado_at DATETIME NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY feriantes_email_unique (email),
    UNIQUE KEY feriantes_numero_registro_unique (numero_registro),
    UNIQUE KEY feriantes_proveedor_proveedor_id_unique (proveedor, proveedor_id),
    CONSTRAINT feriantes_categoria_id_foreign FOREIGN KEY (categoria_id) REFERENCES categorias (id),
    CONSTRAINT feriantes_vetado_desde_evento_id_foreign FOREIGN KEY (vetado_desde_evento_id) REFERENCES eventos (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS puestos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    lugar_id BIGINT UNSIGNED NULL DEFAULT NULL,
    seccion_id BIGINT UNSIGNED NULL DEFAULT NULL,
    numero TINYINT UNSIGNED NOT NULL,
    habilitado TINYINT(1) NOT NULL DEFAULT 1,
    x SMALLINT UNSIGNED NULL DEFAULT NULL,
    y SMALLINT UNSIGNED NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY puestos_lugar_id_numero_unique (lugar_id, numero),
    CONSTRAINT puestos_lugar_id_foreign FOREIGN KEY (lugar_id) REFERENCES lugares (id) ON DELETE CASCADE,
    CONSTRAINT puestos_seccion_id_foreign FOREIGN KEY (seccion_id) REFERENCES secciones (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS inscripciones (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    evento_id BIGINT UNSIGNED NOT NULL,
    feriante_id BIGINT UNSIGNED NOT NULL,
    puesto_id BIGINT UNSIGNED NULL DEFAULT NULL,
    numero SMALLINT UNSIGNED NULL DEFAULT NULL,
    fecha DATE NOT NULL,
    estado ENUM('pendiente', 'aprobada', 'rechazada', 'cancelada') NOT NULL DEFAULT 'pendiente',
    confirmacion ENUM('sin_confirmar', 'confirmada', 'no_asiste') NOT NULL DEFAULT 'sin_confirmar',
    reconfirmada_at DATETIME NULL DEFAULT NULL,
    recordatorio_reconfirmacion_enviado_at DATETIME NULL DEFAULT NULL,
    asistencia ENUM('pendiente', 'presente', 'ausente') NOT NULL DEFAULT 'pendiente',
    presente_at DATETIME NULL DEFAULT NULL,
    reglamento_aceptado_at DATETIME NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY inscripciones_evento_id_fecha_feriante_id_unique (evento_id, fecha, feriante_id),
    UNIQUE KEY inscripciones_evento_id_fecha_puesto_id_unique (evento_id, fecha, puesto_id),
    CONSTRAINT inscripciones_evento_id_foreign FOREIGN KEY (evento_id) REFERENCES eventos (id) ON DELETE CASCADE,
    CONSTRAINT inscripciones_feriante_id_foreign FOREIGN KEY (feriante_id) REFERENCES feriantes (id) ON DELETE CASCADE,
    CONSTRAINT inscripciones_puesto_id_foreign FOREIGN KEY (puesto_id) REFERENCES puestos (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sanciones (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    inscripcion_id BIGINT UNSIGNED NOT NULL,
    registrada_por BIGINT UNSIGNED NULL DEFAULT NULL,
    motivo VARCHAR(255) NOT NULL,
    observaciones TEXT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY sanciones_inscripcion_id_unique (inscripcion_id),
    CONSTRAINT sanciones_inscripcion_id_foreign FOREIGN KEY (inscripcion_id) REFERENCES inscripciones (id) ON DELETE CASCADE,
    CONSTRAINT sanciones_registrada_por_foreign FOREIGN KEY (registrada_por) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS consultas (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    feriante_id BIGINT UNSIGNED NOT NULL,
    asunto VARCHAR(100) NOT NULL,
    mensaje TEXT NOT NULL,
    respuesta TEXT NULL,
    estado ENUM('pendiente', 'respondida') NOT NULL DEFAULT 'pendiente',
    respondida_por BIGINT UNSIGNED NULL DEFAULT NULL,
    respondida_at DATETIME NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    CONSTRAINT consultas_feriante_id_foreign FOREIGN KEY (feriante_id) REFERENCES feriantes (id) ON DELETE CASCADE,
    CONSTRAINT consultas_respondida_por_foreign FOREIGN KEY (respondida_por) REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS avisos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    mensaje VARCHAR(255) NOT NULL,
    leido_at DATETIME NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS migrations (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    migration VARCHAR(255) NOT NULL,
    batch INT NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO migrations (migration, batch) VALUES
    ('0001_01_01_000000_create_users_table', 1),
    ('0001_01_01_000001_create_cache_table', 1),
    ('0001_01_01_000002_create_jobs_table', 1),
    ('2026_08_27_173820_create_personal_access_tokens_table', 1),
    ('2026_09_10_012502_create_feriantes_table', 1),
    ('2026_09_10_014138_create_puestos_table', 1),
    ('2026_09_11_130135_feriantes_login_table', 1),
    ('2026_09_30_100000_create_categorias_table', 1),
    ('2026_09_30_100001_reemplazar_rubro_por_categoria_en_feriantes', 1),
    ('2026_10_14_100000_create_eventos_table', 1),
    ('2026_10_14_100001_add_habilitado_to_puestos_table', 1),
    ('2026_10_14_100002_create_inscripciones_table', 1),
    ('2026_10_14_100003_create_sanciones_table', 1),
    ('2026_10_14_100004_create_consultas_table', 1),
    ('2026_10_30_100000_add_color_to_categorias_table', 1),
    ('2026_10_30_100001_create_lugares_table', 1),
    ('2026_10_30_100002_add_plano_to_puestos_table', 1),
    ('2026_10_30_100003_add_lugar_to_eventos_table', 1),
    ('2026_10_30_100004_add_fecha_to_inscripciones_table', 1),
    ('2026_10_30_100005_add_cuenta_social_to_feriantes_table', 1),
    ('2026_11_04_030924_add_reconfirmacion_y_pago', 1),
    ('2026_11_04_141901_add_recordatorio_reconfirmacion_a_inscripciones', 1),
    ('2026_11_04_144046_create_avisos_table', 1),
    ('2026_11_04_210000_quitar_cobro_de_eventos_inscripciones_y_categorias', 1),
    ('2026_11_04_210001_add_tolerancia_y_veto', 1),
    ('2026_11_05_120000_quitar_asistencia_confirmada_de_feriantes', 1),
    ('2026_11_05_130000_quitar_estado_y_feriante_de_puestos', 1),
    ('2026_11_13_100000_desanulacion_automatica_y_numero_inscripcion', 1),
    ('2026_11_14_100000_add_numero_registro_to_feriantes_table', 1),
    ('2026_11_14_110000_aprobar_feriantes_pendientes', 1);

SET FOREIGN_KEY_CHECKS = 1;
