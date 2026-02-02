@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Screen Data Call'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPP_INSPECTION_SCREEN_DATA
  as select distinct from ZFINISH_FAB_CDS          as A
    left outer join       I_SalesDocumentItem      as C  on  C.SalesDocument     = A.Sonumber
                                                         and C.SalesDocumentItem = A.Soitem
    left outer join       I_Product                as fg on fg.Product = C.Product
    inner join            ZBATCH_STOCK_CDS         as d  on  d.Product        = A.Material
                                                         and d.Plant          = A.Plant
                                                         and d.SDDocument     = A.Sonumber
                                                         and d.SDDocumentItem = A.Soitem
                                                         and d.Batch          = A.Takabatch
    left outer join       I_SalesDocument          as e  on e.SalesDocument = A.Sonumber
    left outer join       I_MaterialDocumentItem_2 as f  on  A.Sonumber                 =  f.SpecialStockIdfgSalesOrder
                                                         and A.Soitem                   =  f.SpecialStockIdfgSalesOrderItem
                                                         and A.Productionorder          =  f.ManufacturingOrder
                                                         and f.GoodsMovementIsCancelled <> 'X'
                                                         and f.GoodsMovementType        =  '261'
    left outer join       I_ProductDescription     as g  on  f.Material = g.Product
                                                         and g.Language = 'E'
    left outer join       ZINSP_ISSUED_BATCH_CDS   as h  on  h.sonumber   = A.Sonumber
                                                         and h.soitem     = A.Soitem
                                                         and h.lotno      = A.Lotno
                                                         and h.issuebatch = A.Takabatch


{


  key A.Plant,
  key A.Sonumber,
  key A.Soitem,
  key A.Productionorder,
  key A.Lotno,
  key A.Material,
  key A.Matdec,
  key A.Postingdate,
  key A.Takabatch,
  key A.Takaqty,
  key A.Actualfinishqty         as Actualfinishqty,
      //  key d.StockQty                as Actualfinishqty,
  key A.Shrinkage,
  key A.totshrinkage,
  key A.Doc101,
  key A.matdocitem,
  key A.Doc261,
  key A.Shade,
  key A.Year101,
  key A.Year261,
      C.YY1_GSM_SDI,
      C.YY1_Width_SDI,
      d.StockQty,
      C.YY1_StyleNo_SDI         as styleno,
      e.PurchaseOrderByCustomer as Customerpo,
      g.ProductDescription      as grey_mat,
      
      fg.BaseUnit as FG_BaseUnit ,

      h.sonumber                as h_so

}
where
     h.sonumber   is initial
  or h.issuebatch is null;

// where f.GoodsMovementIsCancelled <> 'X'

















//  I_StockQuantityCurrentValue_2( P_DisplayCurrency: 'INR' ) as A
//    left outer join I_ProductDescription                                      as B on(
//      B.Product      = A.Product
//      and B.Language = 'E'
//    )
//    left outer join I_SalesDocumentItem as C on (C.SalesDocument = A.SDDocument and C.SalesDocumentItem = A.SDDocumentItem)
//{
//  key A.Plant,
//  key A.Product,
//  key B.ProductDescription,
//  key A.SDDocument,
//  key A.SDDocumentItem,
//  key A.MaterialBaseUnit,
//  key A.Batch,
//  key A.StorageLocation,
//  C.YY1_GSM_SDI,
//  C.YY1_Width_SDI,
//  @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
//  A.MatlWrhsStkQtyInMatlBaseUnit
//
//
//
//}
//where
//  A.StorageLocation = 'FL01'
