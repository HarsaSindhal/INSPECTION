CLASS zinspection_print DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-METHODS :
      read_posts
        IMPORTING
                  lotno                TYPE char8
                  invoiceno            TYPE string
                  plant                TYPE string
                  matdoc               TYPE string OPTIONAL
                  VALUE(xml_requested) TYPE string OPTIONAL

        RETURNING VALUE(result12)      TYPE string
        RAISING   cx_static_check .


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zinspection_print IMPLEMENTATION.


  METHOD read_posts .


    DATA :  indoc  TYPE i_billingdocumentbasic-billingdocument.
    indoc = |{ invoiceno ALPHA = IN }| .

    DATA :  lotnumber TYPE  zinsp_scrn_tab-lotnumber.
    lotnumber = |{ lotno ALPHA = IN }| .


    DATA : it_matdoc TYPE RANGE OF i_materialdocumentitem_2-materialdocument .
    DATA :  matdocument  TYPE i_materialdocumentitem_2-materialdocument.
    IF matdoc IS NOT INITIAL  .
      matdocument = |{ matdoc ALPHA = IN }| .
      APPEND VALUE  #( sign = 'I' option = 'EQ' low = matdocument ) TO it_matdoc  .
    ENDIF .




    IF indoc IS NOT INITIAL .

      SELECT FROM i_billingdocumentitembasic AS b
      LEFT JOIN i_deliverydocumentitem AS c ON ( c~deliverydocument = b~referencesddocument
                                                 AND c~higherlvlitmofbatspltitm = b~referencesddocumentitem )

       FIELDS
    c~batch,
    c~deliverydocument,
    c~higherlvlitmofbatspltitm,
    b~billingdocument


    WHERE b~billingdocument = @indoc
    INTO TABLE @DATA(it_data2) .

      SELECT SINGLE FROM i_billingdocumentitembasic AS b

       FIELDS
    b~billingdocument,
    SUM( b~billingquantity ) AS billingquantity


    WHERE b~billingdocument = @indoc

    GROUP BY  b~billingdocument

    INTO  @DATA(billqty) .



      IF it_data2 IS NOT INITIAL .
        SELECT  FROM zinsp_scrn_tab AS a
        LEFT JOIN i_materialdocumentitem_2 AS b ON ( b~materialdocument = a~materialdocument
                 AND b~materialdocumentyear = a~materialdocumentyear AND b~issgorrcvgbatch = a~takabatch )

   FIELDS
   a~*

       FOR ALL ENTRIES IN @it_data2
        WHERE a~takabatch = @it_data2-batch
        AND a~materialdocument IN @it_matdoc
        AND b~goodsmovementiscancelled IS INITIAL
        AND b~reversedmaterialdocument IS INITIAL
       INTO TABLE @DATA(it_data) .
      ENDIF .

    ELSE .

      SELECT  FROM zinsp_scrn_tab AS a
        LEFT JOIN i_materialdocumentitem_2 AS b ON ( b~materialdocument = a~materialdocument
                 AND b~materialdocumentyear = a~materialdocumentyear AND b~issgorrcvgbatch = a~takabatch )

   FIELDS
   a~*

      WHERE a~lotnumber = @lotnumber
        AND a~materialdocument IN @it_matdoc
        AND b~goodsmovementiscancelled IS INITIAL
        AND b~reversedmaterialdocument IS INITIAL
*      AND a~status = 'OK Dispatch'
     INTO TABLE @it_data .

    ENDIF .

    READ TABLE it_data INTO DATA(wa_data) INDEX 1 .


    SELECT SINGLE FROM i_salesdocumentpartner AS a
    LEFT JOIN i_salesdocument AS so ON ( so~salesdocument = a~salesdocument )
    LEFT JOIN i_salesdocumentitem AS b ON ( b~salesdocument = a~salesdocument )
    LEFT JOIN i_customer AS c ON ( c~customer = a~customer )
    LEFT JOIN i_productdescription_2 AS d ON ( d~product = b~material AND d~language = 'E' )
    LEFT OUTER JOIN zmat_conv_cds AS matuom ON matuom~product = b~material " FG Material
    FIELDS
    a~salesdocument,
    b~salesdocumentitem,
    a~partnerfunction,
    b~yy1_color_sdi,
    b~yy1_gsm_sdi,
    b~yy1_styleno_sdi,
    so~purchaseorderbycustomer AS customerpo,
    b~yy1_width_sdi,
    b~material,
    b~orderquantityunit,
    d~productdescription ,
    a~customer,
    matuom~msqty1,
    matuom~msqty2,
    c~customername

    WHERE a~salesdocument = @wa_data-sonumber
       AND b~salesdocumentitem = @wa_data-soitem
      AND a~partnerfunction = 'RE'
    INTO @DATA(wa_so).



    IF indoc IS NOT INITIAL .
      wa_data-totalqty = billqty-billingquantity .
    ENDIF .

    REPLACE ALL OCCURRENCES  OF '(Do Not Use)' IN wa_so-customername WITH ' ' .


    DATA c_yard_conv TYPE p DECIMALS  10 LENGTH 16 .
    DATA kgyardlable TYPE c  LENGTH 20 .
    IF wa_so-orderquantityunit = 'YD' .
      c_yard_conv =  '1.09361' .
      kgyardlable = 'Yard' .
    ELSEIF wa_so-msqty2 IS NOT INITIAL .
      c_yard_conv = wa_so-msqty1 / wa_so-msqty2  .
      kgyardlable = 'KG' .
    ELSE .
      c_yard_conv = 0 .
      kgyardlable = '' .

    ENDIF.


    SELECT SINGLE FROM i_product AS a
    FIELDS
    a~product,
    a~baseunit

     WHERE a~product = @wa_so-material
    INTO @DATA(mat_uom) .


    DATA(lv_xml) =
  |<form1>| &&
  |   <BODY>| &&
  |      <MAINSUB>| &&
  |         <SUB1>| &&
  |            <SONO>{ wa_so-salesdocument ALPHA = OUT }</SONO>| &&
  |            <SOITEM>{ wa_so-salesdocumentitem ALPHA = OUT }</SOITEM>| &&
  |            <CUSTOMER>{ wa_so-customername }</CUSTOMER>| &&
  |            <MATCODE>{ wa_so-material }</MATCODE>| &&
  |            <MATDES>{ wa_so-productdescription }</MATDES>| &&
  |         </SUB1>| &&
  |         <SUB2>| &&
  |            <INVOICENO>{ indoc }</INVOICENO>| &&
