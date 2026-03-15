CREATE TRIGGER Purchasing.trg_PurchaseDateValidation
ON Purchasing.PurchaseOrderHeader
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Check for future order dates
        IF EXISTS (
            SELECT 1 FROM inserted WHERE OrderDate > GETDATE()
        )
        BEGIN
            RAISERROR('Order date cannot be in the future.', 16, 1);
            RETURN;
        END

        -- Insert only non-computed columns
        INSERT INTO Purchasing.PurchaseOrderHeader
        (
            PurchaseOrderID, VendorID, OrderDate, Status,
            EmployeeID, ShipMethodID, SubTotal, TaxAmt, Freight
        )
        SELECT
            PurchaseOrderID, VendorID, OrderDate, Status,
            EmployeeID, ShipMethodID, SubTotal, TaxAmt, Freight
        FROM inserted;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO