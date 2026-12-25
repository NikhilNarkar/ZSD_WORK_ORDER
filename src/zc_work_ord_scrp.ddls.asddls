@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Work Order'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: {
  typeName: 'Work Order',
  typeNamePlural: 'Work Orders',
  title: { type: #STANDARD, value: 'SalesOrder' }
}
define root view entity ZC_WORK_ORD_SCRP
  provider contract transactional_query
  as projection on ZI_WORK_ORD_SCRP
{
      @UI.facet: [{ id: 'DocInfo', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'Document Info', position: 10 }]
      
      @UI.lineItem:       [{ position: 10, label: 'Sales Order' }]
      @UI.identification: [{ position: 10, label: 'Sales Order' }]
      @UI.selectionField: [{ position: 10 }]
  key SalesOrder,

      @UI.lineItem:       [{ position: 20, label: 'Order Date' }]
      @UI.identification: [{ position: 20, label: 'Order Date' }]
       @UI.selectionField: [{ position: 20 }]
     @EndUserText.label: 'Order Date'
     @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: false }
      SalesOrderDate,
      
      @UI.lineItem:       [{ position: 30, label: 'Sold-To Party' }]
      @UI.identification: [{ position: 30, label: 'Sold-To Party' }]
       @UI.selectionField: [{ position: 30 }]
         @EndUserText.label: 'Sold-To Party'
      SoldToName,

      // Virtual elements for PDF generation
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_WORK_ORD_VE_SCRP'
      virtual FileName  : abap.char( 50 ),

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_WORK_ORD_VE_SCRP'
      @Semantics.mimeType: true
      virtual MimeType  : abap.char( 50 ),

      @UI.lineItem:       [{ position: 60, label: 'PDF Status' }]
      @UI.identification: [{ position: 60, label: 'PDF Status' }]
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_WORK_ORD_VE_SCRP'
      virtual PdfStatus : abap.char( 255 ),

      @UI.identification: [{ position: 40, label: 'Preview PDF' }]
       @UI.lineItem:       [{ position: 50, label: 'Preview PDF' }]
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_WORK_ORD_VE_SCRP'
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      virtual Attachment : abap.rawstring( 0 )
}
