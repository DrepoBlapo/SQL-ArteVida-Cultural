/* ------------------------------------------------------------------------------------------------
Nombre del autor: Pedro Pablo
Nombre de la base de datos: artevida_cultural_entrega
MySQL 8.0.16 o posterior | InnoDB | UTF-8
---------------------------------------------------------------------------------------------------*/

/* ------------------------------------------------------------------------------------------------
Definición de la estructura de la base de datos
---------------------------------------------------------------------------------------------------*/

CREATE SCHEMA artevida_cultural_entrega
    DEFAULT CHARACTER SET utf8mb4;

USE artevida_cultural_entrega;
SET NAMES utf8mb4;

-- Programación cultural

CREATE TABLE artista (
    codArtista INT UNSIGNED NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    biografia TEXT NOT NULL,
    PRIMARY KEY (codArtista),
    CONSTRAINT chkArtistaCodigo CHECK (codArtista > 0)
) ENGINE=InnoDB;

CREATE TABLE actividad (
    codActividad INT UNSIGNED NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    categoria VARCHAR(20) NOT NULL,
    subcategoria VARCHAR(60) NULL,
    otrosCostes DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (codActividad),
    CONSTRAINT chkActividadCodigo CHECK (codActividad > 0),
    CONSTRAINT chkActividadCategoria
        CHECK (categoria IN ('Musical', 'Cultural', 'Teatral', 'Artístico')),
    CONSTRAINT chkActividadCostes CHECK (otrosCostes >= 0)
) ENGINE=InnoDB;

CREATE TABLE participan (
    codActividad INT UNSIGNED NOT NULL,
    codArtista INT UNSIGNED NOT NULL,
    cacheArt DECIMAL(10,2) NULL,
    PRIMARY KEY (codActividad, codArtista),
    CONSTRAINT fkParticipanActividad FOREIGN KEY (codActividad) REFERENCES actividad (codActividad),
    CONSTRAINT fkParticipanArtista FOREIGN KEY (codArtista) REFERENCES artista (codArtista),
    -- Un caché pendiente se guarda como NULL.
    CONSTRAINT chkParticipanCache CHECK (cacheArt >= 0)
) ENGINE=InnoDB;

CREATE TABLE ubicacion (
    codUbicacion INT UNSIGNED NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    ciudadPueblo VARCHAR(100) NOT NULL,
    aforoMax INT NOT NULL,
    precioAlquiler DECIMAL(10,2) NOT NULL,
    caracteristicas TEXT NOT NULL,
    PRIMARY KEY (codUbicacion),
    CONSTRAINT chkUbicacionCodigo CHECK (codUbicacion > 0),
    CONSTRAINT chkUbicacionAforo CHECK (aforoMax > 0),
    CONSTRAINT chkUbicacionAlquiler CHECK (precioAlquiler >= 0)
) ENGINE=InnoDB;

CREATE TABLE evento (
    codEvento INT UNSIGNED NOT NULL,
    codActividad INT UNSIGNED NOT NULL,
    codUbicacion INT UNSIGNED NOT NULL,
    nombre VARCHAR(180) NOT NULL,
    descripcion TEXT NOT NULL,
    fecha DATE NOT NULL,
    alquilerPactado DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (codEvento),
    CONSTRAINT fkEventoActividad FOREIGN KEY (codActividad) REFERENCES actividad (codActividad),
    CONSTRAINT fkEventoUbicacion FOREIGN KEY (codUbicacion) REFERENCES ubicacion (codUbicacion),
    CONSTRAINT chkEventoCodigo CHECK (codEvento > 0),
    CONSTRAINT chkEventoAlquiler CHECK (alquilerPactado >= 0)
) ENGINE=InnoDB;

CREATE TABLE tipoEntrada (
    codEvento INT UNSIGNED NOT NULL,
    codTipoEntrada INT UNSIGNED NOT NULL,
    nombreTipo VARCHAR(50) NOT NULL,
    precioTipo DECIMAL(10,2) NOT NULL,
    cupoTipo INT NOT NULL,

    -- El evento completa la identificación del tipo de entrada.
    PRIMARY KEY (codEvento, codTipoEntrada),
    CONSTRAINT uqTipoEntradaEventoNombre UNIQUE (codEvento, nombreTipo),
    CONSTRAINT fkTipoEntradaEvento FOREIGN KEY (codEvento) REFERENCES evento (codEvento),
    CONSTRAINT chkTipoEntradaCodigo CHECK (codTipoEntrada > 0),
    CONSTRAINT chkTipoEntradaPrecio CHECK (precioTipo >= 0),
    CONSTRAINT chkTipoEntradaCupo CHECK (cupoTipo >= 0)
) ENGINE=InnoDB;

-- Personas y datos de contacto

