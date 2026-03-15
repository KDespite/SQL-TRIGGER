CREATE TRIGGER trg_DatabaseMonitoring
ON DATABASE
FOR DROP_TABLE, ALTER_TABLE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @EventType NVARCHAR(100) = EVENTDATA().value('(/EVENT_INSTANCE/EventType)[1]', 'NVARCHAR(100)');
        DECLARE @ObjectName NVARCHAR(100) = EVENTDATA().value('(/EVENT_INSTANCE/ObjectName)[1]', 'NVARCHAR(100)');

        INSERT INTO Audit.DatabaseChangeLog (EventType, ObjectName, EventDate)
        VALUES (@EventType, @ObjectName, GETDATE());
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO