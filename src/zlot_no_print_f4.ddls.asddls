@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZLOT_NO_PRINT_F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZLOT_NO_PRINT_F4
  as select distinct from Z_4PINSPECTIONREPORT
{
  key Lotno ,
  key Materialdocument
      //  key Takabatch as Batch

}
