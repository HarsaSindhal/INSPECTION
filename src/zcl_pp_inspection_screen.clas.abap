CLASS zcl_pp_inspection_screen DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .
    TYPES: BEGIN OF line_item_str,
             materialtemplate TYPE string,
             srno             TYPE string,
             lotno            TYPE string,
*             takabatch        TYPE c LENGTH 10,
             msbatch          TYPE c LENGTH 10,
             group_shade      TYPE c LENGTH 10,
             issuebatch       TYPE c LENGTH 10,
             rollno           TYPE string,
             qty              TYPE string,
             actualfinishqty  TYPE string,
             gsm              TYPE string,
             csv              TYPE string,
             lsw              TYPE string,
             pbowing          TYPE string,
             width            TYPE string,
             pweaving1        TYPE string,
             status           TYPE string,
             pweaving2        TYPE string,
             pweaving3        TYPE string,
             pweaving4        TYPE string,
             pstain1          TYPE string,
             pstain2          TYPE string,
             pstain3          TYPE string,
             pstain4          TYPE string,
             pholes1          TYPE string,
             pholes2          TYPE string,
             pholes3          TYPE string,
             pholes4          TYPE string,
             ppatta4          TYPE string,
             ppata4           TYPE string,
             totalpoints      TYPE string,
             points100sq      TYPE string,
             remarks          TYPE string,
             grade            TYPE string,
             sendinglocation  TYPE string,
             other            TYPE string,


           END OF line_item_str.
    CLASS-DATA : it_line_item    TYPE TABLE OF line_item_str.
    CLASS-DATA :BEGIN OF respo,
                  lotnumber           TYPE string,
                  sonumber            TYPE c LENGTH 10,
                  soitem              TYPE string,
                  gsm                 TYPE string,
                  materialcode        TYPE c LENGTH 18,
                  materialdescription TYPE string,
                  totalqty            TYPE string,
                  width               TYPE string,
                  storagelocation     TYPE string,
                  operatorname        TYPE string,
                  inspectiondate      TYPE string,
                  lineitemdata        LIKE it_line_item,
                END OF respo.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_pp_inspection_screen IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA(req) = request->get_form_fields(  ).


    DATA(print) = VALUE #( req[ name = 'print' ]-value OPTIONAL )  .
    DATA(lotnumber) = VALUE #( req[ name = 'lotnumber' ]-value OPTIONAL )  .
    DATA(invoiceno) = VALUE #( req[ name = 'invoiceno' ]-value OPTIONAL )  .
    DATA(materialdocument) = VALUE #( req[ name = 'materialdocument' ]-value OPTIONAL )  .




    IF print = 'Print' .
      DATA : lotno TYPE zinsp_scrn_tab-lotnumber .
      lotno = lotnumber .
      lotno = |{ lotno ALPHA = IN }|.

      DATA(pdf1) = zinspection_print=>read_posts( lotno = lotno plant = '1100' invoiceno = invoiceno matdoc = materialdocument ). " year = year
      response->set_text( pdf1 ).

    ELSE .

      DATA(body)  = request->get_text(  )  .
      TRY.
          xco_cp_json=>data->from_string( body )->write_to( REF #(  respo ) ).
        CATCH cx_root INTO DATA(lx_json).
          response->set_text( |ERROR: Invalid JSON - { lx_json->get_longtext( ) }| ).
          RETURN.
      ENDTRY.


*   respo-sonumber = |{ respo-sonumber ALPHA = in }| .
*
* seleCT sINGLE from zinsp_scrn_tab as a
* fiELDS
* a~takabatch



      LOOP AT respo-lineitemdata ASSIGNING FIELD-SYMBOL(<ms>) .

        DATA: nr_number     TYPE cl_numberrange_runtime=>nr_number.
        TRY.
            CALL METHOD cl_numberrange_runtime=>number_get
              EXPORTING
                nr_range_nr = 'MS'
                object      = 'Z4POINT_N'
                quantity    = 00000001
              IMPORTING
                number      = nr_number.

          CATCH cx_nr_object_not_found.
          CATCH cx_number_ranges.
        ENDTRY.
        SHIFT nr_number LEFT DELETING LEADING '0'.
        DATA: lv_nr TYPE zchar8_e.
        lv_nr = |{ nr_number ALPHA = IN }|.


        <ms>-msbatch = |{ nr_number }{ <ms>-group_shade }| .

      ENDLOOP.


 DATA : ZDATE TYPE SY-datum .
  ZDATE = SY-datlo .

      DATA json TYPE string.

      MODIFY ENTITIES OF i_materialdocumenttp
                   ENTITY materialdocument
                   CREATE FROM VALUE #( ( %cid                          = 'My%CID_1'
                                          goodsmovementcode             = '04'
                                          postingdate                   =  ZDATE
                                          documentdate                  =  ZDATE
                                          referencedocument             =  respo-lotnumber
                                          materialdocumentheadertext    =  'INSPECTION_PROGRAM'
                                          %control-goodsmovementcode    = cl_abap_behv=>flag_changed
                                          %control-postingdate          = cl_abap_behv=>flag_changed
                                          %control-documentdate         = cl_abap_behv=>flag_changed
                                      ) )

                   ENTITY materialdocument
                   CREATE BY \_materialdocumentitem
                   FROM VALUE #( (
                                   %cid_ref = 'My%CID_1'
                                    %target = VALUE #( FOR any IN respo-lineitemdata INDEX INTO i  ( %cid   = |My%CID_{ i }_001|
                                                        plant                              = '1100'
                                                        material                           =  respo-materialcode
                                                        goodsmovementtype                  =  '311'
                                                        inventoryspecialstocktype          =  'E'
                                                        storagelocation                    =  respo-storagelocation
                                                        quantityinentryunit                =  any-actualfinishqty
