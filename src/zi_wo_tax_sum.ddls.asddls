@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Aggregation for Tax Invoice'
define view entity ZI_WO_TAX_SUM
  as select from I_SalesOrderItemPricingElement
{
  key SalesOrder,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JOIG' or ConditionType = 'JIIG'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalIGST,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JOCG' or ConditionType = 'JICG'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalCGST,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JOSG' or ConditionType = 'JISG'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalSGST,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JTC2'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalTCS,

      // GST rate (%) taken directly from the pricing condition
      max( case when ConditionType = 'JOIG' or ConditionType = 'JIIG'
                then cast( ConditionRateValue as abap.dec(13,3) )
                else cast( 0 as abap.dec(13,3) ) end ) as IGSTRate,

      max( case when ConditionType = 'JOCG' or ConditionType = 'JICG'
                then cast( ConditionRateValue as abap.dec(13,3) )
                else cast( 0 as abap.dec(13,3) ) end ) as CGSTRate,

      max( case when ConditionType = 'JOSG' or ConditionType = 'JISG'
                then cast( ConditionRateValue as abap.dec(13,3) )
                else cast( 0 as abap.dec(13,3) ) end ) as SGSTRate,

      cast( 'INR' as abap.cuky ) as Currency
}
where ConditionInactiveReason = ''
group by
  SalesOrder
