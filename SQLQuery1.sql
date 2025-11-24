/* ---- TABLA PAIS ---- */
CREATE TABLE Pais (
  IdPais INT PRIMARY KEY,
  NombrePais NVARCHAR(100) NOT NULL
);

/* ---- TABLA INTERPRETE ---- */
CREATE TABLE Interprete (
  IdInterprete INT PRIMARY KEY,
  NombreInterprete NVARCHAR(100) NOT NULL,
  IdPais INT NOT NULL,
  FOREIGN KEY (IdPais) REFERENCES Pais(IdPais)
);

/* ---- TABLA CANCION ---- */
CREATE TABLE Cancion (
  IdCancion INT PRIMARY KEY,
  TituloCancion NVARCHAR(200) NOT NULL,
  Ritmo NVARCHAR(100)
);

/* ---- RELACIÓN MUCHOS A MUCHOS ENTRE INTERPRETE Y CANCION ---- */
CREATE TABLE Interprete_Cancion (
  IdInterprete INT NOT NULL,
  IdCancion INT NOT NULL,
  PRIMARY KEY (IdInterprete, IdCancion),
  FOREIGN KEY (IdInterprete) REFERENCES Interprete(IdInterprete),
  FOREIGN KEY (IdCancion) REFERENCES Cancion(IdCancion)
);

/* ---- TABLA IDIOMA ---- */
CREATE TABLE Idioma (
  IdIdioma INT PRIMARY KEY,
  NombreIdioma NVARCHAR(50) NOT NULL
);

/* ---- RELACIÓN CANCION – IDIOMA ---- */
CREATE TABLE Cancion_Idioma (
  IdCancion INT NOT NULL,
  IdIdioma INT NOT NULL,
  PRIMARY KEY (IdCancion, IdIdioma),
  FOREIGN KEY (IdCancion) REFERENCES Cancion(IdCancion),
  FOREIGN KEY (IdIdioma) REFERENCES Idioma(IdIdioma)
);

/* ============================================================
   2. TABLA GRABACION (BCNF)
============================================================ */

CREATE TABLE Interpretacion (
  IdInterpretacion INT PRIMARY KEY,
  NombreInterpretacion NVARCHAR(200)
);

CREATE TABLE Album (
  IdAlbum INT PRIMARY KEY,
  NombreAlbum NVARCHAR(200)
);

CREATE TABLE Formato (
  IdFormato INT PRIMARY KEY,
  NombreFormato NVARCHAR(100)
);

/* ---- TABLA GRABACION EN BCNF ---- */
CREATE TABLE Grabacion (
  IdInterpretacion INT NOT NULL,
  IdAlbum INT NOT NULL,
  IdFormato INT NOT NULL,
  PRIMARY KEY (IdInterpretacion, IdAlbum, IdFormato),
  FOREIGN KEY (IdInterpretacion) REFERENCES Interpretacion(IdInterpretacion),
  FOREIGN KEY (IdAlbum) REFERENCES Album(IdAlbum),
  FOREIGN KEY (IdFormato) REFERENCES Formato(IdFormato)
);

/* ============================================================
   3. NORMALIZACIÓN A 4FN – 5FN (CAMPAÑAS DE PROMOCIÓN)
============================================================ */

CREATE TABLE Plataforma (
  IdPlataforma INT PRIMARY KEY,
  NombrePlataforma NVARCHAR(100) NOT NULL
);

CREATE TABLE Promocion (
  IdPromocion INT IDENTITY(1,1) PRIMARY KEY,
  IdInterpretacion INT NOT NULL,
  FechaInicio DATE,
  FechaFin DATE,
  FOREIGN KEY (IdInterpretacion) REFERENCES Interpretacion(IdInterpretacion)
);

/* ---- PROMOCION – PLATAFORMA ---- */
CREATE TABLE Promocion_Plataforma (
  IdPromocion INT NOT NULL,
  IdPlataforma INT NOT NULL,
  PRIMARY KEY (IdPromocion, IdPlataforma),
  FOREIGN KEY (IdPromocion) REFERENCES Promocion(IdPromocion),
  FOREIGN KEY (IdPlataforma) REFERENCES Plataforma(IdPlataforma)
);

/* ---- PROMOCION – PAIS ---- */
CREATE TABLE Promocion_Pais (
  IdPromocion INT NOT NULL,
  IdPais INT NOT NULL,
  PRIMARY KEY (IdPromocion, IdPais),
  FOREIGN KEY (IdPromocion) REFERENCES Promocion(IdPromocion),
  FOREIGN KEY (IdPais) REFERENCES Pais(IdPais)
);

/* ============================================================
   4. INSERTS DE EJEMPLO PARA PROBAR
============================================================ */

/* ---- PAISES ---- */
INSERT INTO Pais VALUES (1,'Colombia'), (2,'México');

/* ---- INTERPRETE ---- */
INSERT INTO Interprete VALUES (10,'Carlos V',1);

/* ---- CANCION ---- */
INSERT INTO Cancion VALUES (100,'La Canción X','Pop');

/* ---- RELACIÓN INTERPRETE – CANCION ---- */
INSERT INTO Interprete_Cancion VALUES (10,100);

/* ---- IDIOMAS ---- */
INSERT INTO Idioma VALUES (1,'Español'), (2,'Inglés');
INSERT INTO Cancion_Idioma VALUES (100,1), (100,2);

/* ---- INTERPRETACIONES ---- */
INSERT INTO Interpretacion VALUES (1000,'Versión Live');

/* ---- ALBUM Y FORMATO ---- */
INSERT INTO Album VALUES (2000,'Álbum Hits');
INSERT INTO Formato VALUES (1,'CD'), (2,'Digital');

/* ---- GRABACIONES ---- */
INSERT INTO Grabacion VALUES (1000,2000,1), (1000,2000,2);

/* ---- PLATAFORMAS ---- */
INSERT INTO Plataforma VALUES (1,'Spotify'), (2,'YouTube');

/* ---- PROMOCIÓN ---- */
INSERT INTO Promocion (IdInterpretacion, FechaInicio) 
VALUES (1000,'2025-11-01');

/* Asumimos que IdPromocion = 1 */
INSERT INTO Promocion_Plataforma VALUES (1,1),(1,2);
INSERT INTO Promocion_Pais VALUES (1,1),(1,2);

/* ============================================================
   5. CONSULTAS DE VERIFICACIÓN DEL TALLER
============================================================ */

/* --- Verifica que la interpretación está en un álbum en varios formatos --- */
SELECT IdInterpretacion, IdAlbum, COUNT(*) AS CantidadFilas
FROM Grabacion
GROUP BY IdInterpretacion, IdAlbum
HAVING COUNT(*) > 1;

/* --- Verifica que plataformas y países no generen redundancia --- */
SELECT p.IdPromocion, COUNT(*) AS CombosTeoricos
FROM (
    SELECT gp.IdPromocion, gp.IdPlataforma, gpa.IdPais
    FROM Promocion_Plataforma gp
    CROSS JOIN Promocion_Pais gpa
    WHERE gp.IdPromocion = gpa.IdPromocion
) p
GROUP BY p.IdPromocion;

/* --- Mostrar datos finales normalizados --- */
SELECT * FROM Interprete;
SELECT * FROM Cancion;
SELECT * FROM Cancion_Idioma;
SELECT * FROM Grabacion;
SELECT * FROM Promocion;
SELECT * FROM Promocion_Plataforma;
SELECT * FROM Promocion_Pais;
