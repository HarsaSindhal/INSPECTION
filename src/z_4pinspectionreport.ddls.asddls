@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '4 POINT INSPECTION REPORT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@UI: { headerInfo: { typeName: 'Report', typeNamePlural: '4 Point Inspection Report' },
   presentationVariant: [{ sortOrder: [{ by: 'Lotno', direction: #ASC
       }],
       visualizations: [{ type: #AS_LINEITEM }]
      }]
     }
define view entity Z_4PINSPECTIONREPORT
  as select distinct from zinsp_scrn_tab           as a

    left outer join       I_MaterialDocumentItem_2 as B    on  B.MaterialDocument     = a.materialdocument
                                                           and B.MaterialDocumentYear = a.materialdocumentyear
                                                           and a.takabatch            = B.Batch
                                                           and a.materialcode         = B.Material
                                                           and B.DebitCreditCode      = 'S'

    left outer join       I_StorageLocation        as slo1 on  slo1.StorageLocation = a.storagelocation
                                                           and slo1.Plant           = '1100'
    left outer join       I_StorageLocation        as slo2 on  slo2.StorageLocation = a.sendinglocation
                                                           and slo2.Plant           = '1100'
{


      @UI.lineItem       : [{position: 10 }]
      @UI.selectionField: [{ position: 10 }]
      @EndUserText.label: 'SO Number'
  key a.sonumber               as Sonumber,

      @UI.lineItem       : [{position: 20 }]
      @EndUserText.label: 'SO Item'
  key a.soitem                 as Soitem,

      @UI.lineItem       : [{position: 25 }]
      @UI.selectionField: [{ position: 25 }]
      @EndUserText.label: 'Lot Number'
  key a.lotnumber              as Lotnumber,

      @UI.lineItem       : [{position: 30 }]
      @EndUserText.label: 'Material'
  key a.materialcode           as Materialcode,

      @UI.lineItem       : [{position: 40 }]
      @EndUserText.label: 'Material Description'
  key a.materialdescription    as Materialdescription,

      @EndUserText.label: 'Lot No.'
  key a.lotno                  as Lotno,

      @UI.lineItem       : [{position: 50 }]
      @EndUserText.label: 'Sr. No'
  key a.srno                   as Srno,

      @UI.lineItem       : [{position: 70 }]
      @EndUserText.label: 'Taka Batch'
  key a.issuebatch             as Issuebatch,

      @UI.lineItem       : [{position: 80 }]
      @EndUserText.label: 'Roll No.'
  key a.takabatch              as Takabatch,

      @UI.lineItem       : [{position: 85 }]
      @EndUserText.label: 'Total Qty.'
      @DefaultAggregation: #SUM
  key a.totalqty               as Totalqty,

      @UI.lineItem       : [{position: 90 }]
      @EndUserText.label: 'Inspected Qty.'
      @DefaultAggregation: #SUM
  key a.actualfinishqty        as Actualfinishqty,

      @UI.lineItem       : [{position: 100 }]
      @EndUserText.label: 'GSM'
  key a.gsm                    as Gsm,

      @UI.lineItem       : [{position: 110 }]
      @EndUserText.label: 'Width'
  key a.width                  as Width,

      @UI.lineItem       : [{position: 120 }]
      @EndUserText.label: '1P Weaving'
  key a.pweaving1              as Pweaving1,

      @UI.lineItem       : [{position: 130 }]
      @EndUserText.label: '2P Weaving'
  key a.pweaving2              as Pweaving2,

      @UI.lineItem       : [{position: 140 }]
      @EndUserText.label: '3P Weaving'
  key a.pweaving3              as Pweaving3,

      @UI.lineItem       : [{position: 150 }]
      @EndUserText.label: '4P Weaving'
  key a.pweaving4              as Pweaving4,

      @UI.lineItem       : [{position: 160 }]
      @EndUserText.label: '1P Process'
  key a.pstain1                as Pstain1,

      @UI.lineItem       : [{position: 170 }]
      @EndUserText.label: '2P Process'
  key a.pstain2                as Pstain2,

      @UI.lineItem       : [{position: 180 }]
      @EndUserText.label: '3P Process'
  key a.pstain3                as Pstain3,

      @UI.lineItem       : [{position: 190 }]
      @EndUserText.label: '4P Process'
  key a.pstain4                as Pstain4,

      @UI.lineItem       : [{position: 200 }]
      @EndUserText.label: '4P Stain'
  key a.pholes3                as Pholes3,

      @UI.lineItem       : [{position: 210 }]
      @EndUserText.label: '4P Holes'
  key a.pholes4                as Pholes4,

      @UI.lineItem       : [{position: 220 }]
      @EndUserText.label: '4P Patta'
  key a.ppatta4                as Ppatta4,

      //  @UI.lineItem       : [{position: 230 }]
      //  @EndUserText.label: '4P Patta'
      //  key a.ppata4               as Ppata4,

      @UI.lineItem       : [{position: 240 }]
      @EndUserText.label: 'Total Points'
  key a.totalpoints            as Totalpoints,

      @UI.lineItem       : [{position: 250 }]
      @EndUserText.label: 'Point/100Sq.'
  key a.points100sq            as Points100sq,

      @UI.lineItem       : [{position: 251 }]
      @EndUserText.label: 'CSV'
  key a.csv                    as csv,

      @UI.lineItem       : [{position: 252 }]
      @EndUserText.label: 'LSW'
  key a.lsw,

      @UI.lineItem       : [{position: 253 }]
      @EndUserText.label: 'Bowing %'
  key a.pbowing,


      @UI.lineItem       : [{position: 260 }]
      @EndUserText.label: 'Remarks'
  key a.remarks                as Remarks,

      @UI.lineItem       : [{position: 270 }]
      @EndUserText.label: 'Checker Name'
  key a.operatorname           as Operatorname,

      @UI.lineItem       : [{position: 280 }]
      @EndUserText.label: 'Inspection Date'
  key a.inspectiondate         as Inspectiondate,

      //  @UI.lineItem       : [{position: 290 }]
      //  @EndUserText.label: 'Status'
      //  key a.status               as Status,

      @UI.lineItem       : [{position: 300 }]
      @EndUserText.label: 'Sending Loc'
  key a.storagelocation        as Storagelocation,
      @UI.lineItem       : [{position: 301 }]
      @EndUserText.label: 'Sending Loc Name'
  key slo1.StorageLocationName as StorageLocationName,

      @UI.lineItem       : [{position: 310 }]
      @EndUserText.label: 'Receving Loc'
  key a.sendinglocation        as Sendinglocation,
      @UI.lineItem       : [{position: 311 }]
      @EndUserText.label: 'Receving Loc Name'
  key slo2.StorageLocationName as SendinglocationName,
      @UI.lineItem       : [{position: 312 }]
      @EndUserText.label: 'Grade'
  key a.grade,

      @UI.lineItem       : [{position: 320 }]
      @EndUserText.label: 'Material Doc'
  key a.materialdocument       as Materialdocument,

      @UI.lineItem       : [{position: 320 }]
      @EndUserText.label: 'Material Document Item'
  key B.MaterialDocumentItem   as MaterialdocumentItem,

      @UI.lineItem       : [{position: 340 }]
      @EndUserText.label: 'Material Doc Year'
  key a.materialdocumentyear   as Materialdocumentyear,
      @UI.lineItem       : [{position: 340 }]
      @EndUserText.label: 'Other'
  key a.other                  as other,

      //  @UI.lineItem       : [{position: 345 }]
      //  @EndUserText.label: 'Product'
      //  key a.materialtemplate     as Materialtemplate,

      @UI.lineItem       : [{position: 350}]
      @EndUserText.label: 'Quantity'
      @DefaultAggregation: #SUM
  key a.qty                    as Qty,
      B.GoodsMovementIsCancelled
      //  @UI.lineItem       : [{position: 360 }]
      //  @EndUserText.label: 'Product1'
      //  key a.pholes1              as Pholes1,
      //
      //  @UI.lineItem       : [{position: 370 }]
      //  @EndUserText.label: 'Product2'
      //  key a.pholes2              as Pholes2


}

where
     B.GoodsMovementIsCancelled is null
  or B.GoodsMovementIsCancelled = ' '
  or B.GoodsMovementIsCancelled is initial
