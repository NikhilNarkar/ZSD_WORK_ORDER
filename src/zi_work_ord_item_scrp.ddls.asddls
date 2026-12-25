@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Work Order Items'
@ObjectModel.supportedCapabilities: [ #OUTPUT_FORM_DATA_PROVIDER ]
define view entity ZI_WORK_ORD_ITEM_SCRP
  as select from I_SalesOrderItem as Item
  
   left outer join I_ProductPlantBasic as PlantBasic 
    on  Item.Product = PlantBasic.Product
    and Item.Plant   = PlantBasic.Plant
  
  // Left outer join to fetch item pricing conditions
  left outer join I_SalesOrderItemPricingElement as Pricing
    on  Item.SalesOrder     = Pricing.SalesOrder
    and Item.SalesOrderItem = Pricing.SalesOrderItem
    and  Pricing.ConditionType = 'ZB00' 
    
  association to parent ZI_WORK_ORD_SCRP as _Header
    on $projection.SalesOrder = _Header.SalesOrder
{
  key Item.SalesOrder,
  key Item.SalesOrderItem,
  
      Item.Material,
      Item.SalesOrderItemText as Description,
      
      // Custom fields from your XML schema
      Item.YY1_MaterialDescriptio_SDI as CustomDescription,
      
       @Semantics.amount.currencyCode: 'Currency'
      Pricing.ConditionRateValue as Price,
      Pricing.ConditionCurrency as Currency,
       PlantBasic.ConsumptionTaxCtrlCode as HSNCode,
      
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      Item.OrderQuantity,
      Item.OrderQuantityUnit,
      
      @Semantics.amount.currencyCode: 'Currency'
      cast( 
        cast( coalesce( Pricing.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) * 
        cast( Item.OrderQuantity as abap.dec( 15, 2 ) ) 
      as abap.dec( 15, 2 ) ) as amt,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Item.NetAmount,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Item.TaxAmount,
      
      Item.TransactionCurrency,
      
      _Header
}
