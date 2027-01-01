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

