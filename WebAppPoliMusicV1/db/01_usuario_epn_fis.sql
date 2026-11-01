/* =====================================================================
   PoliMusic - db/01_usuario_epn_fis.sql
   ---------------------------------------------------------------------
   Crea la cuenta de usuario normal "epn.fis" requerida por el enunciado.
   Es idempotente: si la cuenta ya existe no hace nada.

   Uso:
     sqlcmd -S localhost -U usr_polimusic -P Politecnica1 -d BDD_PoliMusic -C -i 01_usuario_epn_fis.sql

   La contrasena se almacena como SHA-1 hexadecimal en mayusculas,
   calculado por el propio SQL Server (HASHBYTES), que es el mismo
   formato que ya usaba la fila de "username1" en BBD_PoliMusic.sql.
   ===================================================================== */

USE [BDD_PoliMusic];
GO

IF NOT EXISTS (SELECT 1 FROM dbo.TBL_USER WHERE USERNAME = 'epn.fis')
BEGIN
    INSERT INTO dbo.TBL_USER (USERNAME, PASSWORD, EMAIL, BIRTHDAY, USER_PHOTO, USER_TYPE)
    VALUES ('epn.fis',
            CONVERT(VARCHAR(40), HASHBYTES('SHA1', CAST('12345678' AS VARCHAR(200))), 2),
            'epn.fis@epn.edu.ec',
            '2000-05-20',
            '~/userImages/default.jpg',
            0);   -- 0 = USER (TBL_CATALOG: COD_CATALOG_PARENT = 1, COD_CATALOG = 0)
    PRINT 'Usuario epn.fis creado.';
END
ELSE
BEGIN
    PRINT 'El usuario epn.fis ya existe.';
END
GO

/* Verificacion */
SELECT ID_USER, USERNAME, EMAIL, USER_TYPE, USER_PHOTO
FROM dbo.TBL_USER
ORDER BY ID_USER;
GO
