CREATE TRIGGER Sales.trg_DiscountValidation
ON Sales.SalesOrderDetail
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (
            SELECT 1 FROM inserted i WHERE i.UnitPriceDiscount > 0.30
        )
        BEGIN
            INSERT INTO Audit.DiscountLog (SalesOrderID, ProductID, DiscountPercent, AttemptDate)
            SELECT i.SalesOrderID, i.ProductID, i.UnitPriceDiscount, GETDATE()
            FROM inserted i
            WHERE i.UnitPriceDiscount > 0.30;

            RAISERROR('Discount cannot exceed 30%% of the unit price.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO