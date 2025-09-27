CREATE DATABASE Musiteca; 
GO 

USE Musiteca; 
GO 

--crear la tabla TIPO 
CREATE TABLE TIPO(
    id int IDENTITY PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL
)

--crear la tabla PAIS
CREATE TABLE PAIS(
    id int IDENTITY PRIMARY KEY, 
    Nombre VARCHAR (100) NOT NULL 
)

--crear la tabla COMPOSITOR
CREATE TABLE COMPOSITOR(
    Id INT IDENTITY PRIMARY KEY,
    Nombre VARCHAR(150) NOT NULL,
    Idpais INT, 
    FOREIGN KEY(IdPais) REFERENCES PAIS(Id)
)

--crear la tabla INTERPRETE
CREATE TABLE INTERPRETE(
    Id INT IDENTITY PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    IdTipoInterprete INT, 
    IdPais INT,
    FOREIGN KEY(IdTipoInterprete) REFERENCES TIPO(Id),
    FOREIGN KEY(IdPais) REFERENCES PAIS(Id)
)

--crear la tabla RITMO
CREATE TABLE RITMO(
    Id INT IDENTITY PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL
)

--crear la tabla IDIOMA
CREATE TABLE IDIOMA(
    Id INT IDENTITY PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL, 
)

--crear la tabla CANCION
CREATE TABLE CANCION(
    Id INT IDENTITY PRIMARY KEY,
    Titulo VARCHAR(150) NOT NULL, 
    IdIdioma INT, 
    FOREIGN KEY(IdIdioma) REFERENCES IDIOMA(Id) 
)

--crear la tabla CANCIONCOMPOSITOR
CREATE TABLE CANCIONCOMPOSITOR(
    IdCancion INT, 
    IdCompositor INT,
    PRIMARY KEY(IdCancion, IdCompositor), 
    FOREIGN KEY(IdCancion) REFERENCES CANCION(Id),
    FOREIGN KEY(IdCompositor) REFERENCES COMPOSITOR (Id)
) 

--crear la tabla INTERPRETACION
CREATE TABLE INTERPRETACION(
    Id INT IDENTITY PRIMARY KEY,
    IdCancion INT,
    IdInterprete INT,
    IdRitmo INT, 
    FOREIGN KEY(IdCancion) REFERENCES CANCION(Id), 
    FOREIGN KEY(IdInterprete) REFERENCES INTERPRETE(Id),
    FOREIGN KEY(IdRitmo) REFERENCES RITMO(Id)
)

--crear la tabla FORMATO
CREATE TABLE FORMATO(
    Id INT IDENTITY PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL
)

--crear la tabla MEDIO
CREATE TABLE MEDIO(
    Id INT IDENTITY PRIMARY KEY, 
    Nombre VARCHAR(50) NOT NULL
)

--crear la tabla ALBUM
CREATE TABLE ALBUM(
    Id INT IDENTITY PRIMARY KEY,
    Nombre VARCHAR(150) NOT NULL,
    Registro VARCHAR(50),
    IdMedio INT, 
    FOREIGN KEY(IdMedio) REFERENCES MEDIO(Id)
)

--crear la tabla GRABACION
CREATE TABLE GRABACION(
    Id INT IDENTITY PRIMARY KEY,
    IdInterpretacion INT, 
    IdAlbum INT,
    IdFormato INT, 
    FOREIGN KEY(IdInterpretacion) REFERENCES INTERPRETACION(Id),
    FOREIGN KEY(IdAlbum) REFERENCES ALBUM(Id),
    FOREIGN KEY(IdFormato) REFERENCES FORMATO(Id)
)

-- TIPOS DE INTERPRETE
INSERT INTO TIPO(Nombre) VALUES 
('Solista'),
('Grupo');

-- PAISES
INSERT INTO PAIS(Nombre) VALUES 
('Colombia'), 
('México');

-- COMPOSITORES
INSERT INTO COMPOSITOR(Nombre, IdPais) VALUES
('JUANES', 1),                         
('Luis Miguel - Luisito Rey', 2),      
('Armando Manzanero', 2);              

-- INTERPRETES
INSERT INTO INTERPRETE(Nombre, IdTipoInterprete, IdPais) VALUES
('JUANES', 1, 1),        
('Luis Miguel', 1, 2),   
('Grupo Niche', 2, 1);   

-- RITMOS
INSERT INTO RITMO(Nombre) VALUES 
('Balada'), 
('Salsa');

-- IDIOMAS
INSERT INTO IDIOMA(Nombre) VALUES 
('Español');

-- CANCIONES
INSERT INTO CANCION(Titulo, IdIdioma) VALUES
('Lluvia', 1),
('Candilejas', 1),
('Malaguena', 1);

