CLASS zcl_work_ord_ve_scrp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read .

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS get_pdf
      IMPORTING im_v_so   TYPE i_salesorder-salesorder
      EXPORTING ev_error  TYPE string
                ev_pdf    TYPE xstring.
ENDCLASS.



CLASS ZCL_WORK_ORD_VE_SCRP IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    APPEND 'SALESORDER' TO et_requested_orig_elements.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA lt_data TYPE STANDARD TABLE OF zc_work_ord WITH DEFAULT KEY.
    lt_data = CORRESPONDING #( it_original_data ).

    LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<fs>).
      " 1. Instant metadata assignment
      <fs>-FileName  = |WorkOrder_{ <fs>-SalesOrder }.pdf|.
      <fs>-MimeType  = 'application/pdf'.
      <fs>-PdfStatus = 'Click to view PDF'.

      " 2. Generate PDF only if the attachment column is requested
      IF line_exists( it_requested_calc_elements[ table_line = 'ATTACHMENT' ] ).
        get_pdf( EXPORTING im_v_so   = <fs>-SalesOrder
                 IMPORTING ev_error  = DATA(lv_err)
                           ev_pdf    = DATA(lv_pdf) ).

        <fs>-Attachment = lv_pdf.
        IF lv_err IS NOT INITIAL.
          <fs>-PdfStatus = lv_err.
        ENDIF.
      ENDIF.
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_data ).
  ENDMETHOD.


  METHOD get_pdf.
    DATA lv_step TYPE string.
    CLEAR: ev_error, ev_pdf.

    TRY.
        lv_step = 'FDP get_instance (ZSD_WORK_ORD_SCRP)'.
        DATA(lo_fdp) = cl_fp_fdp_services=>get_instance(
          iv_service_definition = `ZSD_WORK_ORD_SCRP`
          iv_max_depth          = 1 ).

        lv_step = 'Set key SALESORDER'.
        DATA(lt_keys) = lo_fdp->get_keys( ).
        ASSIGN lt_keys[ name = 'SALESORDER' ] TO FIELD-SYMBOL(<ls_key>).
        <ls_key>-value = im_v_so.

        lv_step = 'FDP read_to_xml_v2'.
        DATA(lv_xml) = lo_fdp->read_to_xml_v2( it_select = lt_keys ).

        lv_step = 'ADS render_pdf (ZFORM_WORK_ORD_SCRP)'.
        DATA(lo_reader)     = cl_fp_form_reader=>create_form_reader( `ZFORM_WORK_ORD_SCRP` ).
        DATA(lv_xdp_layout) = lo_reader->get_layout( ).

        cl_fp_ads_util=>render_pdf(
          EXPORTING iv_xml_data   = lv_xml
                    iv_xdp_layout = lv_xdp_layout
                    iv_locale     = 'en_US'
          IMPORTING ev_pdf        = ev_pdf ).

      CATCH cx_root INTO DATA(lx_error).
        CLEAR ev_pdf.
        ev_error = |ERROR [{ lv_step }]: { lx_error->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
