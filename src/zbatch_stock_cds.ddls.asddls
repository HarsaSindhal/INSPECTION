@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZBATCH_STOCK_CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZBATCH_STOCK_CDS
  as select from I_StockQuantityCurrentValue_2( P_DisplayCurrency:'INR' ) as A

{
  key A.Product,
  key A.Plant,
  key A.Batch,
  key A.SDDocument,
  key A.SDDocumentItem,

      cast(A.MatlWrhsStkQtyInMatlBaseUnit as abap.dec( 16, 3 ) ) as StockQty
}
where
      A.MatlWrhsStkQtyInMatlBaseUnit > 0
  and A.ValuationAreaType            = '1'
  and A.InventoryStockType           = '01'
  and A.StorageLocation              = 'IN01'
  
