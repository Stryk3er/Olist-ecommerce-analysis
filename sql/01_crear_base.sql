-- 01_crear_base.sql
-- Crea la base de datos y las tres capas del proyecto:
--   raw   -> CSV cargados tal cual, todo como texto
--   clean -> tipos corregidos y datos limpios
--   model -> tablas de hechos y dimensiones para Power BI

CREATE DATABASE Olist;
GO

USE Olist;
GO

CREATE SCHEMA raw;
GO

CREATE SCHEMA clean;
GO

CREATE SCHEMA model;
GO
