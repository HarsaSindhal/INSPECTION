@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lot Number F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZLOT_NO_F4

  as select distinct from ZPP_INSPECTION_SCREEN_DATA
{
  key Lotno
}