-- RELACIÓN CANCION - COMPOSITOR
INSERT INTO CANCIONCOMPOSITOR VALUES 
(1,1),   
(2,2),   
(3,3);   

-- INTERPRETACIONES
INSERT INTO INTERPRETACION(IdCancion, IdInterprete, IdRitmo) VALUES
(1,1,1),  
(1,3,2),  
(2,2,1),  
(3,2,1);  

-- FORMATOS
INSERT INTO FORMATO(Nombre) VALUES 
('CD'), 
('Digital');

-- MEDIOS
INSERT INTO MEDIO(Nombre) VALUES 
('Físico'), 
('Streaming');

-- ALBUMS
INSERT INTO ALBUM(Nombre, Registro, IdMedio) VALUES
('Album 1', 'REG001', 1),
('Album 2', 'REG002', 2);

-- GRABACIONES
INSERT INTO GRABACION(IdInterpretacion, IdAlbum, IdFormato) VALUES
(1,1,1),
(2,1,1),
(3,2,2),
(4,2,2);

-- a. ¿Cuántas canciones ha compuesto JUANES? (con CHARINDEX)
SELECT COUNT(DISTINCT c.Id) AS CancionesCompuestas
FROM CANCION c
JOIN CANCIONCOMPOSITOR cc ON c.Id = cc.IdCancion
JOIN COMPOSITOR comp ON cc.IdCompositor = comp.Id
WHERE CHARINDEX('JUANES', comp.Nombre) > 0;

-- b. Interpretaciones de la canción “Lluvia” y en qué ritmos
SELECT DISTINCT c.Titulo, i.Nombre AS Interprete, r.Nombre AS Ritmo
FROM CANCION c
JOIN INTERPRETACION inter ON c.Id = inter.IdCancion
JOIN INTERPRETE i ON inter.IdInterprete = i.Id
JOIN RITMO r ON inter.IdRitmo = r.Id
WHERE c.Titulo = 'Lluvia'
ORDER BY i.Nombre;

-- c. Canciones con mismo Intérprete y Compositor en Balada (solo coincidencias exactas con CHARINDEX)
SELECT DISTINCT c.Titulo, i.Nombre AS Interprete, comp.Nombre AS Compositor
FROM CANCION c
JOIN INTERPRETACION inter ON c.Id = inter.IdCancion
JOIN INTERPRETE i ON inter.IdInterprete = i.Id
JOIN RITMO r ON inter.IdRitmo = r.Id
JOIN CANCIONCOMPOSITOR cc ON c.Id = cc.IdCancion
JOIN COMPOSITOR comp ON cc.IdCompositor = comp.Id
JOIN TIPO t ON i.IdTipoInterprete = t.Id
WHERE r.Nombre = 'Balada'
  AND t.Nombre = 'Solista'
  AND CHARINDEX(i.Nombre, comp.Nombre) > 0
  AND LEN(i.Nombre) = LEN(comp.Nombre)   
ORDER BY c.Titulo, i.Nombre;

-- d. Países con grupos de Salsa
SELECT DISTINCT p.Nombre AS Pais
FROM INTERPRETE i
JOIN PAIS p ON i.IdPais = p.Id
JOIN INTERPRETACION inter ON i.Id = inter.IdInterprete
JOIN RITMO r ON inter.IdRitmo = r.Id
JOIN TIPO t ON i.IdTipoInterprete = t.Id
WHERE r.Nombre = 'Salsa'
  AND t.Nombre = 'Grupo'
ORDER BY p.Nombre;

-- e. Intérpretes de Candilejas y Malagueña
SELECT DISTINCT c.Titulo, i.Nombre AS Interprete
FROM CANCION c
JOIN INTERPRETACION inter ON c.Id = inter.IdCancion
JOIN INTERPRETE i ON inter.IdInterprete = i.Id
WHERE c.Titulo IN ('Candilejas', 'Malaguena')
ORDER BY c.Titulo, i.Nombre;

-- f. Artistas que son intérpretes y compositores a la vez (solo coincidencias exactas con CHARINDEX)
SELECT i.Nombre AS Artista,
       COUNT(DISTINCT cc.IdCancion) AS CancionesCompuestas,
       COUNT(DISTINCT inter.IdCancion) AS CancionesInterpretadas
FROM INTERPRETE i
JOIN COMPOSITOR comp 
     ON CHARINDEX(i.Nombre, comp.Nombre) > 0
    AND LEN(i.Nombre) = LEN(comp.Nombre)  -- asegura igualdad exacta
JOIN CANCIONCOMPOSITOR cc ON comp.Id = cc.IdCompositor
JOIN INTERPRETACION inter ON i.Id = inter.IdInterprete
GROUP BY i.Nombre
ORDER BY i.Nombre;