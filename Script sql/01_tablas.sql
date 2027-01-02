-- Crea la base y las tablas. Si la base ya existe, la borra y la vuelve a crear
USE master;
GO
IF DB_ID(N'GestionHotelera') IS NOT NULL
BEGIN
    ALTER DATABASE GestionHotelera SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE GestionHotelera;
END;
GO
CREATE DATABASE GestionHotelera;
GO
USE GestionHotelera;
GO

-- Ubicación 
CREATE TABLE Provincia(
    id_provincia INT IDENTITY(1,1) NOT NULL,
    nombre NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Provincia PRIMARY KEY (id_provincia),
    CONSTRAINT UQ_Provincia_nombre UNIQUE (nombre)
);

CREATE TABLE Canton(
    id_canton INT IDENTITY(1,1) NOT NULL,
    id_provincia INT NOT NULL,
    nombre NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Canton PRIMARY KEY (id_canton),
    CONSTRAINT UQ_Canton_nombre UNIQUE (id_provincia, nombre),
    CONSTRAINT FK_Canton_Provincia FOREIGN KEY (id_provincia) REFERENCES Provincia(id_provincia)
);

CREATE TABLE Distrito(
    id_distrito INT IDENTITY(1,1) NOT NULL,
    id_canton INT NOT NULL,
    nombre NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Distrito PRIMARY KEY (id_distrito),
    CONSTRAINT UQ_Distrito_nombre UNIQUE (id_canton, nombre),
    CONSTRAINT FK_Distrito_Canton FOREIGN KEY (id_canton) REFERENCES Canton(id_canton)
);

