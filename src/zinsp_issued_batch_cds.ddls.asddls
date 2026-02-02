@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Issued Taka for Inspection'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZINSP_ISSUED_BATCH_CDS
  as select distinct from zinsp_scrn_tab           as a
    inner join            I_MaterialDocumentItem_2 as b on  a.materialdocument         =  b.MaterialDocument
                                                        and a.materialdocumentyear     =  b.MaterialDocumentYear
                                                        and a.issuebatch               =  b.Batch
                                                        and b.GoodsMovementIsCancelled <> 'X'

{
  key a.sonumber,
  key a.soitem,
  key a.lotno,
  key a.issuebatch,
  key a.materialdocument

}
where
  a.issuebatch is not initial;
