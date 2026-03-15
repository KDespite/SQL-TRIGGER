CREATE TRIGGER Production.trg_ProductPriceAudit
ON Production.Product
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF UPDATE(ListPrice)
        BEGIN
            INSERT INTO Audit.PriceChangeLog (ProductID, OldPrice, NewPrice, ChangeDate)
            SELECT d.ProductID, d.ListPrice, i.ListPrice, GETDATE()
            FROM deleted d
            INNER JOIN inserted i ON d.ProductID = i.ProductID
            WHERE d.ListPrice <> i.ListPrice;
        END
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO