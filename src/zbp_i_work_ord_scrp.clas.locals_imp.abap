CLASS lsc_zi_work_ord_scrp DEFINITION INHERITING FROM cl_abap_behavior_saver.
   PROTECTED SECTION.
     METHODS save_modified REDEFINITION.
 ENDCLASS.

 CLASS lsc_zi_work_ord_scrp IMPLEMENTATION.
   METHOD save_modified.
     DATA wa_data TYPE zdb_work_ord_scr.

     IF update-zi_work_ord_scrp_doc IS NOT INITIAL.
       LOOP AT update-zi_work_ord_scrp_doc INTO DATA(ls_data).
         " Force the save to the database regardless of m_ind
         wa_data-salesorder = ls_data-SalesOrder.

         MODIFY zdb_work_ord_scr FROM @wa_data.
       ENDLOOP.
     ENDIF.
   ENDMETHOD.
 ENDCLASS.

 CLASS lhc_zi_work_ord_scrp_doc DEFINITION INHERITING FROM cl_abap_behavior_handler.
   PRIVATE SECTION.
     METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
       IMPORTING REQUEST requested_authorizations FOR zi_work_ord_scrp_doc RESULT result.


 ENDCLASS.

 CLASS lhc_zi_work_ord_scrp_doc IMPLEMENTATION.
   METHOD get_global_authorizations.
     IF requested_authorizations-%update = if_abap_behv=>mk-on.
       result-%update = if_abap_behv=>auth-allowed.
     ENDIF.

   ENDMETHOD.
 ENDCLASS.


