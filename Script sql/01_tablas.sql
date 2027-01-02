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