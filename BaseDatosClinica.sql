-- Script de base de datos para el sistema de citas de clínica
-- Crea BD, tablas, procedimientos almacenados y 5 triggers

CREATE DATABASE ClinicaCitasDB;
GO
USE ClinicaCitasDB;
GO

-- Tablas principales
CREATE TABLE Usuario (
    IdUsuario INT IDENTITY(1,1) PRIMARY KEY,
    UserName  NVARCHAR(50) NOT NULL,
    Clave     NVARCHAR(200) NOT NULL,
    Rol       NVARCHAR(20) NOT NULL
);
GO

CREATE TABLE Paciente (
    IdPaciente     INT IDENTITY(1,1) PRIMARY KEY,
    NombreCompleto NVARCHAR(100) NOT NULL,
    Cedula         NVARCHAR(20)  NOT NULL,
    Edad           INT           NOT NULL,
    Telefono       NVARCHAR(20)  NULL,
    Estado         NVARCHAR(10)  NOT NULL DEFAULT 'ACTIVO'
);
GO

CREATE TABLE Medico (
    IdMedico       INT IDENTITY(1,1) PRIMARY KEY,
    NombreCompleto NVARCHAR(100) NOT NULL,
    Especialidad   NVARCHAR(50)  NOT NULL,
    Telefono       NVARCHAR(20)  NULL
);
GO

CREATE TABLE Cita (
    IdCita      INT IDENTITY(1,1) PRIMARY KEY,
    Fecha       DATE         NOT NULL,
    Hora        NVARCHAR(10) NOT NULL,
    Motivo      NVARCHAR(200) NOT NULL,
    Estado      NVARCHAR(10)  NOT NULL DEFAULT 'ACTIVA',
    IdPacienteFK INT NOT NULL,
    IdMedicoFK   INT NOT NULL,
    CONSTRAINT FK_Cita_Paciente FOREIGN KEY (IdPacienteFK) REFERENCES Paciente(IdPaciente),
    CONSTRAINT FK_Cita_Medico   FOREIGN KEY (IdMedicoFK)   REFERENCES Medico(IdMedico)
);
GO

CREATE TABLE BitacoraCita (
    IdBitacora   INT IDENTITY(1,1) PRIMARY KEY,
    IdCitaFK     INT          NOT NULL,
    FechaAccion  DATETIME     NOT NULL,
    UsuarioAccion NVARCHAR(50) NOT NULL,
    TipoAccion   NVARCHAR(10) NOT NULL,
    CONSTRAINT FK_Bitacora_Cita FOREIGN KEY (IdCitaFK) REFERENCES Cita(IdCita)
);
GO

-- Usuario de prueba
INSERT INTO Usuario (UserName, Clave, Rol)
VALUES ('admin', '1234', 'ADMIN');
GO

-- Procedimientos almacenados CRUD Paciente
CREATE PROCEDURE sp_Paciente_Insert
    @NombreCompleto NVARCHAR(100),
    @Cedula         NVARCHAR(20),
    @Edad           INT,
    @Telefono       NVARCHAR(20)
AS
BEGIN
    INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado)
    VALUES (@NombreCompleto, @Cedula, @Edad, @Telefono, 'ACTIVO');
END;
GO

CREATE PROCEDURE sp_Paciente_Update
    @IdPaciente     INT,
    @NombreCompleto NVARCHAR(100),
    @Cedula         NVARCHAR(20),
    @Edad           INT,
    @Telefono       NVARCHAR(20)
AS
BEGIN
    UPDATE Paciente
    SET NombreCompleto = @NombreCompleto,
        Cedula = @Cedula,
        Edad = @Edad,
        Telefono = @Telefono
    WHERE IdPaciente = @IdPaciente;
END;
GO

CREATE PROCEDURE sp_Paciente_Delete
    @IdPaciente INT
AS
BEGIN
    DELETE FROM Paciente WHERE IdPaciente = @IdPaciente;
END;
GO

CREATE PROCEDURE sp_Paciente_GetAll
AS
BEGIN
    SELECT * FROM Paciente;
END;
GO

-- CRUD básico para Cita
CREATE PROCEDURE sp_Cita_Insert
    @Fecha DATE,
    @Hora NVARCHAR(10),
    @Motivo NVARCHAR(200),
    @IdPacienteFK INT,
    @IdMedicoFK INT
AS
BEGIN
    INSERT INTO Cita (Fecha, Hora, Motivo, Estado, IdPacienteFK, IdMedicoFK)
    VALUES (@Fecha, @Hora, @Motivo, 'ACTIVA', @IdPacienteFK, @IdMedicoFK);
END;
GO

CREATE PROCEDURE sp_Cita_Update
    @IdCita INT,
    @Fecha DATE,
    @Hora NVARCHAR(10),
    @Motivo NVARCHAR(200),
    @Estado NVARCHAR(10)
AS
BEGIN
    UPDATE Cita
    SET Fecha = @Fecha,
        Hora = @Hora,
        Motivo = @Motivo,
        Estado = @Estado
    WHERE IdCita = @IdCita;
END;
GO

CREATE PROCEDURE sp_Cita_Delete
    @IdCita INT
AS
BEGIN
    DELETE FROM Cita WHERE IdCita = @IdCita;
END;
GO

CREATE PROCEDURE sp_Cita_GetAll
AS
BEGIN
    SELECT c.IdCita, c.Fecha, c.Hora, c.Motivo, c.Estado,
           p.NombreCompleto AS NombrePaciente,
           m.NombreCompleto AS NombreMedico
    FROM Cita c
    INNER JOIN Paciente p ON c.IdPacienteFK = p.IdPaciente
    INNER JOIN Medico   m ON c.IdMedicoFK   = m.IdMedico;
END;
GO

-- 5 TRIGGERS

-- 1. Auditoría al insertar cita
CREATE TRIGGER TR_Cita_Insert
ON Cita
AFTER INSERT
AS
BEGIN
    INSERT INTO BitacoraCita (IdCitaFK, FechaAccion, UsuarioAccion, TipoAccion)
    SELECT IdCita, GETDATE(), SYSTEM_USER, 'INSERT'
    FROM inserted;
END;
GO

-- 2. Auditoría al actualizar cita
CREATE TRIGGER TR_Cita_Update
ON Cita
AFTER UPDATE
AS
BEGIN
    INSERT INTO BitacoraCita (IdCitaFK, FechaAccion, UsuarioAccion, TipoAccion)
    SELECT IdCita, GETDATE(), SYSTEM_USER, 'UPDATE'
    FROM inserted;
END;
GO

-- 3. Auditoría al eliminar cita
CREATE TRIGGER TR_Cita_Delete
ON Cita
AFTER DELETE
AS
BEGIN
    INSERT INTO BitacoraCita (IdCitaFK, FechaAccion, UsuarioAccion, TipoAccion)
    SELECT IdCita, GETDATE(), SYSTEM_USER, 'DELETE'
    FROM deleted;
END;
GO

-- 4. Validar edad de paciente (no permitir edad negativa)
CREATE TRIGGER TR_Paciente_ValidarEdad
ON Paciente
FOR INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE Edad < 0)
    BEGIN
        RAISERROR('La edad del paciente no puede ser negativa.',16,1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- 5. Evitar eliminación de paciente con citas
CREATE TRIGGER TR_Paciente_NoDeleteConCitas
ON Paciente
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM deleted d
        JOIN Cita c ON c.IdPacienteFK = d.IdPaciente
    )
    BEGIN
        RAISERROR('No se puede eliminar un paciente con citas registradas.',16,1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    DELETE FROM Paciente
    WHERE IdPaciente IN (SELECT IdPaciente FROM deleted);
END;
GO

-- Datos de ejemplo: 20 pacientes y 20 médicos
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 1','001-000000-0001X',21,'+505 8800-1001','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 2','001-000000-0002X',22,'+505 8800-1002','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 3','001-000000-0003X',23,'+505 8800-1003','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 4','001-000000-0004X',24,'+505 8800-1004','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 5','001-000000-0005X',25,'+505 8800-1005','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 6','001-000000-0006X',26,'+505 8800-1006','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 7','001-000000-0007X',27,'+505 8800-1007','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 8','001-000000-0008X',28,'+505 8800-1008','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 9','001-000000-0009X',29,'+505 8800-1009','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 10','001-000000-0010X',30,'+505 8800-1010','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 11','001-000000-0011X',31,'+505 8800-1011','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 12','001-000000-0012X',32,'+505 8800-1012','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 13','001-000000-0013X',33,'+505 8800-1013','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 14','001-000000-0014X',34,'+505 8800-1014','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 15','001-000000-0015X',35,'+505 8800-1015','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 16','001-000000-0016X',36,'+505 8800-1016','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 17','001-000000-0017X',37,'+505 8800-1017','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 18','001-000000-0018X',38,'+505 8800-1018','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 19','001-000000-0019X',39,'+505 8800-1019','ACTIVO');
INSERT INTO Paciente (NombreCompleto, Cedula, Edad, Telefono, Estado) VALUES (N'Paciente 20','001-000000-0020X',40,'+505 8800-1020','ACTIVO');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 1',N'Especialidad 1','+505 8900-2001');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 2',N'Especialidad 2','+505 8900-2002');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 3',N'Especialidad 3','+505 8900-2003');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 4',N'Especialidad 4','+505 8900-2004');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 5',N'Especialidad 5','+505 8900-2005');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 6',N'Especialidad 6','+505 8900-2006');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 7',N'Especialidad 7','+505 8900-2007');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 8',N'Especialidad 8','+505 8900-2008');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 9',N'Especialidad 9','+505 8900-2009');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 10',N'Especialidad 10','+505 8900-2010');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 11',N'Especialidad 11','+505 8900-2011');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 12',N'Especialidad 12','+505 8900-2012');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 13',N'Especialidad 13','+505 8900-2013');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 14',N'Especialidad 14','+505 8900-2014');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 15',N'Especialidad 15','+505 8900-2015');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 16',N'Especialidad 16','+505 8900-2016');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 17',N'Especialidad 17','+505 8900-2017');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 18',N'Especialidad 18','+505 8900-2018');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 19',N'Especialidad 19','+505 8900-2019');
INSERT INTO Medico (NombreCompleto, Especialidad, Telefono) VALUES (N'Dr. Médico 20',N'Especialidad 20','+505 8900-2020');