*                                                      entryunit                          =  any-uom
*                                                      entryunit                          =  'M'
                                                        batch                              =  any-issuebatch
*                                                      issuingorreceivingplant            =  respo-plant
                                                        issuingorreceivingplant            =  '1100'
                                                        issuingorreceivingstorageloc       =  any-sendinglocation
*                                                      issuingorreceivingstorageloc       =  'DP01'
                                                        issgorrcvgbatch                    = any-msbatch
*                                                      issgorrcvgbatch                    = any-takabatch
                                                        issgorrcvgspclstockind             =  ''
                                                        specialstockidfgsalesorder         =   |{ respo-sonumber ALPHA = IN }|
                                                        specialstockidfgsalesorderitem     =  respo-soitem
*                                                      specialstockidfgsalesorder         =   |0000000058|
*                                                      specialstockidfgsalesorderitem     =  |10|
*                                                      materialdocumentitemtext           =  'INSPECTIONPROGRAM'
                                                      materialdocumentitemtext           =  respo-lotnumber
                                                        unloadingpointname           =   respo-lotnumber
                                                        %control-plant                 = cl_abap_behv=>flag_changed
                                                        %control-material              = cl_abap_behv=>flag_changed
                                                        %control-goodsmovementtype     = cl_abap_behv=>flag_changed
                                                        %control-storagelocation       = cl_abap_behv=>flag_changed
                                                        %control-quantityinentryunit   = cl_abap_behv=>flag_changed
                                                        %control-entryunit             = cl_abap_behv=>flag_changed
                                                    ) )


                               ) )
                   MAPPED   DATA(ls_create_mapped)
                   FAILED   DATA(ls_create_failed)
                   REPORTED DATA(ls_create_reported).

      COMMIT ENTITIES BEGIN
       RESPONSE OF i_materialdocumenttp
       FAILED DATA(commit_failed)
       REPORTED DATA(commit_reported).
      COMMIT ENTITIES END .DATA : responce TYPE string .
      DATA tabsave TYPE string.
      IF commit_reported IS NOT INITIAL.
        LOOP AT commit_reported-materialdocumentitem ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
          IF <ls_reported_deep>-%msg->if_t100_dyn_msg~msgty = 'E'.
            DATA(lv_result) = <ls_reported_deep>-%msg->if_message~get_longtext( ).
            CONCATENATE 'ERROR :- ' lv_result INTO responce .
            tabsave = 'No'.
          ELSE.
            lv_result = <ls_reported_deep>-materialdocument.
            DATA(matdocyear)      = <ls_reported_deep>-materialdocumentyear         .
            DATA(matdoc)      = <ls_reported_deep>-materialdocument         .
            CONCATENATE 'SUCCESS :- Material Document :' lv_result INTO responce .
            tabsave = 'Yes'.
          ENDIF.

        ENDLOOP.
      ENDIF .
      IF tabsave = 'Yes'.
        DATA wa_zinsp_scrn_tab TYPE zinsp_scrn_tab .
        LOOP AT respo-lineitemdata INTO DATA(wa) .
          wa_zinsp_scrn_tab-materialdocument     = matdoc.
          wa_zinsp_scrn_tab-materialdocumentyear = matdocyear.
          wa_zinsp_scrn_tab-materialtemplate     = wa-materialtemplate.
          wa_zinsp_scrn_tab-srno                 = wa-srno.
          wa_zinsp_scrn_tab-lotno                = wa-lotno.