CREATE TABLE asistente (
    codAsistente INT UNSIGNED NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    ape1 VARCHAR(100) NOT NULL,
    ape2 VARCHAR(100) NULL,
    PRIMARY KEY (codAsistente),
    CONSTRAINT chkAsistenteCodigo CHECK (codAsistente > 0)
) ENGINE=InnoDB;

CREATE TABLE comprador (
    codComprador INT UNSIGNED NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    ape1 VARCHAR(100) NOT NULL,
    ape2 VARCHAR(100) NULL,
    PRIMARY KEY (codComprador),
    CONSTRAINT chkCompradorCodigo CHECK (codComprador > 0)
) ENGINE=InnoDB;

CREATE TABLE telefono (
    codTlf INT UNSIGNED NOT NULL,
    codAsistente INT UNSIGNED NULL,
    codComprador INT UNSIGNED NULL,
    tlf VARCHAR(25) NOT NULL,
    PRIMARY KEY (codTlf),
    CONSTRAINT uqTelefonoAsistente UNIQUE (codAsistente, tlf),
    CONSTRAINT uqTelefonoComprador UNIQUE (codComprador, tlf),
    CONSTRAINT fkTelefonoAsistente FOREIGN KEY (codAsistente) REFERENCES asistente (codAsistente),
    CONSTRAINT fkTelefonoComprador FOREIGN KEY (codComprador) REFERENCES comprador (codComprador),
    CONSTRAINT chkTelefonoCodigo CHECK (codTlf > 0),
    CONSTRAINT chkTelefonoTitular CHECK (codAsistente IS NOT NULL OR codComprador IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE email (
    codEmail INT UNSIGNED NOT NULL,
    codAsistente INT UNSIGNED NULL,
    codComprador INT UNSIGNED NULL,
    email VARCHAR(254) NOT NULL,
    PRIMARY KEY (codEmail),
    CONSTRAINT uqEmailAsistente UNIQUE (codAsistente, email),
    CONSTRAINT uqEmailComprador UNIQUE (codComprador, email),
    CONSTRAINT fkEmailAsistente FOREIGN KEY (codAsistente) REFERENCES asistente (codAsistente),
    CONSTRAINT fkEmailComprador FOREIGN KEY (codComprador) REFERENCES comprador (codComprador),
    CONSTRAINT chkEmailCodigo CHECK (codEmail > 0),
    CONSTRAINT chkEmailTitular CHECK (codAsistente IS NOT NULL OR codComprador IS NOT NULL)
) ENGINE=InnoDB;

-- Emisión, venta y valoración

CREATE TABLE entrada (
    codEntrada INT UNSIGNED NOT NULL,
    codEvento INT UNSIGNED NOT NULL,
    codTipoEntrada INT UNSIGNED NOT NULL,
    codAsistente INT UNSIGNED NULL,
    horaConfirma TIME NULL,
    PRIMARY KEY (codEntrada),
    CONSTRAINT uqEntradaEventoAsistente UNIQUE (codEvento, codAsistente),
    CONSTRAINT fkEntradaTipo FOREIGN KEY (codEvento, codTipoEntrada)
        REFERENCES tipoEntrada (codEvento, codTipoEntrada),
    CONSTRAINT fkEntradaAsistente FOREIGN KEY (codAsistente) REFERENCES asistente (codAsistente),
    CONSTRAINT chkEntradaCodigo CHECK (codEntrada > 0),
    CONSTRAINT chkEntradaConfirmacion CHECK (
        horaConfirma IS NULL
        OR (codAsistente IS NOT NULL AND TIME_TO_SEC(horaConfirma) BETWEEN 0 AND 86399)
    )
) ENGINE=InnoDB;

CREATE TABLE compra (
    codCompra INT UNSIGNED NOT NULL,
    codComprador INT UNSIGNED NOT NULL,
    codEntrada INT UNSIGNED NOT NULL,
    fechaCompra DATE NOT NULL,
    importePagado DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (codCompra),
    -- Una entrada admite como máximo una compra.
    CONSTRAINT uqCompraEntrada UNIQUE (codEntrada),
    CONSTRAINT fkCompraComprador FOREIGN KEY (codComprador) REFERENCES comprador (codComprador),
    CONSTRAINT fkCompraEntrada FOREIGN KEY (codEntrada) REFERENCES entrada (codEntrada),
    CONSTRAINT chkCompraCodigo CHECK (codCompra > 0),
    CONSTRAINT chkCompraImporte CHECK (importePagado >= 0)
) ENGINE=InnoDB;

CREATE TABLE valoracion (
    codValoracion INT UNSIGNED NOT NULL,
    codEvento INT UNSIGNED NOT NULL,
    codAsistente INT UNSIGNED NOT NULL,
    valNum TINYINT NOT NULL,
    PRIMARY KEY (codValoracion),
    CONSTRAINT uqValoracionEventoAsistente UNIQUE (codEvento, codAsistente),
    -- La pareja debe existir como asignación de una entrada para el evento.
    CONSTRAINT fkValoracionEntrada FOREIGN KEY (codEvento, codAsistente)
        REFERENCES entrada (codEvento, codAsistente),
    CONSTRAINT chkValoracionCodigo CHECK (codValoracion > 0),
    CONSTRAINT chkValoracionPuntuacion CHECK (valNum BETWEEN 0 AND 5)
) ENGINE=InnoDB;

/* ------------------------------------------------------------------------------------------------
Trigger
Inserción de datos
---------------------------------------------------------------------------------------------------*/

-- Triggers y procedimientos de validación

DELIMITER $$

-- Tanto la oferta de cupos como la emisión se coordinan con filas de sus padres.
CREATE PROCEDURE validarCupoTipo(
    IN pEvento INT UNSIGNED,
    IN pTipo INT UNSIGNED,
    IN pCupo INT,
    IN pCupoAnterior INT
)
BEGIN
    DECLARE vAforo INT DEFAULT NULL;
    DECLARE vTotal BIGINT DEFAULT 0;
    DECLARE vEmitidas BIGINT DEFAULT 0;

    SELECT u.aforoMax INTO vAforo
    FROM evento AS ev
    JOIN ubicacion AS u ON u.codUbicacion = ev.codUbicacion
    WHERE ev.codEvento = pEvento
    FOR UPDATE;

    IF vAforo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El evento del tipo de entrada no existe.';
    END IF;

    SELECT COALESCE(SUM(t.cupoTipo), 0) INTO vTotal
    FROM tipoEntrada AS t
    WHERE t.codEvento = pEvento
    FOR SHARE;

    IF vTotal - pCupoAnterior + pCupo > vAforo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La suma de los cupos supera el aforo de la ubicacion.';
    END IF;

    SELECT COUNT(*) INTO vEmitidas
    FROM entrada AS en
    WHERE en.codEvento = pEvento AND en.codTipoEntrada = pTipo
    FOR SHARE;

    IF vEmitidas > pCupo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cupo es inferior al numero de entradas emitidas.';
    END IF;
END$$

CREATE TRIGGER biTipoEntrada
BEFORE INSERT ON tipoEntrada FOR EACH ROW
CALL validarCupoTipo(NEW.codEvento, NEW.codTipoEntrada, NEW.cupoTipo, 0)$$

CREATE TRIGGER buTipoEntrada
BEFORE UPDATE ON tipoEntrada FOR EACH ROW
BEGIN
    IF NEW.codEvento <> OLD.codEvento
       OR NEW.codTipoEntrada <> OLD.codTipoEntrada
       OR NEW.cupoTipo <> OLD.cupoTipo THEN
        CALL validarCupoTipo(
            NEW.codEvento, NEW.codTipoEntrada, NEW.cupoTipo,
            IF(NEW.codEvento = OLD.codEvento, OLD.cupoTipo, 0)
        );
    END IF;
END$$

CREATE PROCEDURE validarEmision(IN pEvento INT UNSIGNED, IN pTipo INT UNSIGNED)
BEGIN
    DECLARE vCupo INT DEFAULT NULL;
    DECLARE vEmitidas BIGINT DEFAULT 0;

    SELECT t.cupoTipo INTO vCupo
    FROM tipoEntrada AS t
    WHERE t.codEvento = pEvento AND t.codTipoEntrada = pTipo
    FOR UPDATE;

    IF vCupo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de entrada no pertenece al evento.';
    END IF;

    SELECT COUNT(*) INTO vEmitidas
    FROM entrada AS en
    WHERE en.codEvento = pEvento AND en.codTipoEntrada = pTipo
    FOR SHARE;

    IF vEmitidas >= vCupo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Se ha agotado el cupo de este tipo de entrada.';
    END IF;
END$$

CREATE TRIGGER biEntrada
BEFORE INSERT ON entrada FOR EACH ROW
CALL validarEmision(NEW.codEvento, NEW.codTipoEntrada)$$

CREATE TRIGGER buEntrada
BEFORE UPDATE ON entrada FOR EACH ROW
BEGIN
    DECLARE vFechaCompra DATE DEFAULT NULL;
    DECLARE vFechaEvento DATE DEFAULT NULL;
    DECLARE vValoraciones INT DEFAULT 0;

    IF NEW.codEvento <> OLD.codEvento OR NEW.codTipoEntrada <> OLD.codTipoEntrada THEN
        CALL validarEmision(NEW.codEvento, NEW.codTipoEntrada);
    END IF;

    IF NEW.codEvento <> OLD.codEvento THEN
        SELECT MAX(c.fechaCompra) INTO vFechaCompra
        FROM compra AS c WHERE c.codEntrada = OLD.codEntrada FOR SHARE;

        SELECT ev.fecha INTO vFechaEvento
        FROM evento AS ev WHERE ev.codEvento = NEW.codEvento FOR SHARE;

        IF vFechaCompra > vFechaEvento THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La compra es posterior a la fecha del nuevo evento.';
        END IF;
    END IF;

    IF OLD.horaConfirma IS NOT NULL AND NEW.horaConfirma IS NULL THEN
        SELECT COUNT(*) INTO vValoraciones
        FROM valoracion AS v
        WHERE v.codEvento = OLD.codEvento AND v.codAsistente = OLD.codAsistente
        FOR SHARE;

        IF vValoraciones > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La asignacion confirmada tiene una valoracion.';
        END IF;
    END IF;
END$$

CREATE PROCEDURE validarFechaCompra(IN pEntrada INT UNSIGNED, IN pFecha DATE)
BEGIN
    DECLARE vFechaEvento DATE DEFAULT NULL;

    SELECT ev.fecha INTO vFechaEvento
    FROM entrada AS en
    JOIN evento AS ev ON ev.codEvento = en.codEvento
    WHERE en.codEntrada = pEntrada
    FOR SHARE;

    IF vFechaEvento IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se ha encontrado el evento de la entrada.';
    END IF;

    IF pFecha > vFechaEvento THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La compra es posterior a la fecha del evento.';
    END IF;
END$$

CREATE TRIGGER biCompra
BEFORE INSERT ON compra FOR EACH ROW
CALL validarFechaCompra(NEW.codEntrada, NEW.fechaCompra)$$

CREATE TRIGGER buCompra
BEFORE UPDATE ON compra FOR EACH ROW
BEGIN
    IF NEW.codEntrada <> OLD.codEntrada OR NEW.fechaCompra <> OLD.fechaCompra THEN
        CALL validarFechaCompra(NEW.codEntrada, NEW.fechaCompra);
    END IF;
END$$

CREATE PROCEDURE validarValoracion(IN pEvento INT UNSIGNED, IN pAsistente INT UNSIGNED)
BEGIN
    DECLARE vHora TIME DEFAULT NULL;

    SELECT en.horaConfirma INTO vHora
    FROM entrada AS en
    WHERE en.codEvento = pEvento AND en.codAsistente = pAsistente
    FOR SHARE;

    IF vHora IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se puede valorar con una entrada confirmada.';
    END IF;
END$$

CREATE TRIGGER biValoracion
BEFORE INSERT ON valoracion FOR EACH ROW
CALL validarValoracion(NEW.codEvento, NEW.codAsistente)$$

CREATE TRIGGER buValoracion
BEFORE UPDATE ON valoracion FOR EACH ROW
BEGIN
    IF NEW.codEvento <> OLD.codEvento OR NEW.codAsistente <> OLD.codAsistente THEN
        CALL validarValoracion(NEW.codEvento, NEW.codAsistente);
    END IF;
END$$

-- Una actividad puede prepararse en varias operaciones. Para programarla,
-- debe tener un artista, y mientras esté programada no puede perder al último.
CREATE PROCEDURE validarArtistas(IN pActividad INT UNSIGNED, IN pExcluirArtista INT UNSIGNED)
validacion: BEGIN
    DECLARE vActividad INT UNSIGNED DEFAULT NULL;
    DECLARE vEventos BIGINT DEFAULT 0;
    DECLARE vArtistas BIGINT DEFAULT 0;

    SELECT codActividad INTO vActividad
    FROM actividad WHERE codActividad = pActividad FOR UPDATE;

    -- Si se retira un artista de una actividad aún sin eventos, puede seguir en preparación.
    IF pExcluirArtista IS NOT NULL THEN
        SELECT COUNT(*) INTO vEventos
        FROM evento WHERE codActividad = pActividad FOR SHARE;

        IF vEventos = 0 THEN
            LEAVE validacion;
        END IF;
    END IF;

    SELECT COUNT(*) INTO vArtistas
    FROM participan
    WHERE codActividad = pActividad
      AND (pExcluirArtista IS NULL OR codArtista <> pExcluirArtista)
    FOR SHARE;

    IF vActividad IS NULL OR vArtistas = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Una actividad programada necesita al menos un artista.';
    END IF;
END$$

CREATE TRIGGER bdParticipan
BEFORE DELETE ON participan FOR EACH ROW
CALL validarArtistas(OLD.codActividad, OLD.codArtista)$$

CREATE TRIGGER buParticipan
BEFORE UPDATE ON participan FOR EACH ROW
BEGIN
    IF NEW.codActividad <> OLD.codActividad THEN
        CALL validarArtistas(OLD.codActividad, OLD.codArtista);
    END IF;
END$$

CREATE TRIGGER biEvento
BEFORE INSERT ON evento FOR EACH ROW
CALL validarArtistas(NEW.codActividad, NULL)$$

CREATE TRIGGER buEvento
BEFORE UPDATE ON evento FOR EACH ROW
BEGIN
    DECLARE vFechaUltimaCompra DATE DEFAULT NULL;
    DECLARE vAforo INT DEFAULT NULL;
    DECLARE vCupoTotal BIGINT DEFAULT 0;

    IF NEW.codActividad <> OLD.codActividad THEN
        CALL validarArtistas(NEW.codActividad, NULL);
    END IF;

    IF NEW.codUbicacion <> OLD.codUbicacion THEN
        SELECT aforoMax INTO vAforo FROM ubicacion
        WHERE codUbicacion = NEW.codUbicacion
        FOR UPDATE;

        SELECT COALESCE(SUM(cupoTipo), 0) INTO vCupoTotal
        FROM tipoEntrada WHERE codEvento = OLD.codEvento FOR SHARE;

        IF vCupoTotal > vAforo THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Los cupos superan el aforo de la nueva ubicacion.';
        END IF;
    END IF;

    IF NEW.fecha <> OLD.fecha THEN
        SELECT MAX(c.fechaCompra) INTO vFechaUltimaCompra
        FROM entrada AS en
        JOIN compra AS c ON c.codEntrada = en.codEntrada
        WHERE en.codEvento = OLD.codEvento
        FOR SHARE;

        IF vFechaUltimaCompra > NEW.fecha THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hay compras posteriores a la nueva fecha del evento.';
        END IF;
    END IF;
END$$

CREATE TRIGGER buUbicacion
BEFORE UPDATE ON ubicacion FOR EACH ROW
BEGIN
    DECLARE vCupoMayor BIGINT DEFAULT 0;

    IF NEW.aforoMax < OLD.aforoMax THEN
        SELECT COALESCE(MAX(cupos.total), 0) INTO vCupoMayor
        FROM (
            SELECT SUM(t.cupoTipo) AS total
            FROM evento AS ev
            JOIN tipoEntrada AS t ON t.codEvento = ev.codEvento
            WHERE ev.codUbicacion = OLD.codUbicacion
            GROUP BY ev.codEvento
            FOR SHARE
        ) AS cupos;

        IF vCupoMayor > NEW.aforoMax THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Al menos un evento supera el nuevo aforo de la ubicacion.';
        END IF;
    END IF;
END$$

DELIMITER ;

-- Inserción de datos
-- Datos de los CSV incorporados como INSERT con fechas ISO (AAAA-MM-DD).
-- Se conservan los códigos originales. Se integran las confirmaciones en entrada.
-- esDe coincide con la asignación de entrada y no aporta registros adicionales.

START TRANSACTION;

INSERT INTO artista (codArtista, nombre, biografia) VALUES
    (1, 'Paco de Lucía', 'Biografía del artista 1'),
    (2, 'Alejandra Pizarnik', 'Biografía del artista 2'),
    (3, 'Charles Chaplin', 'Biografía del artista 3'),
    (4, 'John Lennon', 'Biografía del artista 4');

INSERT INTO actividad (codActividad, nombre, categoria, subcategoria, otrosCostes) VALUES
    (1, 'Concierto Rock', 'Musical', 'Rock', 100.00),
    (2, 'Conferencia Ciencia', 'Cultural', 'Ciencia', 50.00),
    (3, 'Teatro Clásico', 'Teatral', 'Drama', 75.00),
    (4, 'Exhibición de Arte', 'Artístico', 'Pintura', 60.00);

INSERT INTO participan (codActividad, codArtista, cacheArt) VALUES
    (1, 1, 5000.00),
    (1, 2, 4000.00),
    (2, 2, NULL),
    (3, 3, 3000.00),
    (4, 4, 2000.00);

INSERT INTO ubicacion (codUbicacion, nombre, direccion, ciudadPueblo, aforoMax, precioAlquiler, caracteristicas) VALUES
    (1, 'Teatro Central', 'Calle Mayor 123', 'Madrid', 500, 2000.00, 'Sonido envolvente, iluminación LED'),
    (2, 'Auditorio Nacional', 'Avenida Cultura 45', 'Barcelona', 1000, 5000.00, 'Espacio abierto,  pantallas gigantes'),
    (3, 'Sala de Conferencias', 'Calle Ciencia 33', 'Valencia', 250, 1500.00, 'Proyector HD, sillas ergonómicas');

-- Para esta muestra, el alquiler pactado coincide con la tarifa del recinto.
INSERT INTO evento (codEvento, codActividad, codUbicacion, nombre, descripcion, fecha, alquilerPactado) VALUES
    (1, 1, 1, 'Concierto de Rock en Teatro Central', 'Un concierto de rock en vivo', '2025-04-15', 2000.00),
    (2, 2, 3, 'Conferencia sobre IA en Sala de Conferencias', 'Charla sobre inteligencia artificial', '2025-05-10', 1500.00),
    (3, 3, 1, 'Obra de Teatro en Teatro Central', 'Obra clásica con actores profesionales', '2025-06-22', 2000.00),
    (4, 4, 2, 'Exhibición de Arte en Auditorio Nacional', 'Exhibición de arte moderno y clásico', '2025-07-08', 5000.00);

INSERT INTO tipoEntrada (codEvento, codTipoEntrada, nombreTipo, precioTipo, cupoTipo) VALUES
    (1, 1, 'General', 20.00, 300),
    (1, 2, 'VIP', 50.00, 100),
    (2, 3, 'General', 15.00, 200),
    (3, 4, 'General', 25.00, 250),
    (4, 5, 'General', 10.00, 400);

INSERT INTO comprador (codComprador, nombre, ape1, ape2) VALUES
    (1, 'Juan', 'Pérez', 'Gómez'),
    (2, 'María', 'López', 'Sánchez'),
    (3, 'Pedro', 'Martínez', 'García'),
    (4, 'Laura', 'Fernández', 'Ruiz'),
    (5, 'Carlos', 'Ramírez', 'Torres');

INSERT INTO asistente (codAsistente, nombre, ape1, ape2) VALUES
    (1, 'Juan', 'Pérez', 'Gómez'),
    (2, 'María', 'López', 'Sánchez'),
    (3, 'Pedro', 'Martínez', 'García'),
    (4, 'Laura', 'Fernández', 'Ruiz'),
    (5, 'Ana', 'González', 'Martín');

INSERT INTO telefono (codTlf, codAsistente, codComprador, tlf) VALUES
    (1, 1, 1, '34678123456'),
    (2, 2, 2, '34678987654'),
    (3, 3, 3, '34678987655'),
    (4, 4, 4, '34678987656'),
    (5, 5, 5, '34678987657');

INSERT INTO email (codEmail, codAsistente, codComprador, email) VALUES
    (1, 1, 1, 'juan@example.com'),
    (2, 2, 2, 'maria@example.com'),
    (3, 3, 3, 'pedro@example.com'),
    (4, 4, 4, 'laura@example.com'),
    (5, 5, 5, 'ana@example.com');

INSERT INTO entrada (codEntrada, codEvento, codTipoEntrada, codAsistente, horaConfirma) VALUES
    (1, 1, 1, 1, '10:30:00'),
    (2, 1, 2, 2, NULL),
    (3, 2, 3, 3, '12:00:00'),
    (4, 3, 4, 4, NULL),
    (5, 4, 5, 5, NULL);

-- El CSV de compras carece de importe. Se usa el precio del tipo como importe inicial.
INSERT INTO compra (codCompra, codComprador, codEntrada, fechaCompra, importePagado) VALUES
    (1, 1, 1, '2025-04-06', 20.00),
    (2, 2, 2, '2025-04-12', 50.00),
    (3, 3, 3, '2025-04-07', 15.00),
    (4, 4, 4, '2025-04-09', 25.00),
    (5, 5, 5, '2025-04-10', 10.00);

INSERT INTO valoracion (codValoracion, codEvento, codAsistente, valNum) VALUES
    (1, 1, 1, 5),
    (3, 2, 3, 3);

COMMIT;

/* ------------------------------------------------------------------------------------------------
Consultas, modificaciones, borrados y vistas con enunciado
---------------------------------------------------------------------------------------------------*/

-- Vistas utilizadas en las consultas

-- Obtener el nombre completo del comprador.
CREATE VIEW vistaNombreComprador AS
SELECT codComprador, CONCAT_WS(' ', nombre, ape1, ape2) AS nombreCompleto
FROM comprador;

-- Obtener el nombre completo del asistente.
CREATE VIEW vistaNombreAsistente AS
SELECT codAsistente, CONCAT_WS(' ', nombre, ape1, ape2) AS nombreCompleto
FROM asistente;

-- Calcular el coste artístico e identificar cachés pendientes.
-- Si falta un caché, el coste completo queda indeterminado.
CREATE VIEW vistaCosteActividad AS
SELECT a.codActividad,
       a.nombre,
       a.otrosCostes,
       COUNT(p.codArtista) - COUNT(p.cacheArt) AS cachesPendientes,
       CASE
           WHEN COUNT(p.codArtista) > 0
            AND COUNT(p.codArtista) = COUNT(p.cacheArt)
           THEN SUM(p.cacheArt)
       END AS costeArtistico
FROM actividad AS a
LEFT JOIN participan AS p ON p.codActividad = a.codActividad
GROUP BY a.codActividad, a.nombre, a.otrosCostes;

-- Calcular el coste de cada evento a partir de sus componentes.
CREATE VIEW vistaCosteEvento AS
SELECT ev.codEvento,
       a.costeArtistico,
       a.otrosCostes,
       ev.alquilerPactado,
       a.costeArtistico + a.otrosCostes + ev.alquilerPactado AS costeEvento
FROM evento AS ev
JOIN vistaCosteActividad AS a ON a.codActividad = ev.codActividad;

-- Sumar el importe de las compras por evento.
CREATE VIEW vistaIngresosEvento AS
SELECT ev.codEvento, COALESCE(SUM(c.importePagado), 0.00) AS ingresosEvento
FROM evento AS ev
LEFT JOIN entrada AS en ON en.codEvento = ev.codEvento
LEFT JOIN compra AS c ON c.codEntrada = en.codEntrada
GROUP BY ev.codEvento;

-- Calcular el margen de cada evento a partir de ingresos y costes.
CREATE VIEW vistaMargenEvento AS
SELECT ev.codEvento, ev.nombre AS nombreEvento, i.ingresosEvento, c.costeEvento,
       i.ingresosEvento - c.costeEvento AS margen
FROM evento AS ev
JOIN vistaIngresosEvento AS i ON i.codEvento = ev.codEvento
JOIN vistaCosteEvento AS c ON c.codEvento = ev.codEvento;

-- Consultas

-- 01. Número de valoraciones y puntuación media por evento.
SELECT ev.codEvento, ev.nombre, COUNT(v.codValoracion) AS numValoraciones,
       ROUND(AVG(v.valNum), 2) AS mediaValoracion
FROM evento AS ev
LEFT JOIN valoracion AS v ON v.codEvento = ev.codEvento
GROUP BY ev.codEvento, ev.nombre
ORDER BY ev.codEvento;

-- 02. Compradores con más entradas adquiridas de cada clase comercial.
-- Se agrupa por el nombre del tipo (General, VIP, etc.) y se conservan empates.
WITH comprasPorClase AS (
    SELECT t.nombreTipo, c.codComprador, COUNT(*) AS numEntradas
    FROM compra AS c
    JOIN entrada AS en ON en.codEntrada = c.codEntrada
    JOIN tipoEntrada AS t
      ON t.codEvento = en.codEvento AND t.codTipoEntrada = en.codTipoEntrada
    GROUP BY t.nombreTipo, c.codComprador
),
clasificacion AS (
    SELECT nombreTipo, codComprador, numEntradas,
           DENSE_RANK() OVER (PARTITION BY nombreTipo ORDER BY numEntradas DESC) AS puesto
    FROM comprasPorClase
)
SELECT r.nombreTipo, r.codComprador, c.nombreCompleto, r.numEntradas
FROM clasificacion AS r
JOIN vistaNombreComprador AS c ON c.codComprador = r.codComprador
WHERE r.puesto = 1
ORDER BY r.nombreTipo, r.codComprador;

-- 03. Número de eventos por actividad y posición según frecuencia.
-- Las actividades más programadas tienen puesto 1, con empates.
WITH frecuencia AS (
    SELECT a.codActividad, a.nombre, COUNT(ev.codEvento) AS numEventos
    FROM actividad AS a
    LEFT JOIN evento AS ev ON ev.codActividad = a.codActividad
    GROUP BY a.codActividad, a.nombre
)
SELECT codActividad, nombre, numEventos,
       DENSE_RANK() OVER (ORDER BY numEventos DESC) AS puesto
FROM frecuencia
ORDER BY puesto, codActividad;

-- 04. Eventos de una categoría de actividad.
SELECT ev.codEvento, ev.nombre, ev.fecha, a.categoria, a.subcategoria, u.ciudadPueblo
FROM evento AS ev
JOIN actividad AS a ON a.codActividad = ev.codActividad
JOIN ubicacion AS u ON u.codUbicacion = ev.codUbicacion
WHERE a.categoria = 'Musical'
ORDER BY ev.fecha, ev.codEvento;

-- 05. Fecha o fechas con más eventos.
WITH porFecha AS (
    SELECT fecha, COUNT(*) AS numEventos FROM evento GROUP BY fecha
)
SELECT fecha, numEventos
FROM porFecha
WHERE numEventos = (SELECT MAX(numEventos) FROM porFecha)
ORDER BY fecha;

-- 06. Ciudad o ciudades con más eventos.
WITH porCiudad AS (
    SELECT u.ciudadPueblo, COUNT(*) AS numEventos
    FROM ubicacion AS u
    JOIN evento AS ev ON ev.codUbicacion = u.codUbicacion
    GROUP BY u.ciudadPueblo
)
SELECT ciudadPueblo, numEventos
FROM porCiudad
WHERE numEventos = (SELECT MAX(numEventos) FROM porCiudad)
ORDER BY ciudadPueblo;

-- 07. Actividades con exactamente un artista.
SELECT a.codActividad, a.nombre AS actividad, MIN(ar.nombre) AS artista
FROM actividad AS a
JOIN participan AS p ON p.codActividad = a.codActividad
JOIN artista AS ar ON ar.codArtista = p.codArtista
GROUP BY a.codActividad, a.nombre
HAVING COUNT(*) = 1
ORDER BY a.codActividad;

-- 08. Ciudades con al menos un evento y con todos sus eventos de teatro.
SELECT u.ciudadPueblo, COUNT(*) AS numEventos
FROM ubicacion AS u
JOIN evento AS ev ON ev.codUbicacion = u.codUbicacion
JOIN actividad AS a ON a.codActividad = ev.codActividad
GROUP BY u.ciudadPueblo
HAVING COUNT(*) = SUM(CASE WHEN a.categoria = 'Teatral' THEN 1 ELSE 0 END)
ORDER BY u.ciudadPueblo;

-- 09. Evento o eventos con más puntuaciones de cero.
-- Con la muestra actual el resultado queda vacío.
WITH ceros AS (
    SELECT codEvento, COUNT(*) AS numCeros
    FROM valoracion
    WHERE valNum = 0
    GROUP BY codEvento
)
SELECT ev.codEvento, ev.nombre, c.numCeros
FROM ceros AS c
JOIN evento AS ev ON ev.codEvento = c.codEvento
WHERE c.numCeros = (SELECT MAX(numCeros) FROM ceros)
ORDER BY ev.codEvento;

-- 10. Ingresos, costes y margen por evento.
SELECT codEvento, nombreEvento, ingresosEvento, costeEvento, margen
FROM vistaMargenEvento
ORDER BY codEvento;

/* Ejemplo de modificación. Quita el comentario de este bloque para ejecutarlo por separado.

-- Confirmar al asistente 4 en el evento de su entrada (evento 3).
-- La hora se usa solo para ilustrar el UPDATE. El ROLLBACK revierte el cambio.
START TRANSACTION;

UPDATE entrada
SET horaConfirma = '17:00:00'
WHERE codEntrada = 4 AND codAsistente = 4 AND horaConfirma IS NULL;

SELECT codEntrada, codEvento, codAsistente, horaConfirma
FROM entrada
WHERE codEntrada = 4;

ROLLBACK;
*/

/* Ejemplo de borrado. Quita el comentario de este bloque para ejecutarlo por separado.

-- Mostrar y borrar, a modo de prueba, los eventos anteriores al 10/05/2025.
-- Solo se borra una actividad candidata si ya no tiene ningún evento.
CREATE TEMPORARY TABLE eventosParaBorrar (
    codEvento INT UNSIGNED PRIMARY KEY,
    codActividad INT UNSIGNED NOT NULL
) ENGINE=InnoDB;

CREATE TEMPORARY TABLE actividadesParaBorrar (
    codActividad INT UNSIGNED PRIMARY KEY
) ENGINE=InnoDB;

SET @modoSeguroAnterior = @@SESSION.SQL_SAFE_UPDATES;
SET SESSION SQL_SAFE_UPDATES = 0;

START TRANSACTION;

INSERT INTO eventosParaBorrar (codEvento, codActividad)
SELECT codEvento, codActividad
FROM evento
WHERE fecha < '2025-05-10';

SELECT ev.codEvento, ev.nombre AS nombreEvento, a.nombre AS actividad,
       a.categoria, a.subcategoria, ev.fecha
FROM eventosParaBorrar AS b
JOIN evento AS ev ON ev.codEvento = b.codEvento
JOIN actividad AS a ON a.codActividad = b.codActividad
ORDER BY ev.fecha, ev.codEvento;

DELETE v FROM valoracion AS v
JOIN eventosParaBorrar AS b ON b.codEvento = v.codEvento;

DELETE c FROM compra AS c
JOIN entrada AS en ON en.codEntrada = c.codEntrada
JOIN eventosParaBorrar AS b ON b.codEvento = en.codEvento;

DELETE en FROM entrada AS en
JOIN eventosParaBorrar AS b ON b.codEvento = en.codEvento;

DELETE t FROM tipoEntrada AS t
JOIN eventosParaBorrar AS b ON b.codEvento = t.codEvento;

DELETE ev FROM evento AS ev
JOIN eventosParaBorrar AS b ON b.codEvento = ev.codEvento;

INSERT INTO actividadesParaBorrar (codActividad)
SELECT DISTINCT b.codActividad
FROM eventosParaBorrar AS b
WHERE NOT EXISTS (
    SELECT 1 FROM evento AS ev WHERE ev.codActividad = b.codActividad
);

DELETE p FROM participan AS p
JOIN actividadesParaBorrar AS b ON b.codActividad = p.codActividad;

DELETE a FROM actividad AS a
JOIN actividadesParaBorrar AS b ON b.codActividad = a.codActividad;

ROLLBACK;

SET SESSION SQL_SAFE_UPDATES = @modoSeguroAnterior;
DROP TEMPORARY TABLE actividadesParaBorrar;
DROP TEMPORARY TABLE eventosParaBorrar;
*/
