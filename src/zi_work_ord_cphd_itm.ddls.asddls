@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Helper: Find CPHD Item for Work Order'
define view entity ZI_WORK_ORD_CPHD_ITM 
  as select from I_SalesOrderItem
{
  key SalesOrder,
  min(SalesOrderItem) as CPHD_ItemNo
}
where SalesOrderItemCategory = 'CPHD'
group by SalesOrder