*        wa_zinsp_scrn_tab-takabatch            = wa-takabatch.
          wa_zinsp_scrn_tab-takabatch            = wa-msbatch.
          wa_zinsp_scrn_tab-group_shade          = wa-group_shade.
          wa_zinsp_scrn_tab-issuebatch           = wa-issuebatch .
          wa_zinsp_scrn_tab-qty                  = wa-qty.
          wa_zinsp_scrn_tab-actualfinishqty      = wa-actualfinishqty.
          wa_zinsp_scrn_tab-pweaving1            = wa-pweaving1.
          wa_zinsp_scrn_tab-status               = wa-status.
          wa_zinsp_scrn_tab-pweaving2            = wa-pweaving2.
          wa_zinsp_scrn_tab-pweaving3            = wa-pweaving3.
          wa_zinsp_scrn_tab-pweaving4            = wa-pweaving4.
          wa_zinsp_scrn_tab-pstain1              = wa-pstain1.
          wa_zinsp_scrn_tab-pstain2              = wa-pstain2.
          wa_zinsp_scrn_tab-pstain3              = wa-pstain3.
          wa_zinsp_scrn_tab-pstain4              = wa-pstain4.
          wa_zinsp_scrn_tab-pholes1              = wa-pholes1.
          wa_zinsp_scrn_tab-pholes2              = wa-pholes2.
          wa_zinsp_scrn_tab-pholes3              = wa-pholes3.
          wa_zinsp_scrn_tab-pholes4              = wa-pholes4.
          wa_zinsp_scrn_tab-ppatta4              = wa-ppatta4.
          wa_zinsp_scrn_tab-ppata4               = wa-ppata4.
          wa_zinsp_scrn_tab-totalpoints          = wa-totalpoints.
          wa_zinsp_scrn_tab-points100sq          = wa-points100sq.
          wa_zinsp_scrn_tab-remarks              = wa-remarks.
          wa_zinsp_scrn_tab-sendinglocation      = wa-sendinglocation.
          wa_zinsp_scrn_tab-lotnumber            = respo-lotnumber.
          wa_zinsp_scrn_tab-sonumber             = |{ respo-sonumber ALPHA = IN }|.
          wa_zinsp_scrn_tab-soitem               = respo-soitem.
          wa_zinsp_scrn_tab-gsm                  = wa-gsm.
          wa_zinsp_scrn_tab-csv                  = wa-csv.
          wa_zinsp_scrn_tab-lsw                  = wa-lsw.
          wa_zinsp_scrn_tab-pbowing                  = wa-pbowing.
          wa_zinsp_scrn_tab-materialcode         = |{ respo-materialcode ALPHA = IN }|.
          wa_zinsp_scrn_tab-materialdescription  = respo-materialdescription.
          wa_zinsp_scrn_tab-totalqty             = respo-totalqty.
          wa_zinsp_scrn_tab-width                = wa-width.
          wa_zinsp_scrn_tab-grade                = wa-grade.
          wa_zinsp_scrn_tab-storagelocation      = respo-storagelocation.
          wa_zinsp_scrn_tab-operatorname         = respo-operatorname.
          wa_zinsp_scrn_tab-other                = wa-other.

          IF respo-inspectiondate IS NOT INITIAL .
            wa_zinsp_scrn_tab-inspectiondate       = |{ respo-inspectiondate+0(4) }{ respo-inspectiondate+5(2) }{ respo-inspectiondate+8(2) }|. " 2025-07-09
          ENDIF .

*        UPDATE zinsp_scrn_tab FROM @wa_zinsp_scrn_tab  .
          MODIFY zinsp_scrn_tab FROM @wa_zinsp_scrn_tab  .
          CLEAR:wa_zinsp_scrn_tab,wa.
        ENDLOOP.
      ENDIF.
      response->set_text( responce ).

    ENDIF.

  ENDMETHOD.
ENDCLASS.
