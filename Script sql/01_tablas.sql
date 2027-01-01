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