*  |            <TOTQTY>{ wa_data-totalqty }</TOTQTY>| &&
  |            <LOTNO>{ wa_data-lotnumber }</LOTNO>| &&
  |            <FABRICCOL>{ wa_so-yy1_color_sdi }</FABRICCOL>| &&
  |            <CustomerPO>{ wa_so-customerpo }</CustomerPO>| &&
  |         </SUB2>| &&
  |         <SUB3>| &&
  |            <ACTUAL_GSM>{ wa_so-yy1_gsm_sdi }</ACTUAL_GSM>| &&
  |            <ACTUAL_WIDTH>{ wa_so-yy1_width_sdi }</ACTUAL_WIDTH>| &&
  |            <CHECKDBY>{ wa_data-operatorname }</CHECKDBY>| &&
  |            <INSPECTIONDATE>{ wa_data-inspectiondate }</INSPECTIONDATE>| &&
  |            <StyleNo>{ wa_so-yy1_styleno_sdi }</StyleNo>| &&
  |         </SUB3>| &&
  |      </MAINSUB>| &&
  |      <Table1>| &&
  |<UOM> ({ mat_uom-baseunit })</UOM>| &&
  |<KGYARD>{ kgyardlable }</KGYARD>| .

    CLEAR : wa_data .

    DATA : srno TYPE i .
    DATA : yard      TYPE p LENGTH 16 DECIMALS 3 .

    SORT it_data BY srno .

    LOOP AT it_data INTO wa_data .
      DATA(pw1) = round( val = wa_data-pweaving1 dec = 0 ) .
      DATA(pw2) = round( val = wa_data-pweaving2 dec = 0 ) .
      DATA(pw3) = round( val = wa_data-pweaving3 dec = 0 ) .
      DATA(pw4) = round( val = wa_data-pweaving4 dec = 0 ) .

      DATA(ps1) = round( val = wa_data-pstain1 dec = 0 ) .
      DATA(ps2) = round( val = wa_data-pstain2 dec = 0 ) .
      DATA(ps3) = round( val = wa_data-pstain3 dec = 0 ) .
      DATA(ps4) = round( val = wa_data-pstain4 dec = 0 ) .

      DATA(ph3) = round( val = wa_data-pholes3 dec = 0 ) .
      DATA(ph4) = round( val = wa_data-pholes4 dec = 0 ) .

      DATA(pp41) = round( val = wa_data-ppatta4 dec = 0 ) .
      DATA(pp42) = round( val = wa_data-ppata4 dec = 0 ) .

      DATA(totp) = round( val = wa_data-totalpoints dec = 0 ) .

      SHIFT wa_data-pbowing LEFT DELETING LEADING '0'.



      yard = wa_data-actualfinishqty * c_yard_conv.



*      srno += 1 .
      lv_xml = lv_xml &&

      |         <MAINROW>| &&
      |            <Cell1>{ wa_data-srno ALPHA = OUT }</Cell1>| &&
      |            <Cell2>{ wa_data-group_shade }</Cell2>| &&
      |            <Cell3>{ wa_data-takabatch }</Cell3>| &&
      |            <Cell4>{ wa_data-actualfinishqty }</Cell4>| &&
*      |            <Cell4A>{ wa_data-width }</Cell4A>| &&
      |            <Cell4A>{ wa_data-width }</Cell4A>| &&
      |            <GSM>{ wa_data-gsm }</GSM>| &&

      |            <Cell5>{ pw1 }</Cell5>| &&
      |            <Cell6>{ pw2 }</Cell6>| &&
      |            <Cell7>{ pw3 }</Cell7>| &&
      |            <Cell8>{ pw4 }</Cell8>| &&

      |            <Cell9>{  ps1 }</Cell9>| &&
      |            <Cell10>{ ps2 }</Cell10>| &&
      |            <Cell11>{ ps3 }</Cell11>| &&
      |            <Cell12>{ ps4 }</Cell12>| &&

      |            <Cell13>{ ph3 }</Cell13>| &&
      |            <Cell14>{ ph4 }</Cell14>| &&

      |            <Cell15>{ pp41 }</Cell15>| &&
*      |            <Cell16>{ pp42 }</Cell16>| &&

      |            <Cell17>{ totp }</Cell17>| &&
      |            <Cell18>{ wa_data-points100sq }</Cell18>| &&
      |            <CSV>{ wa_data-csv }</CSV>| &&
      |            <LSW>{ wa_data-lsw }</LSW>| &&
      |            <Bowing>{ wa_data-pbowing  }</Bowing>| &&
      |            <Cell19>{ wa_data-remarks }</Cell19>| &&
      |            <yard>{ yard }</yard>| &&
      |         </MAINROW>|  .

    ENDLOOP.

    lv_xml = lv_xml &&
    |      </Table1>| &&
    |   </BODY>| &&
    |</form1>| .



    CALL METHOD zadobe_print=>adobe(
      EXPORTING
        form_name = 'ZINSPECTION_PRINT'
        xml       = lv_xml
      RECEIVING
        result    = result12 ).


  ENDMETHOD.
ENDCLASS.