-- Hospedaje y sus datos de contacto
CREATE TABLE Hospedaje (
    cedula_juridica CHAR(12) NOT NULL,  -- formato: 3-123-123456
    nombre NVARCHAR(100) NOT NULL,
    tipo NVARCHAR(20) NOT NULL,
    id_distrito INT NOT NULL,
    barrio NVARCHAR(80) NOT NULL,
    senas NVARCHAR(300) NOT NULL,
    latitud DECIMAL(9,6) NOT NULL,
    longitud DECIMAL(9,6) NOT NULL,
    correo VARCHAR(120) NOT NULL,
    CONSTRAINT PK_Hospedaje PRIMARY KEY (cedula_juridica),
    CONSTRAINT FK_Hospedaje_Distrito FOREIGN KEY (id_distrito) REFERENCES Distrito (id_distrito),
    CONSTRAINT CK_Hospedaje_cedula CHECK (cedula_juridica LIKE '[0-9]-[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Hospedaje_tipo CHECK (tipo IN (N'Hotel', N'Hostal', N'Casa', N'Departamento', N'Cuarto compartido', N'Cabaña')),
    CONSTRAINT CK_Hospedaje_latitud CHECK (latitud BETWEEN -90 AND 90),
    CONSTRAINT CK_Hospedaje_longitud CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT CK_Hospedaje_correo CHECK (correo LIKE '%_@__%.__%')
);


-- "orden" solo acepta 1 o 2: así nadie registra más de dos teléfonos
CREATE TABLE TelefonoHospedaje (
    cedula_juridica CHAR(12)    NOT NULL,
    orden           TINYINT     NOT NULL,
    codigo_pais     VARCHAR(5)  NOT NULL CONSTRAINT DF_TelHospedaje_codigo DEFAULT '+506',
    numero          VARCHAR(15) NOT NULL,
    CONSTRAINT PK_TelefonoHospedaje PRIMARY KEY (cedula_juridica, orden),
    CONSTRAINT UQ_TelHospedaje_numero UNIQUE (cedula_juridica, codigo_pais, numero),
    CONSTRAINT FK_TelHospedaje_Hospedaje FOREIGN KEY (cedula_juridica) REFERENCES Hospedaje (cedula_juridica) ON DELETE CASCADE,
    CONSTRAINT CK_TelHospedaje_orden CHECK (orden IN (1, 2)),
    CONSTRAINT CK_TelHospedaje_codigo CHECK (codigo_pais LIKE '+[0-9]%'),
    CONSTRAINT CK_TelHospedaje_numero CHECK (numero NOT LIKE '%[^0-9]%' AND LEN(numero) >= 4)
);

CREATE TABLE RedSocialHospedaje (
    cedula_juridica CHAR(12)     NOT NULL,
    red             VARCHAR(20)  NOT NULL,
    enlace          VARCHAR(300) NOT NULL,
    CONSTRAINT PK_RedSocialHospedaje PRIMARY KEY (cedula_juridica, red),
    CONSTRAINT FK_RedSocial_Hospedaje FOREIGN KEY (cedula_juridica) REFERENCES Hospedaje (cedula_juridica) ON DELETE CASCADE,
    CONSTRAINT CK_RedSocial_red CHECK (red IN ('Facebook', 'Instagram', 'YouTube', 'TikTok', 'Airbnb', 'Threads', 'X'))
);

CREATE TABLE SitioWebHospedaje (
    cedula_juridica CHAR(12)     NOT NULL,
    enlace          VARCHAR(300) NOT NULL,
    CONSTRAINT PK_SitioWebHospedaje PRIMARY KEY (cedula_juridica, enlace),
    CONSTRAINT FK_SitioWeb_Hospedaje FOREIGN KEY (cedula_juridica) REFERENCES Hospedaje (cedula_juridica) ON DELETE CASCADE
);

CREATE TABLE ServicioHospedaje (
    cedula_juridica CHAR(12)     NOT NULL,
    servicio        NVARCHAR(60) NOT NULL,
    CONSTRAINT PK_ServicioHospedaje PRIMARY KEY (cedula_juridica, servicio),
    CONSTRAINT FK_ServicioHospedaje_Hospedaje FOREIGN KEY (cedula_juridica) REFERENCES Hospedaje (cedula_juridica) ON DELETE CASCADE
);

-- Habitaciones
CREATE TABLE TipoHabitacion (
    id_tipo         INT IDENTITY(1,1) NOT NULL,
    cedula_juridica CHAR(12)          NOT NULL,
    nombre          NVARCHAR(60)      NOT NULL,
    descripcion     NVARCHAR(400)     NOT NULL,
    tipo_cama       VARCHAR(10)       NOT NULL,
    precio          DECIMAL(10,2)     NOT NULL,   -- precio por noche, en colones
    CONSTRAINT PK_TipoHabitacion PRIMARY KEY (id_tipo),
    CONSTRAINT UQ_TipoHabitacion_nombre UNIQUE (cedula_juridica, nombre),
    -- Esta UNIQUE existe para que Habitacion pueda apuntar a (tipo, hospedaje)
    CONSTRAINT UQ_TipoHabitacion_hospedaje UNIQUE (id_tipo, cedula_juridica),
    CONSTRAINT FK_TipoHabitacion_Hospedaje FOREIGN KEY (cedula_juridica) REFERENCES Hospedaje (cedula_juridica),
    CONSTRAINT CK_TipoHabitacion_cama CHECK (tipo_cama IN ('Individual', 'Queen', 'King')),
    CONSTRAINT CK_TipoHabitacion_precio CHECK (precio > 0)
);

CREATE TABLE FotoTipoHabitacion (
    id_tipo INT          NOT NULL,
    enlace  VARCHAR(300) NOT NULL,   -- se guarda la ruta, no la imagen
    CONSTRAINT PK_FotoTipoHabitacion PRIMARY KEY (id_tipo, enlace),
    CONSTRAINT FK_Foto_TipoHabitacion FOREIGN KEY (id_tipo) REFERENCES TipoHabitacion (id_tipo) ON DELETE CASCADE
);

CREATE TABLE ComodidadTipoHabitacion (
    id_tipo   INT          NOT NULL,
    comodidad NVARCHAR(60) NOT NULL,
    CONSTRAINT PK_ComodidadTipoHabitacion PRIMARY KEY (id_tipo, comodidad),
    CONSTRAINT FK_Comodidad_TipoHabitacion FOREIGN KEY (id_tipo) REFERENCES TipoHabitacion (id_tipo) ON DELETE CASCADE
);


CREATE TABLE Habitacion (
    cedula_juridica CHAR(12)    NOT NULL,
    numero          VARCHAR(10) NOT NULL,
    id_tipo         INT         NOT NULL,
    estado          VARCHAR(10) NOT NULL CONSTRAINT DF_Habitacion_estado DEFAULT 'Activo',
    CONSTRAINT PK_Habitacion PRIMARY KEY (cedula_juridica, numero),
    CONSTRAINT FK_Habitacion_Hospedaje FOREIGN KEY (cedula_juridica) REFERENCES Hospedaje (cedula_juridica),
    CONSTRAINT FK_Habitacion_TipoHabitacion FOREIGN KEY (id_tipo, cedula_juridica) REFERENCES TipoHabitacion (id_tipo, cedula_juridica),
    CONSTRAINT CK_Habitacion_estado CHECK (estado IN ('Activo', 'Inactivo'))
);