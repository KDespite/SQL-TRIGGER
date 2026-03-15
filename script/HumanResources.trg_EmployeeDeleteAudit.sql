CREATE TRIGGER HumanResources.trg_EmployeeDeleteAudit
ON HumanResources.Employee
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        INSERT INTO Audit.EmployeeDeleteLog
            (EmployeeID, NationalIDNumber, JobTitle, DeleteDate)
        SELECT d.BusinessEntityID, d.NationalIDNumber, d.JobTitle, GETDATE()
        FROM deleted d;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO